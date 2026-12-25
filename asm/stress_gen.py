#!/usr/bin/env python

import argparse
from dataclasses import dataclass
from functools import partial
import random
from typing import Callable, TextIO

# ---------------------------------------------------------------------------
# Constants & corner-case value pools
# ---------------------------------------------------------------------------

MASK64 = (1 << 64) - 1
IMM12_MIN, IMM12_MAX = -2048, 2047
MEM_HALF_BYTES = 2048

CORNER_IMM12 = (-2048, -2047, -8, -4, -2, -1, 0, 1, 2, 4, 8, 2047)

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

MEM_EDGE_QUADS = (
    0x0000000000000000,
    0xFFFFFFFFFFFFFFFF,
    0x8080808080808080,
    0x7F7F7F7F7F7F7F7F,
    0x8000800080008000,
    0x7FFF7FFF7FFF7FFF,
    0x8000000080000000,
    0x7FFFFFFF7FFFFFFF,
    0x8000000000000000,
    0x7FFFFFFFFFFFFFFF,
    0x0123456789ABCDEF,
    0xFEDCBA9876543210,
    0x00FF00FF00FF00FF,
    0xFF00FF00FF00FF00,
    0x0000FFFF0000FFFF,
    0xFFFF0000FFFF0000,
)

# ---------------------------------------------------------------------------
# Low-level RNG & assembly emitters
# ---------------------------------------------------------------------------


def rand_reg(allow_zero: bool = True) -> int:
    return random.randint(0 if allow_zero else 1, 31)


def rand_val64(boundary_prob: float = 0.10) -> int:
    if boundary_prob > 0 and random.random() < boundary_prob:
        return random.choice(BOUNDARY_VALS_64)
    return random.getrandbits(64)


def rand_imm12(nonzero: bool = False, corner_prob: float = 0.0) -> int:
    if nonzero:
        val = random.randint(IMM12_MIN, IMM12_MAX - 1)
        return val if val < 0 else val + 1
    if corner_prob > 0 and random.random() < corner_prob:
        return random.choice(CORNER_IMM12)
    return random.randint(IMM12_MIN, IMM12_MAX)


def emit_li(fd: TextIO, reg: int, val: int) -> None:
    if reg != 0:
        fd.write(f"    li x{reg}, 0x{val & MASK64:016x}\n")


def emit_addi_offset(fd: TextIO, reg: int, offset: int) -> None:
    while offset != 0:
        step = max(IMM12_MIN, min(IMM12_MAX, offset))
        fd.write(f"    addi x{reg}, x{reg}, {step}\n")
        offset -= step


def pick_pad_count() -> int:
    if random.random() < 0.01:
        return random.randint(8, 64)
    return random.randint(0, 3)


def emit_marker_pad(fd: TextIO, count: int) -> None:
    for _ in range(count):
        dst = rand_reg(allow_zero=False)
        delta = rand_imm12(nonzero=True)
        fd.write(f"    addi x{dst}, x{dst}, {delta}\n")


# ---------------------------------------------------------------------------
# ALU & shift generators
# ---------------------------------------------------------------------------


def gen_utype(test: str, fd: TextIO, _idx: int) -> None:
    rd = rand_reg()
    imm20u = random.getrandbits(20)
    fd.write(f"    {test} x{rd}, {imm20u}\n")


def gen_itype_alu(test: str, fd: TextIO, _idx: int) -> None:
    rd = rand_reg()
    rs1 = rand_reg()
    imm12 = rand_imm12()

    if test == "sltiu":
        raw = random.randint(0, 0x0FFF)
        val = raw if random.random() < 0.5 else (0xFFFFFFFFFFFFF000 | raw)
    else:
        val = rand_val64(boundary_prob=0.10)

    fd.write("\n")
    emit_li(fd, rs1, val)
    fd.write(f"    {test} x{rd}, x{rs1}, {imm12}\n")


def gen_shifti(test: str, max_shamt: int, fd: TextIO, _idx: int) -> None:
    rd = rand_reg()
    rs1 = rand_reg()
    val = rand_val64(boundary_prob=0.10)
    shamt = random.randint(0, max_shamt)

    fd.write("\n")
    emit_li(fd, rs1, val)
    fd.write(f"    {test} x{rd}, x{rs1}, {shamt}\n")


def gen_rtype(test: str, fd: TextIO, _idx: int) -> None:
    rd = rand_reg()
    rs1 = rand_reg()
    rs2 = rand_reg()
    val1 = rand_val64(boundary_prob=0.10)
    val2 = rand_val64(boundary_prob=0.10)

    fd.write("\n")
    emit_li(fd, rs1, val1)
    if rs2 != rs1:
        emit_li(fd, rs2, val2)
    fd.write(f"    {test} x{rd}, x{rs1}, x{rs2}\n")


# ---------------------------------------------------------------------------
# Jump generators
# ---------------------------------------------------------------------------


