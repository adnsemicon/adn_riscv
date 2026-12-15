/*

| TEST CASE | TEST NAME           | DATE       | AUTHOR     | DESCRIPTION                                                                |
|-----------|---------------------|------------|------------|----------------------------------------------------------------------------|
| TC_001    | `reset_idle`        | 2026-12-15 | Shykul Islam Siam | Verifies divider behavior while idle after reset.                          |
| TC_002    | `div_basic`         | 2026-12-15 | Shykul Islam Siam | Verifies basic signed DIV operations.                                      |
| TC_003    | `div_sign_cases`    | 2026-12-15 | Shykul Islam Siam | Verifies signed DIV truncation toward zero across all sign combinations.   |
| TC_004    | `divu_basic`        | 2026-12-15 | Shykul Islam Siam | Verifies unsigned DIVU operations including full 64-bit MSB operands.      |
| TC_005    | `rem_basic`         | 2026-12-15 | Shykul Islam Siam | Verifies signed REM remainder sign matches dividend.                       |
| TC_006    | `remu_basic`        | 2026-12-15 | Shykul Islam Siam | Verifies unsigned REMU operations.                                         |
| TC_007    | `divw_remw_basic`   | 2026-12-15 | Shykul Islam Siam | Verifies signed 32-bit DIVW/REMW operations and sign extension.            |
| TC_008    | `divuw_remuw_basic` | 2026-12-15 | Shykul Islam Siam | Verifies unsigned 32-bit DIVUW/REMUW operations and 64-bit sign extension. |
| TC_009    | `divide_by_zero`    | 2026-12-15 | Shykul Islam Siam | Verifies RISC-V divide-by-zero semantics for all 8 instructions.           |
| TC_010    | `signed_overflow`   | 2026-12-15 | Shykul Islam Siam | Verifies RISC-V signed overflow (INT_MIN / -1) semantics.                  |
| TC_011    | `boundary_values`   | 2026-12-15 | Shykul Islam Siam | Verifies zero dividend, div-by-1, x/x, |rs1|<|rs2|, and min/max bounds.    |
| TC_012    | `backpressure`      | 2026-12-15 | Shykul Islam Siam | Verifies output holding and queued next op when wb_ready_i is deasserted.  |
| TC_013    | `non_div_op_ignored`| 2026-12-15 | Shykul Islam Siam | Verifies task_ready_o stays low and no output fires for non-divide ops.    |
| TC_014    | `mixed_operations`  | 2026-12-15 | Shykul Islam Siam | Verifies all 8 divide/remainder instructions in mixed back-to-back order.  |
| TC_015    | `randomized`        | 2026-12-15 | Shykul Islam Siam | Verifies all 8 divide/remainder modes using randomized + edge operands.    |
| --------- | `all`               | 2026-12-15 | Shykul Islam Siam | Runs the complete divider test suite.                                      |

| REVISION | DATE       | AUTHOR     | DESCRIPTION     |
|----------|------------|------------|-----------------|
| 0.1      | 2026-12-15 | Shykul Islam Siam | Initial version |

Author : Shykul Islam Siam (shykulislam32@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_exe_m64_div_tb;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  `include "vip/adn_common_tb_headers.sv"

  import adn_riscv_pkg::*;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam time CLK_PERIOD = 10ns;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic                              clk_i;
  logic                              arst_ni;

  rv_op_t                            op_i;
  logic                       [ 5:0] rd_i;
  logic                       [63:0] rs1_i;
  logic                       [63:0] rs2_i;
  logic                              valid_i;
  logic                              ready_o;

  adn_riscv_pkg::generic_wb_t        wb_o;
  logic                       [63:0] wr_data_o;
  logic                       [ 1:0] wr_size_o;
  logic                       [ 5:0] wr_addr_o;
  logic                              valid_o;
  logic                              ready_i;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // DUT
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_riscv_exe_m64_div #(
      .EXT_64(1)
  ) dut (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),

      .op_i        (op_i),
      .rd_i        (rd_i),
      .rs1_i       (rs1_i),
      .rs2_i       (rs2_i),
      .task_valid_i(valid_i),
      .task_ready_o(ready_o),

      .wb_o      (wb_o),
      .wb_valid_o(valid_o),
      .wb_ready_i(ready_i)
  );

  assign wr_data_o = wb_o.data;
  assign wr_size_o = wb_o.size;
  assign wr_addr_o = wb_o.ridx;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // CLOCK
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin
    clk_i = 1'b0;
    forever begin
      #(CLK_PERIOD / 2);
      clk_i = ~clk_i;
    end
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // RESET
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic reset_dut();
    arst_ni = 1'b0;
    op_i    = INVALID_INSTRUCTION;
    rs1_i   = '0;
    rs2_i   = '0;
    rd_i    = '0;
    valid_i = 1'b0;
    ready_i = 1'b1;

    repeat (3) @(posedge clk_i);
    arst_ni = 1'b1;
    @(posedge clk_i);
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // GOLDEN REFERENCE MODEL
  //////////////////////////////////////////////////////////////////////////////////////////////////

  function automatic logic [63:0] calculate_expected(input logic [63:0] rs1, input logic [63:0] rs2,
                                                     input rv_op_t op);
    logic signed [63:0] s_rs1;
    logic signed [63:0] s_rs2;
    logic signed [31:0] s_rs1_w;
    logic signed [31:0] s_rs2_w;
    logic        [31:0] u_rs1_w;
    logic        [31:0] u_rs2_w;
    logic        [31:0] res32;
    logic        [63:0] result;

    s_rs1   = $signed(rs1);
    s_rs2   = $signed(rs2);
    s_rs1_w = $signed(rs1[31:0]);
    s_rs2_w = $signed(rs2[31:0]);
    u_rs1_w = rs1[31:0];
    u_rs2_w = rs2[31:0];
    result  = 64'd0;

    case (op)
      DIV: begin
        if (rs2 == 64'd0) begin
          result = 64'hFFFF_FFFF_FFFF_FFFF;
        end else if ((rs1 == 64'h8000_0000_0000_0000) && (rs2 == 64'hFFFF_FFFF_FFFF_FFFF)) begin
          result = 64'h8000_0000_0000_0000;
        end else begin
          result = $unsigned(s_rs1 / s_rs2);
        end
      end

      DIVU: begin
        if (rs2 == 64'd0) begin
          result = 64'hFFFF_FFFF_FFFF_FFFF;
        end else begin
          result = $unsigned(rs1) / $unsigned(rs2);
        end
      end

      REM: begin
        if (rs2 == 64'd0) begin
          result = rs1;
        end else if ((rs1 == 64'h8000_0000_0000_0000) && (rs2 == 64'hFFFF_FFFF_FFFF_FFFF)) begin
          result = 64'd0;
        end else begin
          result = $unsigned(s_rs1 % s_rs2);
        end
      end

      REMU: begin
        if (rs2 == 64'd0) begin
          result = rs1;
        end else begin
          result = $unsigned(rs1) % $unsigned(rs2);
        end
      end

      DIVW: begin
        if (u_rs2_w == 32'd0) begin
          result = 64'hFFFF_FFFF_FFFF_FFFF;
        end else if ((u_rs1_w == 32'h8000_0000) && (u_rs2_w == 32'hFFFF_FFFF)) begin
          result = 64'hFFFF_FFFF_8000_0000;
        end else begin
          res32  = $unsigned(s_rs1_w / s_rs2_w);
          result = {{32{res32[31]}}, res32};
        end
      end

      DIVUW: begin
        if (u_rs2_w == 32'd0) begin
          result = 64'hFFFF_FFFF_FFFF_FFFF;
        end else begin
          res32  = $unsigned(u_rs1_w) / $unsigned(u_rs2_w);
          result = {{32{res32[31]}}, res32};
        end
      end

      REMW: begin
        if (u_rs2_w == 32'd0) begin
          result = {{32{u_rs1_w[31]}}, u_rs1_w};
        end else if ((u_rs1_w == 32'h8000_0000) && (u_rs2_w == 32'hFFFF_FFFF)) begin
          result = 64'd0;
        end else begin
          res32  = $unsigned(s_rs1_w % s_rs2_w);
          result = {{32{res32[31]}}, res32};
        end
      end

      REMUW: begin
        if (u_rs2_w == 32'd0) begin
          result = {{32{u_rs1_w[31]}}, u_rs1_w};
        end else begin
          res32  = $unsigned(u_rs1_w) % $unsigned(u_rs2_w);
          result = {{32{res32[31]}}, res32};
        end
      end

      default: result = 64'd0;
    endcase

    return result;
  endfunction

  function automatic logic [1:0] expected_op_size(input rv_op_t op);
    case (op)
      DIVW, DIVUW, REMW, REMUW: return 2'b10;
      default:                  return 2'b11;
    endcase
  endfunction

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TRANSACTION HELPERS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic issue_operation(input logic [63:0] rs1, input logic [63:0] rs2,
                                 input logic [5:0] rd, input rv_op_t op);
    @(negedge clk_i);
    rs1_i   = rs1;
    rs2_i   = rs2;
    rd_i    = rd;
    op_i    = op;
    valid_i = 1'b1;

    do begin
      @(posedge clk_i);
    end while (!ready_o);

    @(negedge clk_i);
    valid_i = 1'b0;
    op_i    = INVALID_INSTRUCTION;
  endtask

  task automatic wait_result(input logic [63:0] expected_data, input logic [5:0] expected_rd,
                             input logic [1:0] expected_size, input string case_name);
    logic pass;
    int   timeout_cnt;

    timeout_cnt = 0;
    while (!valid_o) begin
      @(posedge clk_i);
      timeout_cnt++;
      if (timeout_cnt > 100) begin
        $display("FAIL: %-40s | TIMEOUT waiting for valid_o", case_name);
        note_case(1'b0);
        return;
      end
    end

    #1;

    pass = (wr_data_o === expected_data) &&
           (wr_addr_o === expected_rd)   &&
           (wr_size_o === expected_size) &&
           (wb_o.sign === 1'b1);

    if (pass) begin
      if (debug) begin
        $display("PASS: %-40s | DATA=%h | RD=%0d | SIZE=%b | SIGN=%b", case_name, wr_data_o,
                 wr_addr_o, wr_size_o, wb_o.sign);
      end
    end else begin
      $display(
          "FAIL: %-40s | DATA=%h (exp=%h) | RD=%0d (exp=%0d) | SIZE=%b (exp=%b) | SIGN=%b (exp=1)",
          case_name, wr_data_o, expected_data, wr_addr_o, expected_rd, wr_size_o, expected_size,
          wb_o.sign);
    end

    note_case(pass);

    @(posedge clk_i);
  endtask

  task automatic run_operation(input logic [63:0] rs1, input logic [63:0] rs2, input logic [5:0] rd,
                               input rv_op_t op, input string case_name);
    logic [63:0] expected_data;
    logic [ 1:0] expected_size;

    expected_data = calculate_expected(rs1, rs2, op);
    expected_size = expected_op_size(op);
    ready_i       = 1'b1;

    issue_operation(rs1, rs2, rd, op);
    wait_result(expected_data, rd, expected_size, case_name);
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 1: RESET / IDLE
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_1_reset_idle();
    $display("\n========== TEST 1: RESET / IDLE ==========");
    reset_dut();
    #1;

    if (!valid_o && !ready_o) begin
      $display("PASS: TEST 1: RESET / IDLE");
      note_case(1'b1);
    end else begin
      $display("FAIL: TEST 1: RESET / IDLE | valid_o=%b ready_o=%b", valid_o, ready_o);
      note_case(1'b0);
    end
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 2: DIV BASIC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_2_div_basic();
    $display("\n========== TEST 2: DIV BASIC ==========");
    reset_dut();

    run_operation(64'd21, 64'd7, 6'd1, DIV, "TEST 2.1: 21 / 7");
    run_operation(64'd100, 64'd9, 6'd2, DIV, "TEST 2.2: 100 / 9");
    run_operation(64'd123456789012345, 64'd6789, 6'd3, DIV, "TEST 2.3: 64-bit POS / POS");
    run_operation(64'h7FFF_FFFF_FFFF_FFFF, 64'd3, 6'd4, DIV, "TEST 2.4: INT64_MAX / 3");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 3: DIV SIGN CASES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_3_div_sign_cases();
    $display("\n========== TEST 3: DIV SIGN CASES ==========");
    reset_dut();

    run_operation(64'd23, 64'd5, 6'd1, DIV, "TEST 3.1: +23 / +5");
    run_operation(-64'sd23, 64'd5, 6'd2, DIV, "TEST 3.2: -23 / +5");
    run_operation(64'd23, -64'sd5, 6'd3, DIV, "TEST 3.3: +23 / -5");
    run_operation(-64'sd23, -64'sd5, 6'd4, DIV, "TEST 3.4: -23 / -5");
    run_operation(64'h8000_0000_0000_0000, 64'd2, 6'd5, DIV, "TEST 3.5: INT64_MIN / 2");
    run_operation(64'h8000_0000_0000_0000, -64'sd2, 6'd6, DIV, "TEST 3.6: INT64_MIN / -2");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 4: DIVU BASIC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_4_divu_basic();
    $display("\n========== TEST 4: DIVU BASIC ==========");
    reset_dut();

    run_operation(64'd100, 64'd7, 6'd1, DIVU, "TEST 4.1: 100 / 7");
    run_operation(64'hFFFF_FFFF_FFFF_FFFF, 64'd2, 6'd2, DIVU, "TEST 4.2: UINT64_MAX / 2");
    run_operation(64'hFFFF_FFFF_FFFF_FFFF, 64'h0000_0001_0000_0001, 6'd3, DIVU,
                  "TEST 4.3: UINT64_MAX / (2^32+1)");
    run_operation(64'h8000_0000_0000_0000, 64'h8000_0000_0000_0000, 6'd4, DIVU,
                  "TEST 4.4: 2^63 / 2^63");
    run_operation(64'hFFFF_FFFF_FFFF_FFFF, 64'h8000_0000_0000_0000, 6'd5, DIVU,
                  "TEST 4.5: UINT64_MAX / 2^63");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 5: REM BASIC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_5_rem_basic();
    $display("\n========== TEST 5: REM BASIC ==========");
    reset_dut();

    run_operation(64'd23, 64'd5, 6'd1, REM, "TEST 5.1: +23 % +5");
    run_operation(-64'sd23, 64'd5, 6'd2, REM, "TEST 5.2: -23 % +5");
    run_operation(64'd23, -64'sd5, 6'd3, REM, "TEST 5.3: +23 % -5");
    run_operation(-64'sd23, -64'sd5, 6'd4, REM, "TEST 5.4: -23 % -5");
    run_operation(-64'sd25, 64'd5, 6'd5, REM, "TEST 5.5: -25 % +5 (exact)");
    run_operation(64'h8000_0000_0000_0000, 64'd3, 6'd6, REM, "TEST 5.6: INT64_MIN % 3");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 6: REMU BASIC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_6_remu_basic();
    $display("\n========== TEST 6: REMU BASIC ==========");
    reset_dut();

    run_operation(64'd23, 64'd5, 6'd1, REMU, "TEST 6.1: 23 % 5");
    run_operation(64'hFFFF_FFFF_FFFF_FFFF, 64'd10, 6'd2, REMU, "TEST 6.2: UINT64_MAX % 10");
    run_operation(64'hFFFF_FFFF_FFFF_FFFF, 64'h8000_0000_0000_0001, 6'd3, REMU,
                  "TEST 6.3: UINT64_MAX % (2^63+1)");
    run_operation(64'hFFFF_FFFF_FFFF_FFFE, 64'hFFFF_FFFF_FFFF_FFFF, 6'd4, REMU,
                  "TEST 6.4: (UINT64_MAX-1) % UINT64_MAX");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 7: DIVW / REMW BASIC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_7_divw_remw_basic();
    $display("\n========== TEST 7: DIVW / REMW BASIC ==========");
    reset_dut();

    // Upper 32 bits must be ignored for *W instructions
    run_operation(64'hDEAD_BEEF_0000_0017, 64'hCAFE_BABE_0000_0005, 6'd1, DIVW,
                  "TEST 7.1: DIVW +23 / +5 (dirty hi32)");
    run_operation(64'h1234_5678_FFFF_FFE9, 64'h0000_0000_0000_0005, 6'd2, DIVW,
                  "TEST 7.2: DIVW -23 / +5");
    run_operation(64'h0000_0000_0000_0017, 64'h0000_0000_FFFF_FFFB, 6'd3, DIVW,
                  "TEST 7.3: DIVW +23 / -5");
    run_operation(64'h0000_0000_8000_0000, 64'h0000_0000_0000_0002, 6'd4, DIVW,
                  "TEST 7.4: DIVW INT32_MIN / 2");
    run_operation(64'hAAAA_BBBB_FFFF_FFE9, 64'hCCCC_DDDD_0000_0005, 6'd5, REMW,
                  "TEST 7.5: REMW -23 % +5 (dirty hi32)");
    run_operation(64'h0000_0000_0000_0017, 64'h0000_0000_FFFF_FFFB, 6'd6, REMW,
                  "TEST 7.6: REMW +23 % -5");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 8: DIVUW / REMUW BASIC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_8_divuw_remuw_basic();
    $display("\n========== TEST 8: DIVUW / REMUW BASIC ==========");
    reset_dut();

    // Results with bit 31 == 1 must be sign-extended to 64 bits
    run_operation(64'hDEAD_BEEF_FFFF_FFFF, 64'hCAFE_BABE_0000_0001, 6'd1, DIVUW,
                  "TEST 8.1: DIVUW UINT32_MAX / 1 (sext)");
    run_operation(64'h0000_0000_FFFF_FFFF, 64'h0000_0000_0000_0002, 6'd2, DIVUW,
                  "TEST 8.2: DIVUW UINT32_MAX / 2");
    run_operation(64'hFFFF_FFFF_8000_0005, 64'hFFFF_FFFF_8000_0006, 6'd3, REMUW,
                  "TEST 8.3: REMUW |a|<|b| (sext bit31)");
    run_operation(64'h1111_2222_FFFF_FFFF, 64'h3333_4444_0000_000A, 6'd4, REMUW,
                  "TEST 8.4: REMUW UINT32_MAX % 10");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 9: DIVIDE BY ZERO
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_9_divide_by_zero();
    $display("\n========== TEST 9: DIVIDE BY ZERO ==========");
    reset_dut();

    run_operation(64'd42, 64'd0, 6'd1, DIV, "TEST 9.1: DIV +42 / 0");
    run_operation(-64'sd42, 64'd0, 6'd2, DIV, "TEST 9.2: DIV -42 / 0");
    run_operation(64'h1234_5678_9ABC_DEF0, 64'd0, 6'd3, DIVU, "TEST 9.3: DIVU x / 0");
    run_operation(-64'sd42, 64'd0, 6'd4, REM, "TEST 9.4: REM -42 % 0");
    run_operation(64'h8000_0000_0000_0001, 64'd0, 6'd5, REMU, "TEST 9.5: REMU x % 0");

    // Non-zero upper 32 bits in rs2 with rs2[31:0] == 0 must trigger divide-by-zero for *W
    run_operation(64'h0000_0000_0000_002A, 64'hFFFF_FFFF_0000_0000, 6'd6, DIVW,
                  "TEST 9.6: DIVW +42 / 0 (hi32!=0)");
    run_operation(64'h0000_0000_8000_0001, 64'h1234_5678_0000_0000, 6'd7, DIVUW,
                  "TEST 9.7: DIVUW x / 0 (hi32!=0)");
    run_operation(64'h0000_0000_8000_0001, 64'hDEAD_BEEF_0000_0000, 6'd8, REMW,
                  "TEST 9.8: REMW INT32_MIN+1 % 0");
    run_operation(64'h0000_0000_8000_0001, 64'hDEAD_BEEF_0000_0000, 6'd9, REMUW,
                  "TEST 9.9: REMUW 0x80000001 % 0 (sext)");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 10: SIGNED OVERFLOW
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_10_signed_overflow();
    $display("\n========== TEST 10: SIGNED OVERFLOW ==========");
    reset_dut();

    run_operation(64'h8000_0000_0000_0000, 64'hFFFF_FFFF_FFFF_FFFF, 6'd1, DIV,
                  "TEST 10.1: DIV INT64_MIN / -1");
    run_operation(64'h8000_0000_0000_0000, 64'hFFFF_FFFF_FFFF_FFFF, 6'd2, REM,
                  "TEST 10.2: REM INT64_MIN % -1");
    run_operation(64'h1234_5678_8000_0000, 64'h9ABC_DEF0_FFFF_FFFF, 6'd3, DIVW,
                  "TEST 10.3: DIVW INT32_MIN / -1");
    run_operation(64'h1234_5678_8000_0000, 64'h9ABC_DEF0_FFFF_FFFF, 6'd4, REMW,
                  "TEST 10.4: REMW INT32_MIN % -1");

    // Unsigned equivalents must NOT overflow-trap
    run_operation(64'h8000_0000_0000_0000, 64'hFFFF_FFFF_FFFF_FFFF, 6'd5, DIVU,
                  "TEST 10.5: DIVU 2^63 / UINT64_MAX");
    run_operation(64'h8000_0000_0000_0000, 64'hFFFF_FFFF_FFFF_FFFF, 6'd6, REMU,
                  "TEST 10.6: REMU 2^63 % UINT64_MAX");
    run_operation(64'h0000_0000_8000_0000, 64'h0000_0000_FFFF_FFFF, 6'd7, DIVUW,
                  "TEST 10.7: DIVUW 2^31 / UINT32_MAX");
    run_operation(64'h0000_0000_8000_0000, 64'h0000_0000_FFFF_FFFF, 6'd8, REMUW,
                  "TEST 10.8: REMUW 2^31 % UINT32_MAX");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 11: BOUNDARY VALUES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_11_boundary_values();
    $display("\n========== TEST 11: BOUNDARY VALUES ==========");
    reset_dut();

    run_operation(64'd0, 64'd12345, 6'd1, DIV, "TEST 11.1: 0 / 12345");
    run_operation(64'd0, -64'sd12345, 6'd2, REM, "TEST 11.2: 0 % -12345");
    run_operation(64'hFFFF_FFFF_FFFF_FFFF, 64'd1, 6'd3, DIVU, "TEST 11.3: UINT64_MAX / 1");
    run_operation(64'hFFFF_FFFF_FFFF_FFFF, 64'd1, 6'd4, REMU, "TEST 11.4: UINT64_MAX % 1");
    run_operation(64'h7FFF_FFFF_FFFF_FFFF, 64'h7FFF_FFFF_FFFF_FFFF, 6'd5, DIV,
                  "TEST 11.5: INT64_MAX / INT64_MAX");
    run_operation(-64'sd999, 64'd1000, 6'd6, DIV, "TEST 11.6: |-999| < |1000| DIV");
    run_operation(-64'sd999, 64'd1000, 6'd7, REM, "TEST 11.7: |-999| < |1000| REM");
    run_operation(64'd1, 64'hFFFF_FFFF_FFFF_FFFF, 6'd8, DIVU, "TEST 11.8: 1 / UINT64_MAX");
    run_operation(64'd1, 64'hFFFF_FFFF_FFFF_FFFF, 6'd9, REMU, "TEST 11.9: 1 % UINT64_MAX");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 12: BACKPRESSURE
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_12_backpressure();
    logic [63:0] exp_data_1, exp_data_2;

    $display("\n========== TEST 12: BACKPRESSURE ==========");
    reset_dut();

    exp_data_1 = calculate_expected(64'd1000, 64'd7, DIV);
    exp_data_2 = calculate_expected(64'd1000, 64'd7, REM);

    ready_i = 1'b0;

    issue_operation(64'd1000, 64'd7, 6'd10, DIV);

    // Wait for first result to stall at output pipeline stage
    while (!valid_o) @(posedge clk_i);

    // Issue second operation while output stage is stalled (FSM enters S_IDLE -> S_CALC -> S_DONE)
    issue_operation(64'd1000, 64'd7, 6'd11, REM);

    repeat (40) begin
      @(posedge clk_i);
      #1;
      if (valid_o && (wr_data_o === exp_data_1) && (wr_addr_o === 6'd10) && (wr_size_o === 2'b11)) begin
        note_case(1'b1);
      end else begin
        $display("FAIL: TEST 12: BACKPRESSURE HOLD | valid=%b data=%h (exp=%h) rd=%0d", valid_o,
                 wr_data_o, exp_data_1, wr_addr_o);
        note_case(1'b0);
      end
    end

    // Release backpressure to consume first result, then check queued second result
    @(negedge clk_i);
    ready_i = 1'b1;
    @(posedge clk_i);  // Consumes first result
    #1;

    wait_result(exp_data_2, 6'd11, 2'b11, "TEST 12: BACKPRESSURE QUEUED OP2");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 13: NON-DIVIDE OPS IGNORED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_13_non_div_op_ignored();
    rv_op_t non_div_ops[4];
    logic   ok;

    $display("\n========== TEST 13: NON-DIVIDE OPS IGNORED ==========");
    reset_dut();

    non_div_ops[0] = MUL;
    non_div_ops[1] = ADD;
    non_div_ops[2] = SUB;
    non_div_ops[3] = INVALID_INSTRUCTION;

    ok = 1'b1;
    for (int i = 0; i < 4; i++) begin
      @(negedge clk_i);
      op_i    = non_div_ops[i];
      rs1_i   = 64'd100;
      rs2_i   = 64'd7;
      rd_i    = 6'd15;
      valid_i = 1'b1;
      #1;
      if (ready_o !== 1'b0) begin
        $display("FAIL: TEST 13: ready_o=%b for non-div op %s", ready_o, non_div_ops[i].name);
        ok = 1'b0;
      end
      @(posedge clk_i);
      #1;
      if (valid_o !== 1'b0) begin
        $display("FAIL: TEST 13: valid_o=%b after non-div op %s", valid_o, non_div_ops[i].name);
        ok = 1'b0;
      end
    end

    @(negedge clk_i);
    valid_i = 1'b0;
    op_i    = INVALID_INSTRUCTION;

    if (ok) $display("PASS: TEST 13: NON-DIVIDE OPS IGNORED");
    note_case(ok);
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 14: MIXED OPERATIONS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_14_mixed_operations();
    $display("\n========== TEST 14: MIXED OPERATIONS ==========");
    reset_dut();

    run_operation(-64'sd987654321, 64'd12345, 6'd1, DIV, "TEST 14.1: DIV");
    run_operation(64'hFEDC_BA98_7654_3210, 64'd99999, 6'd2, DIVU, "TEST 14.2: DIVU");
    run_operation(-64'sd987654321, -64'sd12345, 6'd3, REM, "TEST 14.3: REM");
    run_operation(64'hFEDC_BA98_7654_3210, 64'd99999, 6'd4, REMU, "TEST 14.4: REMU");
    run_operation(64'h0000_0000_8000_0001, 64'h0000_0000_FFFF_FFFD, 6'd5, DIVW, "TEST 14.5: DIVW");
    run_operation(64'h0000_0000_FFFF_FFFE, 64'h0000_0000_0000_0003, 6'd6, DIVUW,
                  "TEST 14.6: DIVUW");
    run_operation(64'h0000_0000_8000_0001, 64'h0000_0000_FFFF_FFFD, 6'd7, REMW, "TEST 14.7: REMW");
    run_operation(64'h0000_0000_FFFF_FFFE, 64'h0000_0000_0000_0003, 6'd8, REMUW,
                  "TEST 14.8: REMUW");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 15: RANDOMIZED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_15_randomized();
    rv_op_t        all_ops  [8];
    logic   [63:0] rand_rs1;
    logic   [63:0] rand_rs2;
    int            iters;

    $display("\n========== TEST 15: RANDOMIZED ==========");
    reset_dut();

    all_ops[0] = DIV;
    all_ops[1] = DIVU;
    all_ops[2] = REM;
    all_ops[3] = REMU;
    all_ops[4] = DIVW;
    all_ops[5] = DIVUW;
    all_ops[6] = REMW;
    all_ops[7] = REMUW;

    iters = (test_count > 1) ? test_count : 50;

    for (int op_idx = 0; op_idx < 8; op_idx++) begin
      for (int i = 0; i < iters; i++) begin
        rand_rs1 = {$urandom(), $urandom()};
        rand_rs2 = {$urandom(), $urandom()};

        // Inject small divisors, zero divisors, and MSB-set operands frequently
        case (i % 5)
          0: rand_rs2 = {48'd0, rand_rs2[15:0]};
          1: rand_rs2 = {60'd0, rand_rs2[3:0]};
          2: rand_rs2 = 64'd0;
          3: rand_rs1[63] = 1'b1;
          default: ;
        endcase

        run_operation(rand_rs1, rand_rs2, i[5:0], all_ops[op_idx], $sformatf(
                      "TEST 15: %s #%0d", all_ops[op_idx].name, i));
      end
    end
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // MAIN TEST
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin
    arst_ni = 1'b0;
    op_i    = INVALID_INSTRUCTION;
    rs1_i   = '0;
    rs2_i   = '0;
    rd_i    = '0;
    valid_i = 1'b0;
    ready_i = 1'b1;

    $display("\n");
    $display("============================================================");
    $display("         ADN RISCV M64 DIVIDER DIRECTED TESTBENCH");
    $display("============================================================");
    $display("DATA_WIDTH = 64");
    $display("ARCH       = RADIX-4 RESTORING");

    case (test_name)
      "TC_001", "reset_idle":         test_1_reset_idle();
      "TC_002", "div_basic":          test_2_div_basic();
      "TC_003", "div_sign_cases":     test_3_div_sign_cases();
      "TC_004", "divu_basic":         test_4_divu_basic();
      "TC_005", "rem_basic":          test_5_rem_basic();
      "TC_006", "remu_basic":         test_6_remu_basic();
      "TC_007", "divw_remw_basic":    test_7_divw_remw_basic();
      "TC_008", "divuw_remuw_basic":  test_8_divuw_remuw_basic();
      "TC_009", "divide_by_zero":     test_9_divide_by_zero();
      "TC_010", "signed_overflow":    test_10_signed_overflow();
      "TC_011", "boundary_values":    test_11_boundary_values();
      "TC_012", "backpressure":       test_12_backpressure();
      "TC_013", "non_div_op_ignored": test_13_non_div_op_ignored();
      "TC_014", "mixed_operations":   test_14_mixed_operations();
      "TC_015", "randomized":         test_15_randomized();

      "TC_ALL", "default": begin
        test_1_reset_idle();
        test_2_div_basic();
        test_3_div_sign_cases();
        test_4_divu_basic();
        test_5_rem_basic();
        test_6_remu_basic();
        test_7_divw_remw_basic();
        test_8_divuw_remuw_basic();
        test_9_divide_by_zero();
        test_10_signed_overflow();
        test_11_boundary_values();
        test_12_backpressure();
        test_13_non_div_op_ignored();
        test_14_mixed_operations();
        test_15_randomized();
      end

      default: begin
        $display("ERROR: Unknown test name %s", test_name);
        note_case(1'b0);
      end
    endcase

    $display("\n============================================================");
    $display("               DIVIDER TEST COMPLETE");
    $display("============================================================");

    $finish;
  end

endmodule
