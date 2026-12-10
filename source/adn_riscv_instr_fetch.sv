/*

@foez---bhai, write the purpose of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

@foez---bhai, describe the use case of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-11-23 | Reyad07 | Initial version                                        |
| 1.0      | 2026-11-23 | Reyad07 | Stable release                                         |

Author : Reyad07 (mreyad30207@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv_pkg.sv"

// @foez---bhai, add comments to the parameters, ports
module adn_riscv_instr_fetch #(
    parameter type addr_t = adn_riscv_pkg::generic_addr_t,
    parameter type encoded_instr_t = adn_riscv_pkg::generic_encoded_instr_t,
    parameter int NUM_BTB = adn_riscv_pkg::generic_NUM_BTB
) (
    input logic clk_i,
    input logic arst_ni,

    input addr_t bootaddr_i,

    output addr_t          icache_addr_o,
    input  logic           icache_gnt_i,
    input  encoded_instr_t icache_data_i,
    output logic           icache_req_o,

    input addr_t exe_curr_addr_i,
    input addr_t exe_next_addr_i,
    input logic  exe_direct_load_next_i,
    input logic  exe_is_jump_i,

    output addr_t          pipeline_pc_o,
    output encoded_instr_t pipeline_code_o,
    output logic           pipeline_valid_o,
    input  logic           pipeline_ready_i,

    output logic pipeline_clear_o

);

  // @foez---bhai, add comments to the functional blocks, signals, and submodules

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS GENERATED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam addr_t INSTR_SIZE = 4;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic  i_cen;
  addr_t pc_o;
  addr_t next_pc_o;
  addr_t m_mux_o;
  logic  c_mux;
  addr_t pc_mux;
  logic  s1;
  logic  s0;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  assign pipeline_code_o  = icache_data_i;
  assign pipeline_valid_o = icache_gnt_i & ~exe_direct_load_next_i;
  assign i_cen            = icache_gnt_i & pipeline_ready_i;
  assign s1               = exe_direct_load_next_i;
  assign pc_mux           = c_mux ? pc_o : bootaddr_i;
  assign icache_addr_o    = pc_mux;
  assign pipeline_pc_o    = pc_mux;
  assign icache_req_o     = pipeline_ready_i;


  always_comb begin
    m_mux_o = '0;
    case ({
      s1, s0
    })
      2'b00: m_mux_o = pc_mux + INSTR_SIZE;
      2'b01: m_mux_o = next_pc_o;
      2'b10, 2'b11: m_mux_o = exe_next_addr_i;
    endcase
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_riscv_btb #(
      .NUM_BTB(NUM_BTB),
      .addr_t (addr_t)
  ) u_adn_riscv_btb (
      .clk_i         (clk_i),
      .arst_ni       (arst_ni),
      .current_addr_i(exe_curr_addr_i),
      .next_addr_i   (exe_next_addr_i),
      .pc_i          (pc_mux),
      .is_jump_i     (exe_is_jump_i),
      .match_found_o (s0),
      .flush_o       (pipeline_clear_o),
      .next_pc_o     (next_pc_o)
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // PC initialization control
  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (!arst_ni) begin
      c_mux <= '0;
    end else if (i_cen) begin
      c_mux <= 1'b1;  // after the initial bootaddr_i, for others it will select pc_o
    end
  end

  // PC
  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (!arst_ni) begin
      pc_o <= '0;
    end else if (i_cen) begin
      pc_o <= m_mux_o;
    end
  end

endmodule
