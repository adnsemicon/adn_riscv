.section .text
.align 2
.global _start
_start:

    li x1, 0x1d07d20c23b26ad1
    li x7, 0x24adef7dc51d7956
    xor x24, x1, x7

    li x22, 0x0000000000000001
    li x4, 0x44f34f873fbb550a
    xor x2, x22, x4

    li x23, 0x0000000080000000
    li x1, 0xa36cbfa7b85544ca
    xor x3, x23, x1

    li x6, 0xe3608ec683e6a37a
    li x21, 0x1cb9eea1f2dc18c6
    xor x15, x6, x21

    li x8, 0x939ef122add31ecc
    li x17, 0x79bffa4687198e7a
    xor x22, x8, x17

    li x25, 0x4d7be03fa1fa8df8
    li x19, 0x999f975c0dcef328
    xor x26, x25, x19

    li x11, 0x46453b166f42bff6
    li x15, 0x89f0f4a1401b0277
    xor x7, x11, x15

    li x16, 0x1a8f973eb578afa0
    li x30, 0xa78826d611aee297
    xor x17, x16, x30

    li x1, 0x27e0b98a21d89737
    li x19, 0xffffffff7fffffff
    xor x23, x1, x19

    li x13, 0xc4731c46d9259496
    li x30, 0x4ad70091e37aca27
    xor x9, x13, x30
