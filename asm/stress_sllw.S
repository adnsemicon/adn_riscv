.section .text
.align 2
.global _start
_start:

    li x21, 0x0000000080000000
    sllw x27, x21, x21

    li x30, 0xd50326252a5615f6
    li x28, 0x86426baad1c44202
    sllw x31, x30, x28

    li x25, 0x9ac7640d03c1412d
    li x16, 0x7523b960c82b9ca5
    sllw x19, x25, x16

    li x22, 0xb312bb95358ab2cb
    li x14, 0xb23ef62455e951c5
    sllw x29, x22, x14

    li x24, 0x0000000000000001
    li x27, 0xea5f0e71c8ed5301
    sllw x9, x24, x27

    li x16, 0x5310fbc703d47842
    li x3, 0xe0c215be96d4e1a7
    sllw x0, x16, x3

    li x13, 0xfd3244f2abe63c70
    li x5, 0x20dc84b810f7179e
    sllw x3, x13, x5

    li x26, 0xa4e0880af65f28ee
    li x21, 0xc16a4a632ed80e5c
    sllw x18, x26, x21

    li x19, 0x86c24bd1ed590374
    li x18, 0xddc395d0cf88e833
    sllw x23, x19, x18

    li x12, 0x0acf264a9b9c963f
    li x26, 0x397c6a75a1374ada
    sllw x4, x12, x26
