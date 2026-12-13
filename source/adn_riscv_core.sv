/*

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
  // local_locks_t
  // local_encoded_instr_t
  // local_decoded_instr_t
  // local_launch_rsp_t
  // local_exe_task_t
  // local_wb_t

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  local_addr_t          bootaddr;

  local_addr_t          exe_curr_addr;
  local_addr_t          exe_next_addr;
  logic                 exe_direct_load_next;
  logic                 exe_is_jump;

  local_addr_t          pipeline_pc;
  local_encoded_instr_t pipeline_code;

  logic                 pipeline_valid;
  logic                 pipeline_ready;
  logic                 pipeline_clear;

  local_decoded_instr_t decoded_instr;
  logic                 decode_valid;

  local_locks_t         locks;

  local_launch_rsp_t    launch_rsp;

  local_exe_task_t      exe_task;
  logic                 exe_task_valid;  // TODO FIXME
  logic                 exe_task_ready;  // TODO FIXME


  local_addr_t          rf_rs_addr_i                  [local_NUM_RS];
  local_data_t          rf_rs_data_o                  [local_NUM_RS];

  local_addr_t          rf_rd_addr_i                  [local_NUM_RD];  // TODO FIXME
  local_data_t          rf_rd_data_i                  [local_NUM_RD];  // TODO FIXME
  logic                 rf_rd_we_i                    [local_NUM_RD];  // TODO FIXME

  local_addr_t          rf_rl_addr_i                  [local_NUM_RD];  // TODO FIXME
  logic                 rf_rl_en_i                    [local_NUM_RD];  // TODO FIXME

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  assign bootaddr = 'h40000000;  // TODO FIXME

  assign exe_curr_addr = '0;  // TODO FIXME
  assign exe_next_addr = '0;  // TODO FIXME
  assign exe_direct_load_next = '0;  // TODO FIXME
  assign exe_is_jump = '0;  // TODO FIXME

  always_comb begin
    rf_rs_addr_i[0] = launch_rsp.rs1;
    rf_rs_addr_i[1] = launch_rsp.rs2;
    rf_rs_addr_i[2] = launch_rsp.rs3;

    exe_task.op = launch_rsp.op;
    exe_task.rd = launch_rsp.rd;
    exe_task.rs1 = rf_rs_data_o[0];
    exe_task.rs2 = rf_rs_data_o[1];
    exe_task.rs3 = rf_rs_data_o[2];
    exe_task.imm = launch_rsp.imm;
    exe_task.pc = launch_rsp.pc;
  end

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
      .bootaddr_i            (bootaddr),
      .icache_addr_o         (icache_addr_o),
      .icache_req_o          (icache_req_o),
      .icache_data_i         (icache_data_i),
      .icache_gnt_i          (icache_gnt_i),
      .exe_curr_addr_i       (exe_curr_addr),
      .exe_next_addr_i       (exe_next_addr),
      .exe_direct_load_next_i(exe_direct_load_next),
      .exe_is_jump_i         (exe_is_jump),
      .pipeline_pc_o         (pipeline_pc),
      .pipeline_code_o       (pipeline_code),
      .pipeline_valid_o      (pipeline_valid),
      .pipeline_ready_i      (pipeline_ready),
      .pipeline_clear_o      (pipeline_clear)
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

  adn_riscv_instr_launcher #(
      .NUM_ILP        (local_NUM_ILP),
      .decoded_instr_t(local_decoded_instr_t),
      .launch_rsp_t   (local_launch_rsp_t),
      .ridx_t         (local_ridx_t),
      .locks_t        (local_locks_t)
  ) u_instr_launcher (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),
      .clear_i(pipeline_clear),

      .decoded_instr_i(decoded_instr),
      .decoded_instr_valid_i(pipeline_valid),
      .decoded_instr_ready_o(pipeline_ready),

      .locks_i(locks),

      .launch_rsp_o(launch_rsp),
      .launch_rsp_valid_o(exe_task_valid),
      .launch_rsp_ready_i(exe_task_ready)
  );

  adn_riscv_regfile #(
      .NUM_RD    (local_NUM_RD),
      .NUM_RS    (local_NUM_RS),
      .NUM_REG   (local_NUM_REG),
      .DATA_WIDTH(local_DATA_WIDTH),
      .NUM_ZERO  (1),
      .OUTPUT_PL (0),
      .LOCKS_EN  (1),
      .addr_t    (local_addr_t),
      .data_t    (local_data_t),
      .locks_t   (local_locks_t)
  ) u_regfile (
      .arst_ni(arst_ni),
      .clk_i(clk_i),
      .rs_addr_i(rf_rs_addr_i),
      .rs_data_o(rf_rs_data_o),
      .rd_addr_i(rf_rd_addr_i),
      .rd_data_i(rf_rd_data_i),
      .rd_we_i(rf_rd_we_i),
      .rl_addr_i(rf_rl_addr_i),
      .rl_en_i(rf_rl_en_i),
      .locks_o(locks)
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

