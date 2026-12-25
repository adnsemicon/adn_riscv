.section .text
.align 2
.global _start
_start:

    li x31, 0x00000000000003a7
    sltiu x20, x31, 1833

    li x21, 0x0000000000000604
    sltiu x24, x21, 1400

    li x13, 0x00000000000000aa
    sltiu x16, x13, 1488

    li x9, 0x0000000000000520
    sltiu x25, x9, -1759

    li x14, 0xfffffffffffff724
    sltiu x27, x14, 1645

    li x25, 0x0000000000000da4
    sltiu x1, x25, 583

    li x8, 0x0000000000000184
    sltiu x19, x8, -311

    li x19, 0x0000000000000510
    sltiu x4, x19, 392

    li x8, 0xfffffffffffff136
    sltiu x16, x8, -1979

    li x29, 0x0000000000000132
    sltiu x13, x29, -643
