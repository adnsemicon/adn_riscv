# adn_riscv_instr_launcher (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_instr_launcher.sv

## Top IO

<img src="./adn_riscv_instr_launcher_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|NUM_ILP|int||adn_riscv_pkg::generic_NUM_ILP|Number of pipeline stages|
|NUM_RS|int||adn_riscv_pkg::generic_NUM_RS|Number of parallel source register ports|
|decoded_instr_t|type||adn_riscv_pkg::generic_decoded_instr_t|Type for decoded instruction bundle|
|exe_task_t|type||adn_riscv_pkg::generic_exe_task_t|Type for launch response bundle|
|ridx_t|type||adn_riscv_pkg::generic_ridx_t|Type for register address|
|data_t|type||adn_riscv_pkg::generic_data_t|Type for register data|
|locks_t|type||adn_riscv_pkg::generic_locks_t|Type for register lock status bundle|


## Ports

<img src="./adn_riscv_instr_launcher_des.svg">

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic||Asynchronous reset, active low|
|clk_i|input|logic||Clock input|
|clear_i|input|logic||Synchronous clear signal|
|decoded_instr_i|input|decoded_instr_t||Incoming decoded instruction|
|decoded_instr_valid_i|input|logic||Valid signal for incoming instruction|
|decoded_instr_ready_o|output|logic||Ready signal for incoming instruction|
|rs_addr_o|output|ridx_t [NUM_RS-1:0]||Read source addresses|
|rs_data_i|input|data_t [NUM_RS-1:0]||Read source data outputs|
|locks_i|input|locks_t||Input lock signals for registers from regfile|
|exe_task_o|output|exe_task_t||Outgoing decoded instruction to execution|
|exe_task_valid_o|output|logic||Valid signal for outgoing instruction|
|exe_task_ready_i|input|logic||Ready signal for outgoing instruction|


## Description

# Purpose
The `adn_riscv_instr_launcher` module serves as a high-performance instruction dispatch and ordering unit for a RISC-V processor. It manages a multi-stage pipeline structure that buffers incoming decoded instructions, performs dependency checking via order checkers, and uses a fixed-priority arbiter to ensure instructions are launched to the execution units in the correct order while maintaining data integrity and handling resource locks.

# Use Case
The `adn_riscv_instr_launcher` is designed to be placed between the instruction decoder and the execution units in a RISC-V pipeline. Its primary use cases include:
- **Instruction Buffering**: Providing a multi-stage buffer to decouple the decode stage from execution, allowing for smoother instruction flow.
- **Dependency Management**: Ensuring that instructions with data dependencies (e.g., register hazards) are held back until their required operands are available.
- **In-Order Dispatch**: Guaranteeing that instructions are issued to execution units in the correct program order, even if they arrive at the launcher out of sequence or are delayed by resource locks.
- **Resource Arbitration**: Managing access to shared execution resources by arbitrating between multiple pending instructions across different pipeline stages.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-29 | Foez Ahmed | Initial version                                        |
| 1.0      | 2026-08-29 | Foez Ahmed | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
