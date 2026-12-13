# adn_riscv_exe_m64_mult (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_exe_m64_mult.sv

## Top IO

<img src="./adn_riscv_exe_m64_mult_top.svg">

<img src="./adn_riscv_exe_m64_mult_des.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|EXT_64|bit||adn_riscv_pkg::generic_EXT_64|0: RV32M (XLEN=32), 1: RV64M (XLEN=64, adds MULW)|
|ridx_t|type||adn_riscv_pkg::generic_ridx_t||
|data_t|type||adn_riscv_pkg::generic_data_t||
|addr_t|type||adn_riscv_pkg::generic_addr_t||
|wb_t|type||adn_riscv_pkg::generic_wb_t||


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic||Asynchronous reset, active low|
|clk_i|input|logic||Clock input|
|op_i|input|rv_op_t||Decoded operation|
|rd_i|input|ridx_t||Destination register index|
|rs1_i|input|data_t||Source operand 1 (multiplicand)|
|rs2_i|input|data_t||Source operand 2 (multiplier)|
|task_valid_i|input|logic||Task valid|
|task_ready_o|output|logic||Task accepted (only for ops owned by this module)|
|wb_o|output|wb_t||Writeback (data/ridx/size/sign)|
|wb_valid_o|output|logic||Writeback valid|
|wb_ready_i|input|logic||Writeback ready|


## Description

# Purpose
This module implements a high-performance 64-bit integer multiplier for the RISC-V architecture. It supports standard multiplication (MUL), high-part multiplication (MULH, MULHSU, MULHU), and word-sized multiplication (MULW) operations using a multi-stage pipelined architecture.

### Use Case
This module is designed to be integrated into the execution stage of a 64-bit RISC-V processor pipeline. It serves as the primary arithmetic unit for integer multiplication instructions. By utilizing a multi-stage pipeline, it balances high throughput with timing constraints, allowing the processor to handle complex multiplication operations without stalling the execution flow. It is particularly useful in compute-intensive applications requiring frequent 64-bit arithmetic operations.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-09-01 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-09-01 | Foez Ahmed      | Stable release                                         |
| 2.0      | 2026-09-01 | Foez Ahmed      | Familiar structure                                     |

Author : Foez Ahmed (foez.official@gmail.com)
