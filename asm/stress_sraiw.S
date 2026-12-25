.section .text
.align 2
.global _start
_start:

    li x24, 0x42041769b705fbf3
    sraiw x29, x24, 21

    li x7, 0x142fab55fe909103
    sraiw x31, x7, 2

    sraiw x0, x0, 24

    li x12, 0xd3005630e149a837
    sraiw x18, x12, 9

    sraiw x1, x0, 3

    li x16, 0xa6f38e3e767fe953
    sraiw x24, x16, 19

    li x2, 0xd733230a8660194d
    sraiw x0, x2, 8

    li x17, 0x174e3f4b6eb8f85f
    sraiw x2, x17, 12

    li x31, 0x477e4a80be9f0a63
    sraiw x1, x31, 12

    li x24, 0xf8375d934499e3af
    sraiw x28, x24, 16
