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

  longint                            sym             [string];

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

  // LOAD SYMBOL FILE
  function automatic void load_symbols(string filename);
    int file, r;
    string line;
    string key;
    int value;

    file = $fopen(filename, "r");
    if (file == 0) begin
      $fatal(1, " [FATAL] Could not open file %s", filename);
    end

    while (!$feof(
        file
    )) begin
      r = $fgets(line, file);
      if (r != 0) begin
        r = $sscanf(line, "%h %*s %s", value, key);
        if (r == 2) begin
          sym[key] = value;
        end
      end
    end
    if (`DEBUG) begin
      $display(" [DEBUG] Loaded symbols:");
      foreach (sym[key]) begin
        $display(" [DEBUG]   0x%08x %s", sym[key], key);
      end
    end
    $fclose(file);
  endfunction

  // LOAD PROGRAM
  task automatic load_program(string filename);
    automatic bit [7:0] bmem[int];
    bmem.delete();
    $readmemh(filename, bmem);
    foreach (bmem[i]) u_cache.write_8(i, bmem[i]);
  endtask

  task automatic wait_invalids(input int cnt = 64);
    int x = 0;
    while (x < cnt) begin
      x++;
      do @(posedge clk); while (u_dut.exe_task_valid !== 1 || u_dut.exe_task_ready !== 1);
      if (u_dut.exe_task.op != adn_riscv_pkg::INVALID_INSTRUCTION) x = 0;
    end
  endtask

  task automatic validate();

    // ========================================== REGFILE ==========================================
    for (int reg_idx = 0; reg_idx < 32; reg_idx++) begin

      // ------------------------------------------- GPR -------------------------------------------
      if (sym.exists($sformatf("_GPR_%02d", reg_idx))) begin
        logic [XLEN/8-1:0][7:0] exp_val;
        logic [XLEN/8-1:0][7:0] got_val;
        exp_val = '0;
        foreach (exp_val[byt_idx]) begin
          exp_val[byt_idx] = u_cache.read_8(sym[$sformatf("_GPR_%02d", reg_idx)] + byt_idx);
        end
        got_val = u_dut.u_regfile.regs[reg_idx];
        `NOTE_CASE(exp_val === got_val, 1, ("x%-2d Exp:0x%h Got:0x%h", reg_idx, exp_val, got_val))
      end

      // ------------------------------------------- FPR -------------------------------------------
      if (sym.exists($sformatf("_FPR_%02d", reg_idx))) begin
        logic [FLEN/8-1:0][7:0] exp_val;
        logic [FLEN/8-1:0][7:0] got_val;
        exp_val = '0;
        foreach (exp_val[byt_idx]) begin
          exp_val[byt_idx] = u_cache.read_8(sym[$sformatf("_FPR_%02d", reg_idx)] + byt_idx);
        end
        got_val = u_dut.u_regfile.regs[reg_idx+32];
        `NOTE_CASE(exp_val === got_val, 1, ("f%-2d Exp:0x%h Got:0x%h", reg_idx, exp_val, got_val))
      end
    end

    // ============================================ MEM ============================================
    if (sym.exists("_EXP_MEM_START") && sym.exists("_GOT_MEM_START")) begin
      int len;
      len = sym["_GOT_MEM_START"] - sym["_EXP_MEM_START"];
      for (int addr = sym["_EXP_MEM_START"]; addr < sym["_GOT_MEM_START"]; addr++) begin
        `NOTE_CASE(u_cache.read_8(addr) === u_cache.read_8(addr + len), 1,
                   ("src[0x%x]:0x%x dst[0x%x]:0x%x", addr, u_cache.read_8(addr
                   ), addr + len, u_cache.read_8(addr + len)))
      end
    end else if (sym.exists("_EXP_MEM_START") && sym.exists("_GOT_MEM_START"))
      $fatal(1, "Invalid memory checks configuration in assembly!");

  endtask

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PROCEDURALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin  // main initial

    load_symbols("prog.sym");
    load_program("prog.hex");

    #100ns;

    clk <= '0;
    arst_n <= '0;

    bootaddr <= sym["_start"];

    #100ns;

    arst_n <= '1;

    // SPIKE Preset
    for (int i = 32; i < 64; i++) u_dut.u_regfile.regs[i] = '1;
    u_dut.u_regfile.regs[10] = 'h0000000000000000;
    u_dut.u_regfile.regs[11] = 'h0000000000001020;
    u_dut.u_regfile.regs[5]  = sym["_start"];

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

    validate();

    $finish;

  end

endmodule
