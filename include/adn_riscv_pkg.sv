`ifndef __GUARD_ADN_RISCV_PKG_SV__
`define __GUARD_ADN_RISCV_PKG_SV__ 0

`include "adn_riscv/typedef.svh"
`include "adn_common_pmi/typedef.svh"

package adn_riscv_pkg;

  // DAYA, PATA LAGAW
  // rv_op_t
  // sideband_t

  // RISC-V operation enumeration
  typedef enum logic [7:0] {

    // INVALID
    INVALID_INSTRUCTION,

    // RV32I
    LUI,
    AUIPC,
    JAL,
    JALR,
    BEQ,
    BNE,
    BLT,
    BGE,
    BLTU,
    BGEU,
    LB,
    LH,
    LW,
    LBU,
    LHU,
    SB,
    SH,
    SW,
    ADDI,
    SLTI,
    SLTIU,
    XORI,
    ORI,
    ANDI,
    SLLI,
    SRLI,
    SRAI,
    ADD,
    SUB,
    SLL,
    SLT,
    SLTU,
    XOR,
    SRL,
    SRA,
    OR,
    AND,
    FENCE,
    ECALL,
    EBREAK,

    // RV64I
    LWU,
    LD,
    SD,
    ADDIW,
    SLLIW,
    SRLIW,
    SRAIW,
    ADDW,
    SUBW,
    SLLW,
    SRLW,
    SRAW,

    // Zifencei
    FENCE_I,

    // Zicsr
    CSRRW,
    CSRRS,
    CSRRC,
    CSRRWI,
    CSRRSI,
    CSRRCI,

    // RV32M
    MUL,
    MULH,
    MULHSU,
    MULHU,
    DIV,
    DIVU,
    REM,
    REMU,

    // RV64M
    MULW,
    DIVW,
    DIVUW,
    REMW,
    REMUW,

    // RV32A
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

    // RV64A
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

    // RV32F
    FLW,
    FSW,
    FMADD_S,
    FMSUB_S,
    FNMSUB_S,
    FNMADD_S,
    FADD_S,
    FSUB_S,
    FMUL_S,
    FDIV_S,
    FSQRT_S,
    FSGNJ_S,
    FSGNJN_S,
    FSGNJX_S,
    FMIN_S,
    FMAX_S,
    FCVT_W_S,
    FCVT_WU_S,
    FMV_X_W,
    FEQ_S,
    FLT_S,
    FLE_S,
    FCLASS_S,
    FCVT_S_W,
    FCVT_S_WU,
    FMV_W_X,

    // RV64F
    FCVT_L_S,
    FCVT_LU_S,
    FCVT_S_L,
    FCVT_S_LU,

    // RV32D
    FLD,
    FSD,
    FMADD_D,
    FMSUB_D,
    FNMSUB_D,
    FNMADD_D,
    FADD_D,
    FSUB_D,
    FMUL_D,
    FDIV_D,
    FSQRT_D,
    FSGNJ_D,
    FSGNJN_D,
    FSGNJX_D,
    FMIN_D,
    FMAX_D,
    FCVT_S_D,
    FCVT_D_S,
    FEQ_D,
    FLT_D,
    FLE_D,
    FCLASS_D,
    FCVT_W_D,
    FCVT_WU_D,
    FCVT_D_W,
    FCVT_D_WU,

    // RV64D
    FCVT_L_D,
    FCVT_LU_D,
    FMV_X_D,
    FCVT_D_L,
    FCVT_D_LU,
    FMV_D_X

  } rv_op_t;

  // AMO operation enumeration
  typedef enum logic [3:0] {
    NONE,
    LR,
    SC,
    AMOSWAP,
    AMOADD,
    AMOXOR,
    AMOAND,
    AMOOR,
    AMOMIN,
    AMOMAX,
    AMOMINU,
    AMOMAXU
  } amo_op_t;

  // Sideband information for AMO instructions
  typedef struct packed {
    logic aq;
    logic rl;
    logic doubleword;
    amo_op_t op;
  } sideband_t;

  `ALL_RV_DEFS(generic, 1, 1, 1, 1, 1, 1, 1, 32, 16, 8, 0)
  // generic_EXT_64
  // generic_EXT_ZIFENCEI
  // generic_EXT_ZICSR
  // generic_EXT_M
  // generic_EXT_A
  // generic_EXT_F
  // generic_EXT_D
  // generic_ADDR_WIDTH
  // generic_NUM_BTB
  // generic_NUM_ILP
  // generic_SUPER
  // generic_DATA_WIDTH
  // generic_XLEN
  // generic_FLEN
  // generic_NUM_REG
  // generic_REG_IW
  // generic_NUM_RD
  // generic_NUM_RS
  // generic_ridx_t
  // generic_addr_t
  // generic_data_t
  // generic_locks_t
  // generic_preds_t
  // generic_encoded_instr_t
  // generic_decoded_instr_t
  // generic_launch_rsp_t
  // generic_exe_task_t
  // generic_wb_t

  `PMI_T(generic_pmi, generic_ADDR_WIDTH, generic_DATA_WIDTH)
  // local_pmi_req_t
  // local_pmi_rsp_t

endpackage

`endif
