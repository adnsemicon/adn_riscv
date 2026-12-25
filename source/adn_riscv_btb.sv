/*

## Purpose

The `adn_riscv_btb` module stores branch instruction addresses and their resolved
target addresses in a small Branch Target Buffer (BTB). It looks up the current
fetch PC and, on a hit, supplies the recorded target for speculative instruction
fetch. When execute resolves a jump or branch, the module updates the selected
entry's valid and strength state and indicates when the fetch pipeline should be
flushed.

## Use Case

Instantiate this module in the instruction-fetch stage of a processor. Connect
`pc_i` to the PC being fetched, and connect `current_addr_i`, `next_addr_i`, and
`is_jump_i` to the execute-stage branch/jump resolution signals. Use `found_o`
and `next_pc_o` to select a predicted target for fetch, and use `flush_o` to
clear stale pipeline instructions when the BTB's resolution logic requests it.
`NUM_BTB` controls the number of stored entries; `addr_t` sets the address type
to match the rest of the processor.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-25 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-12-25 | Foez Ahmed      | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv_pkg.sv"

module adn_riscv_btb #(
    // Number of branch-address/target pairs stored in the BTB
    parameter int  NUM_BTB = adn_riscv_pkg::generic_NUM_BTB,
    // Address type shared by the lookup PC, branch address, and target address
    parameter type addr_t  = adn_riscv_pkg::generic_addr_t
) (
    input logic arst_ni,  // Active-low asynchronous reset for the BTB state
    input logic clk_i,    // Clock for BTB lookup state and updates

    input addr_t current_addr_i,  // Resolved control-flow instruction address from execute (BTB tag)
    input addr_t next_addr_i,  // Resolved next address from execute (target used to train the BTB)
    input logic is_jump_i,  // Execute-stage indication that current_addr_i is a jump/branch

    input addr_t pc_i,  // Fetch-stage PC used to look up a predicted target

    output logic  found_o,   // Asserted when pc_i matches a valid BTB entry
    output logic  flush_o,   // Requests a pipeline flush after execute-stage resolution
    output addr_t next_pc_o, // Target from the selected entry for speculative fetch

    input logic [NUM_BTB-1:0] prediction_inflight_i,  // Inflight speculative prediction rows
    output logic [NUM_BTB-1:0] prediction_row_o  // One-hot row for the current fetch hit
);

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  ////////////////////////////////////////////////
  // Per-entry branch instruction addresses (tags) 
  // and their stored target addresses.
  ////////////////////////////////////////////////

  addr_t [        NUM_BTB-1:0] c_addr;  // current address
  addr_t [        NUM_BTB-1:0] n_addr;  // next address

  ////////////////////////////////////////////////
  // Per-entry prediction confidence and
  // allocation state, plus the selected entry's
  // next state.
  ////////////////////////////////////////////////

  logic  [        NUM_BTB-1:0] strengths;  // Strength state for each BTB entry
  logic  [        NUM_BTB-1:0] valids;  // Indicates which BTB entries contain a prediction
  logic                        strength_next;  // Updated strength for the selected entry
  logic                        valid_next;  // Updated valid state for the selected entry

  ////////////////////////////////////////////////
  // Lookup results and selected indices for
  // matching, allocation, and replacement.
  ////////////////////////////////////////////////

  logic  [$clog2(NUM_BTB)-1:0] idx;  // Entry selected for lookup output or execute-stage update

  logic  [        NUM_BTB-1:0] founds;  // Per-entry valid tag matches for pc_i
  logic  [$clog2(NUM_BTB)-1:0] found_idx;  // Index of the matching entry, when found_o is high

  logic  [$clog2(NUM_BTB)-1:0] empty_idx;  // Index of an available invalid entry
  logic                        empty_found;  // Indicates that an invalid entry is available

  logic  [$clog2(NUM_BTB)-1:0] weak_idx;  // Index of an available weak entry
  logic                        weak_found;  // Indicates that an weak entry is available

  logic  [$clog2(NUM_BTB)-1:0] evict_idx;  // First row without an inflight prediction

  logic                        is_sequential;  // Execute resolved to the sequential PC (not taken)

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Compare the fetch PC against every valid BTB tag; the priority encoder selects a hit.
  always_comb begin
    for (int i = 0; i < NUM_BTB; i++) begin
      founds[i] = (pc_i == c_addr[i]) ? valids[i] : '0;
    end
  end

  // Classify the execute-stage resolution as sequential or control-flow redirection.
  always_comb is_sequential = ((current_addr_i + 4) == next_addr_i);

  // Return the target from the hit entry, otherwise from the entry selected for allocation/replacement.
  always_comb next_pc_o = n_addr[idx];

  // Prefer a matching entry, then a free entry, and otherwise use the cycling replacement index.
  always_comb begin
    priority case ('1)
      found_o:     idx = found_idx;
      empty_found: idx = empty_idx;
      weak_found:  idx = weak_idx;
      default:     idx = evict_idx;
    endcase
  end

  // Compute the selected entry's confidence/valid updates and whether resolution requests a flush.
  always_comb begin
    strength_next = strengths[idx];
    valid_next    = valids[idx];
    flush_o       = '0;
    if (is_jump_i) begin
      casez ({
        strengths[idx], valids[idx], is_sequential
      })
        /* verilog_format: off */
        'b?00:   begin strength_next = 1; valid_next = 1; flush_o = 1; end
        'b010:   begin strength_next = 1; valid_next = 1; flush_o = 1; end
        'b011:   begin strength_next = 0; valid_next = 0; flush_o = 0; end
        'b110:   begin strength_next = 1; valid_next = 1; flush_o = 0; end
        'b111:   begin strength_next = 0; valid_next = 1; flush_o = 1; end
        default: begin strength_next = 0; valid_next = 0; flush_o = 0; end
        /* verilog_format: on */
      endcase
    end
  end

  // Assert a one-hot row when pc_i hits the BTB.
  always_comb begin
    prediction_row_o = '0;
    if (found_o) prediction_row_o[idx] = '1;
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Finds a valid entry whose stored instruction address matches the fetch PC.
  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) match_row_find (
      .d_i(founds),
      .addr_o(found_idx),
      .addr_valid_o(found_o)
  );

  // Finds the first invalid entry so new predictions can be allocated before replacing an entry.
  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) empty_row_find (
      .d_i(~valids),
      .addr_o(empty_idx),
      .addr_valid_o(empty_found)
  );

  // Find the first weak entry for low-cost replacement.
  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) weak_row_find (
      .d_i(~strengths),
      .addr_o(weak_idx),
      .addr_valid_o(weak_found)
  );

  // Find the first row that is not marked as having an in-flight prediction.
  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) evict_row_find (
      .d_i(~prediction_inflight_i),
      .addr_o(evict_idx),
      .addr_valid_o()
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Clear validity/confidence on reset, then train the selected entry on each resolved jump/branch.
  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (~arst_ni) begin
      strengths <= '0;
      valids    <= '0;
    end else if (is_jump_i) begin
      strengths[idx] <= strength_next;
      valids[idx]    <= valid_next;
      c_addr[idx]    <= current_addr_i;
      n_addr[idx]    <= (is_sequential) ? n_addr[idx] : next_addr_i ;
    end
  end

endmodule
