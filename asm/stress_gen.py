#!/usr/bin/env python

import argparse
import random
import sys

MASK64 = (1 << 64) - 1
BRANCH_TESTS = ("beq", "bne", "blt", "bge", "bltu", "bgeu")

BOUNDARY_VALS_64 = (
    0x0000000000000000,
    0x0000000000000001,
    0xFFFFFFFFFFFFFFFF,  # -1
    0x7FFFFFFFFFFFFFFF,  # INT64_MAX
    0x8000000000000000,  # INT64_MIN
    0x000000007FFFFFFF,  # INT32_MAX
    0x0000000080000000,
    0x00000000FFFFFFFF,
    0x0000000100000000,
    0xFFFFFFFF7FFFFFFF,
    0xFFFFFFFF80000000,  # INT32_MIN sign-extended
)

BOUNDARY_PAIRS_64 = (
    (0x0000000000000000, 0x0000000000000001),
    (0x0000000000000000, 0xFFFFFFFFFFFFFFFF),
    (0x7FFFFFFFFFFFFFFF, 0x8000000000000000),
    (0x000000007FFFFFFF, 0x0000000080000000),
    (0x00000000FFFFFFFF, 0x0000000100000000),
    (0xFFFFFFFF7FFFFFFF, 0xFFFFFFFF80000000),
    (0x0000000000000001, 0xFFFFFFFFFFFFFFFF),
)

NONZERO_BOUNDARY_VALS_64 = (
    0x0000000000000001,
    0xFFFFFFFFFFFFFFFF,
    0x8000000000000000,
    0x7FFFFFFFFFFFFFFF,
    0x0000000080000000,
    0x00000000FFFFFFFF,
    0x0000000100000000,
)

JALR_CORNER_IMM12 = (-2048, -2047, -4, -1, 0, 1, 4, 2047)


def rand_nonzero_imm12():
    val = random.randint(-2048, 2046)
    return val if val < 0 else val + 1


def pick_pad_count():
    if random.random() < 0.01:
        return random.randint(8, 64)
    return random.randint(0, 3)


def emit_marker_pad(fd, count):
    for _ in range(count):
        dst = random.randint(1, 31)
        delta = rand_nonzero_imm12()
        fd.write(f"    addi x{dst}, x{dst}, {delta}\n")


def emit_addi_offset(fd, reg, offset):
    if offset == 0:
        return
    if -2048 <= offset <= 2047:
        fd.write(f"    addi x{reg}, x{reg}, {offset}\n")
    else:
        half = offset // 2
        rem = offset - half
        fd.write(f"    addi x{reg}, x{reg}, {half}\n")
        fd.write(f"    addi x{reg}, x{reg}, {rem}\n")


def gen_jal(fd, idx):
    if random.random() < 0.15:
        rd = random.choice((0, 1, 5))
    else:
        rd = random.randint(0, 31)

    if random.random() < 0.5:
        lbl_fwd = f".Ljal_{idx}_fwd"
        skipped = 0 if random.random() < 0.10 else 1 + pick_pad_count()
        fd.write(f"\n    jal x{rd}, {lbl_fwd}\n")
        emit_marker_pad(fd, skipped)
        fd.write(f"{lbl_fwd}:\n")
    else:
        lbl_bwd = f".Ljal_{idx}_bwd"
        lbl_entry = f".Ljal_{idx}_entry"
        lbl_done = f".Ljal_{idx}_done"
        fd.write(f"\n    j {lbl_entry}\n")
        fd.write(f"{lbl_bwd}:\n")
        emit_marker_pad(fd, pick_pad_count())
        fd.write(f"    j {lbl_done}\n")
        fd.write(f"{lbl_entry}:\n")
        fd.write(f"    jal x{rd}, {lbl_bwd}\n")
        emit_marker_pad(fd, 1)
        fd.write(f"{lbl_done}:\n")


