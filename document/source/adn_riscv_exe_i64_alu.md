# adn_riscv_exe_i64_alu (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_exe_i64_alu.sv

## Top IO

<img src="./adn_riscv_exe_i64_alu_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|EXT_64|bit||adn_riscv_pkg::generic_EXT_64|Enable RV64I word operations|
|ridx_t|type||adn_riscv_pkg::generic_ridx_t|Register index type|
|data_t|type||adn_riscv_pkg::generic_data_t|Register data type|
|addr_t|type||adn_riscv_pkg::generic_addr_t|Address type|
|wb_t|type||adn_riscv_pkg::generic_wb_t|Writeback struct type|


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic||Asynchronous reset, active low|
|clk_i|input|logic||Clock input|
|op_i|input|rv_op_t|||
|rd_i|input|ridx_t||Destination register index|
|rs1_i|input|data_t||Source operand 1|
|rs2_i|input|data_t||Source operand 2|
|imm_i|input|data_t||Sign-extended immediate|
|pc_i|input|addr_t||Program counter (for AUIPC)|
|task_valid_i|input|logic||Task valid|
|task_ready_o|output|logic|||
|wb_o|output|wb_t|||
|wb_valid_o|output|logic||Writeback valid|
|wb_ready_i|input|logic||Writeback ready|


## Description

# Purpose
This module implements the 64-bit/32-bit integer Arithmetic Logic Unit (ALU) for the ADN-RISC-V execution stage. It executes all RV32I and RV64I register-register, register-immediate, and upper-immediate arithmetic, comparison, logical, and shift instructions in a single pipeline stage.

### Use Case
This module is instantiated in the execution stage of the RISC-V core alongside the LSU, multiplier, and divider units. It decodes ALU operations on `op_i`, asserts `task_ready_o` only for instructions it owns, computes the result combinationally using shared arithmetic/logic/shift datapaths, and drives writeback (`wb_o`) through a ready/valid `adn_common_pipeline` output register.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-15 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-12-15 | Foez Ahmed      | Stable release                                         |
| 1.1      | 2026-12-15 | Foez Ahmed      | Complete RV32I/RV64I ALU datapath and output pipeline  |

Author : Foez Ahmed (foez.official@gmail.com)

*Supported Instruction:** LUI AUIPC ADDI SLTI SLTIU XORI ORI ANDI SLLI SRLI SRAI ADD SUB SLL SLT
SLTU XOR SRL SRA OR AND ADDIW SLLIW SRLIW SRAIW ADDW SUBW SLLW SRLW SRAW
FENCE FENCE_I
