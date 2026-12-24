#!/usr/bin/env python3
"""Random load/store stress program for adn_riscv_core_tb.
Usage: python3 gen_mem_stress.py [--seed N] [--ops N] [-o mem_stress.S]
All accesses are naturally aligned and stay inside a 4 KiB buffer.
"""
import argparse
import random

STORES = {"sb": 1, "sh": 2, "sw": 4, "sd": 8}
LOADS = {"lb": 1, "lbu": 1, "lh": 2, "lhu": 2, "lw": 4, "lwu": 4, "ld": 8}
REGS = [f"x{i}" for i in (6, 7, 8, 9, *range(12, 30))]
BASE = "x31"  # points to the middle of the buffer
HALF = 2048


def offset(size, lo=-HALF, hi=HALF):
    return random.randrange(lo, hi, size)


def access(op, off, reg=None):
    return f"    {op:<4} {reg or random.choice(REGS)}, {off}({BASE})"


def rand_store():
    op = random.choice(list(STORES))
    return [access(op, offset(STORES[op]))]


def rand_load():
    op = random.choice(list(LOADS))
    return [access(op, offset(LOADS[op]))]


def burst():  # back-to-back stores to consecutive addresses
    op = random.choice(list(STORES))
    size = STORES[op]
    start = offset(8, hi=HALF - 16 * size)
    return [access(op, start + i * size) for i in range(16)]


def overlap():  # mixed-size stores and loads inside one doubleword
    dw = offset(8)
    out = [access("sd", dw)]
    for _ in range(6):
        op, size = random.choice(list({**STORES, **LOADS}.items()))
        out.append(access(op, dw + random.randrange(0, 8, size)))
    out.append(access("ld", dw))
    return out


def chain():  # load, then immediately use and store the loaded value
    reg = random.choice(REGS)
    a, b = offset(8), offset(8)
    return [access("ld", a, reg), f"    addi {reg}, {reg}, 1",
            access("sd", b, reg), access("ld", b)]


def conflict():  # same index, different tags (512 B stride)
    low = random.randrange(0, 512, 8) - HALF
    addrs = [low + 512 * i for i in range(8)]
    return [access("sd", a) for a in addrs] + [access("ld", a) for a in addrs]


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--seed", type=int, default=1)
    p.add_argument("--ops", type=int, default=500, help="number of random blocks")
    p.add_argument("-o", "--out", default="mem_stress.S")
    args = p.parse_args()
    random.seed(args.seed)

    asm = [f"# seed={args.seed} ops={args.ops}",
           "    .section .text", "    .globl _start", "_start:",
           f"    la   {BASE}, buf + {HALF}"]
    asm += [f"    li   {r}, 0x{random.getrandbits(64):016x}" for r in REGS]

    blocks = [rand_store, rand_load, burst, overlap, chain, conflict]
    for _ in range(args.ops):
        asm += random.choices(blocks, weights=[30, 25, 10, 20, 10, 5])[0]()

    asm.append("    # read back the whole buffer")
    asm += [access("ld", o, "x6") for o in range(-HALF, HALF, 8)]

    # wait_invalids() ends the test after 64 invalid instructions in a row
    asm += ["    .rept 128", "    .word 0", "    .endr",
            "", "    .section .data", "    .align 4", "buf:"]
    asm += [f"    .dword 0x{random.getrandbits(64):016x}" for _ in range(2 * HALF // 8)]

    with open(args.out, "w") as f:
        f.write("\n".join(asm) + "\n")


if __name__ == "__main__":
    main()