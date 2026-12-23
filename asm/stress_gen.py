#!/usr/bin/env python

import argparse
import random
import sys


def main():
    valid_tests = ["lui", "auipc", "addi", "slti", "sltiu", "andi", "ori", "xori"]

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

            for _ in range(args.count):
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
