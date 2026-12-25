.section .text
.align 2
.global _start
_start:

    li x11, 0xe7db782c4ddf19cb
    li x13, 0xcb7bf9400f0d49ca
    sraw x5, x11, x13

    li x9, 0x3b1ec2f0266a1d83
    li x4, 0x8000000000000000
    sraw x20, x9, x4

    li x3, 0x3a519f3ccb200053
    li x5, 0x0eb4feae1e837f23
    sraw x22, x3, x5

    li x3, 0x7fffffffffffffff
    li x7, 0x408b4204b6cbe1de
    sraw x12, x3, x7

    li x15, 0x31de54a5c3d4a267
    li x2, 0x744ab1fc5b73ee9a
    sraw x27, x15, x2

    li x24, 0xd4fed5423e973b1f
    li x5, 0x57fd0e22e09ab5f2
    sraw x24, x24, x5

    li x7, 0x0000000080000000
    li x15, 0x4dc696d98842c61c
    sraw x11, x7, x15

    li x23, 0x50de36d75a151335
    li x26, 0x82e0766d78a81fb3
    sraw x21, x23, x26

    li x23, 0x911acc7b4d5dd136
    li x8, 0xb61e093d8c6c6764
    sraw x1, x23, x8

    li x10, 0x229be15026f90507
    li x29, 0x9cae8b34d00a2b41
    sraw x9, x10, x29
