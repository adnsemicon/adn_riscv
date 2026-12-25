.section .text
.align 2
.global _start
_start:

    li x16, 0xdfbaaafa6940776c
    slliw x22, x16, 19

    li x29, 0x2b6c57637c0b03ee
    slliw x9, x29, 29

    li x17, 0x9733ef95bea7c879
    slliw x2, x17, 27

    li x22, 0x00000000ffffffff
    slliw x4, x22, 1

    li x10, 0xa2cf179f66e47927
    slliw x10, x10, 17

    li x13, 0xe2d28da83cbb5615
    slliw x19, x13, 21

    li x4, 0x0000000100000000
    slliw x17, x4, 23

    li x3, 0xbc2e9ff5a72f6600
    slliw x29, x3, 17

    li x14, 0x2c1ffacc6653c3b7
    slliw x22, x14, 30

    li x21, 0xf6bad673423e96d0
    slliw x16, x21, 15
