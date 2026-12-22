# RISCV Instructions

## RV32I

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| LUI         | `lui rd, imm20                        ` |     |     |     |     |     |     | #   | 20  |
| AUIPC       | `auipc rd, imm20                      ` |     |     |     |     |     |     | #   | 20  |
| JAL         | `jal rd, imm20                        ` |     |     |     |     |     |     | #   | 20  |
| JALR        | `jalr rd, imm12(rs1)                  ` |     |     |     |     |     | #   | #   | 12  |
| BEQ         | `beq rs1, rs2, imm12                  ` |     |     |     |     | #   | #   |     | 12  |
| BNE         | `bne rs1, rs2, imm12                  ` |     |     |     |     | #   | #   |     | 12  |
| BLT         | `blt rs1, rs2, imm12                  ` |     |     |     |     | #   | #   |     | 12  |
| BGE         | `bge rs1, rs2, imm12                  ` |     |     |     |     | #   | #   |     | 12  |
| BLTU        | `bltu rs1, rs2, imm12                 ` |     |     |     |     | #   | #   |     | 12  |
| BGEU        | `bgeu rs1, rs2, imm12                 ` |     |     |     |     | #   | #   |     | 12  |
| LB          | `lb rd, imm12(rs1)                    ` |     |     |     |     |     | #   | #   | 12  |
| LH          | `lh rd, imm12(rs1)                    ` |     |     |     |     |     | #   | #   | 12  |
| LW          | `lw rd, imm12(rs1)                    ` |     |     |     |     |     | #   | #   | 12  |
| LBU         | `lbu rd, imm12(rs1)                   ` |     |     |     |     |     | #   | #   | 12  |
| LHU         | `lhu rd, imm12(rs1)                   ` |     |     |     |     |     | #   | #   | 12  |
| SB          | `sb rs2, imm12(rs1)                   ` |     |     |     |     | #   | #   |     | 12  |
| SH          | `sh rs2, imm12(rs1)                   ` |     |     |     |     | #   | #   |     | 12  |
| SW          | `sw rs2, imm12(rs1)                   ` |     |     |     |     | #   | #   |     | 12  |
| ADDI        | `addi rd, rs1, imm12                  ` |     |     |     |     |     | #   | #   | 12  |
| SLTI        | `slti rd, rs1, imm12                  ` |     |     |     |     |     | #   | #   | 12  |
| SLTIU       | `sltiu rd, rs1, imm12                 ` |     |     |     |     |     | #   | #   | 12  |
| XORI        | `xori rd, rs1, imm12                  ` |     |     |     |     |     | #   | #   | 12  |
| ORI         | `ori rd, rs1, imm12                   ` |     |     |     |     |     | #   | #   | 12  |
| ANDI        | `andi rd, rs1, imm12                  ` |     |     |     |     |     | #   | #   | 12  |
| SLLI        | `slli rd, rs1, shamt5                 ` |     |     |     |     |     | #   | #   | 5   |
| SRLI        | `srli rd, rs1, shamt5                 ` |     |     |     |     |     | #   | #   | 5   |
| SRAI        | `srai rd, rs1, shamt5                 ` |     |     |     |     |     | #   | #   | 5   |
| ADD         | `add rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| SUB         | `sub rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| SLL         | `sll rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| SLT         | `slt rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| SLTU        | `sltu rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| XOR         | `xor rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| SRL         | `srl rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| SRA         | `sra rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| OR          | `or rd, rs1, rs2                      ` |     |     |     |     | #   | #   | #   |     |
| AND         | `and rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| FENCE       | `fence pred4, succ4                   ` |     |     |     |     |     |     |     | 8   |
| ECALL       | `ecall                                ` |     |     |     |     |     |     |     |     |
| EBREAK      | `ebreak                               ` |     |     |     |     |     |     |     |     |

## RV64I

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| LWU         | `lwu rd, imm12(rs1)                   ` |     |     |     |     |     | #   | #   | 12  |
| LD          | `ld rd, imm12(rs1)                    ` |     |     |     |     |     | #   | #   | 12  |
| SD          | `sd rs2, imm12(rs1)                   ` |     |     |     |     | #   | #   |     | 12  |
| ADDIW       | `addiw rd, rs1, imm12                 ` |     |     |     |     |     | #   | #   | 12  |
| SLLI        | `slli rd, rs1, shamt6                 ` |     |     |     |     |     | #   | #   | 6   |
| SRLI        | `srli rd, rs1, shamt6                 ` |     |     |     |     |     | #   | #   | 6   |
| SRAI        | `srai rd, rs1, shamt6                 ` |     |     |     |     |     | #   | #   | 6   |
| SLLIW       | `slliw rd, rs1, shamt5                ` |     |     |     |     |     | #   | #   | 5   |
| SRLIW       | `srliw rd, rs1, shamt5                ` |     |     |     |     |     | #   | #   | 5   |
| SRAIW       | `sraiw rd, rs1, shamt5                ` |     |     |     |     |     | #   | #   | 5   |
| ADDW        | `addw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| SUBW        | `subw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| SLLW        | `sllw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| SRLW        | `srlw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| SRAW        | `sraw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |

