/*

@#nemotron, write the purpose of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

@#nemotron, describe the use case of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-13 | Foez Ahmed | Initial version                                        |
| 1.0      | 2026-12-13 | Foez Ahmed | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv_pkg.sv"

// @#nemotron, add comments to the parameters, ports
module adn_riscv_exe_branch
  import adn_riscv_pkg::*;
#(
    parameter type ridx_t = adn_riscv_pkg::generic_ridx_t,
    parameter type data_t = adn_riscv_pkg::generic_data_t,
    parameter type addr_t = adn_riscv_pkg::generic_addr_t,
    parameter type wb_t   = adn_riscv_pkg::generic_wb_t
) (
    input logic arst_ni,
    input logic clk_i,

    input  rv_op_t op_i,
    input  ridx_t  rd_i,
    input  data_t  rs1_i,
    input  data_t  rs2_i,
    input  data_t  imm_i,
    input  addr_t  pc_i,
    input  logic   task_valid_i,
    output logic   task_ready_o,

    output wb_t  wb_o,
    output logic wb_valid_o,
    input  logic wb_ready_i,

    output addr_t exe_curr_addr_o,
    output addr_t exe_next_addr_o,
    output logic  exe_direct_load_next_o,
    output logic  exe_is_jump_o
);

  // @#nemotron, add comments to the functional blocks, signals, and submodules

`ifdef SIMULATION
  always_ff @(posedge clk_i) begin
    if (task_valid_i & task_ready_o) begin
      $display("\033[1;32m%m::%s\033[0m [%0t]", op_i.name, $realtime);
    end
  end
`endif

  // TODO FIXME
  assign exe_direct_load_next_o = '0;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS GENERATED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam int XLEN = $bits(imm_i);

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic  is_my_task;
  logic  am_i_ready;

  ridx_t wb_ridx;
  data_t wb_data;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  always_comb exe_curr_addr_o = pc_i;

  always_comb begin
    is_my_task = 0;
    exe_next_addr_o = '0;
    if (task_valid_i) begin
      case (op_i)
        JAL: begin
          is_my_task = 1;
          exe_next_addr_o = pc_i + imm_i;
        end

        JALR: begin
          is_my_task = 1;
          exe_next_addr_o = rs1_i + imm_i;
        end

        BEQ: begin
          is_my_task = 1;
          exe_next_addr_o = (rs1_i == rs2_i) ? (pc_i + imm_i) : (pc_i + 4);
        end

        BNE: begin
          is_my_task = 1;
          exe_next_addr_o = (rs1_i != rs2_i) ? (pc_i + imm_i) : (pc_i + 4);
        end

        BLT: begin
          is_my_task = 1;
          exe_next_addr_o = (signed'(rs1_i) < signed'(rs2_i)) ? (pc_i + imm_i) : (pc_i + 4);
        end

        BGE: begin
          is_my_task = 1;
          exe_next_addr_o = (signed'(rs1_i) >= signed'(rs2_i)) ? (pc_i + imm_i) : (pc_i + 4);
        end

        BLTU: begin
          is_my_task = 1;
          exe_next_addr_o = (unsigned'(rs1_i) < unsigned'(rs2_i)) ? (pc_i + imm_i) : (pc_i + 4);
        end

        BGEU: begin
          is_my_task = 1;
          exe_next_addr_o = (unsigned'(rs1_i) >= unsigned'(rs2_i)) ? (pc_i + imm_i) : (pc_i + 4);
        end

      endcase
    end
  end

  always_comb exe_is_jump_o = task_valid_i & task_ready_o;

  always_comb begin
    task_ready_o = am_i_ready & is_my_task;
  end

  always_comb begin
    wb_ridx   = rd_i;
    wb_data   = pc_i + 4;
    wb_o.size = (XLEN == 32) ? 2 : 3;
    wb_o.sign = '1;
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_common_pipeline #(
      .DATA_WIDTH($bits(wb_ridx) + $bits(wb_data))
  ) u_pipeline (
      .arst_ni         (arst_ni),
      .clk_i           (clk_i),
      .clear_i         ('0),
      .data_in_i       ({wb_ridx, wb_data}),
      .data_in_valid_i (is_my_task),
      .data_in_ready_o (am_i_ready),
      .data_out_o      ({wb_o.ridx, wb_o.data}),
      .data_out_valid_o(wb_valid_o),
      .data_out_ready_i(wb_ready_i)
  );

endmodule
