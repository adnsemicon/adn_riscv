.align 2
.global _start
_start:

    jal x0, .Ljal_0_fwd
    addi x26, x26, -1189
    addi x4, x4, -50
    addi x1, x1, 1612
    addi x27, x27, -452
.Ljal_0_fwd:

    j .Ljal_1_entry
.Ljal_1_bwd:
    addi x19, x19, 1824
    j .Ljal_1_done
.Ljal_1_entry:
    jal x0, .Ljal_1_bwd
    addi x4, x4, 1645
.Ljal_1_done:

    jal x1, .Ljal_2_fwd
    addi x22, x22, -1161
    addi x14, x14, 926
    addi x1, x1, 114
    addi x8, x8, 1081
.Ljal_2_fwd:

    j .Ljal_3_entry
.Ljal_3_bwd:
    addi x25, x25, -166
    j .Ljal_3_done
.Ljal_3_entry:
    jal x31, .Ljal_3_bwd
    addi x31, x31, -862
.Ljal_3_done:

    j .Ljal_4_entry
.Ljal_4_bwd:
    j .Ljal_4_done
.Ljal_4_entry:
    jal x26, .Ljal_4_bwd
    addi x6, x6, 530
.Ljal_4_done:

    jal x18, .Ljal_5_fwd
    addi x17, x17, 1352
    addi x30, x30, 698
    addi x7, x7, -806
    addi x10, x10, 359
.Ljal_5_fwd:

    j .Ljal_6_entry
.Ljal_6_bwd:
    j .Ljal_6_done
.Ljal_6_entry:
    jal x31, .Ljal_6_bwd
    addi x16, x16, -1054
.Ljal_6_done:

    jal x25, .Ljal_7_fwd
    addi x3, x3, -251
    addi x22, x22, 35
    addi x4, x4, 1141
.Ljal_7_fwd:

    jal x25, .Ljal_8_fwd
    addi x23, x23, 1427
    addi x20, x20, 382
    addi x19, x19, -436
.Ljal_8_fwd:

    j .Ljal_9_entry
.Ljal_9_bwd:
    addi x18, x18, 1721
    j .Ljal_9_done
.Ljal_9_entry:
    jal x10, .Ljal_9_bwd
    addi x28, x28, 198
.Ljal_9_done:
