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
`if_pc_i` to the PC being fetched, and connect `exe_pc_i`, `exe_pc_next_i`, and
`exe_is_jump_i` to the execute-stage branch/jump resolution signals. Use `found_o`
and `if_pc_next_o` to select a predicted target for fetch, and use `flush_o` to
clear stale pipeline instructions when the BTB's resolution logic requests it.
`NUM_BTB` controls the number of stored entries; `addr_t` sets the address type
to match the rest of the processor.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-25 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-12-25 | Foez Ahmed      | Stable release                                         |
| 2.0      | 2026-12-26 | Foez Ahmed      | Added proper branch tracking                           |
| 2.1      | 2026-12-27 | Foez Ahmed      | Redesigned the bracnh target buffer                    |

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

    input addr_t exe_pc_i,  // Resolved control-flow instruction address from execute (BTB tag)
    input addr_t exe_pc_next_i,  // Resolved next address from execute (target used to train the BTB)
    input logic exe_is_jump_i,  // Execute-stage indication that exe_pc_i is a jump/branch

    input addr_t if_pc_i,  // Fetch-stage PC used to look up a predicted target
    output addr_t if_pc_next_o,
    output logic found_o,  // Asserted when if_pc_i matches a valid BTB entry
    output logic flush_o  // Requests a pipeline flush after execute-stage resolution
);

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS GENERATED
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  typedef logic [$clog2(NUM_BTB)-1:0] index_t;

  typedef struct packed {
    logic   e_valid;
    logic   e_strong;
    logic   e_taken;
    addr_t  e_addr;
    addr_t  e_addr_next;
    index_t e_age;
  } entry_t;

  localparam index_t MAX_AGE = index_t'(NUM_BTB - 1);

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Buffer
  entry_t [NUM_BTB-1:0] entries;

  // Fetch Match
  logic   [NUM_BTB-1:0] if_pc_array;
  index_t               if_pc_idx;

  // Execution Match
  logic   [NUM_BTB-1:0] match_array;
  index_t               match_idx;
  logic                 match_found;

  // Empty Buffer
  logic   [NUM_BTB-1:0] empty_array;
  index_t               empty_idx;
  logic                 empty_found;

  // Taken Buffer
  logic   [NUM_BTB-1:0] ntake_array;
  index_t               ntake_idx;
  logic                 ntake_found;

  // Execution branch not taken
  logic                 is_seq;

  // Evict Buffer
  logic   [NUM_BTB-1:0] evict_array;
  index_t               evict_idx;

  // BTB update Key
  index_t               work_idx;

  // BTB FSM Next States
  logic                 valid_next;
  logic                 strong_next;
  logic                 taken_next;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  always_comb if_pc_next_o = found_o ? entries[if_pc_idx].e_addr_next : if_pc_i + 4;

  always_comb is_seq = (exe_pc_i + 4) == exe_pc_next_i;

  always_comb begin
    priority case ('1)
      match_found: work_idx = match_idx;
      empty_found: work_idx = empty_idx;
      ntake_found: work_idx = ntake_idx;
      default:     work_idx = evict_idx;
    endcase
  end

  always_comb flush_o = exe_is_jump_i & ~(match_found & (is_seq ^ entries[work_idx].e_taken));

  always_comb valid_next = ~is_seq | entries[work_idx].e_strong;

  always_comb strong_next = ~is_seq & match_found;

  always_comb taken_next = ~is_seq;

  always_comb begin
    foreach (entries[i]) begin
      if_pc_array[i] = entries[i].e_valid ? (entries[i].e_addr == if_pc_i) : 0;
    end
  end

  always_comb begin
    foreach (entries[i]) begin
      match_array[i] = entries[i].e_valid ? (entries[i].e_addr == exe_pc_i) : 0;
    end
  end

  always_comb begin
    foreach (entries[i]) begin
      empty_array[i] = ~entries[i].e_valid;
    end
  end

  always_comb begin
    foreach (entries[i]) begin
      ntake_array[i] = ~entries[i].e_taken;
    end
  end

  always_comb begin
    foreach (entries[i]) begin
      evict_array[i] = (entries[i].e_age == MAX_AGE);
    end
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SUBMODULES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) u_pe_find_if_pc_idx (
      .d_i         (if_pc_array),
      .addr_o      (if_pc_idx),
      .addr_valid_o(found_o)
  );

  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) u_pe_find_match_idx (
      .d_i         (match_array),
      .addr_o      (match_idx),
      .addr_valid_o(match_found)
  );

  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) u_pe_find_empty_idx (
      .d_i         (empty_array),
      .addr_o      (empty_idx),
      .addr_valid_o(empty_found)
  );

  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) u_pe_find_ntake_idx (
      .d_i         (ntake_array),
      .addr_o      (ntake_idx),
      .addr_valid_o(ntake_found)
  );

  adn_common_priority_encoder #(
      .NUM_WIRE(NUM_BTB),
      .HIGH_INDEX_PRIORITY(0)
  ) u_pe_find_evict_idx (
      .d_i         (evict_array),
      .addr_o      (evict_idx),
      .addr_valid_o()
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  always_ff @(posedge clk_i or negedge arst_ni) begin
    if (~arst_ni) begin
      foreach (entries[i]) begin
        entries[i].e_valid     <= '0;
        entries[i].e_strong    <= '0;
        entries[i].e_taken     <= '0;
        entries[i].e_addr      <= '0;
        entries[i].e_addr_next <= '0;
        entries[i].e_age       <= MAX_AGE;
      end
    end else if (exe_is_jump_i) begin
      entries[work_idx].e_valid     <= valid_next;
      entries[work_idx].e_strong    <= strong_next;
      entries[work_idx].e_taken     <= taken_next;
      entries[work_idx].e_addr      <= exe_pc_i;
      entries[work_idx].e_addr_next <= (is_seq) ? entries[work_idx].e_addr_next : exe_pc_next_i;
      entries[work_idx].e_age       <= valid_next ? '0 : MAX_AGE;

      foreach (entries[i]) begin
        if (i != int'(work_idx)) begin
          if (valid_next) begin
            if (entries[i].e_age < entries[work_idx].e_age) begin
              entries[i].e_age <= entries[i].e_age + index_t'(1);
            end
          end
        end
      end
    end
  end

endmodule
