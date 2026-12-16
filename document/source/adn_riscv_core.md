# adn_riscv_core (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_core.sv

## Top IO

<img src="./adn_riscv_core_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|EXT_64|bit||adn_riscv_pkg::generic_EXT_64||
|EXT_ZIFENCEI|bit||adn_riscv_pkg::generic_EXT_ZIFENCEI||
|EXT_ZICSR|bit||adn_riscv_pkg::generic_EXT_ZICSR||
|EXT_M|bit||adn_riscv_pkg::generic_EXT_M||
|EXT_A|bit||adn_riscv_pkg::generic_EXT_A||
|EXT_F|bit||adn_riscv_pkg::generic_EXT_F||
|EXT_D|bit||adn_riscv_pkg::generic_EXT_D||
|ADDR_WIDTH|int||adn_riscv_pkg::generic_ADDR_WIDTH||
|NUM_BTB|int||adn_riscv_pkg::generic_NUM_BTB||
|NUM_ILP|int||adn_riscv_pkg::generic_NUM_ILP||
|SUPER|int||adn_riscv_pkg::generic_SUPER||
|pmi_req_t|type||adn_riscv_pkg::generic_pmi_req_t||
|pmi_rsp_t|type||adn_riscv_pkg::generic_pmi_rsp_t||
|CODE_WIDTH|int||32||
|DATA_WIDTH|int||((EXT_64 \|\| EXT_D) ? 64 : 32)||


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic|||
|clk_i|input|logic|||
|bootaddr_i|input|logic [ADDR_WIDTH-1:0]|||
|icache_addr_o|output|logic [ADDR_WIDTH-1:0]|||
|icache_req_o|output|logic|||
|icache_data_i|input|logic [CODE_WIDTH-1:0]|||
|icache_gnt_i|input|logic|||
|dcache_sideband_o|output|adn_riscv_pkg::sideband_t|||
|dcache_pmi_req_o|output|pmi_req_t|||
|dcache_pmi_rsp_i|input|pmi_rsp_t|||


## Description

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-10 | Foez Ahmed      | Initial version                                        |

Author : Foez Ahmed (foez.official@gmail.com)