def emit_jump_gadget(
    fd: TextIO,
    prefix: str,
    idx: int,
    emit_jump: Callable[[str], None],
) -> None:
    if random.random() < 0.5:
        lbl_fwd = f".L{prefix}_{idx}_fwd"
        skipped = 0 if random.random() < 0.10 else 1 + pick_pad_count()
        fd.write("\n")
        emit_jump(lbl_fwd)
        emit_marker_pad(fd, skipped)
        fd.write(f"{lbl_fwd}:\n")
    else:
        lbl_bwd = f".L{prefix}_{idx}_bwd"
        lbl_entry = f".L{prefix}_{idx}_entry"
        lbl_done = f".L{prefix}_{idx}_done"
        fd.write(f"\n    j {lbl_entry}\n")
        fd.write(f"{lbl_bwd}:\n")
        emit_marker_pad(fd, pick_pad_count())
        fd.write(f"    j {lbl_done}\n")
        fd.write(f"{lbl_entry}:\n")
        emit_jump(lbl_bwd)
        emit_marker_pad(fd, 1)
        fd.write(f"{lbl_done}:\n")


def gen_jal(fd: TextIO, idx: int) -> None:
    rd = random.choice((0, 1, 5)) if random.random() < 0.15 else rand_reg()

    def _emit(target: str) -> None:
        fd.write(f"    jal x{rd}, {target}\n")

    emit_jump_gadget(fd, "jal", idx, _emit)


def gen_jalr(fd: TextIO, idx: int) -> None:
    rs1 = rand_reg(allow_zero=False)
    r = random.random()
    if r < 0.15:
        rd = rs1
    elif r < 0.30:
        rd = random.choice((0, 1, 5))
    else:
        rd = rand_reg()

    imm12 = rand_imm12(corner_prob=0.20)
    lsb = random.randint(0, 1)
    adj = -imm12 + lsb

    def _emit(target: str) -> None:
        fd.write(f"    la x{rs1}, {target}\n")
        emit_addi_offset(fd, rs1, adj)
        fd.write(f"    jalr x{rd}, {imm12}(x{rs1})\n")

    emit_jump_gadget(fd, "jalr", idx, _emit)


# ---------------------------------------------------------------------------
# Branch generators
# ---------------------------------------------------------------------------


def _pick_unequal_pair() -> tuple[int, int]:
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
    return a & MASK64, b & MASK64


def pick_branch_operands(test: str) -> tuple[int, int, int, int]:
    eq_prob = 0.45 if test in ("beq", "bne") else 0.15

    if random.random() < eq_prob:
        if random.random() < 0.20:
            rs1 = rs2 = rand_reg()
        else:
            rs1, rs2 = random.sample(range(32), 2)

        if rs1 == 0 or rs2 == 0:
            val = 0
        else:
            val = rand_val64(boundary_prob=0.30)
        return rs1, rs2, val, val

    rs1, rs2 = random.sample(range(32), 2)
    if rs1 == 0 or rs2 == 0:
        if random.random() < 0.30:
            nz_val = random.choice(NONZERO_BOUNDARY_VALS_64)
        else:
            nz_val = random.getrandbits(64) or 1
        return (rs1, rs2, 0, nz_val) if rs1 == 0 else (rs1, rs2, nz_val, 0)

    val1, val2 = _pick_unequal_pair()
    return rs1, rs2, val1, val2


def gen_branch(test: str, fd: TextIO, idx: int) -> None:
    rs1, rs2, val1, val2 = pick_branch_operands(test)
    dst = rand_reg(allow_zero=False)
    delta_nt = rand_imm12(nonzero=True)
    delta_t = rand_imm12(nonzero=True)
    while delta_t == delta_nt:
        delta_t = rand_imm12(nonzero=True)

    fd.write("\n")
    emit_li(fd, rs1, val1)
    if rs2 != rs1:
        emit_li(fd, rs2, val2)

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


# ---------------------------------------------------------------------------
# Load / store generators & data buffer
# ---------------------------------------------------------------------------


def pick_mem_access(width: int) -> tuple[int, int, int]:
    if random.random() < 0.20:
        slot = random.randrange(-64, 64, width)
    else:
        slot = random.randrange(-MEM_HALF_BYTES, MEM_HALF_BYTES, width)

    imm12 = slot if random.random() < 0.40 else rand_imm12(corner_prob=0.20)
    return slot, imm12, slot - imm12


def gen_load(test: str, width: int, fd: TextIO, _idx: int) -> None:
    rs1 = rand_reg(allow_zero=False)
    r = random.random()
    if r < 0.10:
        rd = rs1
    elif r < 0.15:
        rd = 0
    else:
        rd = rand_reg()

    _, imm12, base_adj = pick_mem_access(width)

    fd.write(f"\n    la x{rs1}, .Lmem_mid\n")
    emit_addi_offset(fd, rs1, base_adj)
    fd.write(f"    {test} x{rd}, {imm12}(x{rs1})\n")


