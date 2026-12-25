.section .text
.align 2
.global _start
_start:

    li x25, 0xeee133ea6e883110
    srliw x1, x25, 15

    li x12, 0xffffffffffffffff
    srliw x17, x12, 28

    li x16, 0x237c9540299bf22d
    srliw x9, x16, 8

    li x23, 0x3d90fd276697f21e
    srliw x28, x23, 7

    li x19, 0x7fffffffffffffff
    srliw x13, x19, 25

    li x31, 0x2fcf9616f48fe7d3
    srliw x20, x31, 2

    li x1, 0xaeecb544377054cf
    srliw x3, x1, 2

    li x28, 0x464a8296d67e8ecf
    srliw x31, x28, 7

    li x6, 0x7eb9d1c83bb42d9d
    srliw x11, x6, 28

    li x10, 0xd1f559af3c593e7f
    srliw x24, x10, 18
