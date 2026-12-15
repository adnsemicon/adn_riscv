/*

# Purpose
This module implements a high-performance 64-bit integer multiplier for the RISC-V architecture. It supports standard multiplication (MUL), high-part multiplication (MULH, MULHSU, MULHU), and word-sized multiplication (MULW) operations using a multi-stage pipelined architecture.

### Use Case
This module is designed to be integrated into the execution stage of a 64-bit RISC-V processor pipeline. It serves as the primary arithmetic unit for integer multiplication instructions. By utilizing a multi-stage pipeline, it balances high throughput with timing constraints, allowing the processor to handle complex multiplication operations without stalling the execution flow. It is particularly useful in compute-intensive applications requiring frequent 64-bit arithmetic operations.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-09-01 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-09-01 | Foez Ahmed      | Stable release                                         |
| 2.0      | 2026-12-13 | Foez Ahmed      | Familiar structure                                     |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_exe_m64_mult
  import adn_riscv_pkg::*;
#(
    parameter bit  EXT_64 = adn_riscv_pkg::generic_EXT_64,
    parameter type ridx_t = adn_riscv_pkg::generic_ridx_t,
    parameter type data_t = adn_riscv_pkg::generic_data_t,
    parameter type addr_t = adn_riscv_pkg::generic_addr_t,
    parameter type wb_t   = adn_riscv_pkg::generic_wb_t
) (
    input logic arst_ni,  // Asynchronous reset, active low
    input logic clk_i,    // Clock input

    input  rv_op_t op_i,          // Decoded operation
    input  ridx_t  rd_i,          // Destination register index
    input  data_t  rs1_i,         // Source operand 1 (multiplicand)
    input  data_t  rs2_i,         // Source operand 2 (multiplier)
    input  logic   task_valid_i,  // Task valid
    output logic   task_ready_o,  // Task accepted (only for ops owned by this module)

    output wb_t  wb_o,        // Writeback (data/ridx/size/sign)
    output logic wb_valid_o,  // Writeback valid
    input  logic wb_ready_i   // Writeback ready
);

`ifdef SIMULATION
  always_ff @(posedge clk_i) begin
    if (task_valid_i & task_ready_o) begin
      $display("\033[1;32m%m::%s\033[0m [%0t]", op_i.name, $realtime);
    end
  end
`endif

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS GENERATED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam int XLEN = EXT_64 ? 64 : 32;  // Operand width
  localparam int NIB = XLEN / 4;  // Number of radix-16 digits in the multiplier
  localparam int GRP = NIB / 4;  // Number of 4-digit groups summed in stage 1
  localparam int PW = XLEN + 4;  // Partial product width (multiplicand x 4-bit digit)
  localparam int GW = XLEN + 16;  // Group sum width (4 digits => +12 shift)
  localparam int RW = 2 * XLEN;  // Full product width

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic q0_valid, q0_ready;  // Input -> stage 0 handshake
  logic q0_q1_valid, q0_q1_ready;  // Stage 0 -> stage 1 handshake
  logic q1_q2_valid, q1_q2_ready;  // Stage 1 -> stage 2 handshake

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PIPELINE Q0 : OPERAND CONDITIONING & PARTIAL PRODUCT PRECOMPUTE
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Operation decode
  logic is_mul, is_mulh, is_mulhsu, is_mulhu, is_mulw;
  always_comb begin
    is_mul    = (op_i == MUL);
    is_mulh   = (op_i == MULH);
    is_mulhsu = (op_i == MULHSU);
    is_mulhu  = (op_i == MULHU);
    is_mulw   = EXT_64 && (op_i == MULW);
  end

  logic this_module;
  always_comb this_module = is_mul | is_mulh | is_mulhsu | is_mulhu | is_mulw;

  // Input handshake
  always_comb q0_valid = this_module & task_valid_i;
  always_comb task_ready_o = this_module & q0_ready;

  // Operands converted to magnitude + sign
  logic [XLEN-1:0] multiplier;
  logic [XLEN-1:0] multiplicand;
  logic            negative;

  always_comb begin
    multiplier   = rs2_i[XLEN-1:0];
    multiplicand = rs1_i[XLEN-1:0];
    negative     = '0;

    // MULW: operate on sign-extended lower words (only exists for RV64)
    if (is_mulw) begin
      multiplier   = XLEN'($signed(rs2_i[31:0]));
      multiplicand = XLEN'($signed(rs1_i[31:0]));
    end

    if (is_mul | is_mulh | is_mulw) begin
      negative = multiplier[XLEN-1] ^ multiplicand[XLEN-1];
      if (multiplier[XLEN-1]) multiplier = ~multiplier + 1;
      if (multiplicand[XLEN-1]) multiplicand = ~multiplicand + 1;
    end else if (is_mulhsu) begin
      negative = multiplicand[XLEN-1];
      if (multiplicand[XLEN-1]) multiplicand = ~multiplicand + 1;
    end
  end

  // Select upper half of the product
  logic upper;
  always_comb upper = is_mulh | is_mulhsu | is_mulhu;

  // Word-size result (MULW)
  logic word;
  always_comb word = is_mulw;

  // Precomputed odd multiples of the multiplicand (even ones derived by shifting)
  logic [PW-1:0] res_0001, res_0011, res_0101, res_0111;
  logic [PW-1:0] res_1001, res_1011, res_1101, res_1111;

  always_comb begin
    res_0001 = PW'(multiplicand);
    res_0011 = {res_0001, 1'b0} + res_0001;
    res_0111 = {res_0001, 2'b0} + res_0011;
    res_0101 = {res_0001, 2'b0} + res_0001;
    res_1001 = {res_0001, 3'b0} + res_0001;
    res_1011 = {res_0001, 1'b0} + res_1001;
    res_1101 = {res_0001, 2'b0} + res_1001;
    res_1111 = {res_0011, 2'b0} + res_0011;
  end

  ridx_t rd_q0;
  logic word_q0, upper_q0, negative_q0;
  logic [PW-1:0] res_0001_q0, res_0011_q0, res_0101_q0, res_0111_q0;
  logic [PW-1:0] res_1001_q0, res_1011_q0, res_1101_q0, res_1111_q0;
  logic [XLEN-1:0] multiplier_q0;

  adn_common_pipeline #(
      .DATA_WIDTH($bits(
          {
            rd_q0,
            word_q0,
            upper_q0,
            negative_q0,
            res_0001_q0,
            res_0011_q0,
            res_0101_q0,
            res_0111_q0,
            res_1001_q0,
            res_1011_q0,
            res_1101_q0,
            res_1111_q0,
            multiplier_q0
          }
      ))
  ) u_q0 (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),
      .clear_i('0),

      .data_in_i({
        rd_i,
        word,
        upper,
        negative,
        res_0001,
        res_0011,
        res_0101,
        res_0111,
        res_1001,
        res_1011,
        res_1101,
        res_1111,
        multiplier
      }),
      .data_in_valid_i(q0_valid),
      .data_in_ready_o(q0_ready),

      .data_out_o({
        rd_q0,
        word_q0,
        upper_q0,
        negative_q0,
        res_0001_q0,
        res_0011_q0,
        res_0101_q0,
        res_0111_q0,
        res_1001_q0,
        res_1011_q0,
        res_1101_q0,
        res_1111_q0,
        multiplier_q0
      }),
      .data_out_valid_o(q0_q1_valid),
      .data_out_ready_i(q0_q1_ready)
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PIPELINE Q1 : DIGIT SELECTION & GROUP SUMMATION
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // All 16 multiples of the multiplicand
  logic [15:0][PW-1:0] mult_tbl;
  logic [NIB-1:0][PW-1:0] xbar_out;

  always_comb begin
    mult_tbl['b0000] = '0;
    mult_tbl['b0001] = res_0001_q0;
    mult_tbl['b0010] = {res_0001_q0, 1'b0};
    mult_tbl['b0011] = res_0011_q0;
    mult_tbl['b0100] = {res_0001_q0, 2'b0};
    mult_tbl['b0101] = res_0101_q0;
    mult_tbl['b0110] = {res_0011_q0, 1'b0};
    mult_tbl['b0111] = res_0111_q0;
    mult_tbl['b1000] = {res_0001_q0, 3'b0};
    mult_tbl['b1001] = res_1001_q0;
    mult_tbl['b1010] = {res_0101_q0, 1'b0};
    mult_tbl['b1011] = res_1011_q0;
    mult_tbl['b1100] = {res_0011_q0, 2'b0};
    mult_tbl['b1101] = res_1101_q0;
    mult_tbl['b1110] = {res_0111_q0, 1'b0};
    mult_tbl['b1111] = res_1111_q0;
  end

  // Each multiplier digit selects its partial product
  adn_common_xbar #(
      .NUM_INPUTS (16),
      .NUM_OUTPUTS(NIB),
      .DATA_WIDTH (PW)
  ) u_xbar (
      .in_i (mult_tbl),
      .out_o(xbar_out),
      .sel_i(multiplier_q0)
  );

  // Sum every 4 consecutive digit products
  logic [GRP-1:0][GW-1:0] grp_sum;

  always_comb begin
    for (int i = 0; i < GRP; i++) begin
      grp_sum[i] = (GW'(xbar_out[4*i+3]) << 12) + (GW'(xbar_out[4*i+2]) << 8)
                 + (GW'(xbar_out[4*i+1]) << 4) + GW'(xbar_out[4*i]);
    end
  end

  ridx_t rd_q1;
  logic word_q1, upper_q1, negative_q1;
  logic [GRP-1:0][GW-1:0] grp_sum_q1;

  adn_common_pipeline #(
      .DATA_WIDTH($bits({rd_q1, word_q1, upper_q1, negative_q1, grp_sum_q1}))
  ) u_q1 (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),
      .clear_i('0),

      .data_in_i({rd_q0, word_q0, upper_q0, negative_q0, grp_sum}),
      .data_in_valid_i(q0_q1_valid),
      .data_in_ready_o(q0_q1_ready),

      .data_out_o({rd_q1, word_q1, upper_q1, negative_q1, grp_sum_q1}),
      .data_out_valid_o(q1_q2_valid),
      .data_out_ready_i(q1_q2_ready)
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PIPELINE Q2 : FINAL ACCUMULATION, SIGN FIX & HALF SELECT
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic [  RW-1:0] final_sum;
  logic [  RW-1:0] signed_res;
  logic [XLEN-1:0] final_res;

  always_comb begin
    final_sum = '0;
    for (int i = 0; i < GRP; i++) final_sum += RW'(grp_sum_q1[i]) << (16 * i);
  end

  always_comb signed_res = negative_q1 ? ~final_sum + 1 : final_sum;

  always_comb final_res = upper_q1 ? signed_res[RW-1:XLEN] : signed_res[XLEN-1:0];

  // Writeback size: 2=word, 3=double. Extension to XLEN is done outside.
  logic [1:0] size_q1;
  always_comb size_q1 = (EXT_64 && !word_q1) ? 2'd3 : 2'd2;

  logic  [XLEN-1:0] wb_data;
  ridx_t            wb_ridx;
  logic  [     1:0] wb_size;

  adn_common_pipeline #(
      .DATA_WIDTH($bits({wb_data, wb_size, wb_ridx}))
  ) u_q2 (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),
      .clear_i('0),

      .data_in_i({final_res, size_q1, rd_q1}),
      .data_in_valid_i(q1_q2_valid),
      .data_in_ready_o(q1_q2_ready),

      .data_out_o({wb_data, wb_size, wb_ridx}),
      .data_out_valid_o(wb_valid_o),
      .data_out_ready_i(wb_ready_i)
  );

  always_comb begin
    wb_o.data = data_t'(wb_data);
    wb_o.ridx = wb_ridx;
    wb_o.size = wb_size;
    wb_o.sign = 1'b1;  // Sign-extend (MULW result is sign-extended to 64)
  end

endmodule
