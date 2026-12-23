.align 2
.global _start
_start:

    li x4, 0x00000000ffffffff
    li x16, 0x00000000ffffffff
    j .Lbne_0_entry
.Lbne_0_bwd:
    addi x16, x16, -494
    j .Lbne_0_done
.Lbne_0_entry:
    bne x4, x16, .Lbne_0_bwd
    addi x16, x16, 621
.Lbne_0_done:

    li x24, 0xd9110d2c008a05a6
    li x27, 0x623238acc324c985
    j .Lbne_1_entry
.Lbne_1_bwd:
    addi x24, x24, -1111
    addi x1, x1, -1957
    addi x1, x1, 613
    j .Lbne_1_done
.Lbne_1_entry:
    bne x24, x27, .Lbne_1_bwd
    addi x24, x24, 1237
.Lbne_1_done:

    li x24, 0xc381e88f8712b8bc
    li x13, 0x38c0c8fd8712b8bc
    bne x24, x13, .Lbne_2_fwd
    addi x16, x16, 217
    addi x31, x31, -862
    addi x30, x30, -1960
    addi x14, x14, 1383
.Lbne_2_fwd:

    li x6, 0x4be03db0dc2574bd
    li x11, 0xb94067edfe175330
    j .Lbne_3_entry
.Lbne_3_bwd:
    addi x11, x11, 908
    addi x17, x17, 1352
    addi x30, x30, 698
    addi x7, x7, -806
    j .Lbne_3_done
.Lbne_3_entry:
    bne x6, x11, .Lbne_3_bwd
    addi x11, x11, 1621
.Lbne_3_done:

    li x31, 0x7af027bc08d6af57
    li x25, 0x7af027bc08d6af57
    bne x31, x25, .Lbne_4_fwd
    addi x8, x8, 999
    addi x18, x18, 1568
    addi x23, x23, 1130
.Lbne_4_fwd:

    li x23, 0xc74803e31ba16215
    li x5, 0x29e821a41ba16215
    j .Lbne_5_entry
.Lbne_5_bwd:
    addi x13, x13, -43
    addi x23, x23, 1427
    addi x20, x20, 382
    j .Lbne_5_done
.Lbne_5_entry:
    bne x23, x5, .Lbne_5_bwd
    addi x13, x13, -531
.Lbne_5_done:

    li x10, 0xffffffffffffffff
    li x14, 0x0000000000000001
    bne x10, x14, .Lbne_6_fwd
    addi x30, x30, 1476
    addi x15, x15, 1679
    addi x9, x9, 653
.Lbne_6_fwd:

    li x24, 0xf463b337d20b5d59
    j .Lbne_7_entry
.Lbne_7_bwd:
    addi x29, x29, 986
    addi x14, x14, 1843
    j .Lbne_7_done
.Lbne_7_entry:
    bne x0, x24, .Lbne_7_bwd
    addi x29, x29, 1796
.Lbne_7_done:

    li x12, 0x6a17b9af5b569643
    li x26, 0x6a17b9af5b569643
    j .Lbne_8_entry
.Lbne_8_bwd:
    addi x12, x12, 158
    addi x15, x15, 410
    addi x1, x1, 1248
    j .Lbne_8_done
.Lbne_8_entry:
    bne x12, x26, .Lbne_8_bwd
    addi x12, x12, -2042
.Lbne_8_done:

    li x11, 0x8d103ed3cc667e97
    j .Lbne_9_entry
.Lbne_9_bwd:
    addi x26, x26, 1297
    j .Lbne_9_done
.Lbne_9_entry:
    bne x11, x11, .Lbne_9_bwd
    addi x26, x26, 1439
.Lbne_9_done:
