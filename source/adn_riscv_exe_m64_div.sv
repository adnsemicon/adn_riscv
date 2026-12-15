/*

# Purpose
This module implements a high-performance 64-bit/32-bit integer divider and remainder unit for the RISC-V M extension. It supports signed and unsigned 64-bit division and remainder (DIV, DIVU, REM, REMU) as well as RV64 32-bit word-sized division and remainder (DIVW, DIVUW, REMW, REMUW) using an iterative radix-4 restoring division architecture with single-cycle fast paths for divide-by-zero and dividend-less-than-divisor cases.

### Use Case
This module is designed to be integrated into the execution stage of a RISC-V processor pipeline alongside the multiplier unit. It handles all integer division and remainder instructions with full RISC-V specification compliance (including divide-by-zero and signed overflow semantics), decoupled via standard ready/valid handshakes and an output pipeline stage.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-15 | Shykul Islam Siam      | Initial version                                        |

Author : Shykul Islam Siam (shykulislam32@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_exe_m64_div
  import adn_riscv_pkg::*;
#(
    parameter bit  EXT_64 = adn_riscv_pkg::generic_EXT_64,  // Enable RV64 word operations
    parameter type ridx_t = adn_riscv_pkg::generic_ridx_t,  // Register index type
    parameter type data_t = adn_riscv_pkg::generic_data_t,  // Register data type
    parameter type addr_t = adn_riscv_pkg::generic_addr_t,  // Address type
    parameter type wb_t   = adn_riscv_pkg::generic_wb_t     // Writeback struct type
) (
    input logic arst_ni,  // Asynchronous reset, active low
    input logic clk_i,    // Clock input

    input  rv_op_t op_i,          // Decoded operation
    input  ridx_t  rd_i,          // Destination register index
    input  data_t  rs1_i,         // Source operand 1 (dividend)
    input  data_t  rs2_i,         // Source operand 2 (divisor)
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
  localparam int N_ITER = XLEN / 2;  // Radix-4 iterations for full XLEN division
  localparam int DW = XLEN + 2;  // Extended partial-remainder / divisor-multiple width

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPES & SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  typedef enum logic [1:0] {
    S_IDLE = 2'd0,
    S_CALC = 2'd1,
    S_DONE = 2'd2
  } div_state_t;

  div_state_t state_r, state_next;

  logic div_in_valid, div_in_ready;
  logic wb_in_valid, wb_in_ready;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // INPUT DECODE & OPERAND CONDITIONING
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic is_div, is_divu, is_rem, is_remu;
  logic is_divw, is_divuw, is_remw, is_remuw;

  always_comb begin
    is_div   = (op_i == DIV);
    is_divu  = (op_i == DIVU);
    is_rem   = (op_i == REM);
    is_remu  = (op_i == REMU);
    is_divw  = EXT_64 && (op_i == DIVW);
    is_divuw = EXT_64 && (op_i == DIVUW);
    is_remw  = EXT_64 && (op_i == REMW);
    is_remuw = EXT_64 && (op_i == REMUW);
  end

  logic this_module;
  always_comb begin
    this_module = is_div | is_divu | is_rem | is_remu | is_divw | is_divuw | is_remw | is_remuw;
  end

  // Handshake only with operations owned by this unit
  always_comb div_in_valid = this_module & task_valid_i;
  always_comb task_ready_o = this_module & div_in_ready;

  logic is_signed, is_rem_op, is_word;
  always_comb begin
    is_signed = is_div | is_rem | is_divw | is_remw;
    is_rem_op = is_rem | is_remu | is_remw | is_remuw;
    is_word   = EXT_64 && (is_divw | is_divuw | is_remw | is_remuw);
  end

  // Extract operands and convert signed values to magnitude + sign
  logic [XLEN-1:0] op_a, op_b;
  logic neg_a, neg_b;
  logic [XLEN-1:0] dividend_mag, divisor_mag;
  logic neg_q, neg_r;

  always_comb begin
    if (is_word) begin
      op_a = is_signed ? XLEN'($signed(rs1_i[31:0])) : XLEN'(rs1_i[31:0]);
      op_b = is_signed ? XLEN'($signed(rs2_i[31:0])) : XLEN'(rs2_i[31:0]);
    end else begin
      op_a = rs1_i[XLEN-1:0];
      op_b = rs2_i[XLEN-1:0];
    end

    neg_a = is_signed & op_a[XLEN-1];
    neg_b = is_signed & op_b[XLEN-1];

    dividend_mag = neg_a ? (~op_a + XLEN'(1)) : op_a;
    divisor_mag = neg_b ? (~op_b + XLEN'(1)) : op_b;

    neg_q = neg_a ^ neg_b;
    neg_r = neg_a;
  end

  // Precompute 1x, 2x, 3x divisor multiples for radix-4 restoring step
  logic [DW-1:0] d1_pre, d2_pre, d3_pre;
  always_comb begin
    d1_pre = DW'(divisor_mag);
    d2_pre = {1'b0, divisor_mag, 1'b0};
    d3_pre = d2_pre + d1_pre;
  end

  // Shift 32-bit word dividend into upper half so word ops complete in 16 radix-4 steps
  logic [XLEN-1:0] word_init_quot;
  generate
    if (EXT_64) begin : gen_word_init
      always_comb word_init_quot = {dividend_mag[31:0], 32'd0};
    end else begin : gen_no_word_init
      always_comb word_init_quot = '0;
    end
  endgenerate

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // RADIX-4 RESTORING DIVIDER FSM
  //////////////////////////////////////////////////////////////////////////////////////////////////

  ridx_t rd_r;
  logic  word_r;
  logic  is_rem_r;
  logic  neg_q_r;
  logic  neg_r_r;
  logic [DW-1:0] d1_r, d2_r, d3_r;
  logic [XLEN-1:0] rem_r;
  logic [XLEN-1:0] quot_r;
  logic [     5:0] cnt_r;

  // Radix-4 iteration combinational step
  logic [  DW-1:0] rem_shift;
  logic [DW:0] diff1, diff2, diff3;
  logic [   1:0]   q_dig;
  logic [DW-1:0]   rem_next;

  always_comb begin
    rem_shift = {rem_r, quot_r[XLEN-1:XLEN-2]};

    diff1 = {1'b0, rem_shift} - {1'b0, d1_r};
    diff2 = {1'b0, rem_shift} - {1'b0, d2_r};
    diff3 = {1'b0, rem_shift} - {1'b0, d3_r};

    if (!diff3[DW]) begin
      q_dig    = 2'd3;
      rem_next = diff3[DW-1:0];
    end else if (!diff2[DW]) begin
      q_dig    = 2'd2;
      rem_next = diff2[DW-1:0];
    end else if (!diff1[DW]) begin
      q_dig    = 2'd1;
      rem_next = diff1[DW-1:0];
    end else begin
      q_dig    = 2'd0;
      rem_next = rem_shift;
    end
  end

  // Control signals per state
  always_comb begin
    div_in_ready = 1'b0;
    wb_in_valid  = 1'b0;
    state_next   = state_r;

    case (state_r)
      S_IDLE: begin
        div_in_ready = arst_ni;
        if (div_in_valid) begin
          if ((divisor_mag == '0) || (dividend_mag < divisor_mag)) begin
            state_next = S_DONE;
          end else begin
            state_next = S_CALC;
          end
        end
      end

      S_CALC: begin
        if (cnt_r == 6'd0) begin
          state_next = S_DONE;
        end
      end

      S_DONE: begin
        wb_in_valid = 1'b1;
        if (wb_in_ready) begin
          state_next = S_IDLE;
        end
      end

      default: begin
        state_next = S_IDLE;
      end
    endcase
  end

  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (!arst_ni) begin
      state_r  <= S_IDLE;
      rd_r     <= '0;
      word_r   <= 1'b0;
      is_rem_r <= 1'b0;
      neg_q_r  <= 1'b0;
      neg_r_r  <= 1'b0;
      d1_r     <= '0;
      d2_r     <= '0;
      d3_r     <= '0;
      rem_r    <= '0;
      quot_r   <= '0;
      cnt_r    <= '0;
    end else begin
      state_r <= state_next;

      case (state_r)
        S_IDLE: begin
          if (div_in_valid) begin
            rd_r     <= rd_i;
            word_r   <= is_word;
            is_rem_r <= is_rem_op;
            d1_r     <= d1_pre;
            d2_r     <= d2_pre;
            d3_r     <= d3_pre;

            if (divisor_mag == '0) begin
              // RISC-V divide-by-zero: quotient = all 1s, remainder = dividend
              neg_q_r <= 1'b0;
              neg_r_r <= 1'b0;
              quot_r  <= '1;
              rem_r   <= op_a;
              cnt_r   <= '0;
            end else if (dividend_mag < divisor_mag) begin
              // Fast path when |dividend| < |divisor|: quotient = 0, remainder = dividend
              neg_q_r <= neg_q;
              neg_r_r <= neg_r;
              quot_r  <= '0;
              rem_r   <= dividend_mag;
              cnt_r   <= '0;
            end else begin
              neg_q_r <= neg_q;
              neg_r_r <= neg_r;
              rem_r   <= '0;
              quot_r  <= is_word ? word_init_quot : dividend_mag;
              cnt_r   <= is_word ? 6'd15 : 6'(N_ITER - 1);
            end
          end
        end

        S_CALC: begin
          rem_r  <= rem_next[XLEN-1:0];
          quot_r <= {quot_r[XLEN-3:0], q_dig};
          if (cnt_r != 6'd0) begin
            cnt_r <= cnt_r - 6'd1;
          end
        end

        default: begin
        end
      endcase
    end
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGN CORRECTION, WORD EXTENSION & OUTPUT PIPELINE
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic [XLEN-1:0] final_quot;
  logic [XLEN-1:0] final_rem;
  logic [XLEN-1:0] raw_res;
  logic [XLEN-1:0] final_res;
  logic [     1:0] size_d;

  always_comb begin
    final_quot = neg_q_r ? (~quot_r + XLEN'(1)) : quot_r;
    final_rem  = neg_r_r ? (~rem_r + XLEN'(1)) : rem_r;
    raw_res    = is_rem_r ? final_rem : final_quot;
    final_res  = (EXT_64 && word_r) ? XLEN'($signed(raw_res[31:0])) : raw_res;
    size_d     = (EXT_64 && !word_r) ? 2'd3 : 2'd2;
  end

  logic  [XLEN-1:0] wb_data;
  ridx_t            wb_ridx;
  logic  [     1:0] wb_size;

  adn_common_pipeline #(
      .DATA_WIDTH($bits({wb_data, wb_size, wb_ridx}))
  ) u_wb (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),
      .clear_i('0),

      .data_in_i      ({final_res, size_d, rd_r}),
      .data_in_valid_i(wb_in_valid),
      .data_in_ready_o(wb_in_ready),

      .data_out_o      ({wb_data, wb_size, wb_ridx}),
      .data_out_valid_o(wb_valid_o),
      .data_out_ready_i(wb_ready_i)
  );

  always_comb begin
    wb_o.data = data_t'(wb_data);
    wb_o.ridx = wb_ridx;
    wb_o.size = wb_size;
    wb_o.sign = 1'b1;  // Sign-extend (*W results are sign-extended to 64)
  end

endmodule
