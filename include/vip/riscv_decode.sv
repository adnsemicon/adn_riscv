`define IMMA    imm: {58'b0, code[25:20]}
`define IMMB    imm: {{51{code[31]}}, code[31], code[7], code[30:25], code[11:8], 1'b0}
`define IMMC    imm: {47'b0, code[19:15], code[31:20]}
`define IMMI    imm: {{52{code[31]}}, code[31:20]}
`define IMMJ    imm: {{43{code[31]}}, code[31], code[19:12], code[20], code[30:21], 1'b0}
`define IMMR    imm: {61'b0, code[14:12]}
`define IMMS    imm: {{52{code[31]}}, code[31:25], code[11:7]}
`define IMMT    imm: {62'b0, code[26:26], code[25:25]}
`define IMMU    imm: {{32{code[31]}},code[31:12], 12'b0}
`define FS3     rs3: {27'b1, code[31:27]}
`define FS2     rs2: {27'b1, code[24:20]}
`define FS1     rs1: {27'b1, code[19:15]}
`define FD      rd : {27'b1, code[11:7]}
`define RS2     rs2: {27'b0, code[24:20]}
`define RS1     rs1: {27'b0, code[19:15]}
`define RD      rd : {27'b0, code[11:7]}

typedef struct {
  adn_riscv_pkg::rv_op_t func;
  bit [63:0]  imm;
  bit [ 5:0]  rd;
  bit [ 5:0]  rs1;
  bit [ 5:0]  rs2;
  bit [ 5:0]  rs3;
} decoded_t;

function automatic decoded_t decode(input bit [31:0] code);
  unique casez (code)
    'b?????????????????????????0110111: return '{default: '0, func: adn_riscv_pkg::LUI,       `IMMU, `RD};
    'b?????????????????????????0010111: return '{default: '0, func: adn_riscv_pkg::AUIPC,     `IMMU, `RD};
    'b?????????????????????????1101111: return '{default: '0, func: adn_riscv_pkg::JAL,       `IMMJ, `RD};
    'b?????????????????000?????1100111: return '{default: '0, func: adn_riscv_pkg::JALR,      `IMMI, `RS1, `RD};
    'b?????????????????000?????1100011: return '{default: '0, func: adn_riscv_pkg::BEQ,       `IMMB, `RS2, `RS1};
    'b?????????????????001?????1100011: return '{default: '0, func: adn_riscv_pkg::BNE,       `IMMB, `RS2, `RS1};
    'b?????????????????100?????1100011: return '{default: '0, func: adn_riscv_pkg::BLT,       `IMMB, `RS2, `RS1};
    'b?????????????????101?????1100011: return '{default: '0, func: adn_riscv_pkg::BGE,       `IMMB, `RS2, `RS1};
    'b?????????????????110?????1100011: return '{default: '0, func: adn_riscv_pkg::BLTU,      `IMMB, `RS2, `RS1};
    'b?????????????????111?????1100011: return '{default: '0, func: adn_riscv_pkg::BGEU,      `IMMB, `RS2, `RS1};
    'b?????????????????000?????0000011: return '{default: '0, func: adn_riscv_pkg::LB,        `IMMI, `RS1, `RD};
    'b?????????????????001?????0000011: return '{default: '0, func: adn_riscv_pkg::LH,        `IMMI, `RS1, `RD};
    'b?????????????????010?????0000011: return '{default: '0, func: adn_riscv_pkg::LW,        `IMMI, `RS1, `RD};
    'b?????????????????100?????0000011: return '{default: '0, func: adn_riscv_pkg::LBU,       `IMMI, `RS1, `RD};
    'b?????????????????101?????0000011: return '{default: '0, func: adn_riscv_pkg::LHU,       `IMMI, `RS1, `RD};
    'b?????????????????000?????0100011: return '{default: '0, func: adn_riscv_pkg::SB,        `IMMS, `RS2, `RS1};
    'b?????????????????001?????0100011: return '{default: '0, func: adn_riscv_pkg::SH,        `IMMS, `RS2, `RS1};
    'b?????????????????010?????0100011: return '{default: '0, func: adn_riscv_pkg::SW,        `IMMS, `RS2, `RS1};
    'b?????????????????000?????0010011: return '{default: '0, func: adn_riscv_pkg::ADDI,      `IMMI, `RS1, `RD};
    'b?????????????????010?????0010011: return '{default: '0, func: adn_riscv_pkg::SLTI,      `IMMI, `RS1, `RD};
    'b?????????????????011?????0010011: return '{default: '0, func: adn_riscv_pkg::SLTIU,     `IMMI, `RS1, `RD};
    'b?????????????????100?????0010011: return '{default: '0, func: adn_riscv_pkg::XORI,      `IMMI, `RS1, `RD};
    'b?????????????????110?????0010011: return '{default: '0, func: adn_riscv_pkg::ORI,       `IMMI, `RS1, `RD};
    'b?????????????????111?????0010011: return '{default: '0, func: adn_riscv_pkg::ANDI,      `IMMI, `RS1, `RD};
    'b000000???????????001?????0010011: return '{default: '0, func: adn_riscv_pkg::SLLI,      `IMMA, `RS1, `RD};
    'b000000???????????101?????0010011: return '{default: '0, func: adn_riscv_pkg::SRLI,      `IMMA, `RS1, `RD};
    'b010000???????????101?????0010011: return '{default: '0, func: adn_riscv_pkg::SRAI,      `IMMA, `RS1, `RD};
    'b0000000??????????000?????0110011: return '{default: '0, func: adn_riscv_pkg::ADD,       `RS2, `RS1, `RD};
    'b0100000??????????000?????0110011: return '{default: '0, func: adn_riscv_pkg::SUB,       `RS2, `RS1, `RD};
    'b0000000??????????001?????0110011: return '{default: '0, func: adn_riscv_pkg::SLL,       `RS2, `RS1, `RD};
    'b0000000??????????010?????0110011: return '{default: '0, func: adn_riscv_pkg::SLT,       `RS2, `RS1, `RD};
    'b0000000??????????011?????0110011: return '{default: '0, func: adn_riscv_pkg::SLTU,      `RS2, `RS1, `RD};
    'b0000000??????????100?????0110011: return '{default: '0, func: adn_riscv_pkg::XOR,       `RS2, `RS1, `RD};
    'b0000000??????????101?????0110011: return '{default: '0, func: adn_riscv_pkg::SRL,       `RS2, `RS1, `RD};
    'b0100000??????????101?????0110011: return '{default: '0, func: adn_riscv_pkg::SRA,       `RS2, `RS1, `RD};
    'b0000000??????????110?????0110011: return '{default: '0, func: adn_riscv_pkg::OR,        `RS2, `RS1, `RD};
    'b0000000??????????111?????0110011: return '{default: '0, func: adn_riscv_pkg::AND,       `RS2, `RS1, `RD};
    'b?????????????????000?????0001111: return '{default: '0, func: adn_riscv_pkg::FENCE,     `IMMI,`RS1, `RD};
    'b00000000000000000000000001110011: return '{default: '0, func: adn_riscv_pkg::ECALL,     `IMMI};
    'b00000000000100000000000001110011: return '{default: '0, func: adn_riscv_pkg::EBREAK,    `IMMI};
    'b?????????????????110?????0000011: return '{default: '0, func: adn_riscv_pkg::LWU,       `IMMI, `RS1, `RD};
    'b?????????????????011?????0000011: return '{default: '0, func: adn_riscv_pkg::LD,        `IMMI, `RS1, `RD};
    'b?????????????????011?????0100011: return '{default: '0, func: adn_riscv_pkg::SD,        `IMMS, `RS2, `RS1};
    'b?????????????????000?????0011011: return '{default: '0, func: adn_riscv_pkg::ADDIW,     `IMMI, `RS1, `RD};
    'b0000000??????????001?????0011011: return '{default: '0, func: adn_riscv_pkg::SLLIW,     `IMMA, `RS1, `RD};
    'b0000000??????????101?????0011011: return '{default: '0, func: adn_riscv_pkg::SRLIW,     `IMMA, `RS1, `RD};
    'b0100000??????????101?????0011011: return '{default: '0, func: adn_riscv_pkg::SRAIW,     `IMMA, `RS1, `RD};
    'b0000000??????????000?????0111011: return '{default: '0, func: adn_riscv_pkg::ADDW,      `RS2, `RS1, `RD};
    'b0100000??????????000?????0111011: return '{default: '0, func: adn_riscv_pkg::SUBW,      `RS2, `RS1, `RD};
    'b0000000??????????001?????0111011: return '{default: '0, func: adn_riscv_pkg::SLLW,      `RS2, `RS1, `RD};
    'b0000000??????????101?????0111011: return '{default: '0, func: adn_riscv_pkg::SRLW,      `RS2, `RS1, `RD};
    'b0100000??????????101?????0111011: return '{default: '0, func: adn_riscv_pkg::SRAW,      `RS2, `RS1, `RD};
    'b?????????????????001?????0001111: return '{default: '0, func: adn_riscv_pkg::FENCE_I,   `IMMI, `RS1, `RD};
    'b?????????????????001?????1110011: return '{default: '0, func: adn_riscv_pkg::CSRRW,     `IMMI, `RS1, `RD};
    'b?????????????????010?????1110011: return '{default: '0, func: adn_riscv_pkg::CSRRS,     `IMMI, `RS1, `RD};
    'b?????????????????011?????1110011: return '{default: '0, func: adn_riscv_pkg::CSRRC,     `IMMI, `RS1, `RD};
    'b?????????????????101?????1110011: return '{default: '0, func: adn_riscv_pkg::CSRRWI,    `IMMC, `RD};
    'b?????????????????110?????1110011: return '{default: '0, func: adn_riscv_pkg::CSRRSI,    `IMMC, `RD};
    'b?????????????????111?????1110011: return '{default: '0, func: adn_riscv_pkg::CSRRCI,    `IMMC, `RD};
    'b0000001??????????000?????0110011: return '{default: '0, func: adn_riscv_pkg::MUL,       `RS2, `RS1, `RD};
    'b0000001??????????001?????0110011: return '{default: '0, func: adn_riscv_pkg::MULH,      `RS2, `RS1, `RD};
    'b0000001??????????010?????0110011: return '{default: '0, func: adn_riscv_pkg::MULHSU,    `RS2, `RS1, `RD};
    'b0000001??????????011?????0110011: return '{default: '0, func: adn_riscv_pkg::MULHU,     `RS2, `RS1, `RD};
    'b0000001??????????100?????0110011: return '{default: '0, func: adn_riscv_pkg::DIV,       `RS2, `RS1, `RD};
    'b0000001??????????101?????0110011: return '{default: '0, func: adn_riscv_pkg::DIVU,      `RS2, `RS1, `RD};
    'b0000001??????????110?????0110011: return '{default: '0, func: adn_riscv_pkg::REM,       `RS2, `RS1, `RD};
    'b0000001??????????111?????0110011: return '{default: '0, func: adn_riscv_pkg::REMU,      `RS2, `RS1, `RD};
    'b0000001??????????000?????0111011: return '{default: '0, func: adn_riscv_pkg::MULW,      `RS2, `RS1, `RD};
    'b0000001??????????100?????0111011: return '{default: '0, func: adn_riscv_pkg::DIVW,      `RS2, `RS1, `RD};
    'b0000001??????????101?????0111011: return '{default: '0, func: adn_riscv_pkg::DIVUW,     `RS2, `RS1, `RD};
    'b0000001??????????110?????0111011: return '{default: '0, func: adn_riscv_pkg::REMW,      `RS2, `RS1, `RD};
    'b0000001??????????111?????0111011: return '{default: '0, func: adn_riscv_pkg::REMUW,     `RS2, `RS1, `RD};
    'b00010??00000?????010?????0101111: return '{default: '0, func: adn_riscv_pkg::LR_W,      `IMMT, `RS1, `RD};
    'b00011????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::SC_W,      `IMMT, `RS2, `RS1, `RD};
    'b00001????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOSWAP_W, `IMMT, `RS2, `RS1, `RD};
    'b00000????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOADD_W,  `IMMT, `RS2, `RS1, `RD};
    'b00100????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOXOR_W,  `IMMT, `RS2, `RS1, `RD};
    'b01100????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOAND_W,  `IMMT, `RS2, `RS1, `RD};
    'b01000????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOOR_W,   `IMMT, `RS2, `RS1, `RD};
    'b10000????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMIN_W,  `IMMT, `RS2, `RS1, `RD};
    'b10100????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMAX_W,  `IMMT, `RS2, `RS1, `RD};
    'b11000????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMINU_W, `IMMT, `RS2, `RS1, `RD};
    'b11100????????????010?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMAXU_W, `IMMT, `RS2, `RS1, `RD};
    'b00010??00000?????011?????0101111: return '{default: '0, func: adn_riscv_pkg::LR_D,      `IMMT, `RS1, `RD};
    'b00011????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::SC_D,      `IMMT, `RS2, `RS1, `RD};
    'b00001????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOSWAP_D, `IMMT, `RS2, `RS1, `RD};
    'b00000????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOADD_D,  `IMMT, `RS2, `RS1, `RD};
    'b00100????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOXOR_D,  `IMMT, `RS2, `RS1, `RD};
    'b01100????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOAND_D,  `IMMT, `RS2, `RS1, `RD};
    'b01000????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOOR_D,   `IMMT, `RS2, `RS1, `RD};
    'b10000????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMIN_D,  `IMMT, `RS2, `RS1, `RD};
    'b10100????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMAX_D,  `IMMT, `RS2, `RS1, `RD};
    'b11000????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMINU_D, `IMMT, `RS2, `RS1, `RD};
    'b11100????????????011?????0101111: return '{default: '0, func: adn_riscv_pkg::AMOMAXU_D, `IMMT, `RS2, `RS1, `RD};
    'b?????????????????010?????0000111: return '{default: '0, func: adn_riscv_pkg::FLW,       `IMMI, `FD,  `RS1};
    'b?????????????????010?????0100111: return '{default: '0, func: adn_riscv_pkg::FSW,       `IMMS, `FS2, `RS1};
    'b?????00??????????????????1000011: return '{default: '0, func: adn_riscv_pkg::FMADD_S,   `IMMR, `FS3, `FS2, `FS1, `FD};
    'b?????00??????????????????1000111: return '{default: '0, func: adn_riscv_pkg::FMSUB_S,   `IMMR, `FS3, `FS2, `FS1, `FD};
    'b?????00??????????????????1001011: return '{default: '0, func: adn_riscv_pkg::FNMSUB_S,  `IMMR, `FS3, `FS2, `FS1, `FD};
    'b?????00??????????????????1001111: return '{default: '0, func: adn_riscv_pkg::FNMADD_S,  `IMMR, `FS3, `FS2, `FS1, `FD};
    'b0000000??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FADD_S,    `IMMR, `FS2, `FS1, `FD};
    'b0000100??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FSUB_S,    `IMMR, `FS2, `FS1, `FD};
    'b0001000??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FMUL_S,    `IMMR, `FS2, `FS1, `FD};
    'b0001100??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FDIV_S,    `IMMR, `FS2, `FS1, `FD};
    'b010110000000?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FSQRT_S,   `IMMR, `FS1, `FD};
    'b0010000??????????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FSGNJ_S,   `FS2, `FS1, `FD};
    'b0010000??????????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FSGNJN_S,  `FS2, `FS1, `FD};
    'b0010000??????????010?????1010011: return '{default: '0, func: adn_riscv_pkg::FSGNJX_S,  `FS2, `FS1, `FD};
    'b0010100??????????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FMIN_S,    `FS2, `FS1, `FD};
    'b0010100??????????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FMAX_S,    `FS2, `FS1, `FD};
    'b110000000000?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_W_S,  `IMMR, `FS1, `RD};
    'b110000000001?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_WU_S, `IMMR, `FS1, `RD};
    'b111000000000?????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FMV_X_W,   `FS1, `RD};
    'b1010000??????????010?????1010011: return '{default: '0, func: adn_riscv_pkg::FEQ_S,     `FS2, `FS1, `RD};
    'b1010000??????????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FLT_S,     `FS2, `FS1, `RD};
    'b1010000??????????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FLE_S,     `FS2, `FS1, `RD};
    'b111000000000?????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FCLASS_S,  `FS1, `RD};
    'b110100000000?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_S_W,  `IMMR, `FD,  `RS1};
    'b110100000001?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_S_WU, `IMMR, `FD,  `RS1};
    'b111100000000?????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FMV_W_X,   `FD,  `RS1};
    'b110000000010?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_L_S,  `IMMR, `FS1, `RD};
    'b110000000011?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_LU_S, `IMMR, `FS1, `RD};
    'b110100000010?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_S_L,  `IMMR, `FD,  `RS1};
    'b110100000011?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_S_LU, `IMMR, `FD,  `RS1};
    'b?????????????????011?????0000111: return '{default: '0, func: adn_riscv_pkg::FLD,       `IMMI, `FD,  `RS1};
    'b?????????????????011?????0100111: return '{default: '0, func: adn_riscv_pkg::FSD,       `IMMS, `FS2, `RS1};
    'b?????01??????????????????1000011: return '{default: '0, func: adn_riscv_pkg::FMADD_D,   `IMMR, `FS3, `FS2, `FS1, `FD};
    'b?????01??????????????????1000111: return '{default: '0, func: adn_riscv_pkg::FMSUB_D,   `IMMR, `FS3, `FS2, `FS1, `FD};
    'b?????01??????????????????1001011: return '{default: '0, func: adn_riscv_pkg::FNMSUB_D,  `IMMR, `FS3, `FS2, `FS1, `FD};
    'b?????01??????????????????1001111: return '{default: '0, func: adn_riscv_pkg::FNMADD_D,  `IMMR, `FS3, `FS2, `FS1, `FD};
    'b0000001??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FADD_D,    `IMMR, `FS2, `FS1, `FD};
    'b0000101??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FSUB_D,    `IMMR, `FS2, `FS1, `FD};
    'b0001001??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FMUL_D,    `IMMR, `FS2, `FS1, `FD};
    'b0001101??????????????????1010011: return '{default: '0, func: adn_riscv_pkg::FDIV_D,    `IMMR, `FS2, `FS1, `FD};
    'b010110100000?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FSQRT_D,   `IMMR, `FS1, `FD};
    'b0010001??????????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FSGNJ_D,   `FS2, `FS1, `FD};
    'b0010001??????????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FSGNJN_D,  `FS2, `FS1, `FD};
    'b0010001??????????010?????1010011: return '{default: '0, func: adn_riscv_pkg::FSGNJX_D,  `FS2, `FS1, `FD};
    'b0010101??????????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FMIN_D,    `FS2, `FS1, `FD};
    'b0010101??????????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FMAX_D,    `FS2, `FS1, `FD};
    'b010000000001?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_S_D,  `IMMR, `FS1, `FD};
    'b010000100000?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_D_S,  `IMMR, `FS1, `FD};
    'b1010001??????????010?????1010011: return '{default: '0, func: adn_riscv_pkg::FEQ_D,     `FS2, `FS1, `RD};
    'b1010001??????????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FLT_D,     `FS2, `FS1, `RD};
    'b1010001??????????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FLE_D,     `FS2, `FS1, `RD};
    'b111000100000?????001?????1010011: return '{default: '0, func: adn_riscv_pkg::FCLASS_D,  `FS1, `RD};
    'b110000100000?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_W_D,  `IMMR, `FS1, `RD};
    'b110000100001?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_WU_D, `IMMR, `FS1, `RD};
    'b110100100000?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_D_W,  `IMMR, `FD,  `RS1};
    'b110100100001?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_D_WU, `IMMR, `FD,  `RS1};
    'b110000100010?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_L_D,  `IMMR, `FS1, `RD};
    'b110000100011?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_LU_D, `IMMR, `FS1, `RD};
    'b111000100000?????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FMV_X_D,   `FS1, `RD};
    'b110100100010?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_D_L,  `IMMR, `FD,  `RS1};
    'b110100100011?????????????1010011: return '{default: '0, func: adn_riscv_pkg::FCVT_D_LU, `IMMR, `FD,  `RS1};
    'b111100100000?????000?????1010011: return '{default: '0, func: adn_riscv_pkg::FMV_D_X,   `FD,  `RS1};
    default: return '{default: '0, func: adn_riscv_pkg::INVALID_INSTRUCTION};
  endcase
endfunction

`undef IMMA
`undef IMMB
`undef IMMC
`undef IMMI
`undef IMMJ
`undef IMMR
`undef IMMS
`undef IMMT
`undef IMMU
`undef FS3
`undef FS2
`undef FS1
`undef FD
`undef RS2
`undef RS1
`undef RD

function automatic int gen_random (int code = $urandom, int x = 2, int f = 2);
  randcase
    x: return ((code | 'h00000037 ) & 'hFFFFFFB7); // LUI
    x: return ((code | 'h00000017 ) & 'hFFFFFF97); // AUIPC
    x: return ((code | 'h0000006F ) & 'hFFFFFFEF); // JAL
    x: return ((code | 'h00000067 ) & 'hFFFF8FE7); // JALR
    x: return ((code | 'h00000063 ) & 'hFFFF8FE3); // BEQ
    x: return ((code | 'h00001063 ) & 'hFFFF9FE3); // BNE
    x: return ((code | 'h00004063 ) & 'hFFFFCFE3); // BLT
    x: return ((code | 'h00005063 ) & 'hFFFFDFE3); // BGE
    x: return ((code | 'h00006063 ) & 'hFFFFEFE3); // BLTU
    x: return ((code | 'h00007063 ) & 'hFFFFFFE3); // BGEU
    x: return ((code | 'h00000003 ) & 'hFFFF8F83); // LB
    x: return ((code | 'h00001003 ) & 'hFFFF9F83); // LH
    x: return ((code | 'h00002003 ) & 'hFFFFAF83); // LW
    x: return ((code | 'h00004003 ) & 'hFFFFCF83); // LBU
    x: return ((code | 'h00005003 ) & 'hFFFFDF83); // LHU
    x: return ((code | 'h00000023 ) & 'hFFFF8FA3); // SB
    x: return ((code | 'h00001023 ) & 'hFFFF9FA3); // SH
    x: return ((code | 'h00002023 ) & 'hFFFFAFA3); // SW
    x: return ((code | 'h00000013 ) & 'hFFFF8F93); // ADDI
    x: return ((code | 'h00002013 ) & 'hFFFFAF93); // SLTI
    x: return ((code | 'h00003013 ) & 'hFFFFBF93); // SLTIU
    x: return ((code | 'h00004013 ) & 'hFFFFCF93); // XORI
    x: return ((code | 'h00006013 ) & 'hFFFFEF93); // ORI
    x: return ((code | 'h00007013 ) & 'hFFFFFF93); // ANDI
    x: return ((code | 'h00001013 ) & 'h03FF9F93); // SLLI
    x: return ((code | 'h00005013 ) & 'h03FFDF93); // SRLI
    x: return ((code | 'h40005013 ) & 'h43FFDF93); // SRAI
    x: return ((code | 'h00000033 ) & 'h01FF8FB3); // ADD
    x: return ((code | 'h40000033 ) & 'h41FF8FB3); // SUB
    x: return ((code | 'h00001033 ) & 'h01FF9FB3); // SLL
    x: return ((code | 'h00002033 ) & 'h01FFAFB3); // SLT
    x: return ((code | 'h00003033 ) & 'h01FFBFB3); // SLTU
    x: return ((code | 'h00004033 ) & 'h01FFCFB3); // XOR
    x: return ((code | 'h00005033 ) & 'h01FFDFB3); // SRL
    x: return ((code | 'h40005033 ) & 'h41FFDFB3); // SRA
    x: return ((code | 'h00006033 ) & 'h01FFEFB3); // OR
    x: return ((code | 'h00007033 ) & 'h01FFFFB3); // AND
    x: return ((code | 'h0000000F ) & 'hFFFF8F8F); // FENCE
    x: return ((code | 'h00000073 ) & 'h00000073); // ECALL
    x: return ((code | 'h00100073 ) & 'h00100073); // EBREAK
    x: return ((code | 'h00006003 ) & 'hFFFFEF83); // LWU
    x: return ((code | 'h00003003 ) & 'hFFFFBF83); // LD
    x: return ((code | 'h00003023 ) & 'hFFFFBFA3); // SD
    x: return ((code | 'h0000001B ) & 'hFFFF8F9B); // ADDIW
    x: return ((code | 'h0000101B ) & 'h01FF9F9B); // SLLIW
    x: return ((code | 'h0000501B ) & 'h01FFDF9B); // SRLIW
    x: return ((code | 'h4000501B ) & 'h41FFDF9B); // SRAIW
    x: return ((code | 'h0000003B ) & 'h01FF8FBB); // ADDW
    x: return ((code | 'h4000003B ) & 'h41FF8FBB); // SUBW
    x: return ((code | 'h0000103B ) & 'h01FF9FBB); // SLLW
    x: return ((code | 'h0000503B ) & 'h01FFDFBB); // SRLW
    x: return ((code | 'h4000503B ) & 'h41FFDFBB); // SRAW
    x: return ((code | 'h0000100F ) & 'hFFFF9F8F); // FENCE_I
    x: return ((code | 'h00001073 ) & 'hFFFF9FF3); // CSRRW
    x: return ((code | 'h00002073 ) & 'hFFFFAFF3); // CSRRS
    x: return ((code | 'h00003073 ) & 'hFFFFBFF3); // CSRRC
    x: return ((code | 'h00005073 ) & 'hFFFFDFF3); // CSRRWI
    x: return ((code | 'h00006073 ) & 'hFFFFEFF3); // CSRRSI
    x: return ((code | 'h00007073 ) & 'hFFFFFFF3); // CSRRCI
    x: return ((code | 'h02000033 ) & 'h03FF8FB3); // MUL
    x: return ((code | 'h02001033 ) & 'h03FF9FB3); // MULH
    x: return ((code | 'h02002033 ) & 'h03FFAFB3); // MULHSU
    x: return ((code | 'h02003033 ) & 'h03FFBFB3); // MULHU
    x: return ((code | 'h02004033 ) & 'h03FFCFB3); // DIV
    x: return ((code | 'h02005033 ) & 'h03FFDFB3); // DIVU
    x: return ((code | 'h02006033 ) & 'h03FFEFB3); // REM
    x: return ((code | 'h02007033 ) & 'h03FFFFB3); // REMU
    x: return ((code | 'h0200003B ) & 'h03FF8FBB); // MULW
    x: return ((code | 'h0200403B ) & 'h03FFCFBB); // DIVW
    x: return ((code | 'h0200503B ) & 'h03FFDFBB); // DIVUW
    x: return ((code | 'h0200603B ) & 'h03FFEFBB); // REMW
    x: return ((code | 'h0200703B ) & 'h03FFFFBB); // REMUW
    x: return ((code | 'h1000202F ) & 'h160FAFAF); // LR_W
    x: return ((code | 'h1800202F ) & 'h1FFFAFAF); // SC_W
    x: return ((code | 'h0800202F ) & 'h0FFFAFAF); // AMOSWAP_W
    x: return ((code | 'h0000202F ) & 'h07FFAFAF); // AMOADD_W
    x: return ((code | 'h2000202F ) & 'h27FFAFAF); // AMOXOR_W
    x: return ((code | 'h6000202F ) & 'h67FFAFAF); // AMOAND_W
    x: return ((code | 'h4000202F ) & 'h47FFAFAF); // AMOOR_W
    x: return ((code | 'h8000202F ) & 'h87FFAFAF); // AMOMIN_W
    x: return ((code | 'hA000202F ) & 'hA7FFAFAF); // AMOMAX_W
    x: return ((code | 'hC000202F ) & 'hC7FFAFAF); // AMOMINU_W
    x: return ((code | 'hE000202F ) & 'hE7FFAFAF); // AMOMAXU_W
    x: return ((code | 'h1000302F ) & 'h160FBFAF); // LR_D
    x: return ((code | 'h1800302F ) & 'h1FFFBFAF); // SC_D
    x: return ((code | 'h0800302F ) & 'h0FFFBFAF); // AMOSWAP_D
    x: return ((code | 'h0000302F ) & 'h07FFBFAF); // AMOADD_D
    x: return ((code | 'h2000302F ) & 'h27FFBFAF); // AMOXOR_D
    x: return ((code | 'h6000302F ) & 'h67FFBFAF); // AMOAND_D
    x: return ((code | 'h4000302F ) & 'h47FFBFAF); // AMOOR_D
    x: return ((code | 'h8000302F ) & 'h87FFBFAF); // AMOMIN_D
    x: return ((code | 'hA000302F ) & 'hA7FFBFAF); // AMOMAX_D
    x: return ((code | 'hC000302F ) & 'hC7FFBFAF); // AMOMINU_D
    x: return ((code | 'hE000302F ) & 'hE7FFBFAF); // AMOMAXU_D
    f: return ((code | 'h00002007 ) & 'hFFFFAF87); // FLW
    f: return ((code | 'h00002027 ) & 'hFFFFAFA7); // FSW
    f: return ((code | 'h00000043 ) & 'hF9FFFFC3); // FMADD_S
    f: return ((code | 'h00000047 ) & 'hF9FFFFC7); // FMSUB_S
    f: return ((code | 'h0000004B ) & 'hF9FFFFCB); // FNMSUB_S
    f: return ((code | 'h0000004F ) & 'hF9FFFFCF); // FNMADD_S
    f: return ((code | 'h00000053 ) & 'h01FFFFD3); // FADD_S
    f: return ((code | 'h08000053 ) & 'h09FFFFD3); // FSUB_S
    f: return ((code | 'h10000053 ) & 'h11FFFFD3); // FMUL_S
    f: return ((code | 'h18000053 ) & 'h19FFFFD3); // FDIV_S
    f: return ((code | 'h58000053 ) & 'h580FFFD3); // FSQRT_S
    f: return ((code | 'h20000053 ) & 'h21FF8FD3); // FSGNJ_S
    f: return ((code | 'h20001053 ) & 'h21FF9FD3); // FSGNJN_S
    f: return ((code | 'h20002053 ) & 'h21FFAFD3); // FSGNJX_S
    f: return ((code | 'h28000053 ) & 'h29FF8FD3); // FMIN_S
    f: return ((code | 'h28001053 ) & 'h29FF9FD3); // FMAX_S
    f: return ((code | 'hC0000053 ) & 'hC00FFFD3); // FCVT_W_S
    f: return ((code | 'hC0100053 ) & 'hC01FFFD3); // FCVT_WU_S
    f: return ((code | 'hE0000053 ) & 'hE00F8FD3); // FMV_X_W
    f: return ((code | 'hA0002053 ) & 'hA1FFAFD3); // FEQ_S
    f: return ((code | 'hA0001053 ) & 'hA1FF9FD3); // FLT_S
    f: return ((code | 'hA0000053 ) & 'hA1FF8FD3); // FLE_S
    f: return ((code | 'hE0001053 ) & 'hE00F9FD3); // FCLASS_S
    f: return ((code | 'hD0000053 ) & 'hD00FFFD3); // FCVT_S_W
    f: return ((code | 'hD0100053 ) & 'hD01FFFD3); // FCVT_S_WU
    f: return ((code | 'hF0000053 ) & 'hF00F8FD3); // FMV_W_X
    f: return ((code | 'hC0200053 ) & 'hC02FFFD3); // FCVT_L_S
    f: return ((code | 'hC0300053 ) & 'hC03FFFD3); // FCVT_LU_S
    f: return ((code | 'hD0200053 ) & 'hD02FFFD3); // FCVT_S_L
    f: return ((code | 'hD0300053 ) & 'hD03FFFD3); // FCVT_S_LU
    f: return ((code | 'h00003007 ) & 'hFFFFBF87); // FLD
    f: return ((code | 'h00003027 ) & 'hFFFFBFA7); // FSD
    f: return ((code | 'h02000043 ) & 'hFBFFFFC3); // FMADD_D
    f: return ((code | 'h02000047 ) & 'hFBFFFFC7); // FMSUB_D
    f: return ((code | 'h0200004B ) & 'hFBFFFFCB); // FNMSUB_D
    f: return ((code | 'h0200004F ) & 'hFBFFFFCF); // FNMADD_D
    f: return ((code | 'h02000053 ) & 'h03FFFFD3); // FADD_D
    f: return ((code | 'h0A000053 ) & 'h0BFFFFD3); // FSUB_D
    f: return ((code | 'h12000053 ) & 'h13FFFFD3); // FMUL_D
    f: return ((code | 'h1A000053 ) & 'h1BFFFFD3); // FDIV_D
    f: return ((code | 'h5A000053 ) & 'h5A0FFFD3); // FSQRT_D
    f: return ((code | 'h22000053 ) & 'h23FF8FD3); // FSGNJ_D
    f: return ((code | 'h22001053 ) & 'h23FF9FD3); // FSGNJN_D
    f: return ((code | 'h22002053 ) & 'h23FFAFD3); // FSGNJX_D
    f: return ((code | 'h2A000053 ) & 'h2BFF8FD3); // FMIN_D
    f: return ((code | 'h2A001053 ) & 'h2BFF9FD3); // FMAX_D
    f: return ((code | 'h40100053 ) & 'h401FFFD3); // FCVT_S_D
    f: return ((code | 'h42000053 ) & 'h420FFFD3); // FCVT_D_S
    f: return ((code | 'hA2002053 ) & 'hA3FFAFD3); // FEQ_D
    f: return ((code | 'hA2001053 ) & 'hA3FF9FD3); // FLT_D
    f: return ((code | 'hA2000053 ) & 'hA3FF8FD3); // FLE_D
    f: return ((code | 'hE2001053 ) & 'hE20F9FD3); // FCLASS_D
    f: return ((code | 'hC2000053 ) & 'hC20FFFD3); // FCVT_W_D
    f: return ((code | 'hC2100053 ) & 'hC21FFFD3); // FCVT_WU_D
    f: return ((code | 'hD2000053 ) & 'hD20FFFD3); // FCVT_D_W
    f: return ((code | 'hD2100053 ) & 'hD21FFFD3); // FCVT_D_WU
    f: return ((code | 'hC2200053 ) & 'hC22FFFD3); // FCVT_L_D
    f: return ((code | 'hC2300053 ) & 'hC23FFFD3); // FCVT_LU_D
    f: return ((code | 'hE2000053 ) & 'hE20F8FD3); // FMV_X_D
    f: return ((code | 'hD2200053 ) & 'hD22FFFD3); // FCVT_D_L
    f: return ((code | 'hD2300053 ) & 'hD23FFFD3); // FCVT_D_LU
    f: return ((code | 'hF2000053 ) & 'hF20F8FD3); // FMV_D_X
    1: return ((code | 'h00000000 ) & 'hFFFFFFFF); // INVALID_INSTRUCTION
  endcase
endfunction