def gen_store(test: str, width: int, fd: TextIO, _idx: int) -> None:
    rs1 = rand_reg(allow_zero=False)
    r = random.random()
    if r < 0.05:
        rs2, val = rs1, None
    elif r < 0.10:
        rs2, val = 0, None
    else:
        rs2 = random.choice([reg for reg in range(1, 32) if reg != rs1])
        val = rand_val64(boundary_prob=0.15)

    slot, imm12, base_adj = pick_mem_access(width)

    fd.write("\n")
    if val is not None:
        emit_li(fd, rs2, val)
    fd.write(f"    la x{rs1}, .Lmem_mid\n")
    emit_addi_offset(fd, rs1, base_adj)
    fd.write(f"    {test} x{rs2}, {imm12}(x{rs1})\n")

    check_rd = rand_reg(allow_zero=False)
    dw_slot = slot & ~7
    dw_off = imm12 - (slot & 7)
    if IMM12_MIN <= dw_off <= IMM12_MAX:
        fd.write(f"    ld x{check_rd}, {dw_off}(x{rs1})\n")
    else:
        fd.write(f"    la x{rs1}, .Lmem_mid\n")
        fd.write(f"    ld x{check_rd}, {dw_slot}(x{rs1})\n")


def emit_mem_section(fd: TextIO) -> None:
    quads_per_half = MEM_HALF_BYTES // 8
    edge_half = len(MEM_EDGE_QUADS) // 2
    pad_quads = quads_per_half - edge_half

    fd.write("    .quad 0x0000000000000000\n    .quad 0x0000000000000000\n    .quad 0x0000000000000000\n    .quad 0x0000000000000000\n")
    fd.write("\n.align 3\n.Lmem_buf:\n")
    for _ in range(pad_quads):
        fd.write(f"    .quad 0x{random.getrandbits(64):016x}\n")
    for q in MEM_EDGE_QUADS[:edge_half]:
        fd.write(f"    .quad 0x{q:016x}\n")
    fd.write(".Lmem_mid:\n")
    for q in MEM_EDGE_QUADS[edge_half:]:
        fd.write(f"    .quad 0x{q:016x}\n")
    for _ in range(pad_quads):
        fd.write(f"    .quad 0x{random.getrandbits(64):016x}\n")


# ---------------------------------------------------------------------------
# Test registry & CLI
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class TestSpec:
    emit: Callable[[TextIO, int], None]
    needs_mem: bool = False


def build_test_specs() -> dict[str, TestSpec]:
    specs: dict[str, TestSpec] = {}

    for name in ("lui", "auipc"):
        specs[name] = TestSpec(partial(gen_utype, name))

    for name in ("addi", "slti", "sltiu", "andi", "ori", "xori", "addiw"):
        specs[name] = TestSpec(partial(gen_itype_alu, name))

    for name in ("slli", "srli", "srai"):
        specs[name] = TestSpec(partial(gen_shifti, name, 63))

    for name in ("slliw", "srliw", "sraiw"):
        specs[name] = TestSpec(partial(gen_shifti, name, 31))

    for name in (
        "add", "sub", "sll", "slt", "sltu", "xor", "srl", "sra", "or", "and",
        "addw", "subw", "sllw", "srlw", "sraw",
    ):
        specs[name] = TestSpec(partial(gen_rtype, name))

    specs["jal"] = TestSpec(gen_jal)
    specs["jalr"] = TestSpec(gen_jalr)

    for name in ("beq", "bne", "blt", "bge", "bltu", "bgeu"):
        specs[name] = TestSpec(partial(gen_branch, name))

    for name, width in (
        ("lb", 1), ("lh", 2), ("lw", 4), ("lbu", 1), ("lhu", 2), ("lwu", 4), ("ld", 8),
    ):
        specs[name] = TestSpec(partial(gen_load, name, width), needs_mem=True)

    for name, width in (("sb", 1), ("sh", 2), ("sw", 4), ("sd", 8)):
        specs[name] = TestSpec(partial(gen_store, name, width), needs_mem=True)

    # TODO: fence, ecall, ebreak
    return specs


def generate_file(test: str, spec: TestSpec, count: int) -> None:
    out_path = f"stress_{test}.S"
    with open(out_path, "w") as fd:
        fd.write(".section .text\n.align 2\n.global _start\n_start:\n")
        for idx in range(count):
            spec.emit(fd, idx)
        if spec.needs_mem:
            emit_mem_section(fd)


def parse_args(valid_tests: list[str]) -> argparse.Namespace:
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
    return parser.parse_args()


def main() -> None:
    specs = build_test_specs()
    args = parse_args(list(specs))

    if args.seed is not None:
        random.seed(args.seed)

    selected = list(specs) if args.test == "all" else [args.test]
    for test in selected:
        generate_file(test, specs[test], args.count)


if __name__ == "__main__":
    main()
