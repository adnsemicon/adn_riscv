/*

Testbench for adn_riscv_btb: verifies asynchronous reset, branch training and lookup,
non-jump filtering, target updates, BTB capacity/eviction, and randomized stress.

| TEST NAME | DATE       | AUTHOR     | DESCRIPTION                                                |
|-----------|------------|------------|------------------------------------------------------------|
| TC_001    | 2026-12-25 | AI         | Verify BTB entries are cleared after async reset           |
| TC_002    | 2026-12-25 | AI         | Verify basic branch training, hit, and miss behavior       |
| TC_003    | 2026-12-25 | AI         | Verify non-jump instructions do not allocate entries       |
| TC_004    | 2026-12-25 | AI         | Verify existing BTB entry target update                    |
| TC_005    | 2026-12-25 | AI         | Verify BTB capacity (NUM_BTB) and entry replacement        |
| TC_006    | 2026-12-25 | AI         | Randomized training and lookup against reference model     |
| TC_007    | 2026-12-25 | AI         | Verify prediction_row_o one-hot encoding and inflight input|

| REVISION | DATE       | AUTHOR      | DESCRIPTION                                                |
|----------|------------|-------------|------------------------------------------------------------|
| 0.1      | 2026-12-25 | AI          | Initial version                                            |
| 1.0      | 2026-12-25 | AI          | Stable release                                             |

Author : AI
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv_pkg.sv"

module adn_riscv_btb_tb;

  `TESTBENCH_SETUP

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Number of branch-address/target pairs stored in the BTB
  localparam int NUM_BTB = adn_riscv_pkg::generic_NUM_BTB;
  // Address type shared by the lookup PC, branch address, and target address
  localparam type addr_t = adn_riscv_pkg::generic_addr_t;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic arst_ni;  // Active-low asynchronous reset for the BTB state
  logic clk_i;  // Clock for BTB lookup state and updates

  addr_t exe_pc_i;  // Resolved control-flow instruction address from execute (BTB tag)
  addr_t exe_pc_next_i;  // Resolved next address from execute (target used to train the BTB)
  logic exe_is_jump_i;  // Execute-stage indication that exe_pc_i is a jump/branch

  addr_t if_pc_i;  // Fetch-stage PC used to look up a predicted target

  logic found_o;  // Asserted when if_pc_i matches a valid BTB entry
  logic flush_o;  // Requests a pipeline flush after execute-stage resolution
  addr_t if_pc_next_o;  // Target from the selected entry for speculative fetch
  logic [NUM_BTB-1:0] prediction_inflight_i;  // Rows with an inflight speculative prediction
  logic [NUM_BTB-1:0] prediction_row_o;  // One-hot row for the current fetch hit

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam time CLK_PERIOD = 10ns;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // RTLS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  adn_riscv_btb #(
      .NUM_BTB(NUM_BTB),
      .addr_t (addr_t)
  ) u_dut (
      .arst_ni(arst_ni),
      .clk_i(clk_i),
      .exe_pc_i(exe_pc_i),
      .exe_pc_next_i(exe_pc_next_i),
      .exe_is_jump_i(exe_is_jump_i),
      .if_pc_i(if_pc_i),
      .found_o(found_o),
      .flush_o(flush_o),
      .if_pc_next_o(if_pc_next_o),
      .prediction_inflight_i(prediction_inflight_i),
      .prediction_row_o(prediction_row_o)
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // METHODS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Apply active-low asynchronous reset and initialize all DUT inputs
  task automatic apply_reset();
    arst_ni               = 1'b0;
    exe_pc_i              = '0;
    exe_pc_next_i         = '0;
    exe_is_jump_i         = 1'b0;
    if_pc_i               = '0;
    prediction_inflight_i = '0;
    repeat (3) @(posedge clk_i);
    #1;
    arst_ni = 1'b1;
    @(posedge clk_i);
    #1;
  endtask

  // Train the BTB with a resolved execute-stage control-flow instruction
  task automatic train_btb(input addr_t curr_addr, input addr_t next_addr, input logic is_jump);
    @(negedge clk_i);
    if_pc_i       = curr_addr;
    exe_pc_i      = curr_addr;
    exe_pc_next_i = next_addr;
    exe_is_jump_i = is_jump;
    @(posedge clk_i);
    #1;
    @(negedge clk_i);
    exe_is_jump_i = 1'b0;
    exe_pc_i      = '0;
    exe_pc_next_i = '0;
  endtask

  // Perform a fetch-stage BTB lookup for the given PC
  task automatic lookup_btb(input addr_t pc, output logic found, output addr_t next_pc);
    @(negedge clk_i);
    if_pc_i = pc;
    @(posedge clk_i);
    #1;
    found   = found_o;
    next_pc = if_pc_next_o;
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
      `NOTE_CASE(prediction_row_o == '0, 1,
                 ("TC_001: Expected prediction_row_o==0 after reset for PC 0x%0h, got 0x%0h", probe_pc,
           prediction_row_o));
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
    `NOTE_CASE($onehot(prediction_row_o), 1,
               ("TC_002: Expected one-hot prediction_row_o on hit for PC 0x%0h, got 0x%0h",
                branch_pc, prediction_row_o));
    `NOTE_CASE(next_pc == target_pc, 1,
               ("TC_002: Target mismatch for PC 0x%0h: expected 0x%0h, got 0x%0h", branch_pc,
                target_pc, next_pc));

    lookup_btb(miss_pc, found, next_pc);
    `NOTE_CASE(found == 1'b0, 1,
               ("TC_002: Expected miss for untrained PC 0x%0h, got found=%0b", miss_pc, found));
    `NOTE_CASE(prediction_row_o == '0, 1,
               ("TC_002: Expected prediction_row_o==0 on miss for PC 0x%0h, got 0x%0h", miss_pc,
                prediction_row_o));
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

    for (int iter = 0; iter < (NUM_BTB * 4); iter++) begin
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

  // TC_007: Verify prediction_row_o one-hot encoding and prediction_inflight_i handling
  task automatic tc_007_inflight_prediction();
    logic                found;
    addr_t               next_pc;
    addr_t               branch_pc_a;
    addr_t               target_pc_a;
    addr_t               branch_pc_b;
    addr_t               target_pc_b;
    logic  [NUM_BTB-1:0] row_a;
    logic  [NUM_BTB-1:0] row_b;

    apply_reset();

    branch_pc_a = addr_t'(32'h0020_0000);
    target_pc_a = addr_t'(32'h0020_1000);
    branch_pc_b = addr_t'(32'h0020_0100);
    target_pc_b = addr_t'(32'h0020_2000);

    train_btb(branch_pc_a, target_pc_a, 1'b1);
    train_btb(branch_pc_b, target_pc_b, 1'b1);

    lookup_btb(branch_pc_a, found, next_pc);
    row_a = prediction_row_o;
    `NOTE_CASE(found == 1'b1 && $onehot(row_a), 1,
               ("TC_007: Expected one-hot prediction_row_o for PC 0x%0h, got found=%0b row=0x%0h",
                branch_pc_a, found, row_a));

    lookup_btb(branch_pc_b, found, next_pc);
    row_b = prediction_row_o;
    `NOTE_CASE(found == 1'b1 && $onehot(row_b), 1,
               ("TC_007: Expected one-hot prediction_row_o for PC 0x%0h, got found=%0b row=0x%0h",
                branch_pc_b, found, row_b));

    if (NUM_BTB > 1) begin
      `NOTE_CASE(row_a != row_b, 1,
                 ("TC_007: Distinct entries should map to distinct rows: row_a=0x%0h row_b=0x%0h",
                  row_a, row_b));
    end

    // Mark row_a as having an inflight speculative prediction, then resolve and clear
    @(negedge clk_i);
    prediction_inflight_i = row_a;
    train_btb(branch_pc_a, target_pc_a, 1'b1);
    @(negedge clk_i);
    prediction_inflight_i = '0;

    lookup_btb(branch_pc_a, found, next_pc);
    `NOTE_CASE(found == 1'b1 && next_pc == target_pc_a, 1,
               ("TC_007: Entry A should remain valid after inflight resolution: found=%0b next=0x%0h",
                found, next_pc));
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
      "TC_007": tc_007_inflight_prediction();
      default: begin
        tc_001_reset_check();
        tc_002_train_and_hit();
        tc_003_non_jump_no_train();
        tc_004_target_update();
        tc_005_capacity_and_eviction();
        tc_006_randomized_stress();
        tc_007_inflight_prediction();
      end
    endcase

    $finish;
  end

endmodule
