.align 2
.global _start
_start:

    lla x5, .Ljalr_0_fwd
    addi x5, x5, -2009
    jalr x4, 2010(x5)
    addi x1, x1, 1612
    addi x27, x27, -452
    addi x14, x14, 441
    addi x25, x25, 1095
.Ljalr_0_fwd:

    j .Ljalr_1_entry
.Ljalr_1_bwd:
    j .Ljalr_1_done
.Ljalr_1_entry:
    lla x1, .Ljalr_1_bwd
    addi x1, x1, 174
    jalr x17, -174(x1)
    addi x21, x21, 170
.Ljalr_1_done:

    j .Ljalr_2_entry
.Ljalr_2_bwd:
    addi x18, x18, -1094
    addi x12, x12, -1103
    addi x22, x22, -1152
    j .Ljalr_2_done
.Ljalr_2_entry:
    lla x1, .Ljalr_2_bwd
    addi x1, x1, -1409
    jalr x24, 1409(x1)
    addi x25, x25, -166
.Ljalr_2_done:

    j .Ljalr_3_entry
.Ljalr_3_bwd:
    addi x4, x4, 996
    addi x11, x11, 1621
    j .Ljalr_3_done
.Ljalr_3_entry:
    lla x31, .Ljalr_3_bwd
    addi x31, x31, 1229
    jalr x0, -1229(x31)
    addi x24, x24, 1939
.Ljalr_3_done:

    lla x23, .Ljalr_4_fwd
    addi x23, x23, 494
    jalr x27, -493(x23)
    addi x19, x19, 1448
    addi x2, x2, -81
    addi x8, x8, 999
    addi x26, x26, -393
.Ljalr_4_fwd:

    lla x14, .Ljalr_5_fwd
    addi x14, x14, -1021
    jalr x23, 1021(x14)
    addi x12, x12, -43
    addi x24, x24, -1927
    addi x16, x16, -1870
    addi x10, x10, 834
.Ljalr_5_fwd:

    j .Ljalr_6_entry
.Ljalr_6_bwd:
    addi x13, x13, 57
    j .Ljalr_6_done
.Ljalr_6_entry:
    lla x28, .Ljalr_6_bwd
    addi x28, x28, 667
    jalr x25, -667(x28)
    addi x12, x12, 1854
.Ljalr_6_done:

    j .Ljalr_7_entry
.Ljalr_7_bwd:
    addi x17, x17, 1137
    j .Ljalr_7_done
.Ljalr_7_entry:
    lla x28, .Ljalr_7_bwd
    addi x28, x28, 2003
    jalr x29, -2002(x28)
    addi x18, x18, -1207
.Ljalr_7_done:

    lla x14, .Ljalr_8_fwd
    addi x14, x14, 412
    jalr x30, -411(x14)
    addi x15, x15, 410
    addi x1, x1, 1248
    addi x8, x8, 555
.Ljalr_8_fwd:

    j .Ljalr_9_entry
.Ljalr_9_bwd:
    j .Ljalr_9_done
.Ljalr_9_entry:
    lla x6, .Ljalr_9_bwd
    addi x6, x6, -43
    jalr x11, 43(x6)
    addi x28, x28, -1980
.Ljalr_9_done:
