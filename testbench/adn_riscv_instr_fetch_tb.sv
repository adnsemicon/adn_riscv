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

  initial begin  // main initial
    
    apply_reset();
    start_clk();

    bootaddr_i  <= 32'h4000_0000; 
    icache_gnt_i <= 1'b1;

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
