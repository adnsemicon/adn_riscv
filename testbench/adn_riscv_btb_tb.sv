/*

Testbench for adn_riscv_btb: verifies asynchronous reset, branch training and lookup,
non-jump filtering, target updates, BTB capacity/eviction, and randomized stress.

| TEST NAME | DATE       | AUTHOR     | DESCRIPTION                                           |
|-----------|------------|------------|-------------------------------------------------------|
| TC_001    | 2026-12-25 | Foez Ahmed | Verify BTB entries are cleared after async reset      |
| TC_002    | 2026-12-25 | Foez Ahmed | Verify basic branch training, hit, and miss behavior  |
| TC_003    | 2026-12-25 | Foez Ahmed | Verify non-jump instructions do not allocate entries  |
| TC_004    | 2026-12-25 | Foez Ahmed | Verify existing BTB entry target update               |
| TC_005    | 2026-12-25 | Foez Ahmed | Verify BTB capacity (NUM_BTB) and entry replacement   |
| TC_006    | 2026-12-25 | Foez Ahmed | Randomized training and lookup against reference model|

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-25 | Foez Ahmed | Initial version                                        |
| 1.0      | 2026-12-25 | Foez Ahmed | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

/*
|              ____ _       _           _  __     __         _       _     _                       |
|             / ___| | ___ | |__   __ _| | \ \   / /_ _ _ __(_) __ _| |__ | | ___  ___             |
|            | |  _| |/ _ \| '_ \ / _` | |  \ \ / / _` | '__| |/ _` | '_ \| |/ _ \/ __|            |
|            | |_| | | (_) | |_) | (_| | |   \ V / (_| | |  | | (_| | |_) | |  __/\__ \            |
|             \____|_|\___/|_.__/_\__,_|_|    \_/ \__,_|_| _|_|\__,_|_.__/|_|\___||___/            |
|                       ( _ )   |  ___|   _ _ __   ___| |_(_) ___  _ __  ___                       |
|                       / _ \/\ | |_ | | | | '_ \ / __| __| |/ _ \| '_ \/ __|                      |
|                      | (_>  < |  _|| |_| | | | | (__| |_| | (_) | | | \__ \                      |
|                       \___/\/ |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/                      |

+===============+=========+========================================================================+
| Macro         | Type    | Description                                                            |
+===============+=========+========================================================================+
| `PASSED_CASES | longint | Counter for the number of passed test cases                            |
+---------------+---------+------------------------------------------------------------------------+
| `FAILED_CASES | longint | Counter for the number of failed test cases                            |
+---------------+---------+------------------------------------------------------------------------+
| `TOP          | string  | Name of the top module being simulated                                 |
+---------------+---------+------------------------------------------------------------------------+
| `TEST         | string  | Name of the test being executed, can be set via command line argument  |
|               |         | `TEST` (default `"default"`)                                           |
+---------------+---------+------------------------------------------------------------------------+
| `COUNT        | int     | Number of test iterations to run, can be set via command line argument |
|               |         | `COUNT` (default `1`)                                                  |
+---------------+---------+------------------------------------------------------------------------+
| `VCD          | int     | Flag to indicate whether to generate VCD file, can be set via command  |
|               |         | line argument `VCD` (default `0`)                                      |
+---------------+---------+------------------------------------------------------------------------+
| `DEBUG        | int     | Flag to indicate whether to enable debug mode, can be set via command  |
|               |         | line argument `DEBUG` (default `0`)                                    |
+---------------+---------+------------------------------------------------------------------------+


`NOTE_CASE(__RESULT__, __DEBUG__, (__MESSAGE__))

Arguments:

  * __RESULT__ (required): The condition you're checking (e.g., out == expected).

  * __DEBUG__ (optional): A verbosity threshold for printing passing results.

  * __MESSAGE__ (optional): Extra text/formatting to include in the log. The extra parentheses
    around (__MESSAGE__) usually mean you can pass a $display-style format string with arguments.
    Because arguments are positional, you must include __DEBUG__ if you pass __MESSAGE__.

What happens at runtime:

  * When __RESULT__ is true: It increments `PASSED_CASES. It prints a green PASS line with the
    current simulation time ($realtime) only if __DEBUG__ <= DEBUG` (so lower numbers print at lower
    verbosity, while higher numbers stay quiet unless you turn up global debug logging).

  * When __RESULT__ is false: It increments `FAILED_CASES and always prints a red FAIL line with
  $realtime, regardless of the debug level.

Example usage:
  1. Result only
  `NOTE_CASE(data_out == expected);

  2. Result + debug level (prints PASS only if global `DEBUG >= 2)
  `NOTE_CASE(data_out == expected, 2);

  3. Result + debug level + custom message (__DEBUG__ is required here)
  `NOTE_CASE(data_out == expected, 1, ("Mismatch at addr %0h: got %0h", addr, data_out));

*/

