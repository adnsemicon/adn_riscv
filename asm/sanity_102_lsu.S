.align 2
.global _src
_src:
  .word 0x12345678

.align 2
.global _dst
_dst:
  .word 0x00000000

.align 2
.global _start
_start:
  la x30, _src
  la x31, _dst
  lw x1, 0(x30)
  sw x1, 0(x31)
