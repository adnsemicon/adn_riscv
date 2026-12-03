/*

| TEST CASE | DATE       | AUTHOR          | DESCRIPTION                                           |
|-----------|------------|-----------------|-------------------------------------------------------|  
| TC_001    | 2026-11-30 | Reyad07 | Test case description goes here                       |
| TC_002    | 2026-11-30 | Reyad07 | Test case description goes here                       |

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-11-30 | Reyad07 | Initial version                                        |
| 1.0      | 2026-11-30 | Reyad07 | Stable release                                         |

Author : Reyad07 (mreyad30207@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_instr_fetch_tb;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // bring in the testbench essentials functions and macros
  `include "vip/adn_common_tb_headers.sv"

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam int XLEN       = 32;
  localparam int DATA_WIDTH = 32;
  localparam int NUM_BTB    = 32;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////
  logic                     clk_i = '0;	            
  logic                     arst_ni; 

  logic [XLEN-1:0]          bootaddr_i			;
  logic [XLEN-1:0]          icache_addr_o		;
  logic [XLEN-1:0]          pipeline_pc_o		;
  logic  [DATA_WIDTH-1:0]   icache_data_i		;
  logic [DATA_WIDTH-1:0]    pipeline_code_o		;
  logic                     icache_gnt_i		;
  logic                     pipeline_valid_o	;
  logic                     pipeline_ready_i	;
  logic                     icache_req_o		;
  logic                     exe_direct_load_next_i;
  logic  [XLEN-1:0]         exe_next_addr_i		;
  logic  [XLEN-1:0]         exe_curr_addr_i		;
  logic                     exe_is_jump_i		;
  logic                     pipeline_clear_o    ;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////////////////////////////////////////////////////
  logic [XLEN-1:0] boot_address;
  logic [XLEN-1:0] branch_pc;
  logic [XLEN-1:0] target_pc;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // RTLS
  //////////////////////////////////////////////////////////////////////////////////////////////////
  adn_riscv_instr_fetch #(
      .XLEN         (XLEN),
      .DATA_WIDTH   (DATA_WIDTH),
      .NUM_BTB      (NUM_BTB)
    ) u_dut_fetch(
      .clk_i		          ( clk_i),
      .arst_ni		          ( arst_ni),
      .bootaddr_i		      ( bootaddr_i),
      .icache_addr_o		  ( icache_addr_o),
      .pipeline_pc_o		  ( pipeline_pc_o),
      .icache_data_i		  ( icache_data_i),
      .pipeline_code_o		  ( pipeline_code_o),
      .icache_gnt_i		      ( icache_gnt_i),
      .pipeline_valid_o		  ( pipeline_valid_o),
      .pipeline_ready_i		  ( pipeline_ready_i),
      .icache_req_o		      ( icache_req_o),
      .exe_direct_load_next_i ( exe_direct_load_next_i),
      .exe_next_addr_i		  ( exe_next_addr_i),
      .exe_curr_addr_i		  ( exe_curr_addr_i),
      .exe_is_jump_i		  ( exe_is_jump_i),
      .pipeline_clear_o       ( pipeline_clear_o) 
    
    );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // METHODS
  //////////////////////////////////////////////////////////////////////////////////////////////////
  task automatic start_clk();
    fork
      forever #5 clk_i = ~clk_i;
    join_none
    @(posedge clk_i);
  endtask

  task automatic apply_reset ();
    #10ns;
    arst_ni                 <= '0;
    bootaddr_i              <= '0;
    icache_data_i           <= '0;
    icache_gnt_i            <= '0;
    pipeline_ready_i        <= '0;
    exe_direct_load_next_i  <= '0;
    exe_next_addr_i         <= '0;
    exe_curr_addr_i         <= '0;
    exe_is_jump_i           <= '0;

    #5ns;
    arst_ni <= 1'b1;
    pipeline_ready_i <= 1'b1;
    #10ns;
  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PROCEDURALS
  //////////////////////////////////////////////////////////////////////////////////////////////////
  always_comb begin
    icache_data_i = icache_addr_o;
    icache_data_i = $random(icache_data_i);
  end

  // boot and sequential fetch:
  // given bootaddr_i will be reflected on the pipeline_pc_o at the same cycle
  // and from the next cycle it will increase by 4
  task automatic boot_n_fetch(
    input logic [XLEN-1:0] bootaddr
   );
   @(posedge clk_i);
    bootaddr_i <= bootaddr;
    icache_gnt_i <= 1'b1;
    exe_is_jump_i <= 1'b0;
  endtask

  // Tests whether the fetch unit handles a first-time jump properly—flushing the pipeline
  // on the miss, jumping to the new target address, and remembering (caching) that jump so 
  // it predicts it automatically the next time.
  task automatic btb_learn_jump(
    input logic [XLEN-1:0] branch_pc,
    input logic [XLEN-1:0] branch_next
      );
    
    while (pipeline_pc_o != branch_pc) begin
        @(posedge clk_i);
    end
    exe_is_jump_i <= 1'b1;
    exe_curr_addr_i <= branch_pc;       
    exe_next_addr_i <= branch_next;

    @(negedge clk_i); 
    note_case (pipeline_clear_o === 1'b1); 
    assert (pipeline_clear_o === 1'b1) 
    else $error("BTB/pipeline_clear_o not flushed");

    @(posedge clk_i);
    exe_is_jump_i <= 1'b0;
    exe_curr_addr_i <= '0;
    exe_next_addr_i <= '0;

    @(negedge clk_i); 
    note_case (pipeline_pc_o === branch_next); 
    assert (pipeline_pc_o === branch_next) 
    else $error("Did not receive the next address");

    @(posedge clk_i);
    exe_direct_load_next_i <= 1'b1;
    exe_next_addr_i <= branch_pc;
    @(posedge clk_i);
    exe_direct_load_next_i <= 1'b0;
    exe_next_addr_i <= '0;

    @(negedge clk_i);
    note_case(pipeline_pc_o === branch_pc && pipeline_clear_o === '0);
    assert (pipeline_pc_o === branch_pc && pipeline_clear_o === '0)
    else $error("Unexpected flush while checking the cached address");

    @(posedge clk_i);
    @(negedge clk_i);
    note_case(pipeline_pc_o === branch_next);
    assert (pipeline_pc_o === branch_next)
    else $error("BTB did not cache target");

  endtask

  // Verifies the fetch unit's autonomous next-PC prediction at a given branch_pc.
  // Forces pipeline_pc_o to branch_pc, releases all Execute-stage controls (exe_is_jump_i = 0),
  // ensures no pipeline flush occurs (pipeline_clear_o == 0), and checks that the next
  // cycle's PC matches expected_pc (either the cached jump target or branch_pc + 4).
  task automatic btb_predict (
    input logic [XLEN-1:0] branch_pc,
    input logic [XLEN-1:0] expected_pc
      );
    // set the next address to cached address
    @(posedge clk_i);
    exe_direct_load_next_i <= 1'b1;
    exe_next_addr_i <= branch_pc;
    exe_is_jump_i <= 1'b0;

    // release load_next and letting btb to predict
    @(posedge clk_i);
    exe_direct_load_next_i <= 1'b0;
    exe_next_addr_i <= '0;
    exe_curr_addr_i <= '0;

    // check whether the pipeline_pc address match with the given address and
    // no flush is happening
    @(negedge clk_i);
    note_case(pipeline_pc_o === branch_pc && pipeline_clear_o === 1'b0);
    assert(pipeline_pc_o === branch_pc && pipeline_clear_o === 1'b0)
    else $error("Unexpected flush or wrong PC at cached branch");

    // after one clk cycle, check for the btb prediction
    @(posedge clk_i);
    @(negedge clk_i);
    note_case(pipeline_pc_o === expected_pc);
    assert(pipeline_pc_o === expected_pc)
    else $error("Expected PC = 0x%0h, got 0x%0h",expected_pc, pipeline_pc_o);

  endtask

  // Simulates a "not-taken" branch execution on a previously cached branch_pc.
  // Forces pipeline_pc_o to branch_pc, pulses exe_is_jump_i = 1 with exe_next_addr_i = branch_pc + 4,
  // verifies that the fetch unit detects the misprediction and asserts pipeline_clear_o = 1,
  // and confirms that pipeline_pc_o recovers to the sequential address (branch_pc + 4).
  task automatic btb_first_not_taken(
    input logic [XLEN-1:0] branch_pc
      );

    logic [XLEN-1:0] next_pc;
    next_pc = branch_pc + 32'd4;

    // Force PC back to the previously cached branch address 
    @(posedge clk_i);
    exe_direct_load_next_i <= 1'b1;
    exe_next_addr_i <= branch_pc;
    exe_is_jump_i <= 1'b0;

    // At branch_pc, tell the fetch unit the branch was NOT taken (next PC is branch_pc + 4)
    @(posedge clk_i);
    exe_direct_load_next_i <= 1'b0;
    exe_is_jump_i <= 1'b1;
    exe_curr_addr_i <= branch_pc;
    exe_next_addr_i <= next_pc;

    // Verify flush triggers because fetch predicted a jump, but EXEC went sequential (+4)
    @(negedge clk_i)
    note_case(pipeline_clear_o === 1'b1);
    assert (pipeline_clear_o === 1'b1)
    else $error ("Expected flush did not happen");

    // End the 1-cycle EXEC pulse; PC latches branch_pc + 4 on this clock edge
   @(posedge clk_i);
   exe_is_jump_i   <= 1'b0;
   exe_curr_addr_i <= '0;
   exe_next_addr_i <= '0;

   // Verify PC moved to the sequential address (branch_pc + 4)
    @(negedge clk_i);
    note_case(pipeline_pc_o === next_pc);
    assert(pipeline_pc_o === next_pc)
    else $error("Expected 0x%0h, Got: 0x%0h",next_pc, pipeline_pc_o);
  endtask

  // Verifies the BTB's maximum capacity (NUM_BTB entries) and FIFO replacement rollover.
  // Populates all 32 entries with unique taken branches, triggers a 33rd taken branch to
  // force buffer wrap-around, and verifies that the oldest entry (entry 0) is evicted
  // (stepping +4 on revisit) while the newly learned 33rd branch is predicted properly.
  task automatic btb_fifo_rollover();
      logic [XLEN-1:0] first_branch_pc;
      logic [XLEN-1:0] first_target_pc;
      logic [XLEN-1:0] current_branch_pc;
      logic [XLEN-1:0] current_target_pc;

      first_branch_pc = 32'h4000_0000;
      first_target_pc = 32'h4000_0200;

      // Fill all NUM_BTB (32) entries
      for (int i = 0; i< NUM_BTB; i++) begin
          current_branch_pc = first_branch_pc + ( i * 32'd4 );  // 0x4000_0000, 0x04, ..., 0x7C
          current_target_pc = first_target_pc + ( i * 32'd4 );  // 0x4000_0200, 0x204, ..., 0x27C

          // force pc to branch address i
          @(posedge clk_i);
          exe_direct_load_next_i <= 1'b1;
          exe_next_addr_i <= current_branch_pc;
          exe_is_jump_i <= 1'b0;

          // report taken jump so fetch unit caches entry i
          @(posedge clk_i);
          exe_direct_load_next_i <= 1'b0;
          exe_is_jump_i <= 1'b1;
          exe_curr_addr_i <= current_branch_pc;
          exe_next_addr_i <= current_target_pc;

          @(negedge clk_i);
          note_case (pipeline_clear_o === 1'b1);
          assert (pipeline_clear_o === 1'b1)
          else $error ("Flush did not happen when learning entry %0d at 0x%0h",i,current_branch_pc);

          // one cycle pulse EXEC
          @ (posedge clk_i);
          exe_is_jump_i <= 1'b0;
          exe_curr_addr_i <= '0;
          exe_next_addr_i <= '0;
      end
    
      // trigger the 33rd taken branch
      current_branch_pc = first_target_pc + (NUM_BTB * 32'd4); // 0x4000_0080
      current_target_pc = 32'h4000_0300;

      @(posedge clk_i);
      exe_direct_load_next_i <= 1'b1;
      exe_next_addr_i <= current_branch_pc;
      exe_is_jump_i <= 1'b0;

      @(posedge clk_i);
      exe_direct_load_next_i <= 1'b0;
      exe_is_jump_i <= 1'b1;
      exe_curr_addr_i <= current_branch_pc;
      exe_next_addr_i <= current_target_pc;

      @(negedge clk_i);
      note_case(pipeline_clear_o === 1'b1) ;
      assert (pipeline_clear_o === 1'b1) 
      else $error("Expected flush on the 33rd jump at 0x%0h",current_branch_pc);

      @(posedge clk_i);
      exe_is_jump_i <= 1'b0;
      exe_curr_addr_i <= '0;
      exe_next_addr_i <= '0;
    
      // Verify entry 0 (0x4000_0000) was overwritten: must step +4 instead of jumping
      btb_predict(first_branch_pc, (first_branch_pc + 32'd4));

     // Verify the 33rd branch (0x4000_0080) is now cached and jumps to 0x4000_0300
     btb_predict (current_branch_pc, current_target_pc);

  endtask

  // Verifies fetch-unit flow control under downstream pipeline backpressure (pipeline_ready_i = 0).
  // Deasserts pipeline_ready_i for a configurable number of cycles, checks that icache_req_o
  // drops to 0 and pipeline_pc_o holds its current address without advancing, and confirms
  // that normal sequential (+4) fetching resumes once pipeline_ready_i returns to 1.
  task automatic stall_backpressure(
    input logic [5:0] stall_cycles
      );

    logic [XLEN-1:0] frozen_pc;

    // Ensure normal fetch is active (gnt and pipeline_ready are high)
    @(posedge clk_i);
    icache_gnt_i <= 1'b1;
    pipeline_ready_i <= 1'b1;
    exe_is_jump_i <= 1'b0;

    // Assert backpressure stall at posedge (PC advances one last time on this edge, then freezes) 
    @(posedge clk_i);
    pipeline_ready_i <= 1'b0;

    // Capture the actual frozen PC once the stall is active
    @(negedge clk_i);
    frozen_pc = pipeline_pc_o;

    
    // Hold stall for N cycles: verify icache_req_o drops to 0 and PC remains frozen
    repeat (stall_cycles) begin
      @(negedge clk_i);
      note_case(icache_req_o === 1'b0);
      assert(icache_req_o === 1'b0)
      else $error("Expected icache_req_o to be 0 but got %0d",icache_req_o);

      note_case(pipeline_pc_o === frozen_pc);
      assert(pipeline_pc_o === frozen_pc)
      else $error("PC changed during stall!!! Expected: 0x%0h, Got: 0x%0h",frozen_pc, pipeline_pc_o);
      @(posedge clk_i);
    end

    // Release stall and verify icache_req_o returns to 1 and PC resumes +4
    pipeline_ready_i <= 1'b1;

    @(negedge clk_i);
    note_case(icache_req_o === 1'b1 && pipeline_pc_o === frozen_pc);
    assert(icache_req_o === 1'b1 && pipeline_pc_o === frozen_pc)
    else $error ("Expected icache_req_o = 1 at frozen PC 0x%0h before next edge", frozen_pc);

    @(posedge clk_i);
    @(negedge clk_i);
    note_case(pipeline_pc_o === (frozen_pc + 32'd4));
    assert(pipeline_pc_o === (frozen_pc + 32'd4))
    else $error("PC did not resume +4 after stall! Expected 0x%0h, got 0x%0h",(frozen_pc + 32'd4), pipeline_pc_o);

  endtask


  initial begin  // main initial
    
    apply_reset();
    start_clk();

    boot_address = 32'h4000_0000;
    branch_pc = 32'h4000_0008;
    target_pc = 32'h4000_0100;

    boot_n_fetch (boot_address);
    btb_learn_jump(branch_pc, target_pc);
    btb_predict(branch_pc, target_pc);
    btb_first_not_taken(branch_pc);
    btb_first_not_taken(branch_pc);
    btb_predict(branch_pc, branch_pc+4);
    btb_fifo_rollover ();
    stall_backpressure(5);
    
    #1000;
    $finish;

  end

  initial begin 
    $dumpfile("fetch_unit.vcd");
    $dumpvars;
  end

endmodule
