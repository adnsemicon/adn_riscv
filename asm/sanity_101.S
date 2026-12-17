.globl _EXP_MEM_START
.globl _GOT_MEM_START
.align 2

_EXP_MEM_START:
  .word 0x12345678

_GOT_MEM_START:
  .word 0x00000000

.align 2
.globl _start
_start:
  la x30, _EXP_MEM_START
  la x31, _GOT_MEM_START
  lw x1, 0(x30)
  sw x1, 0(x31)
