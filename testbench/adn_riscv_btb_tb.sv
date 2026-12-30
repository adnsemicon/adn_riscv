/*

Self-checking testbench for adn_riscv_btb. It treats the DUT as a black box and checks:

  1. A lookup miss predicts PC + 4.
  2. A lookup hit returns the last taken target resolved for that same PC.
  3. flush_o is high exactly when a resolved jump/branch differs from what the BTB
     currently predicts for that PC (assumes no table change between fetch and execute).
  4. Allocation, hysteresis and LRU replacement behave as expected.

| TEST CASE | TEST NAME          | DATE       | AUTHOR | DESCRIPTION                                           |
|-----------|--------------------|------------|--------|-------------------------------------------------------|
| TC_001    | `reset`            | 2026-12-29 | siam   | Verifies reset clears entries asynchronously.         |
| TC_002    | `taken_allocation` | 2026-12-29 | siam   | Verifies taken allocation, lookup, and prediction.    |
| TC_003    | `non_jump_filter`  | 2026-12-29 | siam   | Verifies non-jumps and not-taken misses.              |
| TC_004    | `target_update`    | 2026-12-29 | siam   | Verifies an existing entry's target can be updated.   |
| TC_005    | `strong_entry`     | 2026-12-29 | siam   | Verifies a strong entry survives one not-taken branch.|
| TC_006    | `lru_replacement`  | 2026-12-29 | siam   | Verifies capacity and least-recently-used replacement.|
| TC_007    | `miss_flush`       | 2026-12-29 | siam   | Verifies a not-taken BTB miss asserts flush.           |
| TC_008    | `randomized`       | 2026-12-29 | siam   | Runs randomized lookups and branch resolutions.       |

Author : siam
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`include "adn_riscv_pkg.sv"

module adn_riscv_btb_tb;

  `TESTBENCH_SETUP

  localparam int NUM_BTB = adn_riscv_pkg::generic_NUM_BTB;
  localparam type addr_t = adn_riscv_pkg::generic_addr_t;

  logic  arst_ni;
  logic  clk_i = 1'b0;
  addr_t exe_pc_i;
  addr_t exe_pc_next_i;
  logic  exe_is_jump_i;
  addr_t if_pc_i;
  addr_t if_pc_next_o;
  logic  found_o;
  logic  flush_o;

  // Reference: last taken target resolved for each PC since reset
  addr_t ref_target[addr_t];
  // Reference direction used by the BTB's flush logic
  logic ref_taken[addr_t];

  always #5ns clk_i = ~clk_i;

  adn_riscv_btb #(
      .NUM_BTB(NUM_BTB),
      .addr_t (addr_t)
  ) u_dut (
      .*
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // HELPERS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // Distinct, well separated branch and target addresses
  function automatic addr_t br(int i);
    return addr_t'(32'h0001_0000 + i * 32'h40);
  endfunction

  function automatic addr_t tg(int i);
    return addr_t'(32'h0008_0000 + i * 32'h40);
  endfunction

  task automatic apply_reset();
    @(negedge clk_i);
    arst_ni       = 1'b0;
    exe_pc_i      = '0;
    exe_pc_next_i = '0;
    exe_is_jump_i = 1'b0;
    if_pc_i       = '0;
    ref_target.delete();
    ref_taken.delete();
    repeat (2) @(negedge clk_i);
    arst_ni = 1'b1;
  endtask

  // Checks valid for every lookup, whatever the replacement policy does
  task automatic check_prediction(input addr_t pc);
    if (found_o === 1'b1) begin
      `NOTE_CASE(ref_target.exists(pc) && if_pc_next_o === ref_target[pc], 1,
                 ("Bad hit: PC 0x%0h predicted 0x%0h, which is not its last taken target",
                  pc, if_pc_next_o))
    end else begin
      `NOTE_CASE(found_o === 1'b0 && if_pc_next_o === addr_t'(pc + 4), 1,
                 ("Bad miss: PC 0x%0h found=%b next=0x%0h", pc, found_o, if_pc_next_o))
    end
  endtask

  // Fetch lookup (combinational, does not change BTB state)
  task automatic lookup(input addr_t pc);
    @(negedge clk_i);
    if_pc_i = pc;
    #1;
    check_prediction(pc);
  endtask

  task automatic expect_hit(input addr_t pc, input addr_t target, input string why);
    lookup(pc);
    `NOTE_CASE(found_o === 1'b1 && if_pc_next_o === target, 1,
               ("%s: PC 0x%0h expected hit 0x%0h, got found=%b next=0x%0h",
                why, pc, target, found_o, if_pc_next_o))
  endtask

  task automatic expect_miss(input addr_t pc, input string why);
    lookup(pc);
    `NOTE_CASE(found_o === 1'b0, 1,
               ("%s: PC 0x%0h expected miss, got hit 0x%0h", why, pc, if_pc_next_o))
  endtask

  // Resolve one instruction in execute and check flush_o against the BTB's own prediction
  task automatic resolve(input addr_t pc, input addr_t next_pc, input logic is_jump = 1'b1);
    logic exp_flush;
    @(negedge clk_i);
    if_pc_i       = pc;
    exe_pc_i      = pc;
    exe_pc_next_i = next_pc;
    exe_is_jump_i = is_jump;
    #1;
    check_prediction(pc);
    exp_flush = is_jump & ((!found_o) ||
                           (ref_taken.exists(pc) && (ref_taken[pc] != (next_pc != addr_t'(pc + 4)))));
    `NOTE_CASE(flush_o === exp_flush, 1,
               ("flush_o: PC 0x%0h predicted 0x%0h actual 0x%0h is_jump=%b expected %b got %b",
                pc, if_pc_next_o, next_pc, is_jump, exp_flush, flush_o))
    @(posedge clk_i);
    if (is_jump) begin
      ref_taken[pc] = next_pc != addr_t'(pc + 4);
      if (ref_taken[pc]) ref_target[pc] = next_pc;
    end
    #1;
    exe_is_jump_i = 1'b0;
  endtask

  task automatic taken(input addr_t pc, input addr_t target);
    resolve(pc, target);
  endtask

  task automatic not_taken(input addr_t pc);
    resolve(pc, addr_t'(pc + 4));
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST CASES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 1: RESET
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_001();
    apply_reset();
    for (int i = 0; i < NUM_BTB; i++) expect_miss(br(i), "TC_001 after reset");
    taken(br(0), tg(0));
    // Assert reset between clock edges: the entry must clear without a clock
    @(negedge clk_i);
    if_pc_i = br(0);
    #1 arst_ni = 1'b0;
    #1;
    `NOTE_CASE(found_o === 1'b0, 1, ("TC_001: async reset did not clear the entry"))
    apply_reset();
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 2: TAKEN ALLOCATION
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_002();
    apply_reset();
    taken(br(0), tg(0));                    // miss + taken: flush
    expect_hit(br(0), tg(0), "TC_002 allocate");
    expect_miss(br(1), "TC_002 other PC");
    taken(br(0), tg(0));                    // correct prediction: no flush
    expect_hit(br(0), tg(0), "TC_002 retrain");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 3: NON-JUMP FILTER
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_003();
    apply_reset();
    resolve(br(0), tg(0), 1'b0);
    expect_miss(br(0), "TC_003 non-jump");
    not_taken(br(1));                       // correctly predicted PC + 4: no flush
    expect_miss(br(1), "TC_003 not-taken miss");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 4: TARGET UPDATE
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_004();
    apply_reset();
    taken(br(0), tg(0));
    taken(br(0), tg(1));                    // new target: flush
    expect_hit(br(0), tg(1), "TC_004 updated entry");
    taken(br(0), tg(2));
    expect_hit(br(0), tg(2), "TC_004 updated target");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 5: STRONG ENTRY
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_005();
    apply_reset();
    // Train the entry twice so it becomes strong, then check one not-taken.
    taken(br(1), tg(1));
    taken(br(1), tg(1));
    not_taken(br(1));
    expect_hit(br(1), tg(1), "TC_005 strong entry");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 6: LRU REPLACEMENT
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_006();
    apply_reset();
    for (int i = 0; i < NUM_BTB; i++) taken(br(i), tg(i));
    for (int i = 0; i < NUM_BTB; i++) expect_hit(br(i), tg(i), "TC_006 fill");
    taken(br(0), tg(0));                    // refresh entry 0, so entry 1 is now LRU
    taken(br(NUM_BTB), tg(NUM_BTB));
    expect_miss(br(1), "TC_006 LRU victim");
    expect_hit(br(0), tg(0), "TC_006 refreshed");
    for (int i = 2; i <= NUM_BTB; i++) expect_hit(br(i), tg(i), "TC_006 survivor");
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 7: MISS FLUSH
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_007();
    apply_reset();
    // A not-taken miss exercises the DUT's miss flush behavior.
    not_taken(br(NUM_BTB));
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TEST 8: RANDOMIZED
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic tc_008();
    longint fails_at_start;
    addr_t  pc;
    apply_reset();
    fails_at_start = `FAILED_CASES;
    for (int n = 0; n < 25 * `COUNT; n++) begin
      pc = br($urandom_range(NUM_BTB + 7));  // more PCs than entries, to force replacement
      case ($urandom_range(9))
        0:          resolve(pc, tg($urandom_range(3)), 1'b0);
        1, 2, 3:    not_taken(pc);
        4:          lookup(br($urandom_range(NUM_BTB + 7)));
        default:    taken(pc, tg($urandom_range(3)));
      endcase
      if (`FAILED_CASES - fails_at_start >= 10) begin
        $display("TC_008: stopped after %0d iterations, too many failures", n + 1);
        break;
      end
    end
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // MAIN
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin
    #1;  // let TESTBENCH_SETUP read the plusargs first
    case (`TEST)
      "TC_001", "reset":            tc_001();
      "TC_002", "taken_allocation": tc_002();
      "TC_003", "non_jump_filter":  tc_003();
      "TC_004", "target_update":    tc_004();
      "TC_005", "strong_entry":     tc_005();
      "TC_006", "lru_replacement":  tc_006();
      "TC_007", "miss_flush":       tc_007();
      "TC_008", "randomized":       tc_008();
      "TC_ALL", "all", "default": begin
        tc_001();
        tc_002();
        tc_003();
        tc_004();
        tc_005();
        tc_006();
        tc_007();
        tc_008();
      end
      default: `NOTE_CASE(0, 0, ("Unknown TEST: %s", `TEST))
    endcase
    $finish;
  end

  // Watchdog
  initial begin
    #(1ms * 10);
    $fatal(1, "Testbench timeout");
  end

endmodule
