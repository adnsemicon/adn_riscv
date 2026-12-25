/*

# Purpose
The `adn_riscv_instr_launcher` module serves as a high-performance instruction dispatch and ordering unit for a RISC-V processor. It manages a multi-stage pipeline structure that buffers incoming decoded instructions, performs dependency checking via order checkers, and uses a fixed-priority arbiter to ensure instructions are launched to the execution units in the correct order while maintaining data integrity and handling resource locks.

# Use Case
The `adn_riscv_instr_launcher` is designed to be placed between the instruction decoder and the execution units in a RISC-V pipeline. Its primary use cases include:
- **Instruction Buffering**: Providing a multi-stage buffer to decouple the decode stage from execution, allowing for smoother instruction flow.
- **Dependency Management**: Ensuring that instructions with data dependencies (e.g., register hazards) are held back until their required operands are available.
- **In-Order Dispatch**: Guaranteeing that instructions are issued to execution units in the correct program order, even if they arrive at the launcher out of sequence or are delayed by resource locks.
- **Resource Arbitration**: Managing access to shared execution resources by arbitrating between multiple pending instructions across different pipeline stages.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-29 | Foez Ahmed | Initial version                                        |
| 1.0      | 2026-08-29 | Foez Ahmed | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_instr_launcher #(
    // Number of pipeline stages
    parameter int NUM_ILP = adn_riscv_pkg::generic_NUM_ILP,
    // Type for decoded instruction bundle
    parameter type decoded_instr_t = adn_riscv_pkg::generic_decoded_instr_t,
    // Type for launch response bundle
    parameter type launch_rsp_t = adn_riscv_pkg::generic_launch_rsp_t,
    // Type for register address
    parameter type ridx_t = adn_riscv_pkg::generic_ridx_t,
    // Type for register lock status bundle
    parameter type locks_t = adn_riscv_pkg::generic_locks_t,
    // Type for prediction array
    parameter type preds_t = adn_riscv_pkg::generic_preds_t
) (
    input logic arst_ni,  // Asynchronous reset, active low
    input logic clk_i,    // Clock input
    input logic clear_i,  // Synchronous clear signal

    input  decoded_instr_t decoded_instr_i,        // Incoming decoded instruction
    input  logic           decoded_instr_valid_i,  // Valid signal for incoming instruction
    output logic           decoded_instr_ready_o,  // Ready signal for incoming instruction

    input locks_t locks_i,  // Input lock signals for registers from regfile

    output launch_rsp_t launch_rsp_o,        // Outgoing decoded instruction
    output logic        launch_rsp_valid_o,  // Valid signal for outgoing instruction
    input  logic        launch_rsp_ready_i,  // Ready signal for outgoing instruction

    output preds_t preds_o  // BTB prediction onflight
);

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic clears[NUM_ILP];  // Clear signals for individual pipeline stages

  decoded_instr_t pl_ins[NUM_ILP];  // Pipeline stage input data buses
  logic pl_ins_valid[NUM_ILP];  // Pipeline stage input valid flags
  logic pl_ins_ready[NUM_ILP];  // Pipeline stage input ready backpressure

  decoded_instr_t pl_outs[NUM_ILP];  // Pipeline stage output data buses
  logic pl_outs_valid[NUM_ILP];  // Pipeline stage output valid flags
  logic pl_outs_ready[NUM_ILP];  // Pipeline stage output ready backpressure

  locks_t locks[NUM_ILP];  // Propagated register lock status chain
  logic mem_busy[NUM_ILP];  // Propagated memory busy status chain

  logic [NUM_ILP-1:0] arb_req;  // Arbitration requests from each stage
  logic [NUM_ILP-1:0] arb_gnt;  // Arbitration requests from each stage

  logic [$clog2(NUM_ILP)-1:0] gnt_idx;  // Encoded index of the granted pipeline stage

  preds_t preds[NUM_ILP];

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Assign input instruction to the first pipeline stage
  always_comb pl_ins[NUM_ILP-1] = decoded_instr_i;
  always_comb pl_ins_valid[NUM_ILP-1] = decoded_instr_valid_i;
  always_comb decoded_instr_ready_o = pl_ins_ready[NUM_ILP-1];

  // Initialize lock signals
  always_comb locks[0] = locks_i;
  always_comb mem_busy[0] = '0;

  always_comb foreach (arb_gnt[i]) pl_outs_ready[i] = arb_gnt[i];

  // Assign output instruction and valid signal based on granted request index
  always_comb begin
    launch_rsp_o = '0;
    if (launch_rsp_valid_o) begin
      launch_rsp_o.op  = pl_outs[gnt_idx].op;
      launch_rsp_o.rd  = pl_outs[gnt_idx].rd;
      launch_rsp_o.rs1 = pl_outs[gnt_idx].rs1;
      launch_rsp_o.rs2 = pl_outs[gnt_idx].rs2;
      launch_rsp_o.rs3 = pl_outs[gnt_idx].rs3;
      launch_rsp_o.imm = pl_outs[gnt_idx].imm;
      launch_rsp_o.pc  = pl_outs[gnt_idx].pc;
    end
  end

  // Generate clear signals for pipeline stages
  always_comb begin
    clears[0] = '0;
    for (int i = 1; i < NUM_ILP; i++) begin : g_clears
      clears[i] = clears[i-1] | ((gnt_idx == (i - 1)) & clear_i);
    end
  end

  always_comb begin
    preds_o = '0;
    foreach (preds[pipe_idx, bit_idx]) begin
      preds_o[bit_idx] |= preds[pipe_idx][bit_idx];
    end
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Generate pipeline stages for instruction buffering
  for (genvar i = 1; i < NUM_ILP; i++) begin : g_splits
    adn_common_pipeline_split #(
        .DATA_WIDTH($bits(decoded_instr_i))
    ) u_pipeline_split (
        .arst_ni                   (arst_ni),
        .clk_i                     (clk_i),
        .clear_i                   (clears[i]),
        .data_in_i                 (pl_ins[i]),
        .data_in_valid_i           (pl_ins_valid[i]),
        .data_in_ready_o           (pl_ins_ready[i]),
        .data_out_primary_o        (pl_outs[i]),
        .data_out_primary_valid_o  (pl_outs_valid[i]),
        .data_out_primary_ready_i  (pl_outs_ready[i]),
        .data_out_secondary_o      (pl_ins[i-1]),
        .data_out_secondary_valid_o(pl_ins_valid[i-1]),
        .data_out_secondary_ready_i(pl_ins_ready[i-1])
    );
  end

  // Final pipeline stage buffer
  adn_common_pipeline #(
      .DATA_WIDTH($bits(decoded_instr_i))
  ) u_pipeline_final (
      .arst_ni         (arst_ni),
      .clk_i           (clk_i),
      .clear_i         (clears[0]),
      .data_in_i       (pl_ins[0]),
      .data_in_valid_i (pl_ins_valid[0]),
      .data_in_ready_o (pl_ins_ready[0]),
      .data_out_o      (pl_outs[0]),
      .data_out_valid_o(pl_outs_valid[0]),
      .data_out_ready_i(pl_outs_ready[0])
  );

  // Generate dependency checkers for each pipeline stage
  for (genvar i = 0; i < NUM_ILP - 1; i++) begin : g_checkers
    adn_riscv_instr_order_checker #(
        .ridx_t (ridx_t),
        .locks_t(locks_t),
        .preds_t(preds_t)
    ) u_order_checker (
        .pl_valid_i(pl_outs_valid[i]),
        .rd_i      (pl_outs[i].rd),
        .blocking_i(pl_outs[i].blocking),
        .reg_req_i (pl_outs[i].reg_reqs),
        .mem_op_i  (pl_outs[i].mem_op),
        .locks_i   (locks[i]),
        .locks_o   (locks[i+1]),
        .mem_busy_i(mem_busy[i]),
        .mem_busy_o(mem_busy[i+1]),
        .arb_req_o (arb_req[i]),
        .preds_i   (pl_outs[i].pred),
        .preds_o   (preds[i])
    );
  end

  adn_riscv_instr_order_checker #(
      .ridx_t (ridx_t),
      .locks_t(locks_t),
      .preds_t(preds_t)
  ) u_order_checker (
      .pl_valid_i(pl_outs_valid[NUM_ILP-1]),
      .rd_i      (pl_outs[NUM_ILP-1].rd),
      .blocking_i(pl_outs[NUM_ILP-1].blocking),
      .reg_req_i (pl_outs[NUM_ILP-1].reg_reqs),
      .mem_op_i  (pl_outs[NUM_ILP-1].mem_op),
      .locks_i   (locks[NUM_ILP-1]),
      .locks_o   (),
      .mem_busy_i(mem_busy[NUM_ILP-1]),
      .mem_busy_o(),
      .arb_req_o (arb_req[NUM_ILP-1]),
      .preds_i   (pl_outs[NUM_ILP-1].pred),
      .preds_o   (preds[NUM_ILP-1])
  );

  // Fixed priority arbiter for arbitration among pipeline stages
  adn_common_fixed_priority_arbiter #(
      .NUM_REQ            (NUM_ILP),
      .HIGH_INDEX_PRIORITY(0)
  ) u_fixed_priority_arbiter (
      .allow_req_i (launch_rsp_ready_i),
      .req_i       (arb_req),
      .gnt_o       (arb_gnt),
      .addr_o      (gnt_idx),
      .addr_valid_o(launch_rsp_valid_o)
  );

endmodule
