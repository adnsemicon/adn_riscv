/*

### Purpose
This module serves as the instruction decoder for the ADN-RISC-V processor core. It takes a 32-bit encoded instruction as input and decodes it into a structured format (`decoded_instr_t`), identifying the operation type and extracting relevant immediate values and register indices based on the RISC-V ISA specifications.

### Use Case
The `adn_riscv_instr_decoder` is a critical component in the instruction fetch/decode stage of the ADN-RISC-V pipeline. Its primary responsibilities include:
- **Instruction Parsing**: Translating raw 32-bit binary instructions into a machine-readable `decoded_instr_t` struct.
- **Immediate Extraction**: Calculating and sign-extending immediate values for various instruction formats (I, S, B, U, J types).
- **Control Signal Generation**: Identifying the specific operation (e.g., ADD, LW, BEQ) to drive downstream execution units.
- **ISA Flexibility**: Supporting optional RISC-V extensions (Zifencei, Zicsr, Math/M-extension, Atomics/A-extension, and Floating Point/F & D extensions) via parameter-driven logic.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-18 | Foez Ahmed | Initial version                                        |
| 1.0      | 2026-08-18 | Foez Ahmed | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv_pkg.sv"
`include "adn_riscv/typedef.svh"

module adn_riscv_instr_decoder
  import adn_riscv_pkg::*;
#(
    // Data path width
    parameter int  EXT_64          = 1,
    // Enable Zifencei extension
    parameter bit  EXT_ZIFENCEI    = 1,
    // Enable Zicsr extension
    parameter bit  EXT_ZICSR       = 1,
    // Enable M-extension
    parameter bit  EXT_M           = 1,
    // Enable A-extension
    parameter bit  EXT_A           = 1,
    // Enable F-extension
    parameter bit  EXT_F           = 1,
    // Enable D-extension
    parameter bit  EXT_D           = 1,
    // Decoded instruction structure type
    parameter type addr_t          = adn_riscv_pkg::generic_addr_t,
    // Type for prediction array
    parameter type preds_t = adn_riscv_pkg::generic_preds_t,
    // Decoded instruction structure type
    parameter type encoded_instr_t = adn_riscv_pkg::generic_encoded_instr_t,
    // Decoded instruction structure type
    parameter type decoded_instr_t = adn_riscv_pkg::generic_decoded_instr_t
) (
    input  addr_t           pc_i,
    input  preds_t          pipeline_pred_i,
    input  encoded_instr_t  encoded_instr_i, // Raw 32-bit instruction

    output decoded_instr_t  decoded_instr_o // Decoded instruction structure
);

 logic [31:0] zero; // HARDWIRED ZERO
 logic [31:0] aimm; // SHIFT AMOUNT
 logic [31:0] bimm; // BTYPE INSTRUCTION IMMEDIATE
 logic [31:0] cimm; // CSR INSTRUCTION IMMEDIATE
 logic [31:0] iimm; // ITYPE INSTRUCTION IMMEDIATE
 logic [31:0] jimm; // JTYPE INSTRUCTION IMMEDIATE
 logic [31:0] rimm; // FLOATING ROUND MODE IMMEDIATE
 logic [31:0] simm; // RTYPE INSTRUCTION IMMEDIATE
 logic [31:0] timm; // ATOMICS IMMEDIATE
 logic [31:0] uimm; // UTYPE INSTRUCTION IMMEDIATE

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic x_rd;
  logic x_rs1;
  logic x_rs2;
  logic f_rd;
  logic f_rs1;
  logic f_rs2;
  logic f_rs3;

  always_comb zero = '0;

  always_comb aimm[5:0]   = encoded_instr_i[25:20];
  always_comb aimm[31:6]  = '0;

  always_comb bimm[0]     = '0;
  always_comb bimm[4:1]   = encoded_instr_i[11:8];
  always_comb bimm[10:5]  = encoded_instr_i[30:25];
  always_comb bimm[11]    = encoded_instr_i[7];
  always_comb bimm[12]    = encoded_instr_i[31];
  always_comb bimm[31:13] = {19{encoded_instr_i[31]}};

  always_comb cimm[11:0]  = encoded_instr_i[31:20];
  always_comb cimm[16:12] = encoded_instr_i[19:15];
  always_comb cimm[31:17] = '0;

  always_comb iimm[11:0]  = encoded_instr_i[31:20];
  always_comb iimm[31:12] = {20{encoded_instr_i[31]}};

  always_comb jimm[0]     = '0;
  always_comb jimm[10:1]  = encoded_instr_i[30:21];
  always_comb jimm[19:12] = encoded_instr_i[19:12];
  always_comb jimm[11]    = encoded_instr_i[20];
  always_comb jimm[20]    = encoded_instr_i[31];
  always_comb jimm[31:21] = {11{encoded_instr_i[31]}};

  always_comb rimm[2:0]   = encoded_instr_i[14:12];
  always_comb rimm[31:3]  = '0;

  always_comb simm[4:0]   = encoded_instr_i[11:7];
  always_comb simm[11:5]  = encoded_instr_i[31:25];
  always_comb simm[31:12] = {20{encoded_instr_i[31]}};

  always_comb timm[0]     = encoded_instr_i[25:25];
  always_comb timm[1]     = encoded_instr_i[26:26];
  always_comb timm[31:2]  = '0;

  always_comb uimm[11:0]  = '0;
  always_comb uimm[31:12] = encoded_instr_i[31:12];

  always_comb begin
    case ({x_rd,f_rd})
      'b01   : decoded_instr_o.rd  = {'1, encoded_instr_i[11:7]};
      'b10   : decoded_instr_o.rd  = {'0, encoded_instr_i[11:7]};
      default: decoded_instr_o.rd  = '0;
    endcase
  end

  always_comb begin
    case ({x_rs1,f_rs1})
      'b01   : decoded_instr_o.rs1 = {'1, encoded_instr_i[19:15]};
      'b10   : decoded_instr_o.rs1 = {'0, encoded_instr_i[19:15]};
      default: decoded_instr_o.rs1 = '0;
    endcase
  end

 always_comb begin
    case ({x_rs2,f_rs2})
      'b01   : decoded_instr_o.rs2 = {'1, encoded_instr_i[24:20]};
      'b10   : decoded_instr_o.rs2 = {'0, encoded_instr_i[24:20]};
      default: decoded_instr_o.rs2 = '0;
    endcase
  end

 always_comb begin
    case (f_rs3)
      'b01   : decoded_instr_o.rs3 = {'1, encoded_instr_i[31:27]};
      default: decoded_instr_o.rs3 = '0;
    endcase
  end

  always_comb decoded_instr_o.pc = pc_i;

  always_comb begin
    decoded_instr_o.reg_reqs = '0;
    decoded_instr_o.reg_reqs[decoded_instr_o.rd]  = '1;
    decoded_instr_o.reg_reqs[decoded_instr_o.rs1] = '1;
    decoded_instr_o.reg_reqs[decoded_instr_o.rs2] = '1;
    decoded_instr_o.reg_reqs[decoded_instr_o.rs3] = '1;
  end

  always_comb decoded_instr_o.pred = pipeline_pred_i;

  `define INSTR_USAGE(_MASK_, _EXPF_, _IMM_SRC_, _F_RS3_, _F_RS2_, _F_RS1_, _F_RD_, _X_RS2_, _X_RS1_, _X_RD_, _MEM_, _BLK_, _FUNC_)   \
    if ((encoded_instr_i & 'h``_MASK_``) == 'h``_EXPF_``) begin                                                                       \
      decoded_instr_o.op = ``_FUNC_``;                                                                                                \
      decoded_instr_o.imm = ``_IMM_SRC_``;                                                                                            \
      f_rd  = ``_F_RD_``;                                                                                                             \
      f_rs1 = ``_F_RS1_``;                                                                                                            \
      f_rs2 = ``_F_RS2_``;                                                                                                            \
      f_rs3 = ``_F_RS3_``;                                                                                                            \
      x_rd  = ``_X_RD_``;                                                                                                             \
      x_rs1 = ``_X_RS1_``;                                                                                                            \
      x_rs2 = ``_X_RS2_``;                                                                                                            \
      decoded_instr_o.mem_op = ``_MEM_``;                                                                                             \
      decoded_instr_o.blocking = ``_BLK_``;                                                                                           \
    end                                                                                                                               \


  always_comb begin

    decoded_instr_o.op = INVALID_INSTRUCTION;
    decoded_instr_o.imm = '0;

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // RV32I
    ////////////////////////////////////////////////////////////////////////////////////////////////

    //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
    `INSTR_USAGE(0000007F, 00000037, uimm, '0, '0, '0, '0, '0, '0, '1, '0, '0, LUI)
    `INSTR_USAGE(0000007F, 00000017, uimm, '0, '0, '0, '0, '0, '0, '1, '0, '0, AUIPC)
    `INSTR_USAGE(0000007F, 0000006F, jimm, '0, '0, '0, '0, '0, '0, '1, '0, '1, JAL)
    `INSTR_USAGE(0000707F, 00000067, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '1, JALR)
    `INSTR_USAGE(0000707F, 00000063, bimm, '0, '0, '0, '0, '1, '1, '0, '0, '1, BEQ)
    `INSTR_USAGE(0000707F, 00001063, bimm, '0, '0, '0, '0, '1, '1, '0, '0, '1, BNE)
    `INSTR_USAGE(0000707F, 00004063, bimm, '0, '0, '0, '0, '1, '1, '0, '0, '1, BLT)
    `INSTR_USAGE(0000707F, 00005063, bimm, '0, '0, '0, '0, '1, '1, '0, '0, '1, BGE)
    `INSTR_USAGE(0000707F, 00006063, bimm, '0, '0, '0, '0, '1, '1, '0, '0, '1, BLTU)
    `INSTR_USAGE(0000707F, 00007063, bimm, '0, '0, '0, '0, '1, '1, '0, '0, '1, BGEU)
    `INSTR_USAGE(0000707F, 00000003, iimm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LB)
    `INSTR_USAGE(0000707F, 00001003, iimm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LH)
    `INSTR_USAGE(0000707F, 00002003, iimm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LW)
    `INSTR_USAGE(0000707F, 00004003, iimm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LBU)
    `INSTR_USAGE(0000707F, 00005003, iimm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LHU)
    `INSTR_USAGE(0000707F, 00000023, simm, '0, '0, '0, '0, '1, '1, '0, '1, '0, SB)
    `INSTR_USAGE(0000707F, 00001023, simm, '0, '0, '0, '0, '1, '1, '0, '1, '0, SH)
    `INSTR_USAGE(0000707F, 00002023, simm, '0, '0, '0, '0, '1, '1, '0, '1, '0, SW)
    `INSTR_USAGE(0000707F, 00000013, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, ADDI)
    `INSTR_USAGE(0000707F, 00002013, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SLTI)
    `INSTR_USAGE(0000707F, 00003013, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SLTIU)
    `INSTR_USAGE(0000707F, 00004013, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, XORI)
    `INSTR_USAGE(0000707F, 00006013, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, ORI)
    `INSTR_USAGE(0000707F, 00007013, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, ANDI)
    `INSTR_USAGE(FC00707F, 00001013, aimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SLLI)
    `INSTR_USAGE(FC00707F, 00005013, aimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SRLI)
    `INSTR_USAGE(FC00707F, 40005013, aimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SRAI)
    `INSTR_USAGE(FE00707F, 00000033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, ADD)
    `INSTR_USAGE(FE00707F, 40000033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SUB)
    `INSTR_USAGE(FE00707F, 00001033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SLL)
    `INSTR_USAGE(FE00707F, 00002033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SLT)
    `INSTR_USAGE(FE00707F, 00003033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SLTU)
    `INSTR_USAGE(FE00707F, 00004033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, XOR)
    `INSTR_USAGE(FE00707F, 00005033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SRL)
    `INSTR_USAGE(FE00707F, 40005033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SRA)
    `INSTR_USAGE(FE00707F, 00006033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, OR)
    `INSTR_USAGE(FE00707F, 00007033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, AND)
    `INSTR_USAGE(0000707F, 0000000F, zero, '0, '0, '0, '0, '0, '0, '0, '1, '0, FENCE)
    `INSTR_USAGE(FFFFFFFF, 00000073, zero, '0, '0, '0, '0, '0, '0, '0, '0, '1, ECALL)
    `INSTR_USAGE(FFFFFFFF, 00100073, zero, '0, '0, '0, '0, '0, '0, '0, '0, '1, EBREAK)

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // RV64I
    ////////////////////////////////////////////////////////////////////////////////////////////////

    if (EXT_64) begin

      //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
      `INSTR_USAGE(0000707F, 00006003, iimm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LWU)
      `INSTR_USAGE(0000707F, 00003003, iimm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LD)
      `INSTR_USAGE(0000707F, 00003023, simm, '0, '0, '0, '0, '1, '1, '0, '1, '0, SD)
      `INSTR_USAGE(0000707F, 0000001B, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, ADDIW)
      `INSTR_USAGE(FE00707F, 0000101B, aimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SLLIW)
      `INSTR_USAGE(FE00707F, 0000501B, aimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SRLIW)
      `INSTR_USAGE(FE00707F, 4000501B, aimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, SRAIW)
      `INSTR_USAGE(FE00707F, 0000003B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, ADDW)
      `INSTR_USAGE(FE00707F, 4000003B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SUBW)
      `INSTR_USAGE(FE00707F, 0000103B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SLLW)
      `INSTR_USAGE(FE00707F, 0000503B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SRLW)
      `INSTR_USAGE(FE00707F, 4000503B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, SRAW)

    end

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // Zifencei
    ////////////////////////////////////////////////////////////////////////////////////////////////

    if (EXT_ZIFENCEI) begin
      //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
      `INSTR_USAGE(0000707F, 0000100F, zero, '0, '0, '0, '0, '0, '0, '0, '1, '0, FENCE_I)
    end

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // Zicsr
    ////////////////////////////////////////////////////////////////////////////////////////////////

    if (EXT_ZICSR) begin

      //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
      `INSTR_USAGE(0000707F, 00001073, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, CSRRW)
      `INSTR_USAGE(0000707F, 00002073, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, CSRRS)
      `INSTR_USAGE(0000707F, 00003073, iimm, '0, '0, '0, '0, '0, '1, '1, '0, '0, CSRRC)
      `INSTR_USAGE(0000707F, 00005073, cimm, '0, '0, '0, '0, '0, '0, '1, '0, '0, CSRRWI)
      `INSTR_USAGE(0000707F, 00006073, cimm, '0, '0, '0, '0, '0, '0, '1, '0, '0, CSRRSI)
      `INSTR_USAGE(0000707F, 00007073, cimm, '0, '0, '0, '0, '0, '0, '1, '0, '0, CSRRCI)

    end

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // RV32M
    ////////////////////////////////////////////////////////////////////////////////////////////////

    if (EXT_M) begin

      //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
      `INSTR_USAGE(FE00707F, 02000033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, MUL)
      `INSTR_USAGE(FE00707F, 02001033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, MULH)
      `INSTR_USAGE(FE00707F, 02002033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, MULHSU)
      `INSTR_USAGE(FE00707F, 02003033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, MULHU)
      `INSTR_USAGE(FE00707F, 02004033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, DIV)
      `INSTR_USAGE(FE00707F, 02005033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, DIVU)
      `INSTR_USAGE(FE00707F, 02006033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, REM)
      `INSTR_USAGE(FE00707F, 02007033, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, REMU)

      ////////////////////////////////////////////////////////////////////////////////////////////////
      // RV64M
      ////////////////////////////////////////////////////////////////////////////////////////////////

      if (EXT_64) begin

        //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
        `INSTR_USAGE(FE00707F, 0200003B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, MULW)
        `INSTR_USAGE(FE00707F, 0200403B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, DIVW)
        `INSTR_USAGE(FE00707F, 0200503B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, DIVUW)
        `INSTR_USAGE(FE00707F, 0200603B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, REMW)
        `INSTR_USAGE(FE00707F, 0200703B, zero, '0, '0, '0, '0, '1, '1, '1, '0, '0, REMUW)

      end

    end

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // RV32A
    ////////////////////////////////////////////////////////////////////////////////////////////////

    if (EXT_A) begin

      //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
      `INSTR_USAGE(F9F0707F, 1000202F, timm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LR_W)
      `INSTR_USAGE(F800707F, 1800202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, SC_W)
      `INSTR_USAGE(F800707F, 0800202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOSWAP_W)
      `INSTR_USAGE(F800707F, 0000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOADD_W)
      `INSTR_USAGE(F800707F, 2000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOXOR_W)
      `INSTR_USAGE(F800707F, 6000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOAND_W)
      `INSTR_USAGE(F800707F, 4000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOOR_W)
      `INSTR_USAGE(F800707F, 8000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMIN_W)
      `INSTR_USAGE(F800707F, A000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMAX_W)
      `INSTR_USAGE(F800707F, C000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMINU_W)
      `INSTR_USAGE(F800707F, E000202F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMAXU_W)

      ////////////////////////////////////////////////////////////////////////////////////////////////
      // RV64A
      ////////////////////////////////////////////////////////////////////////////////////////////////

      if (EXT_64) begin

        //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
        `INSTR_USAGE(F9F0707F, 1000302F, timm, '0, '0, '0, '0, '0, '1, '1, '1, '0, LR_D)
        `INSTR_USAGE(F800707F, 1800302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, SC_D)
        `INSTR_USAGE(F800707F, 0800302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOSWAP_D)
        `INSTR_USAGE(F800707F, 0000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOADD_D)
        `INSTR_USAGE(F800707F, 2000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOXOR_D)
        `INSTR_USAGE(F800707F, 6000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOAND_D)
        `INSTR_USAGE(F800707F, 4000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOOR_D)
        `INSTR_USAGE(F800707F, 8000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMIN_D)
        `INSTR_USAGE(F800707F, A000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMAX_D)
        `INSTR_USAGE(F800707F, C000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMINU_D)
        `INSTR_USAGE(F800707F, E000302F, timm, '0, '0, '0, '0, '1, '1, '1, '1, '0, AMOMAXU_D)

      end

    end

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // RV32F
    ////////////////////////////////////////////////////////////////////////////////////////////////

    if (EXT_F) begin

      //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
      `INSTR_USAGE(0000707F, 00002007, iimm, '0, '0, '0, '1, '0, '1, '0, '1, '0, FLW)
      `INSTR_USAGE(0000707F, 00002027, simm, '0, '1, '0, '0, '0, '1, '0, '1, '0, FSW)
      `INSTR_USAGE(0600007F, 00000043, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FMADD_S)
      `INSTR_USAGE(0600007F, 00000047, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FMSUB_S)
      `INSTR_USAGE(0600007F, 0000004B, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FNMSUB_S)
      `INSTR_USAGE(0600007F, 0000004F, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FNMADD_S)
      `INSTR_USAGE(FE00007F, 00000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FADD_S)
      `INSTR_USAGE(FE00007F, 08000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSUB_S)
      `INSTR_USAGE(FE00007F, 10000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FMUL_S)
      `INSTR_USAGE(FE00007F, 18000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FDIV_S)
      `INSTR_USAGE(FFF0007F, 58000053, rimm, '0, '0, '1, '1, '0, '0, '0, '0, '0, FSQRT_S)
      `INSTR_USAGE(FE00707F, 20000053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSGNJ_S)
      `INSTR_USAGE(FE00707F, 20001053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSGNJN_S)
      `INSTR_USAGE(FE00707F, 20002053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSGNJX_S)
      `INSTR_USAGE(FE00707F, 28000053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FMIN_S)
      `INSTR_USAGE(FE00707F, 28001053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FMAX_S)
      `INSTR_USAGE(FFF0007F, C0000053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_W_S)
      `INSTR_USAGE(FFF0007F, C0100053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_WU_S)
      `INSTR_USAGE(FFF0707F, E0000053, zero, '0, '0, '1, '0, '0, '0, '1, '0, '0, FMV_X_W)
      `INSTR_USAGE(FE00707F, A0002053, zero, '0, '1, '1, '0, '0, '0, '1, '0, '0, FEQ_S)
      `INSTR_USAGE(FE00707F, A0001053, zero, '0, '1, '1, '0, '0, '0, '1, '0, '0, FLT_S)
      `INSTR_USAGE(FE00707F, A0000053, zero, '0, '1, '1, '0, '0, '0, '1, '0, '0, FLE_S)
      `INSTR_USAGE(FFF0707F, E0001053, zero, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCLASS_S)
      `INSTR_USAGE(FFF0007F, D0000053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_S_W)
      `INSTR_USAGE(FFF0007F, D0100053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_S_WU)
      `INSTR_USAGE(FFF0707F, F0000053, zero, '0, '0, '0, '1, '0, '1, '0, '0, '0, FMV_W_X)

      ////////////////////////////////////////////////////////////////////////////////////////////////
      // RV64F
      ////////////////////////////////////////////////////////////////////////////////////////////////

      if (EXT_64) begin

        //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
        `INSTR_USAGE(FFF0007F, C0200053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_L_S)
        `INSTR_USAGE(FFF0007F, C0300053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_LU_S)
        `INSTR_USAGE(FFF0007F, D0200053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_S_L)
        `INSTR_USAGE(FFF0007F, D0300053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_S_LU)

      end

    end

    ////////////////////////////////////////////////////////////////////////////////////////////////
    // RV32D
    ////////////////////////////////////////////////////////////////////////////////////////////////

    if (EXT_D) begin

      //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
      `INSTR_USAGE(0000707F, 00003007, iimm, '0, '0, '0, '1, '0, '1, '0, '1, '0, FLD)
      `INSTR_USAGE(0000707F, 00003027, simm, '0, '1, '0, '0, '0, '1, '0, '1, '0, FSD)
      `INSTR_USAGE(0600007F, 02000043, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FMADD_D)
      `INSTR_USAGE(0600007F, 02000047, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FMSUB_D)
      `INSTR_USAGE(0600007F, 0200004B, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FNMSUB_D)
      `INSTR_USAGE(0600007F, 0200004F, rimm, '1, '1, '1, '1, '0, '0, '0, '0, '0, FNMADD_D)
      `INSTR_USAGE(FE00007F, 02000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FADD_D)
      `INSTR_USAGE(FE00007F, 0A000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSUB_D)
      `INSTR_USAGE(FE00007F, 12000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FMUL_D)
      `INSTR_USAGE(FE00007F, 1A000053, rimm, '0, '1, '1, '1, '0, '0, '0, '0, '0, FDIV_D)
      `INSTR_USAGE(FFF0007F, 5A000053, rimm, '0, '0, '1, '1, '0, '0, '0, '0, '0, FSQRT_D)
      `INSTR_USAGE(FE00707F, 22000053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSGNJ_D)
      `INSTR_USAGE(FE00707F, 22001053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSGNJN_D)
      `INSTR_USAGE(FE00707F, 22002053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FSGNJX_D)
      `INSTR_USAGE(FE00707F, 2A000053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FMIN_D)
      `INSTR_USAGE(FE00707F, 2A001053, zero, '0, '1, '1, '1, '0, '0, '0, '0, '0, FMAX_D)
      `INSTR_USAGE(FFF0007F, 40100053, rimm, '0, '0, '1, '1, '0, '0, '0, '0, '0, FCVT_S_D)
      `INSTR_USAGE(FFF0007F, 42000053, rimm, '0, '0, '1, '1, '0, '0, '0, '0, '0, FCVT_D_S)
      `INSTR_USAGE(FE00707F, A2002053, zero, '0, '1, '1, '0, '0, '0, '1, '0, '0, FEQ_D)
      `INSTR_USAGE(FE00707F, A2001053, zero, '0, '1, '1, '0, '0, '0, '1, '0, '0, FLT_D)
      `INSTR_USAGE(FE00707F, A2000053, zero, '0, '1, '1, '0, '0, '0, '1, '0, '0, FLE_D)
      `INSTR_USAGE(FFF0707F, E2001053, zero, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCLASS_D)
      `INSTR_USAGE(FFF0007F, C2000053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_W_D)
      `INSTR_USAGE(FFF0007F, C2100053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_WU_D)
      `INSTR_USAGE(FFF0007F, D2000053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_D_W)
      `INSTR_USAGE(FFF0007F, D2100053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_D_WU)

      ////////////////////////////////////////////////////////////////////////////////////////////////
      // RV64D
      ////////////////////////////////////////////////////////////////////////////////////////////////

      if (EXT_64) begin

        //           MASK      EXPF      IMM,  F3  F2  F1  FD  X2  X1  XD, MM  BK FUN
        `INSTR_USAGE(FFF0007F, C2200053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_L_D)
        `INSTR_USAGE(FFF0007F, C2300053, rimm, '0, '0, '1, '0, '0, '0, '1, '0, '0, FCVT_LU_D)
        `INSTR_USAGE(FFF0707F, E2000053, zero, '0, '0, '1, '0, '0, '0, '1, '0, '0, FMV_X_D)
        `INSTR_USAGE(FFF0007F, D2200053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_D_L)
        `INSTR_USAGE(FFF0007F, D2300053, rimm, '0, '0, '0, '1, '0, '1, '0, '0, '0, FCVT_D_LU)
        `INSTR_USAGE(FFF0707F, F2000053, zero, '0, '0, '0, '1, '0, '1, '0, '0, '0, FMV_D_X)

      end

    end

    for (int i = 32; i < $bits(decoded_instr_o.imm); i++) begin
      decoded_instr_o.imm[i] = decoded_instr_o.imm[31];
    end

  end

  `undef INSTR_USAGE

endmodule
