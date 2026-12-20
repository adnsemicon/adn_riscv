/*

| TEST CASE | TEST NAME              | DATE       | AUTHOR     | DESCRIPTION                                                                |
|-----------|------------------------|------------|------------|----------------------------------------------------------------------------|
| TC_001    | `reset_idle`           | 2026-12-15 | Foez Ahmed | Verifies ALU behavior while idle after reset.                              |
| TC_002    | `lui_auipc`            | 2026-12-15 | Foez Ahmed | Verifies LUI and AUIPC with positive/negative immediates and PC bounds.    |
| TC_003    | `add_sub`              | 2026-12-15 | Foez Ahmed | Verifies ADDI, ADD, and SUB wraparound and boundary operands.              |
| TC_004    | `compare`              | 2026-12-15 | Foez Ahmed | Verifies SLTI, SLTIU, SLT, and SLTU signed/unsigned comparisons.           |
| TC_005    | `logical`              | 2026-12-15 | Foez Ahmed | Verifies XORI, ORI, ANDI, XOR, OR, and AND bitwise operations.             |
| TC_006    | `shifts_64`            | 2026-12-15 | Foez Ahmed | Verifies SLLI, SRLI, SRAI, SLL, SRL, and SRA across 64-bit boundaries.     |
| TC_007    | `word_arith`           | 2026-12-15 | Foez Ahmed | Verifies ADDIW, ADDW, and SUBW 32-bit wraparound and 64-bit sign-extend.   |
| TC_008    | `word_shifts`          | 2026-12-15 | Foez Ahmed | Verifies SLLIW, SRLIW, SRAIW, SLLW, SRLW, and SRAW 5-bit shamt & sext.     |
| TC_009    | `streaming_throughput` | 2026-12-15 | Foez Ahmed | Verifies back-to-back 1 op/cycle streaming throughput across mixed ops.    |
| TC_010    | `backpressure`         | 2026-12-15 | Foez Ahmed | Verifies output hold on wb_ready_i=0 and 1-cycle turnaround on release.    |
| TC_011    | `non_alu_op_ignored`   | 2026-12-15 | Foez Ahmed | Verifies task_ready_o stays low and no output fires for non-ALU ops.       |
| TC_012    | `rv32_mode`            | 2026-12-15 | Foez Ahmed | Verifies EXT_64=0 RV32I ops and rejection of all 9 RV64I *W instructions.  |
| TC_013    | `randomized`           | 2026-12-15 | Foez Ahmed | Verifies all 30 RV64I ALU instructions with randomized operands.           |
| --------- | `all`                  | 2026-12-15 | Foez Ahmed | Runs the complete ALU test suite.                                          |

| REVISION | DATE       | AUTHOR     | DESCRIPTION     |
|----------|------------|------------|-----------------|
| 0.1      | 2026-12-15 | Foez Ahmed | Initial version |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv/typedef.svh"

module adn_riscv_exe_i64_alu_tb;

  `TESTBENCH_SETUP

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS & TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  import adn_riscv_pkg::*;

  `ALL_RV_DEFS(rv32, 0, 1, 1, 1, 1, 0, 0, 32, 16, 8, 0)

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam time CLK_PERIOD = 10ns;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic          clk_i;
  logic          arst_ni;

  // Primary DUT (EXT_64 = 1)
  rv_op_t        op_i;
  generic_ridx_t rd_i;
  generic_data_t rs1_i;
  generic_data_t rs2_i;
  generic_data_t imm_i;
  generic_addr_t pc_i;
  logic          valid_i;
  logic          ready_o;

  generic_wb_t   wb_o;
  logic          wb_valid_o;
  logic          wb_ready_i;

  // Secondary DUT (EXT_64 = 0)
  rv_op_t        op32_i;
  rv32_ridx_t    rd32_i;
  rv32_data_t    rs1_32_i;
  rv32_data_t    rs2_32_i;
  rv32_data_t    imm32_i;
  rv32_addr_t    pc32_i;
  logic          valid32_i;
  logic          ready32_o;

  rv32_wb_t      wb32_o;
  logic          wb_valid32_o;
  logic          wb_ready32_i;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // DUT INSTANCES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_riscv_exe_i64_alu #(
      .EXT_64(1),
      .ridx_t(generic_ridx_t),
      .data_t(generic_data_t),
      .addr_t(generic_addr_t),
      .wb_t  (generic_wb_t)
  ) dut (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),

      .op_i        (op_i),
      .rd_i        (rd_i),
      .rs1_i       (rs1_i),
      .rs2_i       (rs2_i),
      .imm_i       (imm_i),
      .pc_i        (pc_i),
      .task_valid_i(valid_i),
      .task_ready_o(ready_o),

      .wb_o      (wb_o),
      .wb_valid_o(wb_valid_o),
      .wb_ready_i(wb_ready_i)
  );

  adn_riscv_exe_i64_alu #(
      .EXT_64(0),
      .ridx_t(rv32_ridx_t),
      .data_t(rv32_data_t),
      .addr_t(rv32_addr_t),
      .wb_t  (rv32_wb_t)
  ) dut32 (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),

      .op_i        (op32_i),
      .rd_i        (rd32_i),
      .rs1_i       (rs1_32_i),
      .rs2_i       (rs2_32_i),
      .imm_i       (imm32_i),
      .pc_i        (pc32_i),
      .task_valid_i(valid32_i),
      .task_ready_o(ready32_o),

      .wb_o      (wb32_o),
      .wb_valid_o(wb_valid32_o),
      .wb_ready_i(wb_ready32_i)
  );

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
    arst_ni      = 1'b0;

    op_i         = INVALID_INSTRUCTION;
    rd_i         = '0;
    rs1_i        = '0;
    rs2_i        = '0;
    imm_i        = '0;
    pc_i         = '0;
    valid_i      = 1'b0;
    wb_ready_i   = 1'b1;

    op32_i       = INVALID_INSTRUCTION;
    rd32_i       = '0;
    rs1_32_i     = '0;
    rs2_32_i     = '0;
    imm32_i      = '0;
    pc32_i       = '0;
    valid32_i    = 1'b0;
    wb_ready32_i = 1'b1;

    repeat (3) @(posedge clk_i);
    arst_ni = 1'b1;
    @(posedge clk_i);
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // GOLDEN REFERENCE MODELS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  function automatic logic [63:0] calculate_expected_rv64(
      input rv_op_t op, input logic [63:0] rs1, input logic [63:0] rs2, input logic [63:0] imm,
      input logic [31:0] pc);
    logic [31:0] w32;
    case (op)
      LUI:   return imm;
      AUIPC: return {32'd0, pc} + imm;
      ADDI:  return rs1 + imm;
      SLTI:  return 64'($signed(rs1) < $signed(imm));
      SLTIU: return 64'(rs1 < imm);
      XORI:  return rs1 ^ imm;
      ORI:   return rs1 | imm;
      ANDI:  return rs1 & imm;
      SLLI:  return rs1 << imm[5:0];
      SRLI:  return rs1 >> imm[5:0];
      SRAI:  return $unsigned($signed(rs1) >>> imm[5:0]);
      ADD:   return rs1 + rs2;
      SUB:   return rs1 - rs2;
      SLL:   return rs1 << rs2[5:0];
      SLT:   return 64'($signed(rs1) < $signed(rs2));
      SLTU:  return 64'(rs1 < rs2);
      XOR:   return rs1 ^ rs2;
      SRL:   return rs1 >> rs2[5:0];
      SRA:   return $unsigned($signed(rs1) >>> rs2[5:0]);
      OR:    return rs1 | rs2;
      AND:   return rs1 & rs2;
      ADDIW: begin w32 = rs1[31:0] + imm[31:0]; return {{32{w32[31]}}, w32}; end
      SLLIW: begin w32 = rs1[31:0] << imm[4:0]; return {{32{w32[31]}}, w32}; end
      SRLIW: begin w32 = rs1[31:0] >> imm[4:0]; return {{32{w32[31]}}, w32}; end
      SRAIW: begin w32 = $unsigned($signed(rs1[31:0]) >>> imm[4:0]); return {{32{w32[31]}}, w32}; end
      ADDW:  begin w32 = rs1[31:0] + rs2[31:0]; return {{32{w32[31]}}, w32}; end
      SUBW:  begin w32 = rs1[31:0] - rs2[31:0]; return {{32{w32[31]}}, w32}; end
      SLLW:  begin w32 = rs1[31:0] << rs2[4:0]; return {{32{w32[31]}}, w32}; end
      SRLW:  begin w32 = rs1[31:0] >> rs2[4:0]; return {{32{w32[31]}}, w32}; end
      SRAW:  begin w32 = $unsigned($signed(rs1[31:0]) >>> rs2[4:0]); return {{32{w32[31]}}, w32}; end
      default: return 64'd0;
    endcase
  endfunction

  function automatic logic [31:0] calculate_expected_rv32(
      input rv_op_t op, input logic [31:0] rs1, input logic [31:0] rs2, input logic [31:0] imm,
      input logic [31:0] pc);
    case (op)
      LUI:   return imm;
      AUIPC: return pc + imm;
      ADDI:  return rs1 + imm;
      SLTI:  return 32'($signed(rs1) < $signed(imm));
      SLTIU: return 32'(rs1 < imm);
      XORI:  return rs1 ^ imm;
      ORI:   return rs1 | imm;
      ANDI:  return rs1 & imm;
      SLLI:  return rs1 << imm[4:0];
      SRLI:  return rs1 >> imm[4:0];
      SRAI:  return $unsigned($signed(rs1) >>> imm[4:0]);
      ADD:   return rs1 + rs2;
      SUB:   return rs1 - rs2;
      SLL:   return rs1 << rs2[4:0];
      SLT:   return 32'($signed(rs1) < $signed(rs2));
      SLTU:  return 32'(rs1 < rs2);
      XOR:   return rs1 ^ rs2;
      SRL:   return rs1 >> rs2[4:0];
      SRA:   return $unsigned($signed(rs1) >>> rs2[4:0]);
      OR:    return rs1 | rs2;
      AND:   return rs1 & rs2;
      default: return 32'd0;
    endcase
  endfunction

  function automatic logic [1:0] expected_op_size(input rv_op_t op);
    case (op)
      ADDIW, SLLIW, SRLIW, SRAIW, ADDW, SUBW, SLLW, SRLW, SRAW: return 2'b10;
      default: return 2'b11;
    endcase
  endfunction

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TRANSACTION HELPERS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic run_rv64_op(input rv_op_t op, input logic [63:0] rs1, input logic [63:0] rs2,
                             input logic [63:0] imm, input logic [31:0] pc, input logic [5:0] rd,
                             input string case_name);
    logic [63:0] exp_data;
    logic [ 1:0] exp_size;
    logic        pass;

    exp_data = calculate_expected_rv64(op, rs1, rs2, imm, pc);
    exp_size = expected_op_size(op);

    @(negedge clk_i);
    op_i       = op;
    rs1_i      = rs1;
    rs2_i      = rs2;
    imm_i      = imm;
    pc_i       = pc;
    rd_i       = rd;
    valid_i    = 1'b1;
    wb_ready_i = 1'b1;

    do begin
      @(posedge clk_i);
    end while (!ready_o);

    @(negedge clk_i);
    valid_i = 1'b0;
    op_i    = INVALID_INSTRUCTION;

    if (!wb_valid_o) begin
      @(posedge clk_i);
      #1;
    end

    pass = (wb_valid_o === 1'b1)    &&
           (wb_o.data  === exp_data) &&
           (wb_o.ridx  === rd)       &&
           (wb_o.size  === exp_size) &&
           (wb_o.sign  === 1'b1);

    if (pass) begin
      if (`DEBUG) begin
        $display("PASS: %-42s | OP=%-6s | DATA=%h | RD=%0d | SIZE=%b", case_name, op.name,
                 wb_o.data, wb_o.ridx, wb_o.size);
      end
    end else begin
      $display(
          "FAIL: %-42s | OP=%-6s | DATA=%h (exp=%h) | RD=%0d (exp=%0d) | SIZE=%b (exp=%b) | V=%b S=%b",
          case_name, op.name, wb_o.data, exp_data, wb_o.ridx, rd, wb_o.size, exp_size, wb_valid_o,
          wb_o.sign);
    end

    `NOTE_CASE(pass)
    @(posedge clk_i);
  endtask

  task automatic run_rv32_op(input rv_op_t op, input logic [31:0] rs1, input logic [31:0] rs2,
                             input logic [31:0] imm, input logic [31:0] pc, input logic [4:0] rd,
                             input string case_name);
    logic [31:0] exp_data;
    logic        pass;

    exp_data = calculate_expected_rv32(op, rs1, rs2, imm, pc);

    @(negedge clk_i);
    op32_i       = op;
    rs1_32_i     = rs1;
    rs2_32_i     = rs2;
    imm32_i      = imm;
    pc32_i       = pc;
    rd32_i       = rd;
    valid32_i    = 1'b1;
    wb_ready32_i = 1'b1;

    do begin
      @(posedge clk_i);
    end while (!ready32_o);

    @(negedge clk_i);
    valid32_i = 1'b0;
    op32_i    = INVALID_INSTRUCTION;

    if (!wb_valid32_o) begin
      @(posedge clk_i);
      #1;
    end

    pass = (wb_valid32_o === 1'b1)    &&
           (wb32_o.data  === exp_data) &&
           (wb32_o.ridx  === rd)       &&
           (wb32_o.size  === 2'b10)    &&
           (wb32_o.sign  === 1'b1);

    if (pass) begin
      if (`DEBUG) begin
        $display("PASS: %-42s | OP=%-6s | DATA=%h | RD=%0d | SIZE=%b", case_name, op.name,
                 wb32_o.data, wb32_o.ridx, wb32_o.size);
      end
    end else begin
      $display("FAIL: %-42s | OP=%-6s | DATA=%h (exp=%h) | RD=%0d (exp=%0d) | SIZE=%b | V=%b S=%b",
               case_name, op.name, wb32_o.data, exp_data, wb32_o.ridx, rd, wb32_o.size,
               wb_valid32_o, wb32_o.sign);
    end

    `NOTE_CASE(pass)
    @(posedge clk_i);
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 1: RESET / IDLE
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_1_reset_idle();
    $display("\n========== TEST 1: RESET / IDLE ==========");
    reset_dut();
    #1;

    if (!wb_valid_o && !ready_o && !wb_valid32_o && !ready32_o) begin
      $display("PASS: TEST 1: RESET / IDLE");
      `NOTE_CASE(1'b1)
    end else begin
      $display("FAIL: TEST 1: RESET / IDLE | wb_v=%b rdy=%b wb_v32=%b rdy32=%b", wb_valid_o,
               ready_o, wb_valid32_o, ready32_o);
      `NOTE_CASE(1'b0)
    end
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 2: LUI / AUIPC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_2_lui_auipc();
    $display("\n========== TEST 2: LUI / AUIPC ==========");
    reset_dut();

    run_rv64_op(LUI, 64'hDEAD_BEEF_1234_5678, 64'hCAFE_BABE_8765_4321, 64'h0000_0000_1234_5000,
                32'h8000_0000, 6'd1, "TEST 2.1: LUI positive imm");
    run_rv64_op(LUI, 64'h1111_2222_3333_4444, 64'h5555_6666_7777_8888, 64'hFFFF_FFFF_8000_0000,
                32'h0000_1000, 6'd2, "TEST 2.2: LUI sign-extended imm");
    run_rv64_op(LUI, 64'hFFFF_FFFF_FFFF_FFFF, 64'h0, 64'h0000_0000_0000_0000, 32'hFFFF_FFFC, 6'd3,
                "TEST 2.3: LUI zero imm");

    run_rv64_op(AUIPC, 64'hDEAD_BEEF_DEAD_BEEF, 64'h0, 64'h0000_0000_0001_0000, 32'h8000_0000, 6'd4,
                "TEST 2.4: AUIPC pos offset");
    run_rv64_op(AUIPC, 64'h0, 64'h0, 64'hFFFF_FFFF_FFFF_F000, 32'h0000_2000, 6'd5,
                "TEST 2.5: AUIPC neg offset");
    run_rv64_op(AUIPC, 64'h0, 64'h0, 64'h0000_0000_0000_1000, 32'hFFFF_F800, 6'd6,
                "TEST 2.6: AUIPC PC wrap into bit32");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 3: ADD / SUB / ADDI
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_3_add_sub();
    $display("\n========== TEST 3: ADD / SUB / ADDI ==========");
    reset_dut();

    run_rv64_op(ADDI, 64'd100, 64'd999, 64'd25, 32'h0, 6'd1, "TEST 3.1: ADDI pos + pos");
    run_rv64_op(ADDI, 64'd10, 64'd0, -64'sd25, 32'h0, 6'd2, "TEST 3.2: ADDI pos + neg");
    run_rv64_op(ADDI, 64'h7FFF_FFFF_FFFF_FFFF, 64'd0, 64'd1, 32'h0, 6'd3,
                "TEST 3.3: ADDI INT64_MAX + 1 wrap");

    run_rv64_op(ADD, 64'hFFFF_FFFF_FFFF_FFFF, 64'd1, 64'd0, 32'h0, 6'd4, "TEST 3.4: ADD -1 + 1");
    run_rv64_op(ADD, 64'h8000_0000_0000_0000, 64'h8000_0000_0000_0000, 64'd0, 32'h0, 6'd5,
                "TEST 3.5: ADD MIN + MIN wrap");

    run_rv64_op(SUB, 64'd50, 64'd120, 64'd0, 32'h0, 6'd6, "TEST 3.6: SUB 50 - 120");
    run_rv64_op(SUB, 64'h8000_0000_0000_0000, 64'd1, 64'd0, 32'h0, 6'd7,
                "TEST 3.7: SUB INT64_MIN - 1 wrap");
    run_rv64_op(SUB, 64'hDEAD_BEEF_CAFE_BABE, 64'hDEAD_BEEF_CAFE_BABE, 64'd0, 32'h0, 6'd8,
                "TEST 3.8: SUB x - x");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 4: COMPARE (SLTI / SLTIU / SLT / SLTU)
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_4_compare();
    $display("\n========== TEST 4: COMPARE ==========");
    reset_dut();

    run_rv64_op(SLTI, -64'sd1, 64'd0, 64'd1, 32'h0, 6'd1, "TEST 4.1: SLTI -1 < 1");
    run_rv64_op(SLTI, 64'd1, 64'd0, -64'sd1, 32'h0, 6'd2, "TEST 4.2: SLTI 1 < -1");
    run_rv64_op(SLTI, 64'd42, 64'd0, 64'd42, 32'h0, 6'd3, "TEST 4.3: SLTI equal");

    run_rv64_op(SLTIU, -64'sd1, 64'd0, 64'd1, 32'h0, 6'd4, "TEST 4.4: SLTIU UINT_MAX < 1");
    run_rv64_op(SLTIU, 64'd1, 64'd0, -64'sd1, 32'h0, 6'd5, "TEST 4.5: SLTIU 1 < UINT_MAX");
    run_rv64_op(SLTIU, 64'h8000_0000_0000_0000, 64'd0, 64'h8000_0000_0000_0000, 32'h0, 6'd6,
                "TEST 4.6: SLTIU equal MSB");

    run_rv64_op(SLT, 64'h8000_0000_0000_0000, 64'h7FFF_FFFF_FFFF_FFFF, 64'd0, 32'h0, 6'd7,
                "TEST 4.7: SLT INT64_MIN < INT64_MAX");
    run_rv64_op(SLT, 64'h7FFF_FFFF_FFFF_FFFF, 64'h8000_0000_0000_0000, 64'd0, 32'h0, 6'd8,
                "TEST 4.8: SLT INT64_MAX < INT64_MIN");

    run_rv64_op(SLTU, 64'h7FFF_FFFF_FFFF_FFFF, 64'h8000_0000_0000_0000, 64'd0, 32'h0, 6'd9,
                "TEST 4.9: SLTU 2^63-1 < 2^63");
    run_rv64_op(SLTU, 64'd0, 64'd1, 64'd0, 32'h0, 6'd10, "TEST 4.10: SLTU 0 < 1");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 5: LOGICAL (XORI / ORI / ANDI / XOR / OR / AND)
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_5_logical();
    $display("\n========== TEST 5: LOGICAL ==========");
    reset_dut();

    run_rv64_op(XORI, 64'hA5A5_5A5A_1234_5678, 64'd0, 64'hFFFF_FFFF_FFFF_FFFF, 32'h0, 6'd1,
                "TEST 5.1: XORI bitwise invert");
    run_rv64_op(ORI, 64'hF000_0000_0000_000F, 64'd0, 64'h0000_0000_0000_0FF0, 32'h0, 6'd2,
                "TEST 5.2: ORI mask");
    run_rv64_op(ANDI, 64'hFFFF_FFFF_DEAD_BEEF, 64'd0, 64'h0000_0000_0000_0FFF, 32'h0, 6'd3,
                "TEST 5.3: ANDI low-12 mask");
    run_rv64_op(XOR, 64'hDEAD_BEEF_CAFE_BABE, 64'hDEAD_BEEF_CAFE_BABE, 64'd0, 32'h0, 6'd4,
                "TEST 5.4: XOR x ^ x = 0");
    run_rv64_op(OR, 64'hAAAA_AAAA_AAAA_AAAA, 64'h5555_5555_5555_5555, 64'd0, 32'h0, 6'd5,
                "TEST 5.5: OR alt bits");
    run_rv64_op(AND, 64'hF0F0_F0F0_F0F0_F0F0, 64'h0FF0_0FF0_0FF0_0FF0, 64'd0, 32'h0, 6'd6,
                "TEST 5.6: AND nibble mask");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 6: 64-BIT SHIFTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_6_shifts_64();
    $display("\n========== TEST 6: 64-BIT SHIFTS ==========");
    reset_dut();

    run_rv64_op(SLLI, 64'h0000_0000_0000_0001, 64'd0, 64'd0, 32'h0, 6'd1, "TEST 6.1: SLLI sh=0");
    run_rv64_op(SLLI, 64'h0000_0000_0000_0001, 64'd0, 64'd63, 32'h0, 6'd2, "TEST 6.2: SLLI sh=63");
    run_rv64_op(SRLI, 64'h8000_0000_0000_0000, 64'd0, 64'd63, 32'h0, 6'd3, "TEST 6.3: SRLI sh=63");
    run_rv64_op(SRAI, 64'h8000_0000_0000_0000, 64'd0, 64'd63, 32'h0, 6'd4,
                "TEST 6.4: SRAI neg sh=63");
    run_rv64_op(SRAI, 64'h7FFF_FFFF_FFFF_FFFF, 64'd0, 64'd32, 32'h0, 6'd5,
                "TEST 6.5: SRAI pos sh=32");

    // Register shifts mask rs2[5:0] and ignore rs2[63:6]
    run_rv64_op(SLL, 64'h0000_0000_1234_5678, 64'hFFFF_FFFF_FFFF_FFC0, 64'd0, 32'h0, 6'd6,
                "TEST 6.6: SLL sh=0 (upper rs2!=0)");
    run_rv64_op(SLL, 64'h0000_0000_0000_0005, 64'hDEAD_BEEF_0000_0020, 64'd0, 32'h0, 6'd7,
                "TEST 6.7: SLL sh=32");
    run_rv64_op(SRL, 64'h8000_0000_0000_0000, 64'h1234_5678_0000_0020, 64'd0, 32'h0, 6'd8,
                "TEST 6.8: SRL sh=32");
    run_rv64_op(SRA, 64'h8000_0000_0000_0008, 64'hAAAA_BBBB_0000_0004, 64'd0, 32'h0, 6'd9,
                "TEST 6.9: SRA neg sh=4");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 7: RV64 WORD ARITHMETIC (ADDIW / ADDW / SUBW)
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_7_word_arith();
    $display("\n========== TEST 7: WORD ARITHMETIC ==========");
    reset_dut();

    run_rv64_op(ADDIW, 64'hDEAD_BEEF_7FFF_FFFF, 64'd0, 64'h0000_0000_0000_0001, 32'h0, 6'd1,
                "TEST 7.1: ADDIW INT32_MAX+1 sext");
    run_rv64_op(ADDIW, 64'h1234_5678_8000_0000, 64'd0, 64'hFFFF_FFFF_FFFF_FFFF, 32'h0, 6'd2,
                "TEST 7.2: ADDIW INT32_MIN-1 sext");
    run_rv64_op(ADDW, 64'hAAAA_BBBB_0000_0010, 64'hCCCC_DDDD_7FFF_FFF0, 64'd0, 32'h0, 6'd3,
                "TEST 7.3: ADDW bit31=1 sext");
    run_rv64_op(ADDW, 64'hFFFF_FFFF_FFFF_FFFF, 64'h0000_0000_0000_0001, 64'd0, 32'h0, 6'd4,
                "TEST 7.4: ADDW -1 + 1 = 0");
    run_rv64_op(SUBW, 64'h1111_2222_0000_0000, 64'h3333_4444_0000_0001, 64'd0, 32'h0, 6'd5,
                "TEST 7.5: SUBW 0 - 1 = -1 sext");
    run_rv64_op(SUBW, 64'hDEAD_BEEF_8000_0000, 64'hCAFE_BABE_0000_0001, 64'd0, 32'h0, 6'd6,
                "TEST 7.6: SUBW INT32_MIN - 1 pos");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 8: RV64 WORD SHIFTS (SLLIW / SRLIW / SRAIW / SLLW / SRLW / SRAW)
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_8_word_shifts();
    $display("\n========== TEST 8: WORD SHIFTS ==========");
    reset_dut();

    run_rv64_op(SLLIW, 64'hDEAD_BEEF_0000_0001, 64'd0, 64'd31, 32'h0, 6'd1,
                "TEST 8.1: SLLIW 1<<31 sext");
    run_rv64_op(SRLIW, 64'hFFFF_FFFF_8000_0000, 64'd0, 64'd1, 32'h0, 6'd2,
                "TEST 8.2: SRLIW zero-fill bit31");
    run_rv64_op(SRAIW, 64'h0000_0000_8000_0000, 64'd0, 64'd31, 32'h0, 6'd3,
                "TEST 8.3: SRAIW sign-fill");

    // *W register shifts must use ONLY rs2[4:0] (rs2[5] = 1 must be ignored)
    run_rv64_op(SLLW, 64'hDEAD_BEEF_1234_5678, 64'h0000_0000_0000_0020, 64'd0, 32'h0, 6'd4,
                "TEST 8.4: SLLW sh=32 -> mask to 0");
    run_rv64_op(SLLW, 64'h0000_0000_0000_0001, 64'hFFFF_FFFF_FFFF_FFFF, 64'd0, 32'h0, 6'd5,
                "TEST 8.5: SLLW sh=31 sext");
    run_rv64_op(SRLW, 64'hFFFF_FFFF_8000_0000, 64'h0000_0000_0000_003F, 64'd0, 32'h0, 6'd6,
                "TEST 8.6: SRLW sh=31 (bit5=1)");
    run_rv64_op(SRAW, 64'h0000_0000_8000_0000, 64'hDEAD_BEEF_0000_0024, 64'd0, 32'h0, 6'd7,
                "TEST 8.7: SRAW sh=4 (bit5=1)");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 9: STREAMING THROUGHPUT (1 OP / CYCLE)
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_9_streaming_throughput();
    rv_op_t        stream_ops[16];
    logic   [63:0] stream_rs1[16];
    logic   [63:0] stream_rs2[16];
    logic   [63:0] stream_imm[16];
    logic   [31:0] stream_pc [16];
    logic   [ 5:0] stream_rd [16];
    logic   [63:0] exp_d;
    logic   [ 1:0] exp_s;
    logic          pass;

    $display("\n========== TEST 9: STREAMING THROUGHPUT ==========");
    reset_dut();

    stream_ops = '{
        LUI,
        AUIPC,
        ADDI,
        SLTI,
        SLTIU,
        XORI,
        ORI,
        ANDI,
        ADD,
        SUB,
        SLL,
        SRL,
        SRA,
        ADDIW,
        SUBW,
        SRAW
    };

    for (int i = 0; i < 16; i++) begin
      stream_rs1[i] = {$urandom(), $urandom()};
      stream_rs2[i] = {$urandom(), $urandom()};
      stream_imm[i] = {{32{i[0]}}, $urandom()};
      stream_pc[i]  = 32'h8000_0000 + (i * 4);
      stream_rd[i]  = i[5:0] + 6'd1;
    end

    wb_ready_i = 1'b1;

    for (int i = 0; i < 16; i++) begin
      @(negedge clk_i);
      if (i > 0) begin
        exp_d = calculate_expected_rv64(stream_ops[i-1], stream_rs1[i-1], stream_rs2[i-1],
                                        stream_imm[i-1], stream_pc[i-1]);
        exp_s = expected_op_size(stream_ops[i-1]);
        pass  = (wb_valid_o === 1'b1) && (wb_o.data === exp_d) &&
                (wb_o.ridx === stream_rd[i-1]) && (wb_o.size === exp_s) && (wb_o.sign === 1'b1);
        if (!pass) begin
          $display("FAIL: TEST 9 stream[%0d] %s | DATA=%h exp=%h V=%b", i - 1,
                   stream_ops[i-1].name, wb_o.data, exp_d, wb_valid_o);
        end
        `NOTE_CASE(pass)
      end

      op_i    = stream_ops[i];
      rs1_i   = stream_rs1[i];
      rs2_i   = stream_rs2[i];
      imm_i   = stream_imm[i];
      pc_i    = stream_pc[i];
      rd_i    = stream_rd[i];
      valid_i = 1'b1;
      #1;
      if (ready_o !== 1'b1) begin
        $display("FAIL: TEST 9 ready_o low during streaming at i=%0d", i);
        `NOTE_CASE(1'b0)
      end
      @(posedge clk_i);
    end

    @(negedge clk_i);
    valid_i = 1'b0;
    op_i = INVALID_INSTRUCTION;
    exp_d = calculate_expected_rv64(stream_ops[15], stream_rs1[15], stream_rs2[15], stream_imm[15],
                                    stream_pc[15]);
    exp_s = expected_op_size(stream_ops[15]);
    pass  = (wb_valid_o === 1'b1) && (wb_o.data === exp_d) &&
            (wb_o.ridx === stream_rd[15]) && (wb_o.size === exp_s) && (wb_o.sign === 1'b1);
    if (!pass) begin
      $display("FAIL: TEST 9 stream[15] %s | DATA=%h exp=%h V=%b", stream_ops[15].name, wb_o.data,
               exp_d, wb_valid_o);
    end
    `NOTE_CASE(pass)

    @(posedge clk_i);
    @(negedge clk_i);
    `NOTE_CASE(wb_valid_o === 1'b0)
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 10: BACKPRESSURE
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_10_backpressure();
    logic [63:0] exp_1, exp_2;
    logic ok;

    $display("\n========== TEST 10: BACKPRESSURE ==========");
    reset_dut();

    exp_1 = calculate_expected_rv64(ADD, 64'd123, 64'd456, 64'd0, 32'h0);
    exp_2 = calculate_expected_rv64(SUB, 64'd500, 64'd75, 64'd0, 32'h0);

    // Issue op1 with downstream stalled
    @(negedge clk_i);
    op_i       = ADD;
    rs1_i      = 64'd123;
    rs2_i      = 64'd456;
    rd_i       = 6'd10;
    valid_i    = 1'b1;
    wb_ready_i = 1'b0;
    @(posedge clk_i);

    // Hold wb_ready_i = 0 for 5 cycles; pipeline is full so task_ready_o must stay 0
    for (int i = 0; i < 5; i++) begin
      @(negedge clk_i);
      op_i    = SUB;
      rs1_i   = 64'd500;
      rs2_i   = 64'd75;
      rd_i    = 6'd11;
      valid_i = 1'b1;
      #1;
      ok = (wb_valid_o === 1'b1) && (wb_o.data === exp_1) &&
           (wb_o.ridx === 6'd10) && (wb_o.size === 2'b11) && (ready_o === 1'b0);
      if (!ok) begin
        $display("FAIL: TEST 10 hold[%0d] | V=%b data=%h rd=%0d rdy=%b", i, wb_valid_o, wb_o.data,
                 wb_o.ridx, ready_o);
      end
      `NOTE_CASE(ok)
      @(posedge clk_i);
    end

    // Release wb_ready_i = 1 while op2 is presented on the input (1-cycle turnaround)
    @(negedge clk_i);
    wb_ready_i = 1'b1;
    #1;
    ok = (ready_o === 1'b1);
    if (!ok) $display("FAIL: TEST 10 turnaround ready_o=%b", ready_o);
    `NOTE_CASE(ok)
    @(posedge clk_i);

    @(negedge clk_i);
    valid_i = 1'b0;
    op_i = INVALID_INSTRUCTION;
    ok = (wb_valid_o === 1'b1) && (wb_o.data === exp_2) &&
         (wb_o.ridx === 6'd11) && (wb_o.size === 2'b11);
    if (!ok)
      $display(
          "FAIL: TEST 10 op2 | V=%b data=%h (exp=%h) rd=%0d",
          wb_valid_o,
          wb_o.data,
          exp_2,
          wb_o.ridx
      );
    `NOTE_CASE(ok)

    @(posedge clk_i);
    @(negedge clk_i);
    `NOTE_CASE(wb_valid_o === 1'b0)
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 11: NON-ALU OPS IGNORED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_11_non_alu_op_ignored();
    rv_op_t non_alu_ops[8];
    logic   ok;

    $display("\n========== TEST 11: NON-ALU OPS IGNORED ==========");
    reset_dut();

    non_alu_ops = '{INVALID_INSTRUCTION, MUL, DIV, REM, LW, SW, JAL, BEQ};
    ok = 1'b1;

    for (int i = 0; i < 8; i++) begin
      @(negedge clk_i);
      op_i    = non_alu_ops[i];
      rs1_i   = 64'd10;
      rs2_i   = 64'd20;
      imm_i   = 64'd30;
      rd_i    = 6'd15;
      valid_i = 1'b1;
      #1;
      if (ready_o !== 1'b0) begin
        $display("FAIL: TEST 11 ready_o=%b for %s", ready_o, non_alu_ops[i].name);
        ok = 1'b0;
      end
      @(posedge clk_i);
      #1;
      if (wb_valid_o !== 1'b0) begin
        $display("FAIL: TEST 11 wb_valid_o=%b for %s", wb_valid_o, non_alu_ops[i].name);
        ok = 1'b0;
      end
    end

    @(negedge clk_i);
    valid_i = 1'b0;
    op_i    = INVALID_INSTRUCTION;

    if (ok) $display("PASS: TEST 11: NON-ALU OPS IGNORED");
    `NOTE_CASE(ok)
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 12: RV32 MODE (EXT_64 = 0)
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_12_rv32_mode();
    rv_op_t rv32_ops[21];
    rv_op_t rv64_word_ops[9];
    logic ok;

    $display("\n========== TEST 12: RV32 MODE (EXT_64=0) ==========");
    reset_dut();

    rv32_ops = '{
        LUI,
        AUIPC,
        ADDI,
        SLTI,
        SLTIU,
        XORI,
        ORI,
        ANDI,
        SLLI,
        SRLI,
        SRAI,
        ADD,
        SUB,
        SLL,
        SLT,
        SLTU,
        XOR,
        SRL,
        SRA,
        OR,
        AND
    };
    rv64_word_ops = '{ADDIW, SLLIW, SRLIW, SRAIW, ADDW, SUBW, SLLW, SRLW, SRAW};

    for (int i = 0; i < 21; i++) begin
      run_rv32_op(rv32_ops[i], 32'h8000_0005, 32'h0000_003F, 32'hFFFF_F005, 32'h8000_1000, i[4:0],
                  $sformatf("TEST 12.%0d: RV32 dir", i + 1));
      for (int k = 0; k < 4; k++) begin
        run_rv32_op(rv32_ops[i], $urandom(), $urandom(), $urandom(), $urandom(), k[4:0], $sformatf(
                    "TEST 12.%0d: RV32 rand %0d", i + 1, k));
      end
    end

    // All 9 *W instructions must be rejected when EXT_64 == 0
    ok = 1'b1;
    for (int i = 0; i < 9; i++) begin
      @(negedge clk_i);
      op32_i    = rv64_word_ops[i];
      rs1_32_i  = 32'h1234_5678;
      rs2_32_i  = 32'h0000_0004;
      imm32_i   = 32'h0000_0004;
      valid32_i = 1'b1;
      #1;
      if (ready32_o !== 1'b0) begin
        $display("FAIL: TEST 12 ready32_o=%b for RV64 op %s", ready32_o, rv64_word_ops[i].name);
        ok = 1'b0;
      end
      @(posedge clk_i);
      #1;
      if (wb_valid32_o !== 1'b0) begin
        $display("FAIL: TEST 12 wb_valid32_o=%b for RV64 op %s", wb_valid32_o,
                 rv64_word_ops[i].name);
        ok = 1'b0;
      end
    end
    @(negedge clk_i);
    valid32_i = 1'b0;
    op32_i    = INVALID_INSTRUCTION;

    if (ok) $display("PASS: TEST 12: RV32 REJECTS *W OPS");
    `NOTE_CASE(ok)
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 13: RANDOMIZED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  task automatic test_13_randomized();
    rv_op_t        all_ops  [30];
    logic   [63:0] rand_rs1;
    logic   [63:0] rand_rs2;
    logic   [63:0] rand_imm;
    logic   [31:0] rand_pc;
    logic   [31:0] imm32;
    int            iters;

    $display("\n========== TEST 13: RANDOMIZED ==========");
    reset_dut();

    all_ops = '{
        LUI,
        AUIPC,
        ADDI,
        SLTI,
        SLTIU,
        XORI,
        ORI,
        ANDI,
        SLLI,
        SRLI,
        SRAI,
        ADD,
        SUB,
        SLL,
        SLT,
        SLTU,
        XOR,
        SRL,
        SRA,
        OR,
        AND,
        ADDIW,
        SLLIW,
        SRLIW,
        SRAIW,
        ADDW,
        SUBW,
        SLLW,
        SRLW,
        SRAW
    };

    iters = (`TEST_COUNT > 1) ? `TEST_COUNT : 300;

    for (int i = 0; i < iters; i++) begin
      rand_rs1 = {$urandom(), $urandom()};
      rand_rs2 = {$urandom(), $urandom()};
      imm32    = $urandom();
      rand_imm = {{32{imm32[31]}}, imm32};
      rand_pc  = $urandom() & 32'hFFFF_FFFC;

      // Inject frequent edge patterns (equal operands, small shift amounts, MSB-set)
      case (i % 6)
        0: rand_rs2 = rand_rs1;
        1: rand_imm = 64'd0;
        2: rand_rs2 = {58'd0, rand_rs2[5:0]};
        3: rand_rs1[63] = 1'b1;
        default: ;
      endcase

      run_rv64_op(all_ops[i%30], rand_rs1, rand_rs2, rand_imm, rand_pc, i[5:0], $sformatf(
                  "TEST 13.%0d: RANDOM", i + 1));
    end
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // MAIN TEST
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin
    arst_ni      = 1'b0;
    op_i         = INVALID_INSTRUCTION;
    rd_i         = '0;
    rs1_i        = '0;
    rs2_i        = '0;
    imm_i        = '0;
    pc_i         = '0;
    valid_i      = 1'b0;
    wb_ready_i   = 1'b1;

    op32_i       = INVALID_INSTRUCTION;
    rd32_i       = '0;
    rs1_32_i     = '0;
    rs2_32_i     = '0;
    imm32_i      = '0;
    pc32_i       = '0;
    valid32_i    = 1'b0;
    wb_ready32_i = 1'b1;

    $display("\n");
    $display("============================================================");
    $display("          ADN RISCV I64 ALU DIRECTED TESTBENCH");
    $display("============================================================");
    $display("DATA_WIDTH = 64 / 32");
    $display("PIPELINE   = SINGLE-STAGE");

    case (`TEST_NAME)
      "TC_001", "reset_idle":           test_1_reset_idle();
      "TC_002", "lui_auipc":            test_2_lui_auipc();
      "TC_003", "add_sub":              test_3_add_sub();
      "TC_004", "compare":              test_4_compare();
      "TC_005", "logical":              test_5_logical();
      "TC_006", "shifts_64":            test_6_shifts_64();
      "TC_007", "word_arith":           test_7_word_arith();
      "TC_008", "word_shifts":          test_8_word_shifts();
      "TC_009", "streaming_throughput": test_9_streaming_throughput();
      "TC_010", "backpressure":         test_10_backpressure();
      "TC_011", "non_alu_op_ignored":   test_11_non_alu_op_ignored();
      "TC_012", "rv32_mode":            test_12_rv32_mode();
      "TC_013", "randomized":           test_13_randomized();

      "TC_ALL", "default": begin
        test_1_reset_idle();
        test_2_lui_auipc();
        test_3_add_sub();
        test_4_compare();
        test_5_logical();
        test_6_shifts_64();
        test_7_word_arith();
        test_8_word_shifts();
        test_9_streaming_throughput();
        test_10_backpressure();
        test_11_non_alu_op_ignored();
        test_12_rv32_mode();
        test_13_randomized();
      end

      default: begin
        $display("ERROR: Unknown test name %s", `TEST_NAME);
        `NOTE_CASE(1'b0)
      end
    endcase

    $display("\n============================================================");
    $display("                 ALU TEST COMPLETE");
    $display("============================================================");

    $finish;
  end

endmodule
