.section .text
.align 2
.global _start
_start:

    slli x31, x0, 56

    li x15, 0x7a946602afdbe9d2
    slli x14, x15, 28

    li x21, 0xba6cac4ae82d2fef
    slli x26, x21, 35

    li x3, 0x82fe3a4ac360b3b7
    slli x14, x3, 47

    li x13, 0x4cb05ec1b14b69dc
    slli x10, x13, 47

    li x29, 0x1f8ce97adb34fa8d
    slli x10, x29, 48

    li x9, 0xf112cfd037b5dbac
    slli x11, x9, 6

    li x25, 0x624c4b62591550ff
    slli x31, x25, 21

    li x5, 0x19de2deda0e20045
    slli x2, x5, 34

    li x8, 0xd788c7cc9ded54fd
    slli x5, x8, 10