`include "adn_riscv_pkg.sv"

module adn_riscv_btb_tb;

  `TESTBENCH_SETUP

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Number of branch-address/target pairs stored in the BTB
  localparam int NUM_BTB = adn_riscv_pkg::generic_NUM_BTB;
  // Address type shared by the lookup PC, branch address, and target address
  localparam type addr_t = adn_riscv_pkg::generic_addr_t;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic  arst_ni;  // Active-low asynchronous reset for the BTB state
  logic  clk_i;  // Clock for BTB lookup state and updates

  addr_t current_addr_i;  // Resolved control-flow instruction address from execute (BTB tag)
  addr_t next_addr_i;  // Resolved next address from execute (target used to train the BTB)
  logic  is_jump_i;  // Execute-stage indication that current_addr_i is a jump/branch

  addr_t pc_i;  // Fetch-stage PC used to look up a predicted target

  logic  found_o;  // Asserted when pc_i matches a valid BTB entry
  logic  flush_o;  // Requests a pipeline flush after execute-stage resolution
  addr_t next_pc_o;  // Target from the selected entry for speculative fetch

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam time CLK_PERIOD = 10ns;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // INTERFACES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // CLASSES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // RTLS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_riscv_btb #(
      .NUM_BTB(NUM_BTB),
      .addr_t (addr_t)
  ) u_dut (
      .arst_ni(arst_ni),
      .clk_i(clk_i),
      .current_addr_i(current_addr_i),
      .next_addr_i(next_addr_i),
      .is_jump_i(is_jump_i),
      .pc_i(pc_i),
      .found_o(found_o),
      .flush_o(flush_o),
      .next_pc_o(next_pc_o)
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // METHODS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Apply active-low asynchronous reset and initialize all DUT inputs
  task automatic apply_reset();
    arst_ni        = 1'b0;
    current_addr_i = '0;
    next_addr_i    = '0;
    is_jump_i      = 1'b0;
    pc_i           = '0;
    repeat (3) @(posedge clk_i);
    #1;
    arst_ni = 1'b1;
    @(posedge clk_i);
    #1;
  endtask

  // Train the BTB with a resolved execute-stage control-flow instruction
  task automatic train_btb(input addr_t curr_addr, input addr_t next_addr, input logic is_jump);
    @(negedge clk_i);
    current_addr_i = curr_addr;
    next_addr_i    = next_addr;
    is_jump_i      = is_jump;
    @(posedge clk_i);
    #1;
    @(negedge clk_i);
    is_jump_i      = 1'b0;
    current_addr_i = '0;
    next_addr_i    = '0;
  endtask

  // Perform a fetch-stage BTB lookup for the given PC
  task automatic lookup_btb(input addr_t pc, output logic found, output addr_t next_pc);
    @(negedge clk_i);
    pc_i = pc;
    @(posedge clk_i);
    #1;
    found   = found_o;
    next_pc = next_pc_o;
  endtask

  // TC_001: Verify all entries are invalid after reset
  task automatic tc_001_reset_check();
    logic  found;
    addr_t next_pc;
    addr_t probe_pc;

    apply_reset();

    for (int i = 0; i < NUM_BTB + 2; i++) begin
      probe_pc = addr_t'(32'h0000_1000 + (i * 4));
      lookup_btb(probe_pc, found, next_pc);
      `NOTE_CASE(
          found == 1'b0, 1,
          ("TC_001: Expected miss after reset for PC 0x%0h, got found=%0b", probe_pc, found));
    end
  endtask

  // TC_002: Verify basic branch training, hit, and miss behavior
  task automatic tc_002_train_and_hit();
    logic  found;
    addr_t next_pc;
    addr_t branch_pc;
    addr_t target_pc;
    addr_t miss_pc;

    apply_reset();

    branch_pc = addr_t'(32'h0000_2000);
    target_pc = addr_t'(32'h0000_4000);
    miss_pc   = addr_t'(32'h0000_2004);

    train_btb(branch_pc, target_pc, 1'b1);

    lookup_btb(branch_pc, found, next_pc);
    `NOTE_CASE(found == 1'b1, 1,
               ("TC_002: Expected hit for trained PC 0x%0h, got found=%0b", branch_pc, found));
    `NOTE_CASE(next_pc == target_pc, 1,
               ("TC_002: Target mismatch for PC 0x%0h: expected 0x%0h, got 0x%0h", branch_pc,
                target_pc, next_pc));

    lookup_btb(miss_pc, found, next_pc);
    `NOTE_CASE(found == 1'b0, 1,
               ("TC_002: Expected miss for untrained PC 0x%0h, got found=%0b", miss_pc, found));
  endtask

  // TC_003: Verify non-jump instructions do not allocate BTB entries
  task automatic tc_003_non_jump_no_train();
    logic  found;
    addr_t next_pc;
    addr_t seq_pc;
    addr_t seq_next_pc;

    apply_reset();

    seq_pc      = addr_t'(32'h0000_3000);
    seq_next_pc = addr_t'(32'h0000_3004);

    train_btb(seq_pc, seq_next_pc, 1'b0);

    lookup_btb(seq_pc, found, next_pc);
    `NOTE_CASE(found == 1'b0, 1,
               ("TC_003: Non-jump PC 0x%0h should not be in BTB, got found=%0b", seq_pc, found));
  endtask

  // TC_004: Verify existing BTB entry updates its target address on retrain
  task automatic tc_004_target_update();
    logic  found;
    addr_t next_pc;
    addr_t branch_pc;
    addr_t target_old;
    addr_t target_new;

    apply_reset();

    branch_pc  = addr_t'(32'h0000_5000);
    target_old = addr_t'(32'h0000_6000);
    target_new = addr_t'(32'h0000_7000);

    train_btb(branch_pc, target_old, 1'b1);
    lookup_btb(branch_pc, found, next_pc);
    `NOTE_CASE(found == 1'b1 && next_pc == target_old, 1,
               ("TC_004: Initial train failed for PC 0x%0h: found=%0b next_pc=0x%0h", branch_pc,
                found, next_pc));

    train_btb(branch_pc, target_new, 1'b1);
    lookup_btb(branch_pc, found, next_pc);
    `NOTE_CASE(found == 1'b1 && next_pc == target_new, 1,
               ("TC_004: Retrain failed for PC 0x%0h: expected 0x%0h, got found=%0b next_pc=0x%0h",
                branch_pc, target_new, found, next_pc));
  endtask

  // TC_005: Verify BTB capacity up to NUM_BTB entries and replacement on overflow
  task automatic tc_005_capacity_and_eviction();
    logic  found;
    addr_t next_pc;
    addr_t branch_pc;
    addr_t target_pc;
    addr_t extra_pc;
    addr_t extra_target;

    apply_reset();

    // Fill all NUM_BTB entries with distinct word-aligned PCs
    for (int i = 0; i < NUM_BTB; i++) begin
      branch_pc = addr_t'(32'h0001_0000 + (i * 32'h100));
      target_pc = addr_t'(32'h0002_0000 + (i * 32'h100));
      train_btb(branch_pc, target_pc, 1'b1);
    end

    // Verify every trained entry is present
    for (int i = 0; i < NUM_BTB; i++) begin
      branch_pc = addr_t'(32'h0001_0000 + (i * 32'h100));
      target_pc = addr_t'(32'h0002_0000 + (i * 32'h100));
      lookup_btb(branch_pc, found, next_pc);
      `NOTE_CASE(found == 1'b1 && next_pc == target_pc, 1,
                 ("TC_005: Entry %0d (PC 0x%0h) expected 0x%0h, got found=%0b next_pc=0x%0h", i,
                  branch_pc, target_pc, found, next_pc));
    end

    // Insert one additional entry beyond NUM_BTB and verify it is stored
    extra_pc     = addr_t'(32'h0001_0000 + (NUM_BTB * 32'h100));
    extra_target = addr_t'(32'h0002_0000 + (NUM_BTB * 32'h100));
    train_btb(extra_pc, extra_target, 1'b1);

    lookup_btb(extra_pc, found, next_pc);
    `NOTE_CASE(found == 1'b1 && next_pc == extra_target, 1,
               ("TC_005: Overflow entry (PC 0x%0h) expected 0x%0h, got found=%0b next_pc=0x%0h",
                extra_pc, extra_target, found, next_pc));
  endtask

  // TC_006: Randomized training and lookup within NUM_BTB distinct addresses
  task automatic tc_006_randomized_stress();
    addr_t ref_target[addr_t];
    addr_t addr_pool[];
    logic  found;
    addr_t next_pc;
    addr_t sel_pc;
    addr_t sel_target;
    int    idx;
    logic  do_train;

    apply_reset();

    addr_pool = new[NUM_BTB];
    for (int i = 0; i < NUM_BTB; i++) begin
      addr_pool[i] = addr_t'(32'h0010_0000 + (i * 32'h40));
    end

    for (int iter = 0; iter < ((NUM_BTB * 3) / 4); iter++) begin
      idx        = $urandom_range(0, NUM_BTB - 1);
      sel_pc     = addr_pool[idx];
      sel_target = addr_t'({$urandom(), $urandom()} & ~32'h3);
      do_train   = $urandom_range(0, 1);

      if (do_train) begin
        train_btb(sel_pc, sel_target, 1'b1);
        ref_target[sel_pc] = sel_target;
      end

      // Lookup a random address from the pool and compare with reference model
      idx    = $urandom_range(0, NUM_BTB - 1);
      sel_pc = addr_pool[idx];
      lookup_btb(sel_pc, found, next_pc);

      if (ref_target.exists(sel_pc)) begin
        `NOTE_CASE(found == 1'b1 && next_pc == ref_target[sel_pc], 2,
                   ("TC_006 iter %0d: PC 0x%0h expected 0x%0h, got found=%0b next_pc=0x%0h", iter,
                    sel_pc, ref_target[sel_pc], found, next_pc));
      end else begin
        `NOTE_CASE(found == 1'b0, 2,
                   ("TC_006 iter %0d: Untrained PC 0x%0h expected miss, got found=%0b", iter,
                    sel_pc, found));
      end
    end
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin
    clk_i = 1'b0;
    forever #(CLK_PERIOD / 2) clk_i = ~clk_i;
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PROCEDURALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin  // main initial
    case (`TEST)
      "TC_001": tc_001_reset_check();
      "TC_002": tc_002_train_and_hit();
      "TC_003": tc_003_non_jump_no_train();
      "TC_004": tc_004_target_update();
      "TC_005": tc_005_capacity_and_eviction();
      "TC_006": tc_006_randomized_stress();
      default: begin
        tc_001_reset_check();
        tc_002_train_and_hit();
        tc_003_non_jump_no_train();
        tc_004_target_update();
        tc_005_capacity_and_eviction();
        tc_006_randomized_stress();
      end
    endcase

    $finish;
  end

endmodule
