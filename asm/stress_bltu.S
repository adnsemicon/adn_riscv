.section .text
.align 2
.global _start
_start:

    li x19, 0x899675be173c7bdb
    j .Lbltu_0_entry
.Lbltu_0_bwd:
    addi x16, x16, -584
    addi x29, x29, 523
    j .Lbltu_0_done
.Lbltu_0_entry:
    bltu x19, x19, .Lbltu_0_bwd
    addi x16, x16, 495
.Lbltu_0_done:

    li x15, 0x7e7fcd7d3b9095d8
    li x20, 0xd133a0d33f906910
    j .Lbltu_1_entry
.Lbltu_1_bwd:
    addi x7, x7, 1871
    addi x23, x23, -812
    addi x19, x19, -2029
    j .Lbltu_1_done
.Lbltu_1_entry:
    bltu x15, x20, .Lbltu_1_bwd
    addi x7, x7, -776
.Lbltu_1_done:

    li x16, 0x3dde9982f8e853a2
    li x14, 0x3dde9982f8e853a3
    bltu x16, x14, .Lbltu_2_fwd
    addi x13, x13, -1219
.Lbltu_2_fwd:

    li x13, 0x0000000080000000
    li x10, 0x000000007fffffff
    j .Lbltu_3_entry
.Lbltu_3_bwd:
    addi x26, x26, 822
    addi x17, x17, 1981
    addi x26, x26, 622
    j .Lbltu_3_done
.Lbltu_3_entry:
    bltu x13, x10, .Lbltu_3_bwd
    addi x26, x26, -1587
.Lbltu_3_done:

    li x5, 0xffffffffffffffff
    li x4, 0x0000000000000001
    j .Lbltu_4_entry
.Lbltu_4_bwd:
    addi x17, x17, 880
    addi x15, x15, -276
    j .Lbltu_4_done
.Lbltu_4_entry:
    bltu x5, x4, .Lbltu_4_bwd
    addi x17, x17, -150
.Lbltu_4_done:

    li x12, 0xffffffffffffffff
    j .Lbltu_5_entry
.Lbltu_5_bwd:
    addi x17, x17, -844
    addi x9, x9, -871
    addi x2, x2, -1929
    j .Lbltu_5_done
.Lbltu_5_entry:
    bltu x12, x0, .Lbltu_5_bwd
    addi x17, x17, 437
.Lbltu_5_done:

    li x28, 0x50cfcd2113b08589
    li x2, 0x50cfcd2113b0858a
    j .Lbltu_6_entry
.Lbltu_6_bwd:
    addi x4, x4, 709
    addi x21, x21, 1664
    j .Lbltu_6_done
.Lbltu_6_entry:
    bltu x28, x2, .Lbltu_6_bwd
    addi x4, x4, -1038
.Lbltu_6_done:

    li x1, 0x8f3a196c075d16f0
    li x28, 0x8f3a196c075d16f0
    bltu x1, x28, .Lbltu_7_fwd
    addi x8, x8, 1355
.Lbltu_7_fwd:

    li x4, 0xe9ebce7e52006682
    li x1, 0xe9ebce7e52006681
    bltu x4, x1, .Lbltu_8_fwd
    addi x9, x9, -1250
    addi x18, x18, -470
    addi x28, x28, -394
.Lbltu_8_fwd:

    li x29, 0x0000000000000000
    li x17, 0xffffffffffffffff
    j .Lbltu_9_entry
.Lbltu_9_bwd:
    addi x19, x19, -1503
    j .Lbltu_9_done
.Lbltu_9_entry:
    bltu x29, x17, .Lbltu_9_bwd
    addi x19, x19, -435
.Lbltu_9_done:
