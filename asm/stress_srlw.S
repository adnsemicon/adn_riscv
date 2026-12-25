.section .text
.align 2
.global _start
_start:

    li x25, 0xb8579b0f26e85f9b
    li x24, 0xb801fbbcbe6a99e7
    srlw x15, x25, x24

    li x19, 0x5eea1539fdf830f9
    srlw x23, x0, x19

    li x21, 0x1c8c66829a90105e
    li x31, 0xcf766ede4ad36fb5
    srlw x27, x21, x31

    li x27, 0x162054fcc093b8cb
    srlw x17, x27, x0

    li x16, 0x0de0b9d43b05cac0
    li x27, 0x83a1012f83e60e75
    srlw x14, x16, x27

    li x8, 0xe2601e08fa7f335f
    li x18, 0x0000000000000000
    srlw x10, x8, x18

    li x27, 0x0000000000000000
    li x1, 0x000000007fffffff
    srlw x3, x27, x1

    li x1, 0x333a6521780dabba
    srlw x21, x1, x0

    li x14, 0x0f4d2e33e3127fc4
    li x11, 0xb3574c278e2a1e1a
    srlw x16, x14, x11

    li x2, 0x0418008d1ea7c5f6
    li x21, 0xa3e02767816fe127
    srlw x28, x2, x21
