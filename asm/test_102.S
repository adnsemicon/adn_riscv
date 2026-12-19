.global _GPR_00;    _GPR_00: .dword 0x0000000000000000;
.global _GPR_01;    _GPR_01: .dword 0x0000000012345678;

.align 2
.global _EXP_MEM_START
_EXP_MEM_START:
  .word 0x12345678

.align 2
.global _GOT_MEM_START
_GOT_MEM_START:
  .word 0x00000000

.align 2
.global _start
_start:
  la x30, _EXP_MEM_START
  la x31, _GOT_MEM_START
  lw x1, 0(x30)
  sw x1, 0(x31)
