.section .text
.align 2
.global _start
_start:

    li x24, 0x000000007fffffff
    li x11, 0x0000000080000000
    j .Lbne_0_entry
.Lbne_0_bwd:
    addi x31, x31, -614
    addi x8, x8, -1779
    j .Lbne_0_done
.Lbne_0_entry:
    bne x24, x11, .Lbne_0_bwd
    addi x31, x31, 1884
.Lbne_0_done:

    li x20, 0xdf0a47f9b5f3e009
    li x24, 0xdf0a47f9b5f3e008
    bne x20, x24, .Lbne_1_fwd
    addi x1, x1, 1263
    addi x4, x4, 138
.Lbne_1_fwd:

    li x11, 0x6fdfa20f6026b2f0
    li x21, 0x6fdfa20f6026b2f1
    j .Lbne_2_entry
.Lbne_2_bwd:
    addi x21, x21, 823
    addi x7, x7, -1400
    j .Lbne_2_done
.Lbne_2_entry:
    bne x11, x21, .Lbne_2_bwd
    addi x21, x21, 1821
.Lbne_2_done:

    li x9, 0x2140005285a96bf9
    li x7, 0x2140005285a96bf9
    bne x9, x7, .Lbne_3_fwd
    addi x14, x14, -1500
    addi x20, x20, -1487
    addi x1, x1, -580
.Lbne_3_fwd:

    li x14, 0x97aa8d447f3822a1
    li x15, 0x08c584567d1cf870
    bne x14, x15, .Lbne_4_fwd
    addi x3, x3, -1501
    addi x12, x12, 856
.Lbne_4_fwd:

    li x22, 0x876ef9a707a2eca2
    li x4, 0x876ef9a707a2eca2
    j .Lbne_5_entry
.Lbne_5_bwd:
    addi x15, x15, -1242
    j .Lbne_5_done
.Lbne_5_entry:
    bne x22, x4, .Lbne_5_bwd
    addi x15, x15, 1587
.Lbne_5_done:

    li x19, 0x84db8bc6d1d6e349
    li x2, 0x84db8bc6d1d6e348
    j .Lbne_6_entry
.Lbne_6_bwd:
    addi x25, x25, -1597
    addi x23, x23, 1764
    addi x19, x19, 94
    addi x23, x23, 623
    j .Lbne_6_done
.Lbne_6_entry:
    bne x19, x2, .Lbne_6_bwd
    addi x25, x25, 1463
.Lbne_6_done:

    li x17, 0x59514dddc028d2ae
    li x9, 0x59514dddeeb0b5f2
    j .Lbne_7_entry
.Lbne_7_bwd:
    addi x14, x14, 1908
    j .Lbne_7_done
.Lbne_7_entry:
    bne x17, x9, .Lbne_7_bwd
    addi x14, x14, -541
.Lbne_7_done:

    li x15, 0x70d739f69ddcc11c
    li x25, 0x70d739f69ddcc11c
    bne x15, x25, .Lbne_8_fwd
    addi x19, x19, -1658
.Lbne_8_fwd:

    li x17, 0x7fffffffffffffff
    li x26, 0x7fffffffffffffff
    bne x17, x26, .Lbne_9_fwd
    addi x23, x23, 1113
    addi x19, x19, 1014
    addi x2, x2, 26
.Lbne_9_fwd:
