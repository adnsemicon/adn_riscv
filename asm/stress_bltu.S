.align 2
.global _start
_start:

    li x4, 0x00000000ffffffff
    li x16, 0x00000000ffffffff
    j .Lbltu_0_entry
.Lbltu_0_bwd:
    addi x16, x16, -494
    j .Lbltu_0_done
.Lbltu_0_entry:
    bltu x4, x16, .Lbltu_0_bwd
    addi x16, x16, 621
.Lbltu_0_done:

    li x24, 0xd9110d2c008a05a6
    li x27, 0x623238acc324c985
    j .Lbltu_1_entry
.Lbltu_1_bwd:
    addi x24, x24, -1111
    addi x1, x1, -1957
    addi x1, x1, 613
    j .Lbltu_1_done
.Lbltu_1_entry:
    bltu x24, x27, .Lbltu_1_bwd
    addi x24, x24, 1237
.Lbltu_1_done:

    li x24, 0xc381e88f8712b8bc
    li x13, 0x38c0c8fd8712b8bc
    bltu x24, x13, .Lbltu_2_fwd
    addi x16, x16, 217
    addi x31, x31, -862
    addi x30, x30, -1960
    addi x14, x14, 1383
.Lbltu_2_fwd:

    li x6, 0x4be03db0dc2574bd
    li x11, 0xb94067edfe175330
    j .Lbltu_3_entry
.Lbltu_3_bwd:
    addi x11, x11, 908
    addi x17, x17, 1352
    addi x30, x30, 698
    addi x7, x7, -806
    j .Lbltu_3_done
.Lbltu_3_entry:
    bltu x6, x11, .Lbltu_3_bwd
    addi x11, x11, 1621
.Lbltu_3_done:

    li x31, 0x046b57abda711448
    li x25, 0x9f121a717af027bc
    bltu x31, x25, .Lbltu_4_fwd
    addi x13, x13, -351
    addi x3, x3, -251
    addi x22, x22, 35
.Lbltu_4_fwd:

    li x25, 0x07923986bb968a43
    j .Lbltu_5_entry
.Lbltu_5_bwd:
    addi x16, x16, -785
    addi x21, x21, -1351
    addi x6, x6, 10
    addi x8, x8, 1975
    j .Lbltu_5_done
.Lbltu_5_entry:
    bltu x25, x25, .Lbltu_5_bwd
    addi x16, x16, -1870
.Lbltu_5_done:

    li x14, 0xf3d4e7115804f922
    bltu x14, x14, .Lbltu_6_fwd
    addi x28, x28, 319
.Lbltu_6_fwd:

    li x8, 0xdeb8fc4c7b297d0b
    li x13, 0x5d5f576c7b297d0b
    bltu x8, x13, .Lbltu_7_fwd
    addi x7, x7, 1807
    addi x12, x12, -2042
    addi x18, x18, 165
    addi x20, x20, 1174
.Lbltu_7_fwd:

    li x29, 0x2d5db79ba2a7ae1f
    li x1, 0x2d5db79ba2a7ae1e
    j .Lbltu_8_entry
.Lbltu_8_bwd:
    addi x26, x26, 1217
    j .Lbltu_8_done
.Lbltu_8_entry:
    bltu x29, x1, .Lbltu_8_bwd
    addi x26, x26, 210
.Lbltu_8_done:

    li x4, 0x0000000080000000
    li x5, 0x000000007fffffff
    bltu x4, x5, .Lbltu_9_fwd
    addi x25, x25, -897
    addi x12, x12, -859
.Lbltu_9_fwd:
