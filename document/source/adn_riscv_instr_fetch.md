# adn_riscv_instr_fetch (module)

### Author: Reyad07 (mreyad30207@gmail.com)

### Source: adn_riscv_instr_fetch.sv

## Top IO

<img src="./adn_riscv_instr_fetch_top.svg">

<img src="./adn_riscv_instr_fetch_des.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|addr_t|type||adn_riscv_pkg::generic_addr_t|Address type (typically 32-bit)|
|preds_t|type||adn_riscv_pkg::generic_preds_t|Type for prediction array|
|encoded_instr_t|type||adn_riscv_pkg::generic_encoded_instr_t|Encoded instruction type (typically 32-bit)|
|NUM_BTB|int||adn_riscv_pkg::generic_NUM_BTB|Number of entries in Branch Target Buffer|


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|clk_i|input|logic||Rising-edge clock|
|arst_ni|input|logic||Active-low asynchronous reset|
|bootaddr_i|input|addr_t|||
|icache_addr_o|output|addr_t||Fetch address to instruction cache|
|icache_req_o|output|logic||Fetch request to instruction cache|
|icache_data_i|input|encoded_instr_t||Encoded instruction from instruction cache|
|icache_gnt_i|input|logic|||
|exe_curr_addr_i|input|addr_t||Current PC from execute stage (for BTB training)|
|exe_next_addr_i|input|addr_t|||
|exe_direct_load_next_i|input|logic|||
|exe_is_jump_i|input|logic||Execute stage indicates jump/branch instruction|
|pipeline_pc_o|output|addr_t||PC of fetched instruction to decode pipeline|
|pipeline_code_o|output|encoded_instr_t||Encoded instruction to decode pipeline|
|pipeline_valid_o|output|logic||Fetched instruction valid to decode pipeline|
|pipeline_ready_i|input|logic|||
|pipeline_clear_o|output|logic|||
|pipeline_pred_o|output|preds_t||prediction on the current instruction|
|inflight_preds_i|input|preds_t||BTB prediction onflight|


## Description

## Purpose

The `adn_riscv_instr_fetch` module implements the instruction fetch stage of the ADN RISC-V processor. It is responsible for:

- **Program Counter (PC) Management**: Maintains and updates the PC based on sequential flow, branch predictions, and explicit jumps from the execute stage.
- **Instruction Cache Interface**: Generates fetch addresses and requests to the instruction cache, and receives encoded instructions.
- **Branch Target Buffer (BTB) Integration**: Uses a BTB to predict branch targets and reduce pipeline stalls on control flow changes.
- **Pipeline Control**: Outputs fetched instructions and PCs to the decode pipeline with valid/ready handshaking, and signals pipeline flushes on mispredictions.
- **Boot Address Handling**: Initializes the PC from a configurable boot address on reset.

The module coordinates between the instruction cache, BTB, and execute stage to maintain a steady stream of instructions to the pipeline.

## Use Case

This module serves as the **front-end instruction fetch unit** in the ADN RISC-V processor pipeline. It is instantiated once per core and connects directly to:

1. **Instruction Cache** - Supplies fetch addresses and consumes returned instructions
2. **Branch Target Buffer (BTB)** - Provides branch predictions for speculative fetch
3. **Execute Stage** - Receives actual branch/jump resolutions for PC correction and BTB training
4. **Decode Pipeline** - Delivers fetched instructions with associated PCs via valid/ready handshake

*Typical integration scenario:**
- On reset, PC initializes to `bootaddr_i` (e.g., 0x8000_0000 for bare-metal or 0x0000_1000 for bootloader)
- Sequential fetch proceeds at 4-byte increments until a control-flow instruction
- BTB predicts taken branches, redirecting fetch to `next_pc_o` speculatively
- Execute stage resolves actual branch outcome via `exe_direct_load_next_i` and `exe_next_addr_i`
- Mispredictions trigger `pipeline_clear_o` to flush stale instructions
- Backpressure from decode (`pipeline_ready_i`) naturally stalls fetch without losing PC state

*Key behaviors:**
- Single-cycle fetch latency when cache hits (`icache_gnt_i` asserted)
- Zero-overhead sequential fetch when pipeline ready
- BTB hit/miss determines speculative path vs. sequential fallback
- Boot address only used for first fetch after reset (`c_mux` control)

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-11-23 | Reyad07 | Initial version                                        |
| 1.0      | 2026-11-23 | Reyad07 | Stable release                                         |

Author : Reyad07 (mreyad30207@gmail.com)
