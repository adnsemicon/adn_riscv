# adn_riscv/typedef.svh  (include)

### Author: Foez Ahmed (foez.official@gmail.com)

### Source: typedef.svh

## Parameters

_None_


## Include Guard

__GUARD_ADN_RISCV_TYPEDEF_SVH__


## Macros

|Name|Args|Description|Preview|
|-|-|-|-|
|ALL_RV_DEFS|__NM__, __EXT_64__, __EXT_ZIFENCEI__, __EXT_ZICSR__, __EXT_M__, __EXT_A__, __EXT_F__, __EXT_D__, __ADDR_WIDTH__, __NUM_BTB__, __NUM_ILP__, __SUPER__||`define ALL_RV_DEFS(__NM__, __EXT_64__, __EXT_ZIFENCEI__, __EXT_ZICSR__, __EXT_M__, __EXT_A__, __EXT_F__, __EXT_D__, __ADDR_WIDTH__, __NUM_BTB__, __NUM_ILP__, _|


## Description

# adn_riscv/typedef.svh 
This file defines the core SystemVerilog data types, structures, and macros used throughout the
ADN-RISCV architecture to ensure consistent data representation and type safety across the design.

# adn_riscv/typedef.svh  Case
This header file serves as the central repository for global type definitions and parameterized
macros within the ADN-RISCV project. By centralizing these definitions, it enforces strict type
consistency across different modules, prevents signal width mismatches, and simplifies the
instantiation of complex instruction structures. It is intended to be included in all design units
that require access to the architecture's standard data types and instruction formats.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-24 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-08-24 | Foez Ahmed      | Stable release                                         |

Author : Foez Ahmed (foez.official@gmail.com)