def gen_jalr(fd, idx):
    rs1 = random.randint(1, 31)
    r = random.random()
    if r < 0.15:
        rd = rs1
    elif r < 0.30:
        rd = random.choice((0, 1, 5))
    else:
        rd = random.randint(0, 31)

    if random.random() < 0.20:
        imm12 = random.choice(JALR_CORNER_IMM12)
    else:
        imm12 = random.randint(-2048, 2047)

    lsb = random.randint(0, 1)
    adj = -imm12 + lsb

    if random.random() < 0.5:
        lbl_fwd = f".Ljalr_{idx}_fwd"
        skipped = 0 if random.random() < 0.10 else 1 + pick_pad_count()
        fd.write(f"\n    lla x{rs1}, {lbl_fwd}\n")
        emit_addi_offset(fd, rs1, adj)
        fd.write(f"    jalr x{rd}, {imm12}(x{rs1})\n")
        emit_marker_pad(fd, skipped)
        fd.write(f"{lbl_fwd}:\n")
    else:
        lbl_bwd = f".Ljalr_{idx}_bwd"
        lbl_entry = f".Ljalr_{idx}_entry"
        lbl_done = f".Ljalr_{idx}_done"
        fd.write(f"\n    j {lbl_entry}\n")
        fd.write(f"{lbl_bwd}:\n")
        emit_marker_pad(fd, pick_pad_count())
        fd.write(f"    j {lbl_done}\n")
        fd.write(f"{lbl_entry}:\n")
        fd.write(f"    lla x{rs1}, {lbl_bwd}\n")
        emit_addi_offset(fd, rs1, adj)
        fd.write(f"    jalr x{rd}, {imm12}(x{rs1})\n")
        emit_marker_pad(fd, 1)
        fd.write(f"{lbl_done}:\n")


def gen_branch_operands(test):
    eq_prob = 0.45 if test in ("beq", "bne") else 0.15

    if random.random() < eq_prob:
        if random.random() < 0.20:
            rs1 = rs2 = random.randint(0, 31)
        else:
            rs1, rs2 = random.sample(range(32), 2)

        if rs1 == 0 or rs2 == 0:
            val = 0
        elif random.random() < 0.30:
            val = random.choice(BOUNDARY_VALS_64)
        else:
            val = random.getrandbits(64)
        return rs1, rs2, val, val

    rs1, rs2 = random.sample(range(32), 2)
    if rs1 == 0 or rs2 == 0:
        if random.random() < 0.30:
            nz_val = random.choice(NONZERO_BOUNDARY_VALS_64)
        else:
            nz_val = random.getrandbits(64) or 1
        if rs1 == 0:
            val1, val2 = 0, nz_val
        else:
            val1, val2 = nz_val, 0
        return rs1, rs2, val1, val2

    strategy = random.randint(0, 5)
    if strategy == 0:
        a, b = random.choice(BOUNDARY_PAIRS_64)
    elif strategy == 1:
        a = random.getrandbits(64)
        b = (a + random.choice((-1, 1))) & MASK64
    elif strategy == 2:
        a = random.getrandbits(64)
        if random.random() < 0.40:
            bit = random.choice((0, 1, 31, 32, 62, 63))
        else:
            bit = random.randint(0, 63)
        b = a ^ (1 << bit)
    elif strategy == 3:
        if random.random() < 0.5:
            hi = random.getrandbits(32) << 32
            lo_a = random.getrandbits(32)
            lo_b = random.getrandbits(32)
            if lo_b == lo_a:
                lo_b = (lo_b + 1) & 0xFFFFFFFF
            a, b = hi | lo_a, hi | lo_b
        else:
            lo = random.getrandbits(32)
            hi_a = random.getrandbits(32)
            hi_b = random.getrandbits(32)
            if hi_b == hi_a:
                hi_b = (hi_b + 1) & 0xFFFFFFFF
            a, b = (hi_a << 32) | lo, (hi_b << 32) | lo
    elif strategy == 4:
        a = random.getrandbits(63)
        b = (1 << 63) | random.getrandbits(63)
    else:
        a = random.getrandbits(64)
        b = random.getrandbits(64)
        if b == a:
            b = (b + 1) & MASK64

    if random.random() < 0.5:
        a, b = b, a
    return rs1, rs2, a & MASK64, b & MASK64


