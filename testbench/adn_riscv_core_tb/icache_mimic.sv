int mem[longint];

always @(icache_addr_i) icache_data_o = mem[icache_addr_i];

always_ff @(posedge clk_i or negedge arst_ni) begin
  if (~arst_ni) begin
    icache_gnt_o <= '0;
  end else begin
    icache_gnt_o <= $urandom_range(0, icache_req_i);
  end
end

///////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////// UNCOVERED ////////////////////////////////////////////
// ADDIW ADDW AMOADD_D AMOADD_W AMOAND_D AMOAND_W AMOMAX_D AMOMAX_W AMOMAXU_D AMOMAXU_W AMOMIN_D  //
// AMOMIN_W AMOMINU_D AMOMINU_W AMOOR_D AMOOR_W AMOSWAP_D AMOSWAP_W AMOXOR_D AMOXOR_W CSRRC CSRRS //
// CSRRSI CSRRW CSRRWI DIV DIVUW DIVW EBREAK FADD_D FADD_S FCLASS_D FCLASS_S FCVT_D_L FCVT_D_LU   //
// FCVT_D_S FCVT_D_W FCVT_D_WU FCVT_L_D FCVT_L_S FCVT_LU_D FCVT_LU_S FCVT_S_D FCVT_S_L FCVT_S_LU  //
// FCVT_S_W FCVT_S_WU FCVT_W_D FCVT_W_S FCVT_WU_D FCVT_WU_S FDIV_D FDIV_S FENCE FENCE_I FEQ_D     //
// FEQ_S FLD FLE_D FLE_S FLT_D FLT_S FMADD_D FMADD_S FMAX_D FMAX_S FMIN_D FMIN_S FMSUB_D FMSUB_S  //
// FMUL_D FMUL_S FMV_D_X FMV_W_X FMV_X_D FMV_X_W FNMADD_D FNMADD_S FNMSUB_D FNMSUB_S FSD FSGNJ_D  //
// FSGNJ_S FSGNJN_D FSGNJN_S FSGNJX_D FSGNJX_S FSQRT_D FSQRT_S FSUB_D FSUB_S FSW LB LD LH LHU     //
// LR_D LR_W LWU MULHSU MULW REM REMUW REMW SC_D SC_W SD SH SLLIW SLLW SLT SLTI SRA SRAIW SRAW    //
// SRLIW SRLW SUBW XOR XORI                                                                       //
///////////////////////////////////////////// UNCOVERED ////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////

