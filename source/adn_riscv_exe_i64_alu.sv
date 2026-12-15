/*

# Purpose
This module implements the 64-bit/32-bit integer Arithmetic Logic Unit (ALU) for the ADN-RISC-V execution stage. It executes all RV32I and RV64I register-register, register-immediate, and upper-immediate arithmetic, comparison, logical, and shift instructions in a single pipeline stage.

### Use Case
This module is instantiated in the execution stage of the RISC-V core alongside the LSU, multiplier, and divider units. It decodes ALU operations on `op_i`, asserts `task_ready_o` only for instructions it owns, computes the result combinationally using shared arithmetic/logic/shift datapaths, and drives writeback (`wb_o`) through a ready/valid `adn_common_pipeline` output register.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-15 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-12-15 | Foez Ahmed      | Stable release                                         |
| 1.1      | 2026-12-15 | Foez Ahmed      | Complete RV32I/RV64I ALU datapath and output pipeline  |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

**Supported Instruction:** LUI AUIPC ADDI SLTI SLTIU XORI ORI ANDI SLLI SRLI SRAI ADD SUB SLL SLT
                           SLTU XOR SRL SRA OR AND ADDIW SLLIW SRLIW SRAIW ADDW SUBW SLLW SRLW SRAW

*/

module adn_riscv_exe_i64_alu
  import adn_riscv_pkg::*;
#(
    parameter bit  EXT_64 = adn_riscv_pkg::generic_EXT_64,  // Enable RV64I word operations
    parameter type ridx_t = adn_riscv_pkg::generic_ridx_t,  // Register index type
    parameter type data_t = adn_riscv_pkg::generic_data_t,  // Register data type
    parameter type addr_t = adn_riscv_pkg::generic_addr_t,  // Address type
    parameter type wb_t   = adn_riscv_pkg::generic_wb_t     // Writeback struct type
) (
    input logic arst_ni,  // Asynchronous reset, active low
    input logic clk_i,    // Clock input

    input  rv_op_t op_i,          // Decoded operation
    input  ridx_t  rd_i,          // Destination register index
    input  data_t  rs1_i,         // Source operand 1
    input  data_t  rs2_i,         // Source operand 2
    input  data_t  imm_i,         // Sign-extended immediate
    input  addr_t  pc_i,          // Program counter (for AUIPC)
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
  localparam int SHAMT_W = $clog2(XLEN);   // Shift amount width (6 for RV64, 5 for RV32)

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic              is_rv32i_alu;
  logic              is_rv64i_alu;
  logic              this_module;

  logic              alu_in_valid;
  logic              alu_in_ready;

  logic              use_imm;
  logic              is_sub;
  logic [  XLEN-1:0] op_a;
  logic [  XLEN-1:0] op_b;
  logic [SHAMT_W-1:0] shamt;
  logic [       4:0] shamt_w;

  logic [  XLEN-1:0] add_sub_res;
  logic [  XLEN-1:0] slt_res;
  logic [  XLEN-1:0] sltu_res;
  logic [  XLEN-1:0] xor_res;
  logic [  XLEN-1:0] or_res;
  logic [  XLEN-1:0] and_res;
  logic [  XLEN-1:0] sll_res;
  logic [  XLEN-1:0] srl_res;
  logic [  XLEN-1:0] sra_res;
  logic [      31:0] sllw_res;
  logic [      31:0] srlw_res;
  logic [      31:0] sraw_res;

  logic [  XLEN-1:0] res_full;
  logic [      31:0] res32;
  logic [  XLEN-1:0] word_res_ext;
  logic [  XLEN-1:0] alu_res;
  logic [       1:0] size_d;

  logic [  XLEN-1:0] wb_data;
  ridx_t             wb_ridx;
  logic [       1:0] wb_size;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // OPERATION DECODE & HANDSHAKE
  //////////////////////////////////////////////////////////////////////////////////////////////////

  always_comb begin
    is_rv32i_alu = op_i inside {
      LUI, AUIPC,
      ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI,
      ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND
    };
    is_rv64i_alu = EXT_64 && (op_i inside {
      ADDIW, SLLIW, SRLIW, SRAIW,
      ADDW, SUBW, SLLW, SRLW, SRAW
    });
    this_module = is_rv32i_alu | is_rv64i_alu;

    alu_in_valid = this_module & task_valid_i;
    task_ready_o = this_module & alu_in_ready;
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // OPERAND SELECTION & SHARED ALU DATAPATH
  //////////////////////////////////////////////////////////////////////////////////////////////////

  always_comb begin
    use_imm = op_i inside {
      LUI, AUIPC,
      ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI,
      ADDIW, SLLIW, SRLIW, SRAIW
    };
    is_sub = (op_i == SUB) || (EXT_64 && (op_i == SUBW));

    if (op_i == LUI) begin
      op_a = '0;
    end else if (op_i == AUIPC) begin
      op_a = XLEN'(pc_i);
    end else begin
      op_a = rs1_i[XLEN-1:0];
    end

    op_b    = use_imm ? imm_i[XLEN-1:0] : rs2_i[XLEN-1:0];
    shamt   = op_b[SHAMT_W-1:0];
    shamt_w = op_b[4:0];

    add_sub_res = is_sub ? (op_a - op_b) : (op_a + op_b);
    slt_res     = XLEN'($signed(op_a) < $signed(op_b));
    sltu_res    = XLEN'(op_a < op_b);
    xor_res     = op_a ^ op_b;
    or_res      = op_a | op_b;
    and_res     = op_a & op_b;
    sll_res     = op_a << shamt;
    srl_res     = op_a >> shamt;
    sra_res     = $unsigned($signed(op_a) >>> shamt);
    sllw_res    = op_a[31:0] << shamt_w;
    srlw_res    = op_a[31:0] >> shamt_w;
    sraw_res    = $unsigned($signed(op_a[31:0]) >>> shamt_w);
  end

  always_comb begin
    res_full = add_sub_res;
    case (op_i)
      SLTI, SLTIU, SLT, SLTU: begin
        res_full = ((op_i == SLTI) || (op_i == SLT)) ? slt_res : sltu_res;
      end
      XORI, XOR: res_full = xor_res;
      ORI,  OR:  res_full = or_res;
      ANDI, AND: res_full = and_res;
      SLLI, SLL: res_full = sll_res;
      SRLI, SRL: res_full = srl_res;
      SRAI, SRA: res_full = sra_res;
      default:   res_full = add_sub_res;
    endcase

    res32 = add_sub_res[31:0];
    case (op_i)
      SLLIW, SLLW: res32 = sllw_res;
      SRLIW, SRLW: res32 = srlw_res;
      SRAIW, SRAW: res32 = sraw_res;
      default:     res32 = add_sub_res[31:0];
    endcase
  end

  generate
    if (EXT_64) begin : gen_word_ext
      always_comb word_res_ext = {{32{res32[31]}}, res32};
    end else begin : gen_no_word_ext
      always_comb word_res_ext = res32;
    end
  endgenerate

  always_comb begin
    alu_res = is_rv64i_alu ? word_res_ext : res_full;
    size_d  = (EXT_64 && !is_rv64i_alu) ? 2'd3 : 2'd2;
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_common_pipeline #(
      .DATA_WIDTH($bits({wb_data, wb_size, wb_ridx}))
  ) u_wb (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),
      .clear_i('0),

      .data_in_i      ({alu_res, size_d, rd_i}),
      .data_in_valid_i(alu_in_valid),
      .data_in_ready_o(alu_in_ready),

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
