/*

| TEST CASE | DATE       | AUTHOR          | DESCRIPTION                                           |
|-----------|------------|-----------------|-------------------------------------------------------|  
| TC_001    | 2026-12-13 | Reyad07 | Test case description goes here                       |
| TC_002    | 2026-12-13 | Reyad07 | Test case description goes here                       |

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-13 | Reyad07 | Initial version                                        |
| 1.0      | 2026-12-13 | Reyad07 | Stable release                                         |

Author : Reyad07 (mreyad30207@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

module adn_riscv_instr_decoder_tb;

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // IMPORTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  // bring in the testbench essentials functions and macros
  `include "vip/adn_common_tb_headers.sv"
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

  longint unsigned inval_instr_count;       // how many invalid instructions detected   

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // INTERFACES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // CLASSES
  //////////////////////////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////////////////////////
  // ASSIGNMENTS
  //////////////////////////////////////////////////////////////////////////////////////////////////

  assign imma   = encoded_instr[25:20];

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
        ignore_bins invalid = {INVALID_INSTRUCTION};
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
      bins pos_aligned_4k  = {13'b0_0000_0000_0000}; // IMMU positive (low 12 bits 0)
      bins neg_aligned_4k  = {13'b1_0000_0000_0000}; // IMMU negative (low 12 bits 0)
      wildcard bins pos_even        = {13'b0_????_????_???0}; // IMMB / IMMJ positive (bit 0 == 0)
      wildcard bins neg_even        = {13'b1_????_????_???0}; // IMMB / IMMJ negative (bit 0 == 0)
      wildcard bins pos_odd         = {13'b0_????_????_???1}; // IMMI / IMMS / IMMA / IMMC / IMMR / IMMT positive
      wildcard bins neg_odd         = {13'b1_????_????_???1}; // IMMI / IMMS negative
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
   //pc = $random;
   pc               = 32'h4000_0000;
   $display("\nPC: 0x%0h", pc);
   $display("===================================\n");

   //while (cov_inst.get_coverage() < 90.00) begin
   while (cov_inst.cp_op.get_inst_coverage() < 60.00) begin
   //repeat(test_count) begin

    encoded_instr = gen_random($urandom,5,5);

    //encoded_instr = 32'b10101110101110100101011101111;
    model_decoded = decode(encoded_instr);
    #10;

    // COVERAGE:
    cov_inst.sample(decoded_instr.rd, decoded_instr.rs1, decoded_instr.rs2, decoded_instr.rs3, decoded_instr.imm, decoded_instr.op);

    expected_reg_req = func_reg_req(model_decoded);
    if(model_decoded.func inside {mem_ops}) begin
        mem_op = 1'b1; 
    end
    else mem_op = 1'b0;

    if(model_decoded.func inside {block}) blk = 1'b1; 
    else blk = 1'b0;

    if (debug) begin
     $display("-                     DEUBG                          -\n");
     $display("encoded_instr: 0b%0b",encoded_instr);

     if ( decoded_instr.op !== INVALID_INSTRUCTION) begin
        $display("->           MODEL\t\t\t\t\t RTL");
        $display("Instruction:  %s\t\t\t\t\t %s"    ,   model_decoded.func.name(),  decoded_instr.op.name());
        $display("Immediate:    %0d\t\t\t\t\t%0d"   ,   model_decoded.imm,          decoded_instr.imm);
        $display("rd:          x%0d\t\t\t\t\tx%0d"  ,   model_decoded.rd,           decoded_instr.rd);
        $display("rs1:         x%0d\t\t\t\t\tx%0d"  ,   model_decoded.rs1,          decoded_instr.rs1);
        $display("rs2:         x%0d\t\t\t\t\tx%0d"  ,   model_decoded.rs2,          decoded_instr.rs2);
        $display("rs3:         x%0d\t\t\t\t\tx%0d"  ,   model_decoded.rs3,          decoded_instr.rs3);
        $display("Reg_reqs:   0b%0b\t\t\t\t\t0b%0b" ,   expected_reg_req,           decoded_instr.reg_reqs);
        $display("mem_op:     0b%0b\t\t\t\t\t0b%0b" ,   mem_op,                     decoded_instr.mem_op);
        $display("blocking:   0b%0b\t\t\t\t\t0b%0b\n",  blk, decoded_instr.blocking);
     end
     else begin
        $display("Instruction: Model: %s\t RTL: %s",model_decoded.func.name(), decoded_instr.op.name());
        inval_instr_count++;
     end
     $display("INVALID instructions: %0d/%0d\n", inval_instr_count,test_count);
     $display("------------------- DEUBG DONE -----------------------\n");
    end

    // Instruction Counter //////////////////////////////
    //if (decoded_instr.op == FMADD_S) instr_cnt++; //////////
    instr_cnt++;
    ///////////////////////////////////////////////////

    assert (model_decoded.func == decoded_instr.op) else $display("FUNC: model: %s <:::::::::::> RTL: %s",model_decoded.func.name(), decoded_instr.op.name());
    note_case(model_decoded.func == decoded_instr.op);

    if (decoded_instr.op !== INVALID_INSTRUCTION) begin

        assert (model_decoded.imm == decoded_instr.imm) 
        else begin 
            $display("\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL",encoded_instr);
            $display("\timm:  'd%0d\t\t\t'd%0d",model_decoded.imm, decoded_instr.imm);
            $display("\tFUNC:  %s\t\t\t\t%s",model_decoded.func.name(), decoded_instr.op.name());
        end
        note_case(model_decoded.imm == decoded_instr.imm);

        assert (model_decoded.rd === decoded_instr.rd) 
        else begin 
            $display("\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL",encoded_instr);
            $display("\tFUNC:  %s\t\t\t\t%s",model_decoded.func.name(), decoded_instr.op.name());
            $display("\tRD:  x%0d\t\t\t\tx%0d",model_decoded.rd, decoded_instr.rd);
        end
        note_case(model_decoded.rd == decoded_instr.rd);
        
        assert (model_decoded.rs1 === decoded_instr.rs1) 
        else begin 
            $display("\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL",encoded_instr);
            $display("\tFUNC:  %s\t\t\t\t%s",model_decoded.func.name(), decoded_instr.op.name());
            $display("\tRS1: x%0d\t\t\t\t x%0d",model_decoded.rs1, decoded_instr.rs1);
        end
        note_case(model_decoded.rs1 == decoded_instr.rs1);

        assert (model_decoded.rs2 === decoded_instr.rs2) 
        else begin 
            $display("\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL",encoded_instr);
            $display("\tFUNC:  %s\t\t\t\t%s",model_decoded.func.name(), decoded_instr.op.name());
            $display("\tRS2: x%0d\t\t\t\t x%0d",model_decoded.rs2, decoded_instr.rs2);
        end
        note_case(model_decoded.rs2 == decoded_instr.rs2);

        assert (model_decoded.rs3 === decoded_instr.rs3) 
        else begin 
            $display("\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL",encoded_instr);
            $display("\tFUNC:  %s\t\t\t\t%s",model_decoded.func.name(), decoded_instr.op.name());
            $display("\tRS3: x%0d\t\t\t\t x%0d",model_decoded.rs3, decoded_instr.rs3);
        end
        note_case(model_decoded.rs3 == decoded_instr.rs3);

        assert (mem_op === decoded_instr.mem_op) 
        else begin 
            $display("\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL",encoded_instr);
            $display("\tFUNC:  %s\t\t\t\t%s",model_decoded.func.name(), decoded_instr.op.name());
            $display("mem_op:  0b%0b\t\t\t\t\t0b%0b", mem_op,           decoded_instr.mem_op);
        end
        note_case(mem_op === decoded_instr.mem_op);

        assert ( blk === decoded_instr.blocking) 
        else begin 
            $display("\nEncoded_instr: 0b%0b\n\t\tmodel\t\t\t\t RTL",encoded_instr);
            $display("\tFUNC:  %s\t\t\t\t%s",model_decoded.func.name(), decoded_instr.op.name());
            $display("block :  0b%0b\t\t\t\t\t0b%0b", blk,              decoded_instr.blocking);
        end
        note_case( blk === decoded_instr.blocking);

        assert (pc  === decoded_instr.pc) 
        else 
            $display("PC: TB: 0x%0h\t\tRTL: 0x%0h", pc, decoded_instr.pc);
        note_case(pc == decoded_instr.pc);

    end

   end
    
    $display("instr_count = %0d",instr_cnt);

    //////////////
    // COVERAGE //
    //////////////

    $display("Coverage:\n\trd = %0.2f%%",cov_inst.reg_rd.get_inst_coverage());
    $display("\trs1= %0.2f%%",           cov_inst.reg_rs1.get_inst_coverage());
    $display("\trs2= %0.2f%%",           cov_inst.reg_rs2.get_inst_coverage());
    $display("\trs3= %0.2f%%",           cov_inst.reg_rs3.get_inst_coverage());
    $display("\toprtn= %0.2f%%",           cov_inst.cp_op.get_inst_coverage());
    $display("\t  imm= %0.2f%%",             cov_inst.cp_imm.get_inst_coverage());

    $display("\nTotal Coverage: %0.2f%%\n",           cov_inst.get_coverage());

    $finish;

  end


endmodule
