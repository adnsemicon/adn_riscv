.align 2
.global _start
_start:

    li x4, 0x00000000ffffffff
    li x16, 0x00000000ffffffff
    j .Lbeq_0_entry
.Lbeq_0_bwd:
    addi x16, x16, -494
    j .Lbeq_0_done
.Lbeq_0_entry:
    beq x4, x16, .Lbeq_0_bwd
    addi x16, x16, 621
.Lbeq_0_done:

    li x24, 0xd9110d2c008a05a6
    li x27, 0x623238acc324c985
    j .Lbeq_1_entry
.Lbeq_1_bwd:
    addi x24, x24, -1111
    addi x1, x1, -1957
    addi x1, x1, 613
    j .Lbeq_1_done
.Lbeq_1_entry:
    beq x24, x27, .Lbeq_1_bwd
    addi x24, x24, 1237
.Lbeq_1_done:

    li x24, 0xc381e88f8712b8bc
    li x13, 0x38c0c8fd8712b8bc
    beq x24, x13, .Lbeq_2_fwd
    addi x16, x16, 217
    addi x31, x31, -862
    addi x30, x30, -1960
    addi x14, x14, 1383
.Lbeq_2_fwd:

    li x6, 0x4be03db0dc2574bd
    li x11, 0xb94067edfe175330
    j .Lbeq_3_entry
.Lbeq_3_bwd:
    addi x11, x11, 908
    addi x17, x17, 1352
    addi x30, x30, 698
    addi x7, x7, -806
    j .Lbeq_3_done
.Lbeq_3_entry:
    beq x6, x11, .Lbeq_3_bwd
    addi x11, x11, 1621
.Lbeq_3_done:

    li x31, 0x7af027bc08d6af57
    li x25, 0x7af027bc08d6af57
    beq x31, x25, .Lbeq_4_fwd
    addi x8, x8, 999
    addi x18, x18, 1568
    addi x23, x23, 1130
.Lbeq_4_fwd:

    li x23, 0xc74803e31ba16215
    li x5, 0x29e821a41ba16215
    j .Lbeq_5_entry
.Lbeq_5_bwd:
    addi x13, x13, -43
    addi x23, x23, 1427
    addi x20, x20, 382
    j .Lbeq_5_done
.Lbeq_5_entry:
    beq x23, x5, .Lbeq_5_bwd
    addi x13, x13, -531
.Lbeq_5_done:

    li x10, 0xffffffffffffffff
    li x14, 0x0000000000000001
    beq x10, x14, .Lbeq_6_fwd
    addi x30, x30, 1476
    addi x15, x15, 1679
    addi x9, x9, 653
.Lbeq_6_fwd:

    li x24, 0xf463b337d20b5d59
    j .Lbeq_7_entry
.Lbeq_7_bwd:
    addi x29, x29, 986
    addi x14, x14, 1843
    j .Lbeq_7_done
.Lbeq_7_entry:
    beq x0, x24, .Lbeq_7_bwd
    addi x29, x29, 1796
.Lbeq_7_done:

    li x12, 0x6a17b9af5b569643
    li x26, 0x6a17b9af5b569643
    j .Lbeq_8_entry
.Lbeq_8_bwd:
    addi x12, x12, 158
    addi x15, x15, 410
    addi x1, x1, 1248
    j .Lbeq_8_done
.Lbeq_8_entry:
    beq x12, x26, .Lbeq_8_bwd
    addi x12, x12, -2042
.Lbeq_8_done:

    li x11, 0x8d103ed3cc667e97
    j .Lbeq_9_entry
.Lbeq_9_bwd:
    addi x26, x26, 1297
    j .Lbeq_9_done
.Lbeq_9_entry:
    beq x11, x11, .Lbeq_9_bwd
    addi x26, x26, 1439
.Lbeq_9_done:
