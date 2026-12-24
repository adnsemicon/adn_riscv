#!/usr/bin/env python3
"""Usage: python3 gen_hard_lw.py [seed]   -> writes asm/hard_lw.S"""
import random
import sys

random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
regs = [f"x{i}" for i in (5, 6, 7, 8, 9, 12, 13, 14, 15, 16, 17, 18)]
asm = [".option norelax", ".globl _start", "_start:", "    lla x31, buf"]
asm += [f"    li {r}, {random.getrandbits(32)}" for r in regs]

for _ in range(20):
    start = random.randrange(0, 1900, 8)
    # 16 stores in a row fill the LSU, then loads arrive while it is busy
    asm += [f"    sw {random.choice(regs)}, {start + 4 * i}(x31)" for i in range(16)]
    for i in range(16):
        op = random.choice(["lw", "lwu", "lh", "lhu"])
        asm.append(f"    {op} {random.choice(regs)}, {start + 4 * i}(x31)")
        if random.random() < 0.3:
            r = random.choice(regs)
            asm.append(f"    addi {r}, {r}, 1")

asm += ["    .rept 128", "    .word 0", "    .endr", ".section .data", ".align 3", "buf:"]
asm += [f"    .dword {random.getrandbits(64):#018x}" for _ in range(256)]
open("asm/hard_lw.S", "w").write("\n".join(asm) + "\n")