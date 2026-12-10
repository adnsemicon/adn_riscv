/*

## Purpose

The `adn_riscv_instr_fetch` module implements the instruction fetch stage of the ADN RISC-V processor. It is responsible for:

- **Program Counter (PC) Management**: Maintains and updates the PC based on sequential flow, branch predictions, and explicit jumps from the execute stage.
- **Instruction Cache Interface**: Generates fetch addresses and requests to the instruction cache, and receives encoded instructions.
- **Branch Target Buffer (BTB) Integration**: Uses a BTB to predict branch targets and reduce pipeline stalls on control flow changes.
- **Pipeline Control**: Outputs fetched instructions and PCs to the decode pipeline with valid/ready handshaking, and signals pipeline flushes on mispredictions.
- **Boot Address Handling**: Initializes the PC from a configurable boot address on reset.

The module coordinates between the instruction cache, BTB, and execute stage to maintain a steady stream of instructions to the pipeline.

## Use Case

This module serves as the **front-end instruction fetch unit** in the ADN RISC-V processor pipeline. It is instantiated once per core and connects directly to:

1. **Instruction Cache** - Supplies fetch addresses and consumes returned instructions
2. **Branch Target Buffer (BTB)** - Provides branch predictions for speculative fetch
3. **Execute Stage** - Receives actual branch/jump resolutions for PC correction and BTB training
4. **Decode Pipeline** - Delivers fetched instructions with associated PCs via valid/ready handshake

**Typical integration scenario:**
- On reset, PC initializes to `bootaddr_i` (e.g., 0x8000_0000 for bare-metal or 0x0000_1000 for bootloader)
- Sequential fetch proceeds at 4-byte increments until a control-flow instruction
- BTB predicts taken branches, redirecting fetch to `next_pc_o` speculatively
- Execute stage resolves actual branch outcome via `exe_direct_load_next_i` and `exe_next_addr_i`
- Mispredictions trigger `pipeline_clear_o` to flush stale instructions
- Backpressure from decode (`pipeline_ready_i`) naturally stalls fetch without losing PC state

**Key behaviors:**
- Single-cycle fetch latency when cache hits (`icache_gnt_i` asserted)
- Zero-overhead sequential fetch when pipeline ready
- BTB hit/miss determines speculative path vs. sequential fallback
- Boot address only used for first fetch after reset (`c_mux` control)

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

module adn_riscv_instr_fetch #(
    parameter type addr_t = adn_riscv_pkg::generic_addr_t,           // Address type (typically 32-bit)
    parameter type encoded_instr_t = adn_riscv_pkg::generic_encoded_instr_t, // Encoded instruction type (typically 32-bit)
    parameter int NUM_BTB = adn_riscv_pkg::generic_NUM_BTB           // Number of entries in Branch Target Buffer
) (
    input logic clk_i,                                               // Rising-edge clock
    input logic arst_ni,                                             // Active-low asynchronous reset

    input addr_t bootaddr_i,                                         // Boot address for PC initialization after reset

    output addr_t          icache_addr_o,                            // Fetch address to instruction cache
    output logic           icache_req_o,                             // Fetch request to instruction cache
    input  encoded_instr_t icache_data_i,                            // Encoded instruction from instruction cache
    input  logic           icache_gnt_i,                             // Grant from instruction cache (data valid)

    input addr_t exe_curr_addr_i,                                    // Current PC from execute stage (for BTB training)
    input addr_t exe_next_addr_i,                                    // Next PC from execute stage (branch/jump target)
    input logic  exe_direct_load_next_i,                             // Execute stage requests direct PC load (mispredict/jump)
    input logic  exe_is_jump_i,                                      // Execute stage indicates jump/branch instruction

    output addr_t          pipeline_pc_o,                            // PC of fetched instruction to decode pipeline
    output encoded_instr_t pipeline_code_o,                          // Encoded instruction to decode pipeline
    output logic           pipeline_valid_o,                         // Fetched instruction valid to decode pipeline
    input  logic           pipeline_ready_i,                         // Decode pipeline ready to accept instruction

    output logic pipeline_clear_o                                    // Pipeline flush signal (misprediction)
);

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Instruction size in bytes (RISC-V base ISA uses 4-byte instructions)
  localparam addr_t INSTR_SIZE = 4;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // INTERNAL SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic  i_cen;                 // Internal cache enable: asserted when cache grants data AND pipeline is ready
  addr_t pc_o;                  // Program counter register (holds current fetch PC)
  addr_t next_pc_o;             // Predicted next PC from BTB (speculative branch target)
  addr_t m_mux_o;               // Mux output: next PC value selected by control signals (s1, s0)
  logic  c_mux;                 // Control mux select: 0 = use bootaddr_i (first fetch), 1 = use pc_o (subsequent fetches)
  addr_t pc_mux;                // Selected PC for this cycle: bootaddr_i (reset) or pc_o (normal)
  logic  s1;                    // Select bit 1: exe_direct_load_next_i (execute stage forces PC)
  logic  s0;                    // Select bit 0: BTB match_found_o (branch predicted taken)

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // COMBINATIONAL ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Output instruction and PC come directly from cache data and selected PC
  assign pipeline_code_o  = icache_data_i;
  // Valid only when cache grants data AND no execute-stage redirect (avoid stale instructions)
  assign pipeline_valid_o = icache_gnt_i & ~exe_direct_load_next_i;
  // Cache enable: advance PC only when cache returns data AND pipeline accepts it
  assign i_cen            = icache_gnt_i & pipeline_ready_i;
  // s1 = execute stage demands direct PC load (misprediction recovery or jump)
  assign s1               = exe_direct_load_next_i;
  // PC mux: boot address on first fetch (c_mux=0), then registered PC thereafter
  assign pc_mux           = c_mux ? pc_o : bootaddr_i;
  // Cache fetch address is the selected PC
  assign icache_addr_o    = pc_mux;
  // Pipeline receives the same PC
  assign pipeline_pc_o    = pc_mux;
  // Request cache access whenever pipeline is ready (backpressure from decode)
  assign icache_req_o     = pipeline_ready_i;

  // Next-PC select logic: chooses between sequential, BTB-predicted, or execute-forced target
  always_comb begin
    m_mux_o = '0;
    case ({s1, s0})
      2'b00: m_mux_o = pc_mux + INSTR_SIZE;  // Sequential flow: PC + 4
      2'b01: m_mux_o = next_pc_o;            // BTB hit: predicted branch target
      2'b10, 2'b11: m_mux_o = exe_next_addr_i; // Execute redirect: actual jump/branch target
    endcase
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Branch Target Buffer: predicts branch targets for speculative fetch
  // Trained by execute stage (exe_curr_addr_i, exe_next_addr_i, exe_is_jump_i)
  // Queried with current fetch PC (pc_mux) to get prediction (next_pc_o, match_found_o)
  // Outputs pipeline_clear_o on misprediction detection
  adn_riscv_btb #(
      .NUM_BTB(NUM_BTB),
      .addr_t (addr_t)
  ) u_adn_riscv_btb (
      .clk_i         (clk_i),
      .arst_ni       (arst_ni),
      .current_addr_i(exe_curr_addr_i),  // PC of branch instruction (from execute)
      .next_addr_i   (exe_next_addr_i),  // Actual target of branch (from execute)
      .pc_i          (pc_mux),           // Current fetch PC (query)
      .is_jump_i     (exe_is_jump_i),    // Execute indicates this was a control-flow insn
      .match_found_o (s0),               // BTB hit: predicted taken
      .flush_o       (pipeline_clear_o), // Misprediction detected -> flush pipeline
      .next_pc_o     (next_pc_o)         // Predicted target address
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIAL LOGIC
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // PC initialization control: c_mux starts at 0 (select bootaddr_i), switches to 1 after first successful fetch
  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (!arst_ni) begin
      c_mux <= '0;
    end else if (i_cen) begin
      c_mux <= 1'b1;  // After first cache grant+pipeline ready, use registered PC
    end
  end

  // Program Counter register: updates on cache grant + pipeline ready
  // Next value comes from m_mux_o (sequential, BTB-predicted, or execute-forced)
  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (!arst_ni) begin
      pc_o <= '0;
    end else if (i_cen) begin
      pc_o <= m_mux_o;
    end
  end

endmodule
