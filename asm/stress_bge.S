.section .text
.align 2
.global _start
_start:

    li x12, 0xdd9867293a59c4c3
    li x10, 0xdd9867293a59c4c3
    bge x12, x10, .Lbge_0_fwd
    addi x7, x7, -1681
    addi x9, x9, 470
    addi x5, x5, -877
    addi x19, x19, 1280
.Lbge_0_fwd:

    li x16, 0x000000007fffffff
    li x3, 0x0000000080000000
    bge x16, x3, .Lbge_1_fwd
    addi x10, x10, 1407
.Lbge_1_fwd:

    li x2, 0x5adfbc95e92caccb
    li x27, 0x5adfbc9582fad2a1
    bge x2, x27, .Lbge_2_fwd
    addi x6, x6, 1185
    addi x3, x3, 1506
    addi x15, x15, -730
.Lbge_2_fwd:

    li x14, 0xe432817ab0e0fc1b
    li x16, 0xe432817ab0e0fc1a
    j .Lbge_3_entry
.Lbge_3_bwd:
    addi x22, x22, 1633
    addi x10, x10, -973
    addi x25, x25, 1201
    addi x23, x23, -856
    j .Lbge_3_done
.Lbge_3_entry:
    bge x14, x16, .Lbge_3_bwd
    addi x22, x22, 952
.Lbge_3_done:

    li x13, 0x616baa2da2f95494
    li x8, 0x08f608bea9a4a8a0
    j .Lbge_4_entry
.Lbge_4_bwd:
    addi x13, x13, 145
    addi x21, x21, -1643
    addi x29, x29, -836
    addi x23, x23, 512
    j .Lbge_4_done
.Lbge_4_entry:
    bge x13, x8, .Lbge_4_bwd
    addi x13, x13, -176
.Lbge_4_done:

    li x21, 0x7ddeaa3c3e138af5
    li x6, 0x7ddeaa3c3e138af6
    j .Lbge_5_entry
.Lbge_5_bwd:
    addi x12, x12, 587
    addi x13, x13, 220
    addi x14, x14, 1382
    addi x25, x25, -1951
    j .Lbge_5_done
.Lbge_5_entry:
    bge x21, x6, .Lbge_5_bwd
    addi x12, x12, 848
.Lbge_5_done:

    li x9, 0x4adfecf00f86cef3
    li x27, 0x4adfecf00f86cef4
    j .Lbge_6_entry
.Lbge_6_bwd:
    addi x21, x21, -1223
    addi x9, x9, 36
    addi x27, x27, 1095
    addi x4, x4, -714
    j .Lbge_6_done
.Lbge_6_entry:
    bge x9, x27, .Lbge_6_bwd
    addi x21, x21, -1658
.Lbge_6_done:

    li x9, 0xad67949de6ee6fc8
    li x16, 0x8fc01fd40644b92a
    bge x9, x16, .Lbge_7_fwd
    addi x30, x30, -1651
.Lbge_7_fwd:

    li x5, 0x61643660f88d3a11
    li x26, 0x7a9b95730723d4a2
    j .Lbge_8_entry
.Lbge_8_bwd:
    addi x5, x5, 1091
    addi x17, x17, -1933
    j .Lbge_8_done
.Lbge_8_entry:
    bge x5, x26, .Lbge_8_bwd
    addi x5, x5, 1127
.Lbge_8_done:

    li x3, 0x1ffb53271583c996
    li x26, 0x8513e8ccac39b52b
    bge x3, x26, .Lbge_9_fwd
    addi x3, x3, -846
.Lbge_9_fwd:
