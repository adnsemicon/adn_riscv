.section .text
.align 2
.global _start
_start:

    li x20, 0x659b13c151936b51
    li x9, 0x659b13c151936b50
    bgeu x20, x9, .Lbgeu_0_fwd
    addi x24, x24, 1372
.Lbgeu_0_fwd:

    li x2, 0xc5ab8c2363bd9972
    li x8, 0x45e0c9c46927a663
    bgeu x2, x8, .Lbgeu_1_fwd
    addi x2, x2, -1157
    addi x30, x30, 74
    addi x1, x1, 1772
.Lbgeu_1_fwd:

    li x12, 0x35ffd0b31682971a
    li x10, 0x35ffd0b316829719
    j .Lbgeu_2_entry
.Lbgeu_2_bwd:
    addi x22, x22, -400
    j .Lbgeu_2_done
.Lbgeu_2_entry:
    bgeu x12, x10, .Lbgeu_2_bwd
    addi x22, x22, 1397
.Lbgeu_2_done:

    li x2, 0xd19cbd76f117d587
    li x27, 0x37d59d17f117d587
    bgeu x2, x27, .Lbgeu_3_fwd
    addi x26, x26, 658
    addi x28, x28, -1131
    addi x3, x3, -1528
    addi x11, x11, 25
.Lbgeu_3_fwd:

    li x23, 0xb8b69c4df39711fd
    li x27, 0x6c5e31fc3f81c608
    j .Lbgeu_4_entry
.Lbgeu_4_bwd:
    addi x13, x13, -466
    addi x29, x29, 495
    addi x28, x28, -1613
    addi x6, x6, 766
    j .Lbgeu_4_done
.Lbgeu_4_entry:
    bgeu x23, x27, .Lbgeu_4_bwd
    addi x13, x13, -591
.Lbgeu_4_done:

    li x22, 0x000000007fffffff
    li x4, 0x0000000080000000
    j .Lbgeu_5_entry
.Lbgeu_5_bwd:
    addi x16, x16, 1959
    addi x15, x15, -610
    j .Lbgeu_5_done
.Lbgeu_5_entry:
    bgeu x22, x4, .Lbgeu_5_bwd
    addi x16, x16, -1799
.Lbgeu_5_done:

    li x21, 0x96e3bf71d7b3f4ea
    li x2, 0x96e3bb71d7b3f4ea
    bgeu x21, x2, .Lbgeu_6_fwd
    addi x6, x6, -288
    addi x16, x16, 1024
.Lbgeu_6_fwd:

    li x16, 0x06597db0427fcc02
    li x7, 0x06597fb0427fcc02
    bgeu x16, x7, .Lbgeu_7_fwd
    addi x22, x22, -1307
    addi x12, x12, -415
    addi x21, x21, 1285
    addi x25, x25, 1900
.Lbgeu_7_fwd:

    li x30, 0x4800db327d1fcd46
    li x6, 0xf769fb7c1557617f
    bgeu x30, x6, .Lbgeu_8_fwd
    addi x2, x2, -1972
    addi x20, x20, 891
    addi x22, x22, -667
    addi x1, x1, -186
.Lbgeu_8_fwd:

    li x15, 0xd8439943bc2a4064
    li x14, 0xd8439943bc2a40e4
    bgeu x15, x14, .Lbgeu_9_fwd
    addi x17, x17, -1237
.Lbgeu_9_fwd:
