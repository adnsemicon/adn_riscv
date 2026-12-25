.section .text
.align 2
.global _start
_start:

    li x15, 0x00000000ffffffff
    li x13, 0x0000000100000000
    subw x16, x15, x13

    li x13, 0xed004c2c56f44f81
    li x4, 0x221ce34e8423fa5b
    subw x19, x13, x4

    li x28, 0x075983cf098bbbbf
    li x23, 0xbff18e2d6ae10436
    subw x2, x28, x23

    li x2, 0x328a7f0ce7371f87
    li x27, 0x214aa97c96629599
    subw x10, x2, x27

    li x17, 0x5c7e94520e27b9d9
    li x29, 0xed53bda455bdab5f
    subw x7, x17, x29

    li x14, 0x00000000ffffffff
    subw x22, x14, x0

    li x14, 0xf22343ef08fc9944
    subw x2, x0, x14

    li x13, 0x81823d607d9062f5
    li x28, 0xf1c75fdf6458ce09
    subw x12, x13, x28

    li x12, 0x4c05c1fb9f80be13
    li x11, 0x6d1e121d94cd826d
    subw x4, x12, x11

    li x23, 0x1ad21096ee16ca5a
    li x1, 0xaa1f845293f57068
    subw x30, x23, x1
