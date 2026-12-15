# adn_riscv_exe_m64_div (module)

### Author: Shykul Islam Siam (shykulislam32@gmail.com)

### Source: adn_riscv_exe_m64_div.sv

## Top IO

<img src="./adn_riscv_exe_m64_div_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|EXT_64|bit||adn_riscv_pkg::generic_EXT_64|Enable RV64 word operations|
|ridx_t|type||adn_riscv_pkg::generic_ridx_t|Register index type|
|data_t|type||adn_riscv_pkg::generic_data_t|Register data type|
|addr_t|type||adn_riscv_pkg::generic_addr_t|Address type|
|wb_t|type||adn_riscv_pkg::generic_wb_t|Writeback struct type|


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic||Asynchronous reset, active low|
|clk_i|input|logic||Clock input|
|op_i|input|rv_op_t||Decoded operation|
|rd_i|input|ridx_t||Destination register index|
|rs1_i|input|data_t||Source operand 1 (dividend)|
|rs2_i|input|data_t||Source operand 2 (divisor)|
|task_valid_i|input|logic||Task valid|
|task_ready_o|output|logic||Task accepted (only for ops owned by this module)|
|wb_o|output|wb_t||Writeback (data/ridx/size/sign)|
|wb_valid_o|output|logic||Writeback valid|
|wb_ready_i|input|logic||Writeback ready|


## Description

# Purpose
This module implements a high-performance 64-bit/32-bit integer divider and remainder unit for the RISC-V M extension. It supports signed and unsigned 64-bit division and remainder (DIV, DIVU, REM, REMU) as well as RV64 32-bit word-sized division and remainder (DIVW, DIVUW, REMW, REMUW) using an iterative radix-4 restoring division architecture with single-cycle fast paths for divide-by-zero and dividend-less-than-divisor cases.

### Use Case
This module is designed to be integrated into the execution stage of a RISC-V processor pipeline alongside the multiplier unit. It handles all integer division and remainder instructions with full RISC-V specification compliance (including divide-by-zero and signed overflow semantics), decoupled via standard ready/valid handshakes and an output pipeline stage.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-15 | Shykul Islam Siam      | Initial version                                        |

Author : Shykul Islam Siam (shykulislam32@gmail.com)