## Zifencei

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| FENCE_I     | `fence.i                              ` |     |     |     |     |     |     |     |     |

## Zicsr

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| CSRRW       | `csrrw rd, csr12, rs1                 ` |     |     |     |     |     | #   | #   | 17  |
| CSRRS       | `csrrs rd, csr12, rs1                 ` |     |     |     |     |     | #   | #   | 17  |
| CSRRC       | `csrrc rd, csr12, rs1                 ` |     |     |     |     |     | #   | #   | 17  |
| CSRRWI      | `csrrwi rd, csr12, uimm5              ` |     |     |     |     |     |     | #   | 17  |
| CSRRSI      | `csrrsi rd, csr12, uimm5              ` |     |     |     |     |     |     | #   | 17  |
| CSRRCI      | `csrrci rd, csr12, uimm5              ` |     |     |     |     |     |     | #   | 17  |

## RV32M

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| MUL         | `mul rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| MULH        | `mulh rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| MULHSU      | `mulhsu rd, rs1, rs2                  ` |     |     |     |     | #   | #   | #   |     |
| MULHU       | `mulhu rd, rs1, rs2                   ` |     |     |     |     | #   | #   | #   |     |
| DIV         | `div rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| DIVU        | `divu rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| REM         | `rem rd, rs1, rs2                     ` |     |     |     |     | #   | #   | #   |     |
| REMU        | `remu rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |

## RV64M

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| MULW        | `mulw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| DIVW        | `divw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| DIVUW       | `divuw rd, rs1, rs2                   ` |     |     |     |     | #   | #   | #   |     |
| REMW        | `remw rd, rs1, rs2                    ` |     |     |     |     | #   | #   | #   |     |
| REMUW       | `remuw rd, rs1, rs2                   ` |     |     |     |     | #   | #   | #   |     |

## RV32A

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| LR_W        | `lr.w[.aq1][.rl1] rd, (rs1)           ` |     |     |     |     |     | #   | #   | 2   |
| SC_W        | `sc.w[.aq1][.rl1] rd, rs2, (rs1)      ` |     |     |     |     | #   | #   | #   | 2   |
| AMOSWAP_W   | `amoswap.w[.aq1][.rl1] rd, rs2, (rs1) ` |     |     |     |     | #   | #   | #   | 2   |
| AMOADD_W    | `amoadd.w[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOXOR_W    | `amoxor.w[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOAND_W    | `amoand.w[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOOR_W     | `amoor.w[.aq1][.rl1] rd, rs2, (rs1)   ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMIN_W    | `amomin.w[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMAX_W    | `amomax.w[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMINU_W   | `amominu.w[.aq1][.rl1] rd, rs2, (rs1) ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMAXU_W   | `amomaxu.w[.aq1][.rl1] rd, rs2, (rs1) ` |     |     |     |     | #   | #   | #   | 2   |

## RV64A

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| LR_D        | `lr.d[.aq1][.rl1] rd, (rs1)           ` |     |     |     |     |     | #   | #   | 2   |
| SC_D        | `sc.d[.aq1][.rl1] rd, rs2, (rs1)      ` |     |     |     |     | #   | #   | #   | 2   |
| AMOSWAP_D   | `amoswap.d[.aq1][.rl1] rd, rs2, (rs1) ` |     |     |     |     | #   | #   | #   | 2   |
| AMOADD_D    | `amoadd.d[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOXOR_D    | `amoxor.d[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOAND_D    | `amoand.d[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOOR_D     | `amoor.d[.aq1][.rl1] rd, rs2, (rs1)   ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMIN_D    | `amomin.d[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMAX_D    | `amomax.d[.aq1][.rl1] rd, rs2, (rs1)  ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMINU_D   | `amominu.d[.aq1][.rl1] rd, rs2, (rs1) ` |     |     |     |     | #   | #   | #   | 2   |
| AMOMAXU_D   | `amomaxu.d[.aq1][.rl1] rd, rs2, (rs1) ` |     |     |     |     | #   | #   | #   | 2   |

## RV32F

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| FLW         | `flw fd, imm12(rs1)                   ` |     |     |     | #   |     | #   |     | 12  |
| FSW         | `fsw fs2, imm12(rs1)                  ` |     | #   |     |     |     | #   |     | 12  |
| FMADD_S     | `fmadd.s fd, fs1, fs2, fs3[, rm]      ` | #   | #   | #   | #   |     |     |     | 3   |
| FMSUB_S     | `fmsub.s fd, fs1, fs2, fs3[, rm]      ` | #   | #   | #   | #   |     |     |     | 3   |
| FNMSUB_S    | `fnmsub.s fd, fs1, fs2, fs3[, rm]     ` | #   | #   | #   | #   |     |     |     | 3   |
| FNMADD_S    | `fnmadd.s fd, fs1, fs2, fs3[, rm]     ` | #   | #   | #   | #   |     |     |     | 3   |
| FADD_S      | `fadd.s fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FSUB_S      | `fsub.s fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FMUL_S      | `fmul.s fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FDIV_S      | `fdiv.s fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FSQRT_S     | `fsqrt.s fd, fs1[, rm]                ` |     |     | #   | #   |     |     |     | 3   |
| FSGNJ_S     | `fsgnj.s fd, fs1, fs2                 ` |     | #   | #   | #   |     |     |     |     |
| FSGNJN_S    | `fsgnjn.s fd, fs1, fs2                ` |     | #   | #   | #   |     |     |     |     |
| FSGNJX_S    | `fsgnjx.s fd, fs1, fs2                ` |     | #   | #   | #   |     |     |     |     |
| FMIN_S      | `fmin.s fd, fs1, fs2                  ` |     | #   | #   | #   |     |     |     |     |
| FMAX_S      | `fmax.s fd, fs1, fs2                  ` |     | #   | #   | #   |     |     |     |     |
| FCVT_W_S    | `fcvt.w.s rd, fs1[, rm]               ` |     |     | #   |     |     |     | #   | 3   |
| FCVT_WU_S   | `fcvt.wu.s rd, fs1[, rm]              ` |     |     | #   |     |     |     | #   | 3   |
| FMV_X_W     | `fmv.x.w rd, fs1                      ` |     |     | #   |     |     |     | #   |     |
| FEQ_S       | `feq.s rd, fs1, fs2                   ` |     | #   | #   |     |     |     | #   |     |
| FLT_S       | `flt.s rd, fs1, fs2                   ` |     | #   | #   |     |     |     | #   |     |
| FLE_S       | `fle.s rd, fs1, fs2                   ` |     | #   | #   |     |     |     | #   |     |
| FCLASS_S    | `fclass.s rd, fs1                     ` |     |     | #   |     |     |     | #   |     |
| FCVT_S_W    | `fcvt.s.w fd, rs1[, rm]               ` |     |     |     | #   |     | #   |     | 3   |
| FCVT_S_WU   | `fcvt.s.wu fd, rs1[, rm]              ` |     |     |     | #   |     | #   |     | 3   |
| FMV_W_X     | `fmv.w.x fd, rs1                      ` |     |     |     | #   |     | #   |     |     |

## RV64F

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| FCVT_L_S    | `fcvt.l.s rd, fs1[, rm]               ` |     |     | #   |     |     |     | #   | 3   |
| FCVT_LU_S   | `fcvt.lu.s rd, fs1[, rm]              ` |     |     | #   |     |     |     | #   | 3   |
| FCVT_S_L    | `fcvt.s.l fd, rs1[, rm]               ` |     |     |     | #   |     | #   |     | 3   |
| FCVT_S_LU   | `fcvt.s.lu fd, rs1[, rm]              ` |     |     |     | #   |     | #   |     | 3   |

## RV32D

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| FLD         | `fld fd, imm12(rs1)                   ` |     |     |     | #   |     | #   |     | 12  |
| FSD         | `fsd fs2, imm12(rs1)                  ` |     | #   |     |     |     | #   |     | 12  |
| FMADD_D     | `fmadd.d fd, fs1, fs2, fs3[, rm]      ` | #   | #   | #   | #   |     |     |     | 3   |
| FMSUB_D     | `fmsub.d fd, fs1, fs2, fs3[, rm]      ` | #   | #   | #   | #   |     |     |     | 3   |
| FNMSUB_D    | `fnmsub.d fd, fs1, fs2, fs3[, rm]     ` | #   | #   | #   | #   |     |     |     | 3   |
| FNMADD_D    | `fnmadd.d fd, fs1, fs2, fs3[, rm]     ` | #   | #   | #   | #   |     |     |     | 3   |
| FADD_D      | `fadd.d fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FSUB_D      | `fsub.d fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FMUL_D      | `fmul.d fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FDIV_D      | `fdiv.d fd, fs1, fs2[, rm]            ` |     | #   | #   | #   |     |     |     | 3   |
| FSQRT_D     | `fsqrt.d fd, fs1[, rm]                ` |     |     | #   | #   |     |     |     | 3   |
| FSGNJ_D     | `fsgnj.d fd, fs1, fs2                 ` |     | #   | #   | #   |     |     |     |     |
| FSGNJN_D    | `fsgnjn.d fd, fs1, fs2                ` |     | #   | #   | #   |     |     |     |     |
| FSGNJX_D    | `fsgnjx.d fd, fs1, fs2                ` |     | #   | #   | #   |     |     |     |     |
| FMIN_D      | `fmin.d fd, fs1, fs2                  ` |     | #   | #   | #   |     |     |     |     |
| FMAX_D      | `fmax.d fd, fs1, fs2                  ` |     | #   | #   | #   |     |     |     |     |
| FCVT_S_D    | `fcvt.s.d fd, fs1[, rm]               ` |     |     | #   | #   |     |     |     | 3   |
| FCVT_D_S    | `fcvt.d.s fd, fs1[, rm]               ` |     |     | #   | #   |     |     |     | 3   |
| FEQ_D       | `feq.d rd, fs1, fs2                   ` |     | #   | #   |     |     |     | #   |     |
| FLT_D       | `flt.d rd, fs1, fs2                   ` |     | #   | #   |     |     |     | #   |     |
| FLE_D       | `fle.d rd, fs1, fs2                   ` |     | #   | #   |     |     |     | #   |     |
| FCLASS_D    | `fclass.d rd, fs1                     ` |     |     | #   |     |     |     | #   |     |
| FCVT_W_D    | `fcvt.w.d rd, fs1[, rm]               ` |     |     | #   |     |     |     | #   | 3   |
| FCVT_WU_D   | `fcvt.wu.d rd, fs1[, rm]              ` |     |     | #   |     |     |     | #   | 3   |
| FCVT_D_W    | `fcvt.d.w fd, rs1[, rm]               ` |     |     |     | #   |     | #   |     | 3   |
| FCVT_D_WU   | `fcvt.d.wu fd, rs1[, rm]              ` |     |     |     | #   |     | #   |     | 3   |

## RV64D

| Instruction | Assembly Code Format                    | fs3 | fs2 | fs1 | fd  | rs2 | rs1 | rd  | imm |
| ----------- | --------------------------------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| FCVT_L_D    | `fcvt.l.d rd, fs1[, rm]               ` |     |     | #   |     |     |     | #   | 3   |
| FCVT_LU_D   | `fcvt.lu.d rd, fs1[, rm]              ` |     |     | #   |     |     |     | #   | 3   |
| FMV_X_D     | `fmv.x.d rd, fs1                      ` |     |     | #   |     |     |     | #   |     |
| FCVT_D_L    | `fcvt.d.l fd, rs1[, rm]               ` |     |     |     | #   |     | #   |     | 3   |
| FCVT_D_LU   | `fcvt.d.lu fd, rs1[, rm]              ` |     |     |     | #   |     | #   |     | 3   |
| FMV_D_X     | `fmv.d.x fd, rs1                      ` |     |     |     | #   |     | #   |     |     |
