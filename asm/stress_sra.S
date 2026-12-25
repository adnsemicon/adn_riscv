.section .text
.align 2
.global _start
_start:

    li x25, 0x000000007fffffff
    li x14, 0xa817f426543c859b
    sra x11, x25, x14

    li x29, 0xc5ed8155a6c40444
    li x30, 0x319ac940efd01861
    sra x15, x29, x30

    li x28, 0x7cffc46c924925d4
    li x25, 0x200e1425d6f9abcd
    sra x27, x28, x25

    li x24, 0x2ed6d44cf0fc4b47
    sra x9, x0, x24

    li x24, 0xf8db903a277f7617
    li x18, 0xf2604f521b1174fa
    sra x29, x24, x18

    li x1, 0xb466120da240998e
    li x29, 0x3a763bf0e9a3788d
    sra x16, x1, x29

    li x15, 0xa99343b657ac78d0
    sra x25, x0, x15

    li x4, 0x0585d23f95d9ad91
    li x10, 0x3c5467166d6bbc9c
    sra x15, x4, x10

    li x12, 0x7706c34ac78bce5b
    li x4, 0x0c607fe9a4d5daf8
    sra x2, x12, x4

    li x5, 0x0b83c7057a9abb94
    li x6, 0xc700c80c3d3bc16b
    sra x24, x5, x6
