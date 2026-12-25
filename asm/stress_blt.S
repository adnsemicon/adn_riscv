.section .text
.align 2
.global _start
_start:

    li x23, 0xd758594e1e022143
    li x3, 0xd758594e1e02a143
    blt x23, x3, .Lblt_0_fwd
    addi x5, x5, 1251
.Lblt_0_fwd:

    li x1, 0x0000000000000001
    li x30, 0xffffffffffffffff
    blt x1, x30, .Lblt_1_fwd
    addi x19, x19, -283
.Lblt_1_fwd:

    li x25, 0x0000000100000000
    li x26, 0x0000000100000000
    j .Lblt_2_entry
.Lblt_2_bwd:
    addi x13, x13, 1363
    j .Lblt_2_done
.Lblt_2_entry:
    blt x25, x26, .Lblt_2_bwd
    addi x13, x13, -92
.Lblt_2_done:

    li x23, 0x8000000000000000
    li x6, 0x7fffffffffffffff
    j .Lblt_3_entry
.Lblt_3_bwd:
    addi x30, x30, -1593
    j .Lblt_3_done
.Lblt_3_entry:
    blt x23, x6, .Lblt_3_bwd
    addi x30, x30, -1246
.Lblt_3_done:

    li x15, 0x9c8210927cd1686b
    li x5, 0x9c8210937cd1686b
    j .Lblt_4_entry
.Lblt_4_bwd:
    addi x13, x13, -1881
    addi x15, x15, -1152
    addi x9, x9, 1677
    addi x28, x28, -731
    j .Lblt_4_done
.Lblt_4_entry:
    blt x15, x5, .Lblt_4_bwd
    addi x13, x13, 525
.Lblt_4_done:

    li x30, 0x226abb770e0321fe
    li x28, 0x963f7a4b83806fc9
    j .Lblt_5_entry
.Lblt_5_bwd:
    addi x15, x15, -837
    addi x25, x25, 1914
    addi x22, x22, 789
    addi x14, x14, 2002
    j .Lblt_5_done
.Lblt_5_entry:
    blt x30, x28, .Lblt_5_bwd
    addi x15, x15, -183
.Lblt_5_done:

    li x25, 0x4e6db796387ec319
    li x30, 0x102bba69046129f1
    j .Lblt_6_entry
.Lblt_6_bwd:
    addi x16, x16, 1317
    addi x28, x28, 1388
    addi x10, x10, 1187
    j .Lblt_6_done
.Lblt_6_entry:
    blt x25, x30, .Lblt_6_bwd
    addi x16, x16, 1937
.Lblt_6_done:

    li x19, 0x00000000ffffffff
    li x8, 0x0000000100000000
    blt x19, x8, .Lblt_7_fwd
    addi x15, x15, 1438
    addi x18, x18, -528
    addi x5, x5, 865
.Lblt_7_fwd:

    li x12, 0xbb21bcbac8f6d742
    li x17, 0x084a84e8cf7083e8
    j .Lblt_8_entry
.Lblt_8_bwd:
    addi x21, x21, 922
    addi x4, x4, -1648
    addi x22, x22, -729
    addi x20, x20, 491
    j .Lblt_8_done
.Lblt_8_entry:
    blt x12, x17, .Lblt_8_bwd
    addi x21, x21, -959
.Lblt_8_done:

    li x28, 0x43cf34ca7f943543
    li x5, 0xcb6521b857ff76e1
    blt x28, x5, .Lblt_9_fwd
    addi x2, x2, -1279
.Lblt_9_fwd:
