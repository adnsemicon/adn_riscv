/*

| TEST CASE | DATE       | AUTHOR          | DESCRIPTION                                           |
|-----------|------------|-----------------|-------------------------------------------------------|  
| TC_001    | 2026-12-10 | Mohiuddin Reyad | Test case description goes here                       |
| TC_002    | 2026-12-10 | Mohiuddin Reyad | Test case description goes here                       |

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-10 | Mohiuddin Reyad | Initial version                                        |

Author : Mohiuddin Reyad (mreyad30207@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_core_tb;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // bring in the testbench essentials functions and macros
  `include "vip/adn_common_tb_headers.sv"
  `include "adn_common_pmi/typedef.svh"

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam AW = 40;
  localparam DW = 64;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  `PMI_T(pmi, AW, DW)
  // local_pmi_req_t
  // local_pmi_rsp_t

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  ////////////////////////////////////////////////
  // DUT SIGNALS
  ////////////////////////////////////////////////

  logic                              arst_n;
  logic                              clk;

  logic                     [AW-1:0] bootaddr;

  logic                     [AW-1:0] icache_addr;
  logic                              icache_req;

  logic                     [  31:0] icache_data;
  logic                              icache_gnt;

  adn_riscv_pkg::sideband_t          dcache_sideband;
  pmi_req_t                          dcache_pmi_req;
  pmi_rsp_t                          dcache_pmi_rsp;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////////////////////////////////////////////////////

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

  adn_riscv_core #(
      .EXT_64      (1),
      .EXT_ZIFENCEI(1),
      .EXT_ZICSR   (1),
      .EXT_M       (1),
      .EXT_A       (1),
      .EXT_F       (1),
      .EXT_D       (1),
      .ADDR_WIDTH  (AW),
      .NUM_BTB     (16),
      .NUM_ILP     (8),
      .SUPER       (0),
      .pmi_req_t   (pmi_req_t),
      .pmi_rsp_t   (pmi_rsp_t)
  ) u_dut (
      .arst_ni(arst_n),
      .clk_i  (clk),

      .bootaddr_i(bootaddr),

      .icache_addr_o(icache_addr),
      .icache_req_o (icache_req),

      .icache_data_i(icache_data),
      .icache_gnt_i (icache_gnt),

      .dcache_sideband_o(dcache_sideband),
      .dcache_pmi_req_o (dcache_pmi_req),
      .dcache_pmi_rsp_i (dcache_pmi_rsp)
  );

  unified_cache_mem #(
      .pmi_req_t(pmi_req_t),
      .pmi_rsp_t(pmi_rsp_t),
      .ICACHE_DELAY_MIN(0),
      .ICACHE_DELAY_MAX(1),
      .DCACHE_LATENCY(2)
  ) u_cache (
      .arst_ni(arst_n),
      .clk_i(clk),
      .icache_addr_i(icache_addr),
      .icache_req_i(icache_req),
      .icache_data_o(icache_data),
      .icache_gnt_o(icache_gnt),
      .dcache_pmi_req_i(dcache_pmi_req),
      .dcache_pmi_rsp_o(dcache_pmi_rsp)
  );

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // METHODS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PROCEDURALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin  // main initial

    #100ns;

    clk <= '0;
    arst_n <= '0;

    // TODO SATARMATA REMOVE

    case (test_name)
      "b0"   : bootaddr <= 'h20000000;
      "b1"   : bootaddr <= 'h20000100;
      "b2"   : bootaddr <= 'h20000200;
      default: bootaddr <= 'h20000000;
    endcase

    #100ns;

    arst_n <= '1;

    #100ns;

    fork
      forever begin
        clk <= '1;
        #5ns;
        clk <= '0;
        #5ns;
      end
    join_none

    #100ns @(posedge clk);
    u_dut.exe_task_ready <= '1;  // TODO REMOVE

    note_case(1);  // This is a PASS
    // note_case(0);  // And this is a FAIL

    #1us;

    $finish;

  end

endmodule
