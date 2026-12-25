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
`include "adn_common_pmi/typedef.svh"

`include "adn_riscv_pkg.sv"

module adn_riscv_core #(
    parameter  bit  EXT_64       = adn_riscv_pkg::generic_EXT_64,
    parameter  bit  EXT_ZIFENCEI = adn_riscv_pkg::generic_EXT_ZIFENCEI,
    parameter  bit  EXT_ZICSR    = adn_riscv_pkg::generic_EXT_ZICSR,
    parameter  bit  EXT_M        = adn_riscv_pkg::generic_EXT_M,
    parameter  bit  EXT_A        = adn_riscv_pkg::generic_EXT_A,
    parameter  bit  EXT_F        = adn_riscv_pkg::generic_EXT_F,
    parameter  bit  EXT_D        = adn_riscv_pkg::generic_EXT_D,
    parameter  int  ADDR_WIDTH   = adn_riscv_pkg::generic_ADDR_WIDTH,
    parameter  int  NUM_BTB      = adn_riscv_pkg::generic_NUM_BTB,
    parameter  int  NUM_ILP      = adn_riscv_pkg::generic_NUM_ILP,
    parameter  int  SUPER        = adn_riscv_pkg::generic_SUPER,
    parameter  type pmi_req_t    = adn_riscv_pkg::generic_pmi_req_t,
    parameter  type pmi_rsp_t    = adn_riscv_pkg::generic_pmi_rsp_t,
    localparam int  CODE_WIDTH   = 32,
    localparam int  DATA_WIDTH   = ((EXT_64 || EXT_D) ? 64 : 32)
) (
    input logic arst_ni,
    input logic clk_i,

    input logic [ADDR_WIDTH-1:0] bootaddr_i,

    output logic [ADDR_WIDTH-1:0] icache_addr_o,
    output logic                  icache_req_o,

    input logic [CODE_WIDTH-1:0] icache_data_i,
    input logic                  icache_gnt_i,

    output adn_riscv_pkg::sideband_t dcache_sideband_o,
    output pmi_req_t                 dcache_pmi_req_o,
    input  pmi_rsp_t                 dcache_pmi_rsp_i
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
  // local_preds_t
  // local_encoded_instr_t
  // local_decoded_instr_t
  // local_launch_rsp_t
  // local_exe_task_t
  // local_wb_t

  `PMI_T(local_pmi, local_ADDR_WIDTH, local_DATA_WIDTH)
  // local_pmi_req_t
  // local_pmi_rsp_t

  ///////////////////////////////////////////////////////
  //   _______  _______   ___ _   _ ____  _______  __  //
  //  | ____\ \/ / ____| |_ _| \ | |  _ \| ____\ \/ /  //
  //  |  _|  \  /|  _|    | ||  \| | | | |  _|  \  /   //
  //  | |___ /  \| |___   | || |\  | |_| | |___ /  \   //
  //  |_____/_/\_\_____| |___|_| \_|____/|_____/_/\_\  //
  //                                                   //
  ///////////////////////////////////////////////////////

  /* verilog_format: off*/
  localparam int EXE_ALU_IDX             = 0;
  localparam int EXE_BRANCH_IDX          = EXE_ALU_IDX             + 1;
  localparam int EXE_LSU_IDX             = EXE_BRANCH_IDX          + 1;
  localparam int EXE_MATH_MULT_IDX       = EXE_LSU_IDX             + EXT_M;
  localparam int EXE_MATH_DIV_IDX        = EXE_MATH_MULT_IDX       + EXT_M;
  localparam int EXE_UNKNOWN_HANDLER_IDX = EXE_MATH_DIV_IDX        + 1;

  localparam int NUM_EXECUTION_UNITS     = EXE_UNKNOWN_HANDLER_IDX + 1;
  /* verilog_format: on*/

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  local_addr_t                                    exe_curr_addr;
  local_addr_t                                    exe_next_addr;
  logic                                           exe_direct_load_next;
  logic                                           exe_is_jump;

  local_addr_t                                    pipeline_pc;
  local_encoded_instr_t                           pipeline_code;

  logic                                           pipeline_valid;
  logic                                           pipeline_ready;
  logic                                           pipeline_clear;

  local_preds_t                                   pipeline_pred;
  local_preds_t                                   inflight_preds;

  local_decoded_instr_t                           decoded_instr;

  local_locks_t                                   locks;

  local_launch_rsp_t                              launch_rsp;

  local_exe_task_t                                exe_task;
  logic                                           exe_task_valid;
  logic                                           exe_task_ready;


  local_ridx_t          [       local_NUM_RS-1:0] rf_rs_addr_i;
  local_data_t          [       local_NUM_RS-1:0] rf_rs_data_o;

  local_ridx_t          [       local_NUM_RD-1:0] rf_rd_addr_i;
  local_data_t          [       local_NUM_RD-1:0] rf_rd_data_i;
  logic                 [       local_NUM_RD-1:0] rf_rd_we_i;

  logic                 [NUM_EXECUTION_UNITS-1:0] eu_ready;
  local_wb_t            [NUM_EXECUTION_UNITS-1:0] eu_wb_req;
  logic                 [NUM_EXECUTION_UNITS-1:0] eu_wb_req_valid;
  logic                 [NUM_EXECUTION_UNITS-1:0] eu_wb_req_ready;

  local_addr_t                                    mem_fault_addr;  // TODO
  logic                                           mem_fault;  // TODO

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  always_comb begin
    exe_task.op  = launch_rsp.op;
    exe_task.rd  = launch_rsp.rd;
    exe_task.imm = launch_rsp.imm;
    exe_task.pc  = launch_rsp.pc;
  end

  always_comb begin
    exe_task_ready = |eu_ready;
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_riscv_instr_fetch #(
      .addr_t         (local_addr_t),
      .encoded_instr_t(local_encoded_instr_t),
      .preds_t        (local_preds_t),
      .NUM_BTB        (local_NUM_BTB)
  ) u_instruction_fetch (
      .clk_i                 (clk_i),
      .arst_ni               (arst_ni),
      .bootaddr_i            (bootaddr_i),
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
      .pipeline_clear_o      (pipeline_clear),
      .pipeline_pred_o       (pipeline_pred),
      .inflight_preds_i      (inflight_preds)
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
      .preds_t        (local_preds_t),
      .encoded_instr_t(local_encoded_instr_t),
      .decoded_instr_t(local_decoded_instr_t)
  ) u_instruction_decoder (
      .pc_i           (pipeline_pc),
      .pipeline_pred_i(pipeline_pred),
      .encoded_instr_i(pipeline_code),
      .decoded_instr_o(decoded_instr)
  );

  adn_riscv_instr_launcher #(
      .NUM_ILP        (local_NUM_ILP),
      .decoded_instr_t(local_decoded_instr_t),
      .launch_rsp_t   (local_launch_rsp_t),
      .ridx_t         (local_ridx_t),
      .locks_t        (local_locks_t),
      .preds_t        (local_preds_t)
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
      .launch_rsp_ready_i(exe_task_ready),

      .preds_o(inflight_preds)
  );

  adn_riscv_regfile #(
      .NUM_ZERO  (1),
      .OUTPUT_PL (0),
      .LOCKS_EN  (1),
      .NUM_RD    (local_NUM_RD),
      .NUM_RS    (local_NUM_RS),
      .NUM_REG   (local_NUM_REG),
      .DATA_WIDTH(local_DATA_WIDTH),
      .ridx_t    (local_ridx_t),
      .data_t    (local_data_t),
      .locks_t   (local_locks_t)
  ) u_regfile (
      .arst_ni(arst_ni),
      .clk_i(clk_i),
      .rs_addr_i({launch_rsp.rs3, launch_rsp.rs2, launch_rsp.rs1}),
      .rs_data_o({exe_task.rs3, exe_task.rs2, exe_task.rs1}),
      .rd_addr_i(rf_rd_addr_i),
      .rd_data_i(rf_rd_data_i),
      .rd_we_i(rf_rd_we_i),
      .rl_addr_i(exe_task.rd),
      .rl_en_i(exe_task_valid & exe_task_ready),
      .locks_o(locks)
  );

  adn_riscv_wb_mux #(
      .NUM_REQ(NUM_EXECUTION_UNITS),
      .wb_t   (local_wb_t),
      .ridx_t (local_ridx_t),
      .data_t (local_data_t)
  ) u_arbiter (
      .wb_i(eu_wb_req),
      .req_i(eu_wb_req_valid),
      .gnt_o(eu_wb_req_ready),
      .rd_ridx_o(rf_rd_addr_i),
      .rd_data_o(rf_rd_data_i),
      .rd_en_o(rf_rd_we_i)
  );

  adn_riscv_exe_unknown_handler #(
      .ridx_t(local_ridx_t),
      .data_t(local_data_t),
      .addr_t(local_addr_t),
      .wb_t  (local_wb_t)
  ) u_exe_unknown_handler (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),

      .task_valid_i(exe_task_valid),

      .op_i (exe_task.op),
      .rd_i (exe_task.rd),
      .rs1_i(exe_task.rs1),
      .rs2_i(exe_task.rs2),
      .rs3_i(exe_task.rs3),
      .imm_i(exe_task.imm),
      .pc_i (exe_task.pc),

      .task_ready_o(eu_ready[EXE_UNKNOWN_HANDLER_IDX]),
      .wb_o(eu_wb_req[EXE_UNKNOWN_HANDLER_IDX]),
      .wb_valid_o(eu_wb_req_valid[EXE_UNKNOWN_HANDLER_IDX]),
      .wb_ready_i(eu_wb_req_ready[EXE_UNKNOWN_HANDLER_IDX])
  );

  adn_riscv_exe_i64_alu #(
      .EXT_64(local_EXT_64),
      .ridx_t(local_ridx_t),
      .data_t(local_data_t),
      .addr_t(local_addr_t),
      .wb_t  (local_wb_t)
  ) u_exe_alu (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),

      .task_valid_i(exe_task_valid),

      .op_i (exe_task.op),
      .rd_i (exe_task.rd),
      .rs1_i(exe_task.rs1),
      .rs2_i(exe_task.rs2),
      .imm_i(exe_task.imm),
      .pc_i (exe_task.pc),

      .task_ready_o(eu_ready[EXE_ALU_IDX]),
      .wb_o(eu_wb_req[EXE_ALU_IDX]),
      .wb_valid_o(eu_wb_req_valid[EXE_ALU_IDX]),
      .wb_ready_i(eu_wb_req_ready[EXE_ALU_IDX])
  );

  adn_riscv_exe_i64_lsu #(
      .EXT_64   (local_EXT_64),
      .EXT_A    (local_EXT_A),
      .EXT_F    (local_EXT_F),
      .EXT_D    (local_EXT_D),
      .ridx_t   (local_ridx_t),
      .data_t   (local_data_t),
      .addr_t   (local_addr_t),
      .wb_t     (local_wb_t),
      .pmi_req_t(local_pmi_req_t),
      .pmi_rsp_t(local_pmi_rsp_t)
  ) u_exe_i64_lsu (

      .arst_ni(arst_ni),
      .clk_i  (clk_i),

      .task_valid_i(exe_task_valid),

      .op_i (exe_task.op),
      .rd_i (exe_task.rd),
      .rs1_i(exe_task.rs1),
      .rs2_i(exe_task.rs2),
      .imm_i(exe_task.imm),

      .task_ready_o(eu_ready[EXE_LSU_IDX]),
      .wb_o(eu_wb_req[EXE_LSU_IDX]),
      .wb_valid_o(eu_wb_req_valid[EXE_LSU_IDX]),
      .wb_ready_i(eu_wb_req_ready[EXE_LSU_IDX]),

      .dmem_sideband_o(dcache_sideband_o),
      .dmem_pmi_req_o (dcache_pmi_req_o),
      .dmem_pmi_rsp_i (dcache_pmi_rsp_i),

      .mem_fault_addr_o(mem_fault_addr),
      .mem_fault_o(mem_fault)

  );

  if (local_EXT_M) begin
    adn_riscv_exe_m64_mult #(
        .EXT_64(local_EXT_64),
        .ridx_t(local_ridx_t),
        .data_t(local_data_t),
        .addr_t(local_addr_t),
        .wb_t  (local_wb_t)
    ) u_exe_math_mult (
        .arst_ni(arst_ni),
        .clk_i  (clk_i),

        .task_valid_i(exe_task_valid),

        .op_i (exe_task.op),
        .rd_i (exe_task.rd),
        .rs1_i(exe_task.rs1),
        .rs2_i(exe_task.rs2),

        .task_ready_o(eu_ready[EXE_MATH_MULT_IDX]),
        .wb_o(eu_wb_req[EXE_MATH_MULT_IDX]),
        .wb_valid_o(eu_wb_req_valid[EXE_MATH_MULT_IDX]),
        .wb_ready_i(eu_wb_req_ready[EXE_MATH_MULT_IDX])
    );

    adn_riscv_exe_m64_div #(
        .EXT_64(local_EXT_64),
        .ridx_t(local_ridx_t),
        .data_t(local_data_t),
        .addr_t(local_addr_t),
        .wb_t  (local_wb_t)
    ) u_exe_math_div (
        .arst_ni(arst_ni),
        .clk_i  (clk_i),

        .task_valid_i(exe_task_valid),

        .op_i (exe_task.op),
        .rd_i (exe_task.rd),
        .rs1_i(exe_task.rs1),
        .rs2_i(exe_task.rs2),

        .task_ready_o(eu_ready[EXE_MATH_DIV_IDX]),
        .wb_o(eu_wb_req[EXE_MATH_DIV_IDX]),
        .wb_valid_o(eu_wb_req_valid[EXE_MATH_DIV_IDX]),
        .wb_ready_i(eu_wb_req_ready[EXE_MATH_DIV_IDX])
    );
  end

  adn_riscv_exe_branch #(
      .ridx_t(local_ridx_t),
      .data_t(local_data_t),
      .addr_t(local_addr_t),
      .wb_t  (local_wb_t)
  ) u_exe_branch (
      .arst_ni(arst_ni),
      .clk_i  (clk_i),

      .task_valid_i(exe_task_valid),

      .op_i (exe_task.op),
      .rd_i (exe_task.rd),
      .rs1_i(exe_task.rs1),
      .rs2_i(exe_task.rs2),
      .imm_i(exe_task.imm),
      .pc_i (exe_task.pc),

      .task_ready_o(eu_ready[EXE_BRANCH_IDX]),
      .wb_o(eu_wb_req[EXE_BRANCH_IDX]),
      .wb_valid_o(eu_wb_req_valid[EXE_BRANCH_IDX]),
      .wb_ready_i(eu_wb_req_ready[EXE_BRANCH_IDX]),

      .exe_curr_addr_o(exe_curr_addr),
      .exe_next_addr_o(exe_next_addr),
      .exe_direct_load_next_o(exe_direct_load_next),
      .exe_is_jump_o(exe_is_jump)
  );

endmodule

