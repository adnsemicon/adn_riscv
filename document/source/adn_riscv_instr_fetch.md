# adn_riscv_instr_fetch (module)

### Author: Reyad07 (mreyad30207@gmail.com)

### Source: adn_riscv_instr_fetch.sv

## Top IO

<img src="./adn_riscv_instr_fetch_top.svg">

<img src="./adn_riscv_instr_fetch_des.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|addr_t|type||adn_riscv_pkg::generic_addr_t||
|encoded_instr_t|type||adn_riscv_pkg::generic_encoded_instr_t||
|NUM_BTB|int||adn_riscv_pkg::generic_NUM_BTB||


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|clk_i|input|logic|||
|arst_ni|input|logic|||
|bootaddr_i|input|addr_t|||
|icache_addr_o|output|addr_t|||
|icache_gnt_i|input|logic|||
|icache_data_i|input|encoded_instr_t|||
|icache_req_o|output|logic|||
|exe_curr_addr_i|input|addr_t|||
|exe_next_addr_i|input|addr_t|||
|exe_direct_load_next_i|input|logic|||
|exe_is_jump_i|input|logic|||
|pipeline_pc_o|output|addr_t|||
|pipeline_code_o|output|encoded_instr_t|||
|pipeline_valid_o|output|logic|||
|pipeline_ready_i|input|logic|||
|pipeline_clear_o|output|logic|||


## Description

@foez---bhai, write the purpose of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

@foez---bhai, describe the use case of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-11-23 | Reyad07 | Initial version                                        |
| 1.0      | 2026-11-23 | Reyad07 | Stable release                                         |

Author : Reyad07 (mreyad30207@gmail.com)
