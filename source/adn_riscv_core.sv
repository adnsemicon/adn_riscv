/*

@foez---bhai, write the purpose of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

@foez---bhai, describe the use case of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-10 | Foez Ahmed      | Initial version                                        |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv/typedef.svh"

`include "adn_riscv_pkg.sv"

// @foez---bhai, add comments to the parameters, ports
module adn_riscv_core #(
    parameter  bit EXT_64       = 1,
    parameter  bit EXT_ZIFENCEI = 1,
    parameter  bit EXT_ZICSR    = 1,
    parameter  bit EXT_M        = 1,
    parameter  bit EXT_A        = 1,
    parameter  bit EXT_F        = 1,
    parameter  bit EXT_D        = 1,
    parameter  int ADDR_WIDTH   = 64,
    parameter  int NUM_BTB      = 16,
    parameter  int NUM_ILP      = 8,
    parameter  int SUPER        = 0,
    localparam int CODE_WIDTH   = 32,
    localparam int DATA_WIDTH   = ((EXT_64 || EXT_D) ? 64 : 32)
) (
    input logic arst_ni,
    input logic clk_i,

    output logic [ADDR_WIDTH-1:0] icache_addr_o,
    output logic                  icache_req_o,

    input logic [CODE_WIDTH-1:0] icache_data_i,
    input logic                  icache_gnt_i
);

  // @foez---bhai, add comments to the functional blocks, signals, and submodules

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS & TYPEDEFS GENERATED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  import adn_riscv_pkg::*;

  `ALL_RV_DEFS(local, EXT_64, EXT_ZIFENCEI, EXT_ZICSR, EXT_M, EXT_A, EXT_F, EXT_D, ADDR_WIDTH,
               NUM_BTB, NUM_ILP, SUPER)
  // local_EXT_64
  // local_EXT_ZIFENCEI
  // local_EXT_ZICSR
  // local_EXT_M
  // local_EXT_A
  // local_EXT_F
  // local_EXT_D
  // local_ADDR_WIDTH
  // local_NUM_BTB
  // local_NUM_ILP
  // local_SUPER
  // local_DATA_WIDTH
  // local_XLEN
  // local_FLEN
  // local_NUM_REG
  // local_REG_IW
  // local_NUM_RD
  // local_NUM_RS
  // local_ridx_t
  // local_addr_t
  // local_data_t
  // local_encoded_instr_t
  // local_decoded_instr_t
  // local_launch_rsp_t
  // local_execution_op_t
  // local_wb_t

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  local_addr_t          pipeline_pc;
  local_encoded_instr_t pipeline_code;
  local_decoded_instr_t decoded_instr;
  logic                 decode_valid;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_riscv_instr_fetch #(
      .addr_t         (local_addr_t),
      .encoded_instr_t(local_encoded_instr_t),
      .NUM_BTB        (local_NUM_BTB)
  ) u_instruction_fetch (
      .clk_i                 (clk_i),
      .arst_ni               (arst_ni),
      .bootaddr_i            ('h40000000),     // TODO FIXME
      .icache_addr_o         (icache_addr_o),
      .icache_req_o          (icache_req_o),
      .icache_data_i         (icache_data_i),
      .icache_gnt_i          (icache_gnt_i),
      .exe_curr_addr_i       ('0),             // TODO FIXME
      .exe_next_addr_i       ('0),             // TODO FIXME
      .exe_direct_load_next_i('0),             // TODO FIXME
      .exe_is_jump_i         ('0),             // TODO FIXME
      .pipeline_pc_o         (pipeline_pc),
      .pipeline_code_o       (pipeline_code),
      .pipeline_valid_o      (),               // TODO FIXME
      .pipeline_ready_i      ('1),             // TODO FIXME
      .pipeline_clear_o      ()                // TODO FIXME
  );

  adn_riscv_instr_decoder #(
      .EXT_64         (local_EXT_64),
      .EXT_ZIFENCEI   (local_EXT_ZIFENCEI),
      .EXT_ZICSR      (local_EXT_ZICSR),
      .EXT_M          (local_EXT_M),
      .EXT_A          (local_EXT_A),
      .EXT_F          (local_EXT_F),
      .EXT_D          (local_EXT_D),
      .addr_t         (local_addr_t),
      .encoded_instr_t(local_encoded_instr_t),
      .decoded_instr_t(local_decoded_instr_t)
  ) u_instruction_decoder (
      .pc_i           (pipeline_pc),
      .encoded_instr_i(pipeline_code),
      .decoded_instr_o(decoded_instr),
      .found_o        (decode_valid)
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // INITIAL CHECKS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // METHODS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSERTIONS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // INITIAL CHECKS
  //////////////////////////////////////////////////////////////////////////////////////////////////

endmodule