initial begin

  mem['h20000000] = 'h00020037;  //  lui x0 0x20
  mem['h20000004] = 'h000010B7;  //  lui x1 0x1
  mem['h20000008] = 'h00002137;  //  lui x2 0x2
  mem['h2000000C] = 'h000031B7;  //  lui x3 0x3
  mem['h20000010] = 'h00004237;  //  lui x4 0x4
  mem['h20000014] = 'h000052B7;  //  lui x5 0x5
  mem['h20000018] = 'h00006337;  //  lui x6 0x6
  mem['h2000001C] = 'h000073B7;  //  lui x7 0x7
  mem['h20000020] = 'h00008437;  //  lui x8 0x8
  mem['h20000024] = 'h000094B7;  //  lui x9 0x9
  mem['h20000028] = 'h0000A537;  //  lui x10 0xa
  mem['h2000002C] = 'h0000B5B7;  //  lui x11 0xb
  mem['h20000030] = 'h0000C637;  //  lui x12 0xc
  mem['h20000034] = 'h0000D6B7;  //  lui x13 0xd
  mem['h20000038] = 'h0000E737;  //  lui x14 0xe
  mem['h2000003C] = 'h0000F7B7;  //  lui x15 0xf
  mem['h20000040] = 'h00010837;  //  lui x16 0x10
  mem['h20000044] = 'h000118B7;  //  lui x17 0x11
  mem['h20000048] = 'h00012937;  //  lui x18 0x12
  mem['h2000004C] = 'h000139B7;  //  lui x19 0x13
  mem['h20000050] = 'h00014A37;  //  lui x20 0x14
  mem['h20000054] = 'h00015AB7;  //  lui x21 0x15
  mem['h20000058] = 'h00016B37;  //  lui x22 0x16
  mem['h2000005C] = 'h00017BB7;  //  lui x23 0x17
  mem['h20000060] = 'h00018C37;  //  lui x24 0x18
  mem['h20000064] = 'h00019CB7;  //  lui x25 0x19
  mem['h20000068] = 'h0001AD37;  //  lui x26 0x1a
  mem['h2000006C] = 'h0001BDB7;  //  lui x27 0x1b
  mem['h20000070] = 'h0001CE37;  //  lui x28 0x1c
  mem['h20000074] = 'h0001DEB7;  //  lui x29 0x1d
  mem['h20000078] = 'h0001EF37;  //  lui x30 0x1e
  mem['h2000007C] = 'h0001FFB7;  //  lui x31 0x1f

  mem['h20000100] = 'h00001017;  //  auipc x0 0x1
  mem['h20000104] = 'h00001097;  //  auipc x1 0x1
  mem['h20000108] = 'h00001117;  //  auipc x2 0x1
  mem['h2000010C] = 'h00001197;  //  auipc x3 0x1
  mem['h20000110] = 'h00001217;  //  auipc x4 0x1
  mem['h20000114] = 'h00001297;  //  auipc x5 0x1
  mem['h20000118] = 'h00001317;  //  auipc x6 0x1
  mem['h2000011C] = 'h00001397;  //  auipc x7 0x1
  mem['h20000120] = 'h00001417;  //  auipc x8 0x1
  mem['h20000124] = 'h00001497;  //  auipc x9 0x1
  mem['h20000128] = 'h00001517;  //  auipc x10 0x1
  mem['h2000012C] = 'h00001597;  //  auipc x11 0x1
  mem['h20000130] = 'h00001617;  //  auipc x12 0x1
  mem['h20000134] = 'h00001697;  //  auipc x13 0x1
  mem['h20000138] = 'h00001717;  //  auipc x14 0x1
  mem['h2000013C] = 'h00001797;  //  auipc x15 0x1
  mem['h20000140] = 'h00001817;  //  auipc x16 0x1
  mem['h20000144] = 'h00001897;  //  auipc x17 0x1
  mem['h20000148] = 'h00001917;  //  auipc x18 0x1
  mem['h2000014C] = 'h00001997;  //  auipc x19 0x1
  mem['h20000150] = 'h00001A17;  //  auipc x20 0x1
  mem['h20000154] = 'h00001A97;  //  auipc x21 0x1
  mem['h20000158] = 'h00001B17;  //  auipc x22 0x1
  mem['h2000015C] = 'h00001B97;  //  auipc x23 0x1
  mem['h20000160] = 'h00001C17;  //  auipc x24 0x1
  mem['h20000164] = 'h00001C97;  //  auipc x25 0x1
  mem['h20000168] = 'h00001D17;  //  auipc x26 0x1
  mem['h2000016C] = 'h00001D97;  //  auipc x27 0x1
  mem['h20000170] = 'h00001E17;  //  auipc x28 0x1
  mem['h20000174] = 'h00001E97;  //  auipc x29 0x1
  mem['h20000178] = 'h00001F17;  //  auipc x30 0x1
  mem['h2000017C] = 'h00001F97;  //  auipc x31 0x1

  mem['h20000200] = 'h001F8013;  //  addi x0 x31 1
  mem['h20000204] = 'h00100093;  //  addi x1 x0 1
  mem['h20000208] = 'h00108113;  //  addi x2 x1 1
  mem['h2000020C] = 'h00110193;  //  addi x3 x2 1
  mem['h20000210] = 'h00118213;  //  addi x4 x3 1
  mem['h20000214] = 'h00120293;  //  addi x5 x4 1
  mem['h20000218] = 'h00128313;  //  addi x6 x5 1
  mem['h2000021C] = 'h00130393;  //  addi x7 x6 1
  mem['h20000220] = 'h00138413;  //  addi x8 x7 1
  mem['h20000224] = 'h00140493;  //  addi x9 x8 1
  mem['h20000228] = 'h00148513;  //  addi x10 x9 1
  mem['h2000022C] = 'h00150593;  //  addi x11 x10 1
  mem['h20000230] = 'h00158613;  //  addi x12 x11 1
  mem['h20000234] = 'h00160693;  //  addi x13 x12 1
  mem['h20000238] = 'h00168713;  //  addi x14 x13 1
  mem['h2000023C] = 'h00170793;  //  addi x15 x14 1
  mem['h20000240] = 'h00178813;  //  addi x16 x15 1
  mem['h20000244] = 'h00180893;  //  addi x17 x16 1
  mem['h20000248] = 'h00188913;  //  addi x18 x17 1
  mem['h2000024C] = 'h00190993;  //  addi x19 x18 1
  mem['h20000250] = 'h00198A13;  //  addi x20 x19 1
  mem['h20000254] = 'h001A0A93;  //  addi x21 x20 1
  mem['h20000258] = 'h001A8B13;  //  addi x22 x21 1
  mem['h2000025C] = 'h001B0B93;  //  addi x23 x22 1
  mem['h20000260] = 'h001B8C13;  //  addi x24 x23 1
  mem['h20000264] = 'h001C0C93;  //  addi x25 x24 1
  mem['h20000268] = 'h001C8D13;  //  addi x26 x25 1
  mem['h2000026C] = 'h001D0D93;  //  addi x27 x26 1
  mem['h20000270] = 'h001D8E13;  //  addi x28 x27 1
  mem['h20000274] = 'h001E0E93;  //  addi x29 x28 1
  mem['h20000278] = 'h001E8F13;  //  addi x30 x29 1
  mem['h2000027C] = 'h001F0F93;  //  addi x31 x30 1

end
