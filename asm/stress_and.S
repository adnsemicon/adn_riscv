.section .text
.align 2
.global _start
_start:

    li x23, 0x0d5419000ee95a3a
    li x28, 0x28ef543b50cb7fc0
    and x6, x23, x28

    li x6, 0x9624d494a228587a
    li x7, 0x811580bc353719fd
    and x8, x6, x7

    li x7, 0xa92daea262420fd3
    li x13, 0xd05b490a224adc1f
    and x25, x7, x13

    li x7, 0x7b665c24a9bdb4ee
    and x16, x0, x7

    li x17, 0xabac4a78abec2357
    li x2, 0x3bad948580bbe14e
    and x14, x17, x2

    li x17, 0x1904f4cd7e7534d9
    li x26, 0x212d7797d5734e1a
    and x26, x17, x26

    li x1, 0x36ded7157d0b6da5
    li x29, 0x89e598babae95d91
    and x11, x1, x29

    li x15, 0x0000000000000000
    li x6, 0x711829afd5718418
    and x21, x15, x6

    li x11, 0x859693e962827e2b
    li x12, 0x5c175a9a3b937128
    and x12, x11, x12

    li x21, 0x9c50e95fd584b246
    li x3, 0xda92657b25cea933
    and x4, x21, x3
