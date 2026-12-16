# adn_riscv_exe_branch (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_exe_branch.sv

## Top IO

<img src="./adn_riscv_exe_branch_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|ridx_t|type||adn_riscv_pkg::generic_ridx_t||
|data_t|type||adn_riscv_pkg::generic_data_t||
|addr_t|type||adn_riscv_pkg::generic_addr_t||
|wb_t|type||adn_riscv_pkg::generic_wb_t||


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic|||
|clk_i|input|logic|||
|op_i|input|rv_op_t|||
|rd_i|input|ridx_t|||
|rs1_i|input|data_t|||
|rs2_i|input|data_t|||
|imm_i|input|data_t|||
|pc_i|input|addr_t|||
|task_valid_i|input|logic|||
|task_ready_o|output|logic|||
|wb_o|output|wb_t|||
|wb_valid_o|output|logic|||
|wb_ready_i|input|logic|||
|exe_curr_addr_o|output|addr_t|||
|exe_next_addr_o|output|addr_t|||
|exe_direct_load_next_o|output|logic|||
|exe_is_jump_o|output|logic|||


## Description

@#nemotron, write the purpose of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

@#nemotron, describe the use case of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-13 | Foez Ahmed | Initial version                                        |
| 1.0      | 2026-12-13 | Foez Ahmed | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
