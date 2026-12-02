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
    assert (pipeline_clear_o === 1'b1) else $error("BTB/pipeline_clear_o not flushed");

    @(posedge clk_i);
    exe_is_jump_i <= 1'b0;
    exe_curr_addr_i <= '0;
    exe_next_addr_i <= '0;

    @(negedge clk_i); 
    assert (pipeline_pc_o === branch_next) else $error("Did not receive the next address");

    exe_direct_load_next_i <= 1'b1;
    exe_next_addr_i <= branch_pc;
    @(posedge clk_i);
    exe_direct_load_next_i <= 1'b0;
    exe_next_addr_i <= '0;

    @(negedge clk_i);
    assert (pipeline_pc_o === branch_pc && pipeline_clear_o === '0)
    else $error("Unexpected flush while checking the cached address");

    @(posedge clk_i);
    @(negedge clk_i);
    assert (pipeline_pc_o === branch_next)
    else $error("BTB did not cache target");

  endtask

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
    assert(pipeline_pc_o === branch_pc && pipeline_clear_o === 1'b0)
    else $error("Unexpected flush or wrong PC at cached branch");

    // after one clk cycle, check for the btb prediction
    @(posedge clk_i);
    @(negedge clk_i);
    assert(pipeline_pc_o === expected_pc)
    else $error("Expected PC = 0x%0h, got 0x%0h",expected_pc, pipeline_pc_o);

  endtask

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
    assert (pipeline_clear_o === 1'b1)
    else $error ("Expected flush did not happen");

    // End the 1-cycle EXEC pulse; PC latches branch_pc + 4 on this clock edge
   @(posedge clk_i);
   exe_is_jump_i   <= 1'b0;
   exe_curr_addr_i <= '0;
   exe_next_addr_i <= '0;

   // Verify PC moved to the sequential address (branch_pc + 4)
    @(negedge clk_i);
    assert(pipeline_pc_o === next_pc)
    else $error("Expected 0x%0h, Got: 0x%0h",next_pc, pipeline_pc_o);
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

    //note_case(1);  // This is a PASS
    //note_case(0);  // And this is a FAIL

    #1000;
    $finish;

  end

  initial begin 
    $dumpfile("fetch_unit.vcd");
    $dumpvars;
  end

endmodule
