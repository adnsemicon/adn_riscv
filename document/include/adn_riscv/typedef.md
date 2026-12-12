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
|ALL_RV_DEFS|__NM__, __EXT_64__, __EXT_ZIFENCEI__, __EXT_ZICSR__, __EXT_M__, __EXT_A__, __EXT_F__, __EXT_D__, __ADDR_WIDTH__, __NUM_BTB__, __NUM_ILP__, __SUPER__|Macro ALL_RV_DEFS: Generates a complete set of parameterized type definitions and local parameters for a RISC-V core. Parameters: __NM__           - Name prefix for generated symbols __EXT_64__       - Enable RV64 extension __EXT_ZIFENCEI__ - Enable Zifencei extension __EXT_ZICSR__    - Enable Zicsr extension __EXT_M__        - Enable M extension __EXT_A__        - Enable A extension __EXT_F__        - Enable F extension __EXT_D__        - Enable D extension (implies F) __ADDR_WIDTH__   - Address bus width __NUM_BTB__      - Number of BTB entries __NUM_ILP__      - Number of ILP entries __SUPER__        - Enable supervisor mode Defines localparams for each extension, derived widths (DATA_WIDTH, XLEN, FLEN, NUM_REG, REG_IW, NUM_RD, NUM_RS), and typedefs: _ridx_t, _addr_t, _data_t, _locks_t, _encoded_instr_t, _decoded_instr_t, _launch_rsp_t, _execution_op_t, _wb_t.|`define ALL_RV_DEFS(__NM__, __EXT_64__, __EXT_ZIFENCEI__, __EXT_ZICSR__, __EXT_M__, __EXT_A__, __EXT_F__, __EXT_D__, __ADDR_WIDTH__, __NUM_BTB__, __NUM_ILP__, _|


## Description

# adn_riscv/typedef.svh 
This file provides a macro `ALL_RV_DEFS` that generates parameterized type definitions and local
parameters for a RISC-V processor core. It configures ISA extensions (RV64, Zifencei, Zicsr, M, A,
F, D), address width, BTB/ILP entries, supervisor mode, and derives data widths, register counts,
and instruction structure types for decode, launch, execution, and writeback stages.

# adn_riscv/typedef.svh  Case
The `ALL_RV_DEFS` macro generates a complete set of parameterized type definitions and local
parameters for a RISC-V processor core configuration. It accepts 12 arguments: a name prefix
(`__NM__`), boolean flags for ISA extensions (RV64, Zifencei, Zicsr, M, A, F, D), address width
(`__ADDR_WIDTH__`), number of BTB entries (`__NUM_BTB__`), number of ILP entries (`__NUM_ILP__`),
and supervisor mode enable (`__SUPER__`). The macro defines local parameters for each extension,
derives data width (`_DATA_WIDTH`), XLEN, FLEN, register count (`_NUM_REG`), register index width
(`_REG_IW`), number of read ports (`_NUM_RS`), and write ports (`_NUM_RD`). It also declares
typedefs for register index (`_ridx_t`), address (`_addr_t`), data (`_data_t`), register locks
(`_locks_t`)encoded instruction (`_encoded_instr_t`), and packed structures for decoded instruction
(`_decoded_instr_t`), launch response (`_launch_rsp_t`), execution operands (`_execution_op_t`), and
writeback (`_wb_t`). This macro should be invoked once per core instance to establish consistent
type definitions across the design.

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-24 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-08-24 | Foez Ahmed      | Stable release                                         |
| 2.0      | 2026-12-12 | Foez Ahmed      | More flexible type definitions                         |

Author : Foez Ahmed (foez.official@gmail.com)
