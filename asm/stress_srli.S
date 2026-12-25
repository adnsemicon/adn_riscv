.section .text
.align 2
.global _start
_start:

    li x15, 0xf0a3a66861e1e80d
    srli x28, x15, 55

    li x10, 0x20572aeb70293815
    srli x25, x10, 62

    li x7, 0x68815fda88b7cc6b
    srli x13, x7, 15

    li x17, 0x8f332483bfe4440e
    srli x18, x17, 0

    li x28, 0xa0a5951807e30f11
    srli x12, x28, 31

    li x13, 0x8ad6c1c425fe3a18
    srli x16, x13, 25

    li x19, 0xd51536644039d142
    srli x17, x19, 57

    li x22, 0x1f2e490cdb0f0126
    srli x10, x22, 26

    li x13, 0xe76db5ef1baf02cf
    srli x24, x13, 3

    srli x7, x0, 17
