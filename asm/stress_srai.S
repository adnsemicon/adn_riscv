.section .text
.align 2
.global _start
_start:

    li x23, 0x6fea51ca4fae2cf5
    srai x4, x23, 45

    srai x20, x0, 44

    li x25, 0xaef4259cbb2b92c3
    srai x19, x25, 63

    li x24, 0x00fdfeae8e903fd9
    srai x7, x24, 35

    li x29, 0x68b1f3c984546026
    srai x12, x29, 39

    li x28, 0x3286423887ecbe86
    srai x10, x28, 46

    li x24, 0x67be9998f86668c1
    srai x0, x24, 43

    li x31, 0xa3ee54d43f64c50c
    srai x4, x31, 37

    li x26, 0xa23c4b2727f52fa9
    srai x1, x26, 50

    li x11, 0xc6ad0327d0b93207
    srai x17, x11, 1
