.section .text
.align 2
.global _start
_start:

    li x13, 0x01a5f41eaea6035c
    li x18, 0x01a5f41eaea6035c
    beq x13, x18, .Lbeq_0_fwd
    addi x27, x27, 1972
    addi x20, x20, 1587
.Lbeq_0_fwd:

    li x28, 0x15cdd3570dd49263
    li x23, 0x15cdd3570dd49263
    j .Lbeq_1_entry
.Lbeq_1_bwd:
    addi x24, x24, -1650
    addi x6, x6, -103
    addi x15, x15, 90
    addi x28, x28, 384
    j .Lbeq_1_done
.Lbeq_1_entry:
    beq x28, x23, .Lbeq_1_bwd
    addi x24, x24, -1609
.Lbeq_1_done:

    li x28, 0xe9a33aee4a6d4bfd
    beq x28, x28, .Lbeq_2_fwd
    addi x12, x12, 1130
    addi x29, x29, 1130
.Lbeq_2_fwd:

    li x4, 0x3ad4e5cb8cd262ee
    beq x4, x4, .Lbeq_3_fwd
    addi x15, x15, 1433
.Lbeq_3_fwd:

    li x17, 0x18955b0b81e9acce
    li x26, 0x18955b0b81e9acce
    j .Lbeq_4_entry
.Lbeq_4_bwd:
    addi x6, x6, 169
    addi x17, x17, -1438
    addi x11, x11, -1451
    addi x12, x12, 1931
    j .Lbeq_4_done
.Lbeq_4_entry:
    beq x17, x26, .Lbeq_4_bwd
    addi x6, x6, -405
.Lbeq_4_done:

    li x13, 0xe08e9cd2a64bfcaf
    beq x13, x13, .Lbeq_5_fwd
    addi x5, x5, -1625
    addi x12, x12, 247
.Lbeq_5_fwd:

    li x24, 0x0000000000000000
    beq x0, x24, .Lbeq_6_fwd
    addi x16, x16, 888
    addi x11, x11, 1431
    addi x25, x25, -862
    addi x6, x6, -1638
.Lbeq_6_fwd:

    li x28, 0x1f962d50518ef8c9
    li x9, 0x1f962d5089405803
    j .Lbeq_7_entry
.Lbeq_7_bwd:
    addi x27, x27, 1850
    addi x24, x24, 334
    addi x11, x11, 256
    j .Lbeq_7_done
.Lbeq_7_entry:
    beq x28, x9, .Lbeq_7_bwd
    addi x27, x27, -24
.Lbeq_7_done:

    li x29, 0xe85d4a78d2e0f22e
    li x20, 0x89484847d2e0f22e
    j .Lbeq_8_entry
.Lbeq_8_bwd:
    addi x8, x8, -1229
    j .Lbeq_8_done
.Lbeq_8_entry:
    beq x29, x20, .Lbeq_8_bwd
    addi x8, x8, 150
.Lbeq_8_done:

    li x3, 0x5c0972b15822f194
    li x21, 0x5c8f8d9a5822f194
    beq x3, x21, .Lbeq_9_fwd
    addi x29, x29, 659
    addi x30, x30, -1129
    addi x11, x11, -421
.Lbeq_9_fwd:
