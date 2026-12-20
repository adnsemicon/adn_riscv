# vip/riscv_decode.sv  (include)

### Source: riscv_decode.sv

## Parameters

_None_


## Macros

|Name|Args|Description|Preview|
|-|-|-|-|
|IMMA|||`define IMMA    imm: {58'b0, code[25:20]}|
|IMMB|||`define IMMB    imm: {{51{code[31]}}, code[31], code[7], code[30:25], code[11:8], 1'b0}|
|IMMC|||`define IMMC    imm: {47'b0, code[19:15], code[31:20]}|
|IMMI|||`define IMMI    imm: {{52{code[31]}}, code[31:20]}|
|IMMJ|||`define IMMJ    imm: {{43{code[31]}}, code[31], code[19:12], code[20], code[30:21], 1'b0}|
|IMMR|||`define IMMR    imm: {61'b0, code[14:12]}|
|IMMS|||`define IMMS    imm: {{52{code[31]}}, code[31:25], code[11:7]}|
|IMMT|||`define IMMT    imm: {62'b0, code[26:26], code[25:25]}|
|IMMU|||`define IMMU    imm: {{32{code[31]}},code[31:12], 12'b0}|
|FS3|||`define FS3     rs3: {27'b1, code[31:27]}|
|FS2|||`define FS2     rs2: {27'b1, code[24:20]}|
|FS1|||`define FS1     rs1: {27'b1, code[19:15]}|
|FD|||`define FD      rd : {27'b1, code[11:7]}|
|RS2|||`define RS2     rs2: {27'b0, code[24:20]}|
|RS1|||`define RS1     rs1: {27'b0, code[19:15]}|
|RD|||`define RD      rd : {27'b0, code[11:7]}|


## Description

_No top-level description found._
