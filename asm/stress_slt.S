.section .text
.align 2
.global _start
_start:

    li x8, 0x4207158a69b48c0e
    li x18, 0xbd512b39498afb13
    slt x23, x8, x18

    li x17, 0x7c5d00bee9f9fa5b
    li x27, 0x7dcada54d4620a8b
    slt x26, x17, x27

    li x27, 0x7fffffffffffffff
    li x5, 0xbaec1fcf3aaeb5ed
    slt x25, x27, x5

    li x6, 0xf3c151a4c652fc97
    li x16, 0xffffffff80000000
    slt x1, x6, x16

    li x5, 0x7fffffffffffffff
    slt x11, x0, x5

    li x22, 0xed10e6b8f837a7d6
    li x3, 0xadd763fa8d86850e
    slt x27, x22, x3

    li x7, 0x7ace77832dd5ad98
    li x16, 0xdb9be515b444090f
    slt x26, x7, x16

    li x13, 0xab3007941fb0975f
    li x5, 0x820062ecae94e386
    slt x3, x13, x5

    li x25, 0x1b17a7547aac3fa2
    li x7, 0xe7c7999c9d173f5b
    slt x31, x25, x7

    li x10, 0xef65f0f8e350835f
    li x16, 0xde72428749e133b0
    slt x12, x10, x16
