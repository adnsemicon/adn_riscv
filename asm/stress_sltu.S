.section .text
.align 2
.global _start
_start:

    li x13, 0x02311cea1a54fec6
    li x21, 0xa843a823bab24193
    sltu x31, x13, x21

    li x17, 0x4cc3e66870b44e18
    li x3, 0x19cb517bd7a6965b
    sltu x22, x17, x3

    li x17, 0x25f9672969617062
    sltu x14, x17, x17

    li x9, 0xb2073b397aeae92e
    li x26, 0x36e2f04e7dc7922e
    sltu x3, x9, x26

    li x23, 0x9b1143322d18be2f
    li x30, 0xe141cd02bd3caa1f
    sltu x31, x23, x30

    li x9, 0xb0aae07c874a9033
    li x3, 0xcfdc3a81c2eba580
    sltu x28, x9, x3

    li x20, 0x20bf83611e4fed4c
    li x31, 0x41a7fb5fb2c6fbd0
    sltu x13, x20, x31

    li x5, 0x1dbb2fb1af4cdfb5
    li x3, 0x80c5b52f330c29c0
    sltu x14, x5, x3

    li x27, 0x0000000000000000
    li x20, 0x9d892a6dd27c3a5b
    sltu x19, x27, x20

    li x5, 0xfc286e97a02ac240
    li x14, 0x99e43e9444e20d0d
    sltu x14, x5, x14