def gen_branch(fd, test, idx):
    rs1, rs2, val1, val2 = gen_branch_operands(test)
    dst = random.randint(1, 31)
    delta_nt = rand_nonzero_imm12()
    delta_t = rand_nonzero_imm12()
    while delta_t == delta_nt:
        delta_t = rand_nonzero_imm12()

    fd.write("\n")
    if rs1 != 0:
        fd.write(f"    li x{rs1}, 0x{val1:016x}\n")
    if rs2 != 0 and rs2 != rs1:
        fd.write(f"    li x{rs2}, 0x{val2:016x}\n")

    if random.random() < 0.5:
        lbl_fwd = f".L{test}_{idx}_fwd"
        fd.write(f"    {test} x{rs1}, x{rs2}, {lbl_fwd}\n")
        fd.write(f"    addi x{dst}, x{dst}, {delta_nt}\n")
        emit_marker_pad(fd, pick_pad_count())
        fd.write(f"{lbl_fwd}:\n")
    else:
        lbl_bwd = f".L{test}_{idx}_bwd"
        lbl_entry = f".L{test}_{idx}_entry"
        lbl_done = f".L{test}_{idx}_done"
        fd.write(f"    j {lbl_entry}\n")
        fd.write(f"{lbl_bwd}:\n")
        fd.write(f"    addi x{dst}, x{dst}, {delta_t}\n")
        emit_marker_pad(fd, pick_pad_count())
        fd.write(f"    j {lbl_done}\n")
        fd.write(f"{lbl_entry}:\n")
        fd.write(f"    {test} x{rs1}, x{rs2}, {lbl_bwd}\n")
        fd.write(f"    addi x{dst}, x{dst}, {delta_nt}\n")
        fd.write(f"{lbl_done}:\n")

    # lb
    # lh
    # lw
    # lbu
    # lhu
    # sb
    # sh
    # sw

    # slli
    # srli
    # srai
    
    # add
    # sub
    # sll
    # slt
    # sltu
    # xor
    # srl
    # sra
    # or
    # and
    # fence
    # ecall
    # ebreak

    # lwu
    # ld
    # sd
    # addiw
    # slliw
    # srliw
    # sraiw
    # addw
    # subw
    # sllw
    # srlw
    # sraw

def main():
    valid_tests = [
        "lui", "auipc", "addi", "slti", "sltiu", "andi", "ori", "xori",
        "jal", "jalr",
        "beq", "bne", "blt", "bge", "bltu", "bgeu",
    ]

    parser = argparse.ArgumentParser(
        description="Generate RISC-V stress test assembly files.",
        epilog="Example: python3 stress_gen.py --test addi --count 100",
    )
    parser.add_argument(
        "--test",
        choices=valid_tests + ["all"],
        default="all",
        help="RISC-V instruction test name to generate",
    )
    parser.add_argument(
        "--count",
        type=int,
        default=100000,
        help="Number of instruction repetitions to generate",
    )
    parser.add_argument(
        "--seed",
        type=int,
        default=1,
        help="Optional RNG seed for reproducibility",
    )
    args = parser.parse_args()

    if args.seed is not None:
        random.seed(args.seed)

    tests = valid_tests if args.test == "all" else [args.test]

    for test in tests:
        out_path = f"stress_{test}.S"

        with open(out_path, "w") as fd:
            fd.write(".align 2\n.global _start\n_start:\n")

            for idx in range(args.count):
                if test == "jal":
                    gen_jal(fd, idx)
                    continue
                elif test == "jalr":
                    gen_jalr(fd, idx)
                    continue
                elif test in BRANCH_TESTS:
                    gen_branch(fd, test, idx)
                    continue

                rd = random.randint(0, 31)
                rs1 = random.randint(0, 31)
                imm12 = random.randint(-2048, 2047)
                imm20u = random.getrandbits(20)
                imm64u = random.getrandbits(64)

                if test in ("lui", "auipc"):
                    fd.write(f"    {test} x{rd}, {imm20u}\n")

                elif test in ("addi", "slti", "andi", "ori", "xori"):
                    fd.write(f"\n    li x{rs1}, 0x{imm64u:016x}\n")
                    fd.write(f"    {test} x{rd}, x{rs1}, {imm12}\n")

                elif test == "sltiu":
                    imm12_rand = random.randint(0, 0x0FFF)
                    fd.write(f"\n    li x{rs1}, 0x{imm12_rand:016x}\n")
                    fd.write(f"    {test} x{rd}, x{rs1}, {imm12}\n")

                else:
                    sys.stderr.write("Unknown Instruction\n")
                    sys.exit(1)


if __name__ == "__main__":
    main()
