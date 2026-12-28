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

/* verilog_format: off */
`define CORE     u_dut
`define REGFILE  `CORE.u_regfile
`define LAUNCHER `CORE.u_instr_launcher
/* verilog_format: on */

module adn_riscv_core_tb;

  `TESTBENCH_SETUP

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  `include "adn_common_pmi/typedef.svh"

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  localparam AW = 40;
  localparam DW = 64;

  localparam XLEN = 64;
  localparam FLEN = 64;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  `PMI_T(pmi, AW, DW)
  // local_pmi_req_t
  // local_pmi_rsp_t

  typedef struct packed {
    logic [AW-1:0] addr;
    logic [1:0] size;
    logic [DW-1:0] data;
  } mlogs_t;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  ////////////////////////////////////////////////
  // DUT SIGNALS
  ////////////////////////////////////////////////

  logic arst_n;
  logic clk;

  logic [AW-1:0] bootaddr;

  logic [AW-1:0] icache_addr;
  logic icache_req;

  logic [31:0] icache_data;
  logic icache_gnt;

  adn_riscv_pkg::sideband_t dcache_sideband;
  pmi_req_t dcache_pmi_req;
  pmi_rsp_t dcache_pmi_rsp;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  longint sym[string];

  logic [XLEN-1:0] xlogs[32][$];
  logic [FLEN-1:0] flogs[32][$];
  mlogs_t mlogs[$];

  int il_queue;
  int il_queue_max;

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
  ) `CORE(
      .arst_ni(arst_n),
      .clk_i  (clk),

      .bootaddr_i(bootaddr),

      .icache_addr_o(icache_addr),
      .icache_req_o (icache_req),

      .icache_data_i(icache_data),
      .icache_gnt_i (icache_gnt),

      .dcache_sideband_o(dcache_sideband),
      .dcache_pmi_req_o (dcache_pmi_req),
      .dcache_pmi_rsp_i (dcache_pmi_rsp));

  unified_cache_mem #(
      .pmi_req_t(pmi_req_t),
      .pmi_rsp_t(pmi_rsp_t),
      .ICACHE_DELAY_MIN(0),
      .ICACHE_DELAY_MAX(1),
      .DCACHE_LATENCY(12)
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

  `include "adn_riscv_core_tb/methods.sv"
  // function automatic void load_symbols(string filename);
  // task automatic load_program(string filename);
  // task automatic wait_invalids(input int cnt = 64);
  // task automatic load_refs();
  // function automatic logic [DW-1:0] lanes_to_mask(input logic [DW/8-1:0] strb);
  // function automatic longint get_commits();

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  always @(posedge `REGFILE.clk_i or negedge `REGFILE.arst_ni) begin
    logic [   5:0] dut_ridx;
    logic [DW-1:0] dut_data;
    logic [DW-1:0] ref_data;
    dut_ridx = `REGFILE.rd_addr_i[0];
    dut_data = `REGFILE.rd_data_i[0];
    if (`REGFILE.arst_ni && `REGFILE.rd_we_i[0] && (dut_ridx != 0)) begin
      if (dut_ridx < 32) ref_data = xlogs[dut_ridx].pop_front();
      else ref_data = flogs[dut_ridx%32].pop_front();
      `NOTE_CASE(dut_data === ref_data, 2,
                 ("REGFILE REG:%02d EXP:0x%016h GOT:0x%016h", dut_ridx, ref_data, dut_data))
    end
  end

  // MEMORY WRITE CHECKER ADDR SIZE DATA
  always @(posedge clk) begin
    mlogs_t            mlog;
    logic   [  AW-1:0] addr;
    int                size;
    logic   [  DW-1:0] data;
    logic   [DW/8-1:0] strb;

    if (arst_n && dcache_pmi_req.mreq && dcache_pmi_req.mwe && dcache_pmi_req.mstrb && dcache_pmi_rsp.mgnt) begin
      if (mlogs.size() == 0) begin
        `NOTE_CASE(0, 0, ("Unexpected write at 0x%0h", dcache_pmi_req.maddr))
      end else begin

        addr = dcache_pmi_req.maddr;
        strb = dcache_pmi_req.mstrb;
        data = dcache_pmi_req.mwdata;

        repeat (addr[$clog2(
            DW/8
        )-1:0]) begin
          strb = strb >> 1;
          data = data >> 8;
        end

        size = $clog2($countones(strb));

        case (size)
          0: data = {'0, data[7:0]};
          1: data = {'0, data[15:0]};
          2: data = {'0, data[31:0]};
          default: data = data;
        endcase

        mlog = mlogs.pop_front();
        `NOTE_CASE(addr === mlog.addr, 2, ("ADDR EXP:0x%0h GOT:0x%0h", mlog.addr, addr))
        `NOTE_CASE(size === mlog.size, 2, ("SIZE EXP:%0d GOT:%0d", mlog.size, size))
        `NOTE_CASE(data === mlog.data, 2, ("DATA EXP:0x%0h GOT:0x%0h", mlog.data, data))

      end
    end
  end

  always_ff @(posedge `LAUNCHER.clk_i or negedge `LAUNCHER.arst_ni) begin
    if (`LAUNCHER.arst_ni) begin
      automatic int x;
      foreach (`LAUNCHER.pl_outs_valid[i]) x += `LAUNCHER.pl_outs_valid[i];
      il_queue = x;
      if (x > il_queue_max) il_queue_max = x;
    end
  end

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PROCEDURALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin  // main initial

    load_symbols("prog.sym");
    load_program("prog.hex");
    load_refs();

    fork
      begin
        longint total;
        longint remaining;

        total = get_commits();
        $timeformat(-6, 2, "us");

        while ($realtime < 100ms) begin
          automatic string remaining_words;
          remaining = get_commits();
          $sformat(remaining_words, "%0d", (remaining));
          if (remaining > 1000) $sformat(remaining_words, "%0dK", (remaining / 1000));
          if (remaining > 1000000) $sformat(remaining_words, "%0dM", (remaining / 1000000));
          if (remaining > 1000000000) $sformat(remaining_words, "%0dG", (remaining / 1000000000));
          $display("     [%0t] C:%s Q:%0d     \033[1A\033[0G", $realtime, remaining_words,
                   il_queue);
          #200us;
        end

        `NOTE_CASE(0, 0, ("TESTTIME OUT"))
        $finish;
      end

      if (`DEBUG >= 3) begin
        forever begin
          @(posedge `CORE.clk_i);
          if (`CORE.exe_task_valid && `CORE.exe_task_ready) begin
            $display("\033[0;33mEXECUTING - PC:0x%h - INS:%s\033[0m", `CORE.exe_task.pc,
                     `CORE.exe_task.op.name);
          end
        end
      end

    join_none

    #100ns;

    clk <= '0;
    arst_n <= '0;

    bootaddr <= sym["_start"];

    #100ns;

    arst_n <= '1;

    // SPIKE Preset
    for (int i = 32; i < 64; i++) `REGFILE.regs[i] = '1;
    `REGFILE.regs[10] = 'h0000000000000000;
    `REGFILE.regs[11] = 'h0000000000001020;
    `REGFILE.regs[5]  = sym["_start"];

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

    wait_invalids(64);

    `NOTE_CASE(get_commits() == 0, 2, ("%0d remaining commits", get_commits()));

    $display("Maximum Instruction Queue Length: %0d", il_queue_max);

    $finish;

  end
endmodule
