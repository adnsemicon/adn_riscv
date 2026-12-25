.section .text
.align 2
.global _start
_start:

    j .Ljalr_0_entry
.Ljalr_0_bwd:
    j .Ljalr_0_done
.Ljalr_0_entry:
    la x29, .Ljalr_0_bwd
    addi x29, x29, -955
    jalr x2, 956(x29)
    addi x17, x17, -743
.Ljalr_0_done:

    la x22, .Ljalr_1_fwd
    addi x22, x22, 1316
    jalr x19, -1315(x22)
    addi x1, x1, 2007
    addi x6, x6, 1674
    addi x11, x11, -1124
.Ljalr_1_fwd:

    j .Ljalr_2_entry
.Ljalr_2_bwd:
    addi x2, x2, -1574
    addi x14, x14, -285
    j .Ljalr_2_done
.Ljalr_2_entry:
    la x11, .Ljalr_2_bwd
    addi x11, x11, -1945
    jalr x1, 1946(x11)
    addi x30, x30, 463
.Ljalr_2_done:

    j .Ljalr_3_entry
.Ljalr_3_bwd:
    addi x5, x5, -608
    addi x4, x4, -422
    j .Ljalr_3_done
.Ljalr_3_entry:
    la x7, .Ljalr_3_bwd
    addi x7, x7, -1999
    jalr x5, 2000(x7)
    addi x12, x12, 92
.Ljalr_3_done:

    j .Ljalr_4_entry
.Ljalr_4_bwd:
    addi x2, x2, 944
    j .Ljalr_4_done
.Ljalr_4_entry:
    la x24, .Ljalr_4_bwd
    addi x24, x24, -1632
    jalr x12, 1632(x24)
    addi x21, x21, -1034
.Ljalr_4_done:

    j .Ljalr_5_entry
.Ljalr_5_bwd:
    addi x19, x19, 853
    j .Ljalr_5_done
.Ljalr_5_entry:
    la x3, .Ljalr_5_bwd
    addi x3, x3, -1814
    jalr x2, 1815(x3)
    addi x16, x16, -420
.Ljalr_5_done:

    la x1, .Ljalr_6_fwd
    addi x1, x1, -3
    jalr x28, 4(x1)
    addi x8, x8, 769
    addi x21, x21, 665
    addi x18, x18, -805
    addi x28, x28, -1687
.Ljalr_6_fwd:

    j .Ljalr_7_entry
.Ljalr_7_bwd:
    addi x19, x19, -667
    addi x26, x26, -1338
    j .Ljalr_7_done
.Ljalr_7_entry:
    la x15, .Ljalr_7_bwd
    addi x15, x15, 9
    jalr x22, -8(x15)
    addi x19, x19, -40
.Ljalr_7_done:

    j .Ljalr_8_entry
.Ljalr_8_bwd:
    addi x15, x15, -1543
    addi x11, x11, -975
    addi x5, x5, 2013
    j .Ljalr_8_done
.Ljalr_8_entry:
    la x16, .Ljalr_8_bwd
    addi x16, x16, 1563
    jalr x16, -1562(x16)
    addi x6, x6, -697
.Ljalr_8_done:

    j .Ljalr_9_entry
.Ljalr_9_bwd:
    addi x17, x17, 214
    addi x10, x10, -1353
    addi x17, x17, 474
    j .Ljalr_9_done
.Ljalr_9_entry:
    la x5, .Ljalr_9_bwd
    addi x5, x5, -476
    jalr x5, 476(x5)
    addi x17, x17, 1865
.Ljalr_9_done:
