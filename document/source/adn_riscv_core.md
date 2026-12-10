# adn_riscv_core (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_core.sv

## Top IO

<img src="./adn_riscv_core_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|EXT_64|bit||1||
|EXT_ZIFENCEI|bit||1||
|EXT_ZICSR|bit||1||
|EXT_M|bit||1||
|EXT_A|bit||1||
|EXT_F|bit||1||
|EXT_D|bit||1||
|ADDR_WIDTH|int||64||
|NUM_BTB|int||16||
|NUM_ILP|int||8||
|SUPER|int||0||
|DATA_WIDTH|int||((EXT_64 \|\| EXT_D) ? 64 : 32)||


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic|||
|clk_i|input|logic|||
|icache_addr_o|output|logic [ADDR_WIDTH-1:0]|||
|icache_req_o|output|logic|||
|icache_data_i|input|logic [32-1:0]||TODO FIX IMPORT ENCODED_INSTR_T|
|icache_gnt_i|input|logic|||


## Description

@foez---bhai, write the purpose of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

@foez---bhai, describe the use case of this module in markdown format here. This is already in multi-line comment, so don't add any additional comment syntax.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-10 | Foez Ahmed      | Initial version                                        |

Author : Foez Ahmed (foez.official@gmail.com)
