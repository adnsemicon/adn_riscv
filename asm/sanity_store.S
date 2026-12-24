.align 2
.global _start
_start:

    li x5, 0x80001000

    li x6, 0x1122334455667788
    sd x6, 0(x5)

    li x7, 0xaa
    sb x7, 0(x5)
    sb x7, 1(x5)