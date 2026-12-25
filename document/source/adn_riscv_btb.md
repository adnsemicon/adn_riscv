# adn_riscv_btb (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_btb.sv

## Top IO

<img src="./adn_riscv_btb_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|NUM_BTB|int||adn_riscv_pkg::generic_NUM_BTB||
|addr_t|type||adn_riscv_pkg::generic_addr_t||


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic||Active-low asynchronous reset for the BTB state|
|clk_i|input|logic||Clock for BTB lookup state and updates|
|current_addr_i|input|addr_t|||
|next_addr_i|input|addr_t|||
|is_jump_i|input|logic|||
|pc_i|input|addr_t|||
|found_o|output|logic|||
|flush_o|output|logic|||
|next_pc_o|output|addr_t|||
|prediction_inflight_i|input|logic [NUM_BTB-1:0]||Inflight speculative prediction rows|
|prediction_row_o|output|logic [NUM_BTB-1:0]||One-hot row for the current fetch hit|


## Description

## Purpose

The `adn_riscv_btb` module stores branch instruction addresses and their resolved
target addresses in a small Branch Target Buffer (BTB). It looks up the current
fetch PC and, on a hit, supplies the recorded target for speculative instruction
fetch. When execute resolves a jump or branch, the module updates the selected
entry's valid and strength state and indicates when the fetch pipeline should be
flushed.

## Use Case

Instantiate this module in the instruction-fetch stage of a processor. Connect
`pc_i` to the PC being fetched, and connect `current_addr_i`, `next_addr_i`, and
`is_jump_i` to the execute-stage branch/jump resolution signals. Use `found_o`
and `next_pc_o` to select a predicted target for fetch, and use `flush_o` to
clear stale pipeline instructions when the BTB's resolution logic requests it.
`NUM_BTB` controls the number of stored entries; `addr_t` sets the address type
to match the rest of the processor.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-25 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-12-25 | Foez Ahmed      | Stable release                                         |
| 2.0      | 2026-12-26 | Foez Ahmed      | Added proper branch tracking                           |

Author : Foez Ahmed (foez.official@gmail.com)
