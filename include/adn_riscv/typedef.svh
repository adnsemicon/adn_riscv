/*

# Purpose
@foez-bhai, describe the purpose of this file


# Use Case
@foez-bhai, describe the usage of this macro

| REVISION | DATE       | AUTHOR          | DESCRIPTION                                            |
|----------|------------|-----------------|--------------------------------------------------------|
| 0.1      | 2026-08-24 | Foez Ahmed      | Initial version                                        |
| 1.0      | 2026-08-24 | Foez Ahmed      | Stable release                                         |
| 2.0      | 2026-12-12 | Foez Ahmed      | More flexible type definitions                         |

Author : Foez Ahmed (foez.official@gmail.com)
This file is part of adnsemicon/adn_riscv
Copyright (c) 2026 ADN Semiconductors
Licensed under the MIT License
See LICENSE file in the project root for full license information

*/

`ifndef __GUARD_ADN_RISCV_TYPEDEF_SVH__
`define __GUARD_ADN_RISCV_TYPEDEF_SVH__ 0

  `include "adn_riscv_pkg.sv"

  // @foez-bhai, describe the macro here
  `define ALL_RV_DEFS(__NM__, __EXT_64__, __EXT_ZIFENCEI__, __EXT_ZICSR__, __EXT_M__, __EXT_A__, __EXT_F__, __EXT_D__, __ADDR_WIDTH__, __NUM_BTB__, __NUM_ILP__, __SUPER__) \
                                                                                                                                                                            \
    localparam bit ``__NM__``_EXT_64       = ``__EXT_64__``;                                                                                                                \
    localparam bit ``__NM__``_EXT_ZIFENCEI = ``__EXT_ZIFENCEI__``;                                                                                                          \
    localparam bit ``__NM__``_EXT_ZICSR    = ``__EXT_ZICSR__``;                                                                                                             \
    localparam bit ``__NM__``_EXT_M        = ``__EXT_M__``;                                                                                                                 \
    localparam bit ``__NM__``_EXT_A        = ``__EXT_A__``;                                                                                                                 \
    localparam bit ``__NM__``_EXT_F        = (``__EXT_F__`` || ``__EXT_D__``);                                                                                              \
    localparam bit ``__NM__``_EXT_D        = ``__EXT_D__``;                                                                                                                 \
                                                                                                                                                                            \
    localparam int ``__NM__``_ADDR_WIDTH   = ``__ADDR_WIDTH__``;                                                                                                            \
    localparam int ``__NM__``_NUM_BTB      = ``__NUM_BTB__``;                                                                                                               \
    localparam int ``__NM__``_NUM_ILP      = ``__NUM_ILP__``;                                                                                                               \
    localparam int ``__NM__``_SUPER        = ``__SUPER__``;                                                                                                                 \
                                                                                                                                                                            \
    localparam int ``__NM__``_DATA_WIDTH   = ((``__EXT_64__`` || ``__EXT_D__``) ? 64 : 32);                                                                                 \
    localparam int ``__NM__``_XLEN         = (``__EXT_64__`` ? 64 : 32);                                                                                                    \
    localparam int ``__NM__``_FLEN         = (``__EXT_D__`` ? 64 : (``__EXT_F__`` ? 32 : 0));                                                                               \
    localparam int ``__NM__``_NUM_REG      = (32 + (32 * (``__NM__``_EXT_F)));                                                                                              \
    localparam int ``__NM__``_REG_IW       = $clog2(``__NM__``_NUM_REG);                                                                                                    \
    localparam int ``__NM__``_NUM_RD       = (1 + ``__SUPER__``);                                                                                                           \
    localparam int ``__NM__``_NUM_RS       = ((1 + ``__SUPER__``) * (2 + ``__NM__``_EXT_F));                                                                                \
                                                                                                                                                                            \
    typedef logic [``__NM__``_REG_IW-1:0]     ``__NM__``_ridx_t;                                                                                                            \
    typedef logic [``__NM__``_ADDR_WIDTH-1:0] ``__NM__``_addr_t;                                                                                                            \
    typedef logic [``__NM__``_DATA_WIDTH-1:0] ``__NM__``_data_t;                                                                                                            \
                                                                                                                                                                            \
    typedef logic [``__NM__``_DATA_WIDTH-1:0] ``__NM__``_encoded_instr_t;                                                                                                   \
                                                                                                                                                                            \
    typedef struct packed {                                                                                                                                                 \
      rv_op_t                        op;        /* Instruction opcode */                                                                                                    \
      ``__NM__``_ridx_t              rd;        /* Destination register index */                                                                                            \
      ``__NM__``_ridx_t              rs1;       /* Source register 1 index */                                                                                               \
      ``__NM__``_ridx_t              rs2;       /* Source register 2 index */                                                                                               \
      ``__NM__``_ridx_t              rs3;       /* Source register 3 index */                                                                                               \
      ``__NM__``_data_t              imm;       /* Immediate value */                                                                                                       \
      ``__NM__``_addr_t              pc;        /* Program counter */                                                                                                       \
      logic [``__NM__``_NUM_REG-1:0] reg_reqs;  /* Register access requests */                                                                                              \
      logic                          mem_op;    /* Memory operation flag */                                                                                                 \
      logic                          blocking;  /* Blocking instruction flag */                                                                                             \
    } ``__NM__``_decoded_instr_t;                                                                                                                                           \
                                                                                                                                                                            \
    typedef struct packed {                                                                                                                                                 \
      rv_op_t           op;   /* Instruction opcode */                                                                                                                      \
      ``__NM__``_ridx_t rd;   /* Destination register index */                                                                                                              \
      ``__NM__``_ridx_t rs1;  /* Source register 1 index */                                                                                                                 \
      ``__NM__``_ridx_t rs2;  /* Source register 2 index */                                                                                                                 \
      ``__NM__``_ridx_t rs3;  /* Source register 3 index */                                                                                                                 \
      ``__NM__``_data_t imm;  /* Immediate value */                                                                                                                         \
      ``__NM__``_addr_t pc;   /* Program counter */                                                                                                                         \
    } ``__NM__``_launch_rsp_t;                                                                                                                                              \
                                                                                                                                                                            \
    typedef struct packed {                                                                                                                                                 \
      rv_op_t           op;   /* Instruction opcode */                                                                                                                      \
      ``__NM__``_ridx_t rd;   /* Destination register index */                                                                                                              \
      ``__NM__``_data_t rs1;  /* Source register 1 data */                                                                                                                  \
      ``__NM__``_data_t rs2;  /* Source register 2 data */                                                                                                                  \
      ``__NM__``_data_t rs3;  /* Source register 3 data */                                                                                                                  \
      ``__NM__``_data_t imm;  /* Immediate value */                                                                                                                         \
      ``__NM__``_addr_t pc;   /* Program counter */                                                                                                                         \
    } ``__NM__``_execution_op_t;                                                                                                                                            \
                                                                                                                                                                            \
    typedef struct packed {                                                                                                                                                 \
      ``__NM__``_ridx_t addr;  /* Destination register index */                                                                                                             \
      ``__NM__``_data_t data;  /* Destination register data */                                                                                                              \
      logic       [1:0] size;  /* Destination register size */                                                                                                              \
      logic             sign;  /* Destination register signedness */                                                                                                        \
    } ``__NM__``_wb_t;                                                                                                                                                      \


`endif
