.section .text
.align 2
.global _start
_start:

    j .Ljal_0_entry
.Ljal_0_bwd:
    addi x10, x10, -1732
    addi x14, x14, -1418
    addi x18, x18, -602
    j .Ljal_0_done
.Ljal_0_entry:
    jal x22, .Ljal_0_bwd
    addi x29, x29, -207
.Ljal_0_done:

    j .Ljal_1_entry
.Ljal_1_bwd:
    addi x16, x16, 142
    j .Ljal_1_done
.Ljal_1_entry:
    jal x9, .Ljal_1_bwd
    addi x2, x2, 1988
.Ljal_1_done:

    j .Ljal_2_entry
.Ljal_2_bwd:
    addi x17, x17, 1780
    addi x28, x28, -593
    j .Ljal_2_done
.Ljal_2_entry:
    jal x0, .Ljal_2_bwd
    addi x28, x28, 1439
.Ljal_2_done:

    jal x23, .Ljal_3_fwd
    addi x9, x9, 1578
.Ljal_3_fwd:

    jal x13, .Ljal_4_fwd
    addi x8, x8, -575
    addi x25, x25, -1846
    addi x8, x8, 1810
    addi x10, x10, 810
.Ljal_4_fwd:

    jal x12, .Ljal_5_fwd
    addi x5, x5, -1383
    addi x8, x8, -1740
    addi x10, x10, 301
.Ljal_5_fwd:

    j .Ljal_6_entry
.Ljal_6_bwd:
    addi x6, x6, 51
    addi x28, x28, -592
    addi x7, x7, -275
    j .Ljal_6_done
.Ljal_6_entry:
    jal x27, .Ljal_6_bwd
    addi x26, x26, -1745
.Ljal_6_done:

    j .Ljal_7_entry
.Ljal_7_bwd:
    addi x1, x1, -1378
    j .Ljal_7_done
.Ljal_7_entry:
    jal x14, .Ljal_7_bwd
    addi x16, x16, -562
.Ljal_7_done:

    jal x23, .Ljal_8_fwd
    addi x3, x3, -241
    addi x21, x21, 639
.Ljal_8_fwd:

    jal x21, .Ljal_9_fwd
    addi x7, x7, -754
.Ljal_9_fwd:
