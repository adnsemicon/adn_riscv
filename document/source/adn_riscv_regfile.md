# adn_riscv_regfile (module)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: adn_riscv_regfile.sv

## Top IO

<img src="./adn_riscv_regfile_top.svg">

## Parameters

|Name|Type|Dimension|Default|Description|
|-|-|-|-|-|
|NUM_ZERO|int||1||
|OUTPUT_PL|bit||0||
|LOCKS_EN|bit||1||
|NUM_RD|int||adn_riscv_pkg::generic_NUM_RD||
|NUM_RS|int||adn_riscv_pkg::generic_NUM_RS||
|NUM_REG|int||adn_riscv_pkg::generic_NUM_REG||
|DATA_WIDTH|int||adn_riscv_pkg::generic_DATA_WIDTH||
|ridx_t|type||adn_riscv_pkg::generic_ridx_t||
|data_t|type||adn_riscv_pkg::generic_data_t||
|locks_t|type||adn_riscv_pkg::generic_locks_t||


## Ports

|Name|Direction|Type|Dimension|Description|
|-|-|-|-|-|
|arst_ni|input|logic||Asynchronous reset, active low|
|clk_i|input|logic||System clock|
|rs_addr_i|input|ridx_t [NUM_RS-1:0]||Read source addresses|
|rs_data_o|output|data_t [NUM_RS-1:0]||Read source data outputs|
|rd_addr_i|input|ridx_t [NUM_RD-1:0]||Write destination addresses|
|rd_data_i|input|data_t [NUM_RD-1:0]||Write destination data inputs|
|rd_we_i|input|logic [NUM_RD-1:0]||Write enable signals|
|rl_addr_i|input|ridx_t [NUM_RD-1:0]||Register lock addresses|
|rl_en_i|input|logic [NUM_RD-1:0]||Register lock enable signals|
|locks_o|output|locks_t||Current lock status vector|


## Description

### Purpose
This module implements a parameterized RISC-V register file supporting multiple read and write
ports, optional register locking mechanisms, and configurable data widths. It provides asynchronous
reset capabilities and handles transparent read-after-write behavior via internal combinatorial
forwarding logic.

### Use Case
The `adn_riscv_regfile` is designed to serve as the primary architectural state storage in a RISC-V
processor pipeline. Its primary use cases include:
- **General Purpose Register (GPR) File:** Providing high-speed access for integer arithmetic units.
- **Pipeline Integration:** Supporting multiple read/write ports to facilitate concurrent
instruction dispatch and write-back.
- **Hazard Management:** Utilizing internal combinatorial forwarding to ensure that read operations
immediately reflect pending writes within the same cycle.
- **Resource Locking:** Enabling atomic operations or synchronization primitives by tracking
register availability via the optional locking mechanism.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-14 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-08-14 | Foez Ahmed      | Stable release                                         |
| 1.1      | 2026-08-15 | Foez Ahmed      | Added optional output pipelining feature               |

Author : Foez Ahmed (foez.official@gmail.com)
