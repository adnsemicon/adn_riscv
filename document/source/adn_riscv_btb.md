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
|exe_pc_i|input|addr_t|||
|exe_pc_next_i|input|addr_t|||
|exe_is_jump_i|input|logic|||
|if_pc_i|input|addr_t|||
|if_pc_next_o|output|addr_t|||
|found_o|output|logic|||
|flush_o|output|logic|||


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
`if_pc_i` to the PC being fetched, and connect `exe_pc_i`, `exe_pc_next_i`, and
`exe_is_jump_i` to the execute-stage branch/jump resolution signals. Use `found_o`
and `if_pc_next_o` to select a predicted target for fetch, and use `flush_o` to
clear stale pipeline instructions when the BTB's resolution logic requests it.
`NUM_BTB` controls the number of stored entries; `addr_t` sets the address type
to match the rest of the processor.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-12-25 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-12-25 | Foez Ahmed      | Stable release                                         |
| 2.0      | 2026-12-26 | Foez Ahmed      | Added proper branch tracking                           |
| 2.1      | 2026-12-27 | Foez Ahmed      | Redesigned the bracnh target buffer                    |

Author : Foez Ahmed (foez.official@gmail.com)
