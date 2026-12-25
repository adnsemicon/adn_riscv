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
| 2.0      | 2026-12-26 | Foez Ahmed      | Added proper branch tracking                           |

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
  // TYPES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Standard 2-bit saturating branch prediction counter states
  typedef enum logic [1:0] {
    STRONGLY_NOT_TAKEN = 2'b00,
    WEAKLY_NOT_TAKEN   = 2'b01,
    WEAKLY_TAKEN       = 2'b10,
    STRONGLY_TAKEN     = 2'b11
  } pred_state_e;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  ////////////////////////////////////////////////
  // Per-entry branch instruction addresses (tags)
  // and their stored target addresses.
  ////////////////////////////////////////////////

  addr_t [NUM_BTB-1:0] c_addr;  // current address (tag)
  addr_t [NUM_BTB-1:0] j_addr;  // jump target address

  addr_t [NUM_BTB-1:0] c_addr_next;  // current address next
  addr_t [NUM_BTB-1:0] j_addr_next;  // jump target address next

  ////////////////////////////////////////////////
  // Per-entry prediction state and allocation
  // state, plus the updated entry's next state.
  ////////////////////////////////////////////////

  pred_state_e [NUM_BTB-1:0] pred_states;  // 2-bit saturating counter per entry
  logic [NUM_BTB-1:0] valids;  // Indicates which BTB entries are allocated
  pred_state_e pred_state_next;  // Updated counter state for update_idx
  logic valid_next;  // Updated valid bit for update_idx
  logic update_en;  // Enables writing the BTB entry on clock edge

  ////////////////////////////////////////////////
  // Separate Fetch and Execute lookup indices
  // plus allocation/replacement candidates.
  ////////////////////////////////////////////////

  logic [NUM_BTB-1:0] fetch_founds;  // Fetch PC matches with taken prediction
  logic [$clog2(NUM_BTB)-1:0] fetch_idx;  // Index of fetch-stage matching entry

  logic [NUM_BTB-1:0] exe_founds;  // Execute PC matches among valid entries
  logic [$clog2(NUM_BTB)-1:0] exe_idx;  // Index of execute-stage matching entry
  logic exe_found;  // Execute PC already exists in the BTB

  logic [$clog2(NUM_BTB)-1:0] update_idx;  // Entry selected for execute-stage update

  logic [$clog2(NUM_BTB)-1:0] empty_idx;  // Index of an available invalid entry
  logic empty_found;  // Indicates that an invalid entry is available

  logic [NUM_BTB-1:0] weak_candidates;  // Valid non-strong-taken, non-inflight rows
  logic [$clog2(NUM_BTB)-1:0] weak_idx;  // Index of an available weak entry
  logic weak_found;  // Indicates that a weak entry is available

  logic [$clog2(NUM_BTB)-1:0] evict_idx;  // First row without an inflight prediction

  logic is_sequential;  // Execute resolved to sequential PC (not taken)
  logic actual_taken;  // Execute resolved to a taken branch/jump
  logic predicted_taken;  // Fetch predicted taken for current_addr_i
  logic target_mismatch;  // Stored target differs from next_addr_i

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Fetch lookup: match pc_i against valid entries whose 2-bit counter predicts taken (MSB == 1).
  always_comb begin
    for (int i = 0; i < NUM_BTB; i++) begin
      fetch_founds[i] = (pc_i == c_addr[i]) && valids[i] && pred_states[i][1];
    end
  end

  // Execute lookup: match current_addr_i against all valid entries (regardless of taken/not-taken).
  always_comb begin
    for (int i = 0; i < NUM_BTB; i++) begin
      exe_founds[i] = (current_addr_i == c_addr[i]) && valids[i];
    end
  end

  // Candidate rows for weak replacement: valid, not strongly taken, and not currently inflight.
  always_comb begin
    for (int i = 0; i < NUM_BTB; i++) begin
      weak_candidates[i] = valids[i] && (pred_states[i] != STRONGLY_TAKEN) && !prediction_inflight_i[i];
    end
  end

  // Classify the execute-stage resolution as sequential (not taken) or control-flow redirection.
  always_comb is_sequential = ((current_addr_i + 4) == next_addr_i);
  always_comb actual_taken = !is_sequential;

  // Return the predicted target from the fetch-matching entry.
  always_comb next_pc_o = j_addr[fetch_idx];

  // Select the execute update index: existing match, else empty, else weak, else non-inflight.
  always_comb begin
    priority case ('1)
      exe_found:   update_idx = exe_idx;
      empty_found: update_idx = empty_idx;
      weak_found:  update_idx = weak_idx;
      default:     update_idx = evict_idx;
    endcase
  end

  // Compute execute-stage prediction comparison, combinational flush_o, and next BTB state.
  always_comb begin
    predicted_taken = exe_found && pred_states[exe_idx][1];
    target_mismatch = (j_addr[exe_idx] != next_addr_i);

    flush_o         = 1'b0;
    update_en       = 1'b0;
    pred_state_next = pred_states[update_idx];
    valid_next      = valids[update_idx];
    c_addr_next     = c_addr;
    j_addr_next     = j_addr;

    if (is_jump_i) begin
      // Flush on direction misprediction or taken prediction with a mismatched target address.
      flush_o = (predicted_taken != actual_taken) ||
                (predicted_taken && actual_taken && target_mismatch);

      if (exe_found) begin
        update_en = 1'b1;
        if (actual_taken) begin
          j_addr_next[update_idx] = next_addr_i;
          case (pred_states[exe_idx])
            STRONGLY_NOT_TAKEN: pred_state_next = WEAKLY_NOT_TAKEN;
            WEAKLY_NOT_TAKEN:   pred_state_next = WEAKLY_TAKEN;
            WEAKLY_TAKEN:       pred_state_next = STRONGLY_TAKEN;
            STRONGLY_TAKEN:     pred_state_next = STRONGLY_TAKEN;
            default:            pred_state_next = WEAKLY_TAKEN;
          endcase
        end else begin
          case (pred_states[exe_idx])
            STRONGLY_NOT_TAKEN: pred_state_next = STRONGLY_NOT_TAKEN;
            WEAKLY_NOT_TAKEN:   pred_state_next = STRONGLY_NOT_TAKEN;
            WEAKLY_TAKEN:       pred_state_next = WEAKLY_NOT_TAKEN;
            STRONGLY_TAKEN:     pred_state_next = WEAKLY_TAKEN;
            default:            pred_state_next = WEAKLY_NOT_TAKEN;
          endcase
        end
      end else if (actual_taken) begin
        // Allocate a new entry only when a missed branch/jump is actually taken.
        update_en               = 1'b1;
        valid_next              = 1'b1;
        pred_state_next         = WEAKLY_TAKEN;
        c_addr_next[update_idx] = current_addr_i;
        j_addr_next[update_idx] = next_addr_i;
      end
    end
  end

  // Assert a one-hot row when pc_i hits the BTB with a taken prediction.
  always_comb begin
    prediction_row_o = '0;
    if (found_o) prediction_row_o[fetch_idx] = 1'b1;
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Finds a valid, predicted-taken entry matching the fetch PC.
  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) fetch_match_row_find (
      .d_i(fetch_founds),
      .addr_o(fetch_idx),
      .addr_valid_o(found_o)
  );

  // Finds a valid entry matching the execute-stage instruction address.
  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) exe_match_row_find (
      .d_i(exe_founds),
      .addr_o(exe_idx),
      .addr_valid_o(exe_found)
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

  // Finds the first weak, non-inflight entry for low-cost replacement.
  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) weak_row_find (
      .d_i(weak_candidates),
      .addr_o(weak_idx),
      .addr_valid_o(weak_found)
  );

  // Finds the first row that is not marked as having an in-flight prediction.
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

  // Clear validity/prediction state on reset, then train the selected entry on resolved jumps.
  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (~arst_ni) begin
      for (int i = 0; i < NUM_BTB; i++) begin
        pred_states[i] <= STRONGLY_NOT_TAKEN;
      end
      valids <= '0;
    end else if (update_en) begin
      pred_states[update_idx] <= pred_state_next;
      valids[update_idx]      <= valid_next;
    end
  end

  always_ff @(posedge clk_i) begin
    c_addr <= c_addr_next;
    j_addr <= j_addr_next;
  end


endmodule
