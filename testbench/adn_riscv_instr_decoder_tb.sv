/*
How to run the testbench:
  make simulate TOP=adn_riscv_instr_decoder_tb
  Options:
    TEST= <string> : name of the instruction you want to count; default: LUI
    COUNT=<#>      : number of testcases
    COV=1          : turn on the coverage report
    DEBUG=2        : prints the structs from model and rtl
    DEBUG=3        : prints each field regardless of PASS or FAIL case

| TEST CASE | DATE       | AUTHOR          | DESCRIPTION                                           |
|-----------|------------|-----------------|-------------------------------------------------------|
| TC_001    | 2026-12-13 | Reyad07 | Test case description goes here                               |
| TC_002    | 2026-12-13 | Reyad07 | Test case description goes here                               |

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-13 | Reyad07 | Initial version                                                |
| 1.0      | 2026-12-13 | Reyad07 | Stable release                                                 |

Author : Reyad07 (mreyad30207@gmail.com)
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

module adn_riscv_instr_decoder_tb;

  `TESTBENCH_SETUP

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  import adn_riscv_pkg::*;
  `include "adn_riscv_pkg.sv"
  `include "adn_riscv/typedef.svh"
  `include "vip/riscv_decode.sv"

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // LOCALPARAMS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // TYPEDEFS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  generic_addr_t            pc;
  generic_encoded_instr_t   encoded_instr; // Raw 32-bit instruction
  generic_decoded_instr_t   decoded_instr; // Decoded instruction structure

  decoded_t model_decoded;

  const rv_op_t mem_ops[$] = '{
    LB,
    LH,
    LW,
    LBU,
    LHU,
    SB,
    SH,
    SW,
    FENCE,
    LWU,
    LD,
    SD,
    FENCE_I,
    LR_W,
    SC_W,
    AMOSWAP_W,
    AMOADD_W,
    AMOXOR_W,
    AMOAND_W,
    AMOOR_W,
    AMOMIN_W,
    AMOMAX_W,
    AMOMINU_W,
    AMOMAXU_W,
    LR_D,
    SC_D,
    AMOSWAP_D,
    AMOADD_D,
    AMOXOR_D,
    AMOAND_D,
    AMOOR_D,
    AMOMIN_D,
    AMOMAX_D,
    AMOMINU_D,
    AMOMAXU_D,
    FLW,
    FSW,
    FLD,
    FSD
  };

  const rv_op_t block[$] = '{
    JAL,
    JALR,
    BEQ,
    BNE,
    BLT,
    BGE,
    BLTU,
    BGEU,
    ECALL,
    EBREAK
  };

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SIGNALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  logic found;         // Valid instruction detected

  bit   [63:0]   expected_reg_req;
  bit            mem_op;
  bit            blk;


  //////////////////////////////////////////////////////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  int hits [rv_op_t];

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
  adn_riscv_instr_decoder
  #(
      .EXT_64       (1),
      .EXT_ZIFENCEI (1),
      .EXT_ZICSR    (1),
      .EXT_M        (1),
      .EXT_A        (1),
      .EXT_F        (1),
      .EXT_D        (1),
      .addr_t          ( adn_riscv_pkg::generic_addr_t          ),
      .encoded_instr_t ( adn_riscv_pkg::generic_encoded_instr_t ),
      .decoded_instr_t ( adn_riscv_pkg::generic_decoded_instr_t )
  ) u_adn_riscv_instr_decoder(
      .pc_i            (pc            ),
      .encoded_instr_i (encoded_instr ), // Raw 32-bit instruction
      .decoded_instr_o (decoded_instr ), // Decoded instruction structure
      .found_o         (found         )  // Valid instruction detected
  );
  //////////////////////////////////////////////////////////////////////////////////////////////////
  // METHODS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  function automatic [63:0] func_reg_req(input decoded_t model);
    func_reg_req[model.rd]  = '1;
    func_reg_req[model.rs1] = '1;
    func_reg_req[model.rs2] = '1;
    func_reg_req[model.rs3] = '1;
  endfunction

  covergroup cov with function sample (
   input bit [5:0] reg_rd,
   input bit [5:0] reg_rs1,
   input bit [5:0] reg_rs2,
   input bit [5:0] reg_rs3,
   input bit [63:0] imm,
   input rv_op_t   oprtn
  );

    cp_op:coverpoint oprtn {
        //ignore_bins invalid = {INVALID_INSTRUCTION};  // comment out to reach 100%
    }

    cp_imm: coverpoint imm {
      // Shared zero & all-ones (-1)
      bins zero          = {64'd0};
      bins minus_one     = {64'hFFFF_FFFF_FFFF_FFFF};

      // Small unsigned formats: IMMT (2-bit), IMMR (3-bit), IMMA (6-bit)
      bins imm_2bit      = {[64'h1  : 64'h3]};
      bins imm_3bit      = {[64'h4  : 64'h7]};
      bins imm_6bit      = {[64'h8  : 64'h3F]};

      // 12-bit signed: IMMI, IMMS (-2048 .. +2047)
      bins imm12_pos     = {[64'h40 : 64'h7FF]};
      bins imm12_neg     = {[64'hFFFF_FFFF_FFFF_F800 : 64'hFFFF_FFFF_FFFF_FFFE]};

      // 13-bit signed branch offset: IMMB (-4096 .. +4094, bit[0] == 0)
      bins immB_pos      = {[64'h800 : 64'hFFE]};
      bins immB_neg      = {[64'hFFFF_FFFF_FFFF_F000 : 64'hFFFF_FFFF_FFFF_F7FE]};

      // 17-bit unsigned CSR + zimm: IMMC (0 .. 0x1_FFFF)
      bins immC_17bit    = {[64'h1000 : 64'h1_FFFF]};

      // 21-bit signed jump offset: IMMJ (-1MB .. +1MB-2, bit[0] == 0)
      bins immJ_pos      = {[64'h2_0000 : 64'h000F_FFFE]};
      bins immJ_neg      = {[64'hFFFF_FFFF_FFF0_0000 : 64'hFFFF_FFFF_FFFF_EFFE]};

      // 32-bit signed upper-20: IMMU (bits[11:0] == 0, sign-extended from bit[31])
      bins immU_pos      = {[64'h0010_0000 : 64'h7FFF_F000]};
      bins immU_neg      = {[64'hFFFF_FFFF_8000_0000 : 64'hFFFF_FFFF_FFE0_0000]};

      // Catch-all for illegal sign-extensions or malformed upper bits
      bins unexpected    = default;
    }

    // Alignment & Sign-Extension Sanity Check (Catches wiring bugs in IMMB/IMMJ/IMMU)
    cp_imm_align: coverpoint {imm[63], imm[11:0]} {
      // IMMU positive (low 12 bits 0)
      bins pos_aligned_4k  = {13'b0_0000_0000_0000};
      // IMMU negative (low 12 bits 0)
      bins neg_aligned_4k  = {13'b1_0000_0000_0000};
      // IMMB / IMMJ positive (bit 0 == 0)
      wildcard bins pos_even        = {13'b0_????_????_???0};
      // IMMB / IMMJ negative (bit 0 == 0)
      wildcard bins neg_even        = {13'b1_????_????_???0};
      // IMMI / IMMS / IMMA / IMMC / IMMR / IMMT positive
      wildcard bins pos_odd         = {13'b0_????_????_???1};
      // IMMI / IMMS negative
      wildcard bins neg_odd         = {13'b1_????_????_???1};
    }

   coverpoint reg_rd {
       bins rd [] =  {[0:31]};
   }

   coverpoint reg_rs1 {
       bins rs1 [] = {[0:31]};
   }

   coverpoint reg_rs2 {
       bins rs2 [] = {[0:31]};
   }

   coverpoint reg_rs3 {
       bins rs3 [] = {[0:31]};
   }

  endgroup

  cov cov_inst;
  //////////////////////////////////////////////////////////////////////////////////////////////////
  // SEQUENTIALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // PROCEDURALS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  initial begin
    $dumpfile ("adn_riscv_instr_decoder.vcd");
    $dumpvars;
  end

  initial begin  // main initial

    automatic int instr_cnt = '0;
    cov_inst = new();

    `TEST = "LUI";

    pc = $urandom;

    $display("\nPC: 0x%0h", pc);
    $display("--------------------------------\n");

    repeat(`COUNT) begin

      encoded_instr = gen_random($urandom,5,5); // equally weighted for randomization

      model_decoded = decode(encoded_instr);
      #10;

      hits[model_decoded.func]++;

      // COVERAGE:
      cov_inst.sample(decoded_instr.rd, decoded_instr.rs1, decoded_instr.rs2, decoded_instr.rs3,
                    decoded_instr.imm, decoded_instr.op);

      // Model Data Matching
      expected_reg_req = func_reg_req(model_decoded);
      if(model_decoded.func inside {mem_ops}) begin
        mem_op = 1'b1;
      end
      else mem_op = 1'b0;
      if(model_decoded.func inside {block}) blk = 1'b1;
      else blk = 1'b0;

      // Only print the fields if the DEBUG flag is set to 2
      if (`DEBUG == 2) begin
        $display("-                     DEUBG                          -\n");
        $display("encoded_instr: 0b%0b",encoded_instr);

        if ( decoded_instr.op !== INVALID_INSTRUCTION) begin
          $display("->           MODEL\t\t\t\t\t RTL");
          $display("Instruction:  %s\t\t\t\t\t %s"     ,
                    model_decoded.func.name(),  decoded_instr.op.name());
          $display("Immediate:    %0d\t\t\t\t\t%0d"    ,
                    model_decoded.imm,          decoded_instr.imm);
          $display("rd:          x%0d\t\t\t\t\tx%0d"   ,
                    model_decoded.rd,           decoded_instr.rd);
          $display("rs1:         x%0d\t\t\t\t\tx%0d"   ,
                    model_decoded.rs1,          decoded_instr.rs1);
          $display("rs2:         x%0d\t\t\t\t\tx%0d"   ,
                    model_decoded.rs2,          decoded_instr.rs2);
          $display("rs3:         x%0d\t\t\t\t\tx%0d"   ,
                    model_decoded.rs3,          decoded_instr.rs3);
          $display("Reg_reqs:   0b%0b\t\t\t\t\t0b%0b"  ,
                    expected_reg_req,           decoded_instr.reg_reqs);
          $display("mem_op:     0b%0b\t\t\t\t\t0b%0b"  ,
                    mem_op,                     decoded_instr.mem_op);
          $display("blocking:   0b%0b\t\t\t\t\t0b%0b\n",
                    blk, decoded_instr.blocking);
        end
        else begin
          $display("Instruction: Model: %s\t RTL: %s",
                      model_decoded.func.name(), decoded_instr.op.name());
        end
        $display("------------------- DEUBG DONE -----------------------\n");
      end

      // Instruction Counter //////////////////////////////
      if (decoded_instr.op.name() == `TEST) instr_cnt++;
      ///////////////////////////////////////////////////

      `NOTE_CASE(model_decoded.func == decoded_instr.op, 3, ("\nFUNC: model: %s <----------> RTL: %s",
                  model_decoded.func.name(), decoded_instr.op.name()))

      if (decoded_instr.op !== INVALID_INSTRUCTION) begin

        `NOTE_CASE(model_decoded.imm == decoded_instr.imm, 3, (
                   "\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL\n",encoded_instr,
                   "\timm:  'd%0d\t\t\t'd%0d\n",model_decoded.imm, decoded_instr.imm,
                   "\tFUNC:  %s\t\t\t\t%s\n",model_decoded.func.name(), decoded_instr.op.name()))

        `NOTE_CASE(model_decoded.rd === decoded_instr.rd, 3, (
                   "\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL\n",encoded_instr,
                   "\tFUNC:  %s\t\t\t\t%s\n",model_decoded.func.name(), decoded_instr.op.name(),
                   "\tRD:  \tx%0d\t\t\t\tx%0d\n",model_decoded.rd, decoded_instr.rd))

        `NOTE_CASE(model_decoded.rs1 === decoded_instr.rs1, 3, (
                   "\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL\n",encoded_instr,
                   "\tFUNC:  %s\t\t\t\t%s\n",model_decoded.func.name(), decoded_instr.op.name(),
                   "\tRS1: \tx%0d\t\t\t\t x%0d\n",model_decoded.rs1, decoded_instr.rs1))

        `NOTE_CASE(model_decoded.rs2 === decoded_instr.rs2, 3, (
                   "\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL\n",encoded_instr,
                   "\tFUNC:  %s\t\t\t\t%s\n",model_decoded.func.name(), decoded_instr.op.name(),
                   "\tRS2: \tx%0d\t\t\t\t x%0d\n",model_decoded.rs2, decoded_instr.rs2))

        `NOTE_CASE(model_decoded.rs3 === decoded_instr.rs3, 3, (
                   "\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL\n",encoded_instr,
                   "\tFUNC:  %s\t\t\t\t%s\n",model_decoded.func.name(), decoded_instr.op.name(),
                   "\tRS3: \tx%0d\t\t\t\t x%0d\n",model_decoded.rs3, decoded_instr.rs3))

        `NOTE_CASE(mem_op === decoded_instr.mem_op, 3, (
                   "\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL\n",encoded_instr,
                   "\tFUNC:  %s\t\t\t\t%s\n",model_decoded.func.name(), decoded_instr.op.name(),
                   "mem_op:  0b%0b\t\t\t\t\t0b%0b\n", mem_op,           decoded_instr.mem_op))

        `NOTE_CASE(blk === decoded_instr.blocking, 3, (
                   "\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL\n",encoded_instr,
                   "\tFUNC:  %s\t\t\t\t%s\n",model_decoded.func.name(), decoded_instr.op.name(),
                   "block :  0b%0b\t\t\t\t\t0b%0b\n", blk,              decoded_instr.blocking))

        `NOTE_CASE(pc == decoded_instr.pc, 3, ("PC: TB: 0x%0h\t\tRTL: 0x%0h", pc, decoded_instr.pc))
      end

    end

    $display("Number of %s = %0d",`TEST, instr_cnt);
    $display("+---------------------+-------+");
    $display("| Instruction         | Count |");
    $display("+---------------------+-------+");

    foreach (hits[i]) begin
      $display("| %-19s : %0d\033[31G |",i.name,hits[i]);
    end

    $display("+---------------------+--------+");

    $display("\n\n");

    $display("All instructions List:");
    $display("+---------------------+-------+");
    $display("| Instruction         | Count |");
    $display("+---------------------+-------+");
    begin
      automatic rv_op_t i = i.first();
      do begin
        $display("| %-19s : %0d\033[31G|",i.name,hits[i]);
        i = i.next();
      end while (i != i.first());
    end
    $display("+---------------------+-------+");

    //////////////
    // COVERAGE //
    //////////////

    $display("+-----------------------------------------------------------------+" );
    $display("|                        COVERAGE SUMMARY                         |" );
    $display("+-----------------------------------------------------------------+" );
    $display("|  rd      : %6.2f%% \033[67G|", cov_inst.reg_rd.get_inst_coverage() );
    $display("|  rs1     : %6.2f%%\033[67G|",  cov_inst.reg_rs1.get_inst_coverage());
    $display("|  rs2     : %6.2f%%\033[67G|",  cov_inst.reg_rs2.get_inst_coverage());
    $display("|  rs3     : %6.2f%% \033[67G|", cov_inst.reg_rs3.get_inst_coverage());
    $display("|  oprtn   : %6.2f%% \033[67G|", cov_inst.cp_op.get_inst_coverage()  );
    $display("|  imm     : %6.2f%% \033[67G|", cov_inst.cp_imm.get_inst_coverage() );
    $display("+-----------------------------------------------------------------+" );
    $display("|   Total     : %6.2f%% \033[67G|", cov_inst.get_coverage()          );
    $display("+-----------------------------------------------------------------+" );

    $display("+-----------------------------------------------------------------+");
    $display("|                         SIMULATION END                          |");
    $display("+-----------------------------------------------------------------+");
    $display("| Runtime Options Used:                                           |");
    $display("|   COUNT     : %0d                                       \033[67G|", `COUNT);
    $display("|   DEBUG     : %0d                                       \033[67G|", `DEBUG);
    $display("+-----------------------------------------------------------------+");

    $finish;

  end

  initial begin
    $display("+-------------------------------------------------------------------------------+");
    $display("|                     INSTRUCTION DECODER TB                                    |");
    $display("+-------------------------------------------------------------------------------+");
    $display("| Options:                                                                      |");
    $display("|   TEST= <string> : name of the instruction you want to count; default: LUI    |");
    $display("|   COUNT=<#>      : number of testcases                                        |");
    $display("|   COV=1          : turn on the coverage report                                |");
    $display("|   DEBUG=2        : prints the structs from model and rtl                      |");
    $display("|   DEBUG=3        : prints each field regardless of PASS or FAIL case          |");
    $display("+-------------------------------------------------------------------------------+");
  end

endmodule
