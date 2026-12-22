# Spike RISC-V ISA Simulator Guide

**Spike** is the reference functional (instruction-accurate, **not** cycle-accurate) RISC-V ISA simulator. It models one or more RISC-V hardware threads (harts) and serves as the golden reference model for ISA verification, software bring-up, and RTL comparison.

---

## Basic Usage & Execution Modes

General command syntax:

```bash
spike [host options] <target program> [target options]
```

### Running Bare-Metal ELF Binaries

Bare-metal tests compiled without a standard library or OS run directly on Spike:

```bash
riscv64-unknown-elf-gcc -march=rv64g -mabi=lp64d -nostdlib -nostartfiles -o prog.elf test.S
```

In order to extract the tests symbolic address run the following command:

```bash
riscv64-unknown-elf-nm -n prog.elf
```

Key flags when running bare-metal ELFs:

- **`-m<base>:<size>`** — Maps custom memory regions (both base and size in bytes, 4 KiB-aligned) to cover ELF sections outside Spike's default `0x80000000` DRAM base.
- **`--pc=<addr>`** — Overrides the initial PC to start directly at your entry symbol (e.g., `_start`), bypassing Spike's built-in boot ROM at `0x1000`.
- **Stopping execution** — Bare-metal code without an HTIF `tohost` exit sequence will not terminate on its own. Use one of:
  - `-d` (interactive debug mode) to step or run until a PC/register/memory condition,
  - `--instructions=<n>` to stop after `n` instructions, or
  - an HTIF `tohost` store convention in the test program.

Example:

```bash
spike --isa=rv64g -m0x2000:0x80000 --pc=0x103B0 --instructions=100 -l --log-commits prog.elf
```

---

## Command-Line Options Reference

The tables below reflect the options defined in `spike_main/spike.cc`.

### Architecture & Hart Options

| Option                 | Description                                                               |
| ---------------------- | ------------------------------------------------------------------------- |
| `--isa=<name>`         | RISC-V ISA string (e.g., `rv64g`, `rv64gc`, `rv32imac`).                  |
| `--priv=<m\|mu\|msu>`  | Supported privilege modes (`M`, `MU`, or `MSU`).                          |
| `-p<n>`                | Number of processors (harts) to simulate `[default: 1]`.                  |
| `--hartids=<a,b,...>`  | Explicitly specify hart IDs `[default: 0,1,...]`.                         |
| `--pc=<address>`       | Override the ELF entry point (bypasses built-in boot ROM).                |
| `--pcs=<H:A,...>`      | Override start PC `A` for specific hart `H` (bypasses built-in boot ROM). |
| `--pmpregions=<n>`     | Number of PMP regions `[default: 16]`.                                    |
| `--pmpgranularity=<n>` | PMP granularity in bytes `[default: 4]`.                                  |
| `--big-endian`         | Use a big-endian memory system.                                           |
| `--wfi-as-nop`         | Do not wait on `WFI`; retain privilege checks.                            |
| `--real-time-clint`    | Increment CLINT time at a real-time rate.                                 |

### Memory & Cache Modeling

| Option             | Description                                                                                            |
| ------------------ | ------------------------------------------------------------------------------------------------------ |
| `-m<n>`            | Provide `<n>` MiB of target memory `[default: 2048]`.                                                  |
| `-m<a:m,b:n,...>`  | Provide memory regions of size `m`, `n` bytes at base addresses `a`, `b` (4 KiB-aligned).              |
| `--ic=<S>:<W>:<B>` | Instantiate an instruction cache model (`S` sets, `W` ways, `B`-byte blocks; `S` and `B` powers of 2). |
| `--dc=<S>:<W>:<B>` | Instantiate a data cache model (`S` sets, `W` ways, `B`-byte blocks).                                  |
| `--l2=<S>:<W>:<B>` | Instantiate an L2 cache model (`S` sets, `W` ways, `B`-byte blocks).                                   |
| `--blocksz=<size>` | Cache block size (bytes) for CMO operations, power of 2 `[default: 64]`.                               |

### Logging, Tracing & Profiling

| Option               | Description                                                                     |
| -------------------- | ------------------------------------------------------------------------------- |
| `-l`                 | Generate an execution log (printed to `stderr` unless `--log` is given).        |
| `--log=<name>`       | Write `-l` execution log to file `<name>`.                                      |
| `--log-commits`      | Include instruction commit information (register/memory writebacks) in the log. |
| `--log-cache-miss`   | Generate a log of cache misses (used with `--ic` / `--dc` / `--l2`).            |
| `-g`                 | Track and print a histogram of executed PCs.                                    |
| `--instructions=<n>` | Stop simulation after `n` instructions.                                         |
| `-h`, `--help`       | Print Spike's help message and exit.                                            |

### Debugging & External Debug Module

| Option                          | Description                                                               |
| ------------------------------- | ------------------------------------------------------------------------- |
| `-d`                            | Enable interactive debug mode.                                            |
| `--debug-cmd=<name>`            | Read interactive debug commands from file `<name>` (use with `-d`).       |
| `-s`                            | Command I/O via socket (use with `-d`; requires Boost Asio).              |
| `--halted`                      | Start harts halted, allowing an external debugger to connect immediately. |
| `--rbb-port=<port>`             | Listen on `<port>` for a Remote Bitbang connection (e.g., OpenOCD).       |
| `--no-dm`                       | Do not attach the Debug Module to the internal bus.                       |
| `--triggers=<n>`                | Number of supported hardware triggers `[default: 4]`.                     |
| `--no-trigger-hit-bits`         | Hardwire trigger hit bits to `0`.                                         |
| `--mcontrol6-napot-maskmax=<n>` | Max programmable NAPOT bits in `mcontrol6` `tdata2` `[default: XLEN-1]`.  |
| `--dm-progsize=<words>`         | Program buffer size for the Debug Module `[default: 2]`.                  |
| `--dm-datacount=<n>`            | Number of data registers in the Debug Module `[default: 2]`.              |
| `--dm-sba=<bits>`               | Debug System Bus Access max width in bits `[default: 0]`.                 |
| `--dm-auth`                     | Require debugger authentication for the Debug Module.                     |
| `--dmi-rti=<n>`                 | Run-Test/Idle cycles required for a DMI access `[default: 0]`.            |
| `--dm-abstract-rti=<n>`         | Run-Test/Idle cycles required for an abstract command `[default: 0]`.     |
| `--dm-no-hasel`                 | Disable `hasel` support in the Debug Module.                              |
| `--dm-no-abstract-csr`          | Disable abstract CSR access.                                              |
| `--dm-no-abstract-fpr`          | Disable abstract FPR access.                                              |
| `--dm-no-halt-groups`           | Disable halt groups.                                                      |
| `--dm-no-impebreak`             | Disable implicit `ebreak` in program buffer.                              |
| `--dm-no-abstractauto`          | Disable the `abstractauto` register.                                      |

### Device Tree, Kernel & Plugins

| Option                     | Description                                                                                     |
| -------------------------- | ----------------------------------------------------------------------------------------------- |
| `--dump-dts`               | Print the generated device tree string and exit.                                                |
| `--dtb=<path>`             | Use the specified device tree blob `[default: auto-generate]`.                                  |
| `--disable-dtb`            | Do not write the device tree blob into memory.                                                  |
| `--dtb-discovery`          | Enable direct device discovery from DTB (requires `--dtb` and `spike_plugin_params` DTS field). |
| `--kernel=<path>`          | Load a flat kernel image into memory.                                                           |
| `--initrd=<path>`          | Load a kernel initrd image into memory.                                                         |
| `--bootargs=<args>`        | Provide custom kernel boot arguments.                                                           |
| `--extlib=<name>`          | Load a shared library plugin (repeatable).                                                      |
| `--extension=<name>`       | Enable a RoCC extension (repeatable).                                                           |
| `--device=<name>[,<args>]` | Attach an MMIO plugin device from an `--extlib` library with optional comma-separated args.     |

---

## Execution Logging & Commit Traces

Spike supports two complementary trace flags:

- **`-l`** — Logs every executed instruction (core ID, PC, raw encoding, disassembly).
- **`--log-commits`** — Logs committed architectural state changes (privilege level, PC, encoding, destination register writeback, and memory accesses).
- **`--log=<file>`** — Writes the log to `<file>` instead of `stderr`.

```bash
spike -l --log-commits --log=trace.log --isa=rv64g --pc=0x103B0 -m0x2000:0x80000 prog.elf
```

### Example Commit Trace Format

With `-l --log-commits`, Spike prints lines like:

```text
core   0: 0x00000000000103b0 (0x001f8013) addi    zero, t6, 1
core   0: 3 0x00000000000103b0 (0x001f8013)
core   0: 0x00000000000103b4 (0x00100093) addi    ra, zero, 1
core   0: 3 0x00000000000103b4 (0x00100093) x1  0x0000000000000001
core   0: 0x00000000000103b8 (0x0000a103) ld      sp, 0(ra)
core   0: 3 0x00000000000103b8 (0x0000a103) x2  0x0000000000000002 mem 0x00000000000100b8
```

Commit line fields:

| Field                | Meaning                                                                                    |
| -------------------- | ------------------------------------------------------------------------------------------ |
| `core   0:`          | Hart index executing the instruction.                                                      |
| `3` / `1` / `0`      | Privilege level: `3` = Machine (`M`), `1` = Supervisor (`S`), `0` = User (`U`).            |
| `0x00000000000103b4` | Program counter (PC) of the retired instruction.                                           |
| `(0x00100093)`       | Raw instruction encoding.                                                                  |
| `x1  0x...`          | Destination register and value written (omitted when writing `x0` or no reg write occurs). |
| `mem 0x... [0x...]`  | Effective address (and stored value for stores) of memory accesses.                        |

### Additional Profiling & Cache Logs

```bash
# Track a PC execution histogram
spike -g --instructions=10000 prog.elf

# Log instruction and data cache misses
spike --ic=64:4:64 --dc=64:4:64 --log-cache-miss prog.elf
```

---

## Interactive Debug Mode (`-d`)

Launch Spike paused at the `:` prompt by passing `-d`:

```bash
spike -d hello
```

You can also:

- Press **`Ctrl+C`** at any time during normal execution (even without `-d`) to drop into the interactive prompt.
- Script commands from a file using **`--debug-cmd=<file>`** together with `-d`.
- Drive the prompt over a socket with **`-s`** (requires Boost Asio at build time).

> **Tip:** All numeric addresses and values in interactive commands are interpreted in **hexadecimal** (the `0x` prefix is optional).

### Interactive Commands Reference

Commands below match `riscv/interactive.cc` (`h` / `help` at the `:` prompt):

#### Execution & Control

| Command                     | Description                                                                                |
| --------------------------- | ------------------------------------------------------------------------------------------ |
| `<Enter>`                   | Step one instruction (alias for `run 1`).                                                  |
| `run [count]` / `r [count]` | Resume **noisy** execution (prints instructions) until `Ctrl+C` or `[count]` instructions. |
| `rs [count]`                | Resume **silent** execution until `Ctrl+C` or `[count]` instructions.                      |
| `quit` / `q`                | End the simulation.                                                                        |
| `help` / `h`                | Display the built-in interactive help screen.                                              |

#### Registers & Hart State

| Command              | Description                                                                       |
| -------------------- | --------------------------------------------------------------------------------- |
| `reg <core> [reg]`   | Display integer register or CSR `[reg]` (or all GPRs if omitted) in `<core>`.     |
| `freg <core> <reg>`  | Display floating-point register `<reg>` in `<core>` as hex.                       |
| `fregh <core> <reg>` | Display half-precision floating-point register `<reg>` in `<core>`.               |
| `fregs <core> <reg>` | Display single-precision floating-point register `<reg>` in `<core>`.             |
| `fregd <core> <reg>` | Display double-precision floating-point register `<reg>` in `<core>`.             |
| `vreg <core> [reg]`  | Display vector register `[reg]` (or all vector registers if omitted) in `<core>`. |
| `pc <core>`          | Show current PC in `<core>`.                                                      |
| `insn <core>`        | Show instruction corresponding to the current PC in `<core>`.                     |
| `priv <core>`        | Show current privilege level in `<core>`.                                         |
| `mtime`              | Show CLINT `mtime` value.                                                         |
| `mtimecmp <core>`    | Show CLINT `mtimecmp` value for `<core>`.                                         |

#### Memory Inspection

| Command                 | Description                                                                                                |
| ----------------------- | ---------------------------------------------------------------------------------------------------------- |
| `mem [core] <hex addr>` | Show contents of virtual memory `<hex addr>` in `[core]` (or physical memory if `[core]` is omitted).      |
| `str [core] <hex addr>` | Show NUL-terminated C string at virtual address `<hex addr>` in `[core]` (or physical address if omitted). |
| `dump`                  | Dump physical memory to binary files.                                                                      |

#### Conditional Execution

The `untiln` variants run **noisy** (printing every executed instruction) while `until` variants run silently.

| Command                          | Description                                                                                       |
| -------------------------------- | ------------------------------------------------------------------------------------------------- |
| `until reg <core> <reg> <val>`   | Run silently until `<reg>` in `<core>` equals `<val>`.                                            |
| `untiln reg <core> <reg> <val>`  | Run noisily until `<reg>` in `<core>` equals `<val>`.                                             |
| `until pc <core> <val>`          | Run silently until PC in `<core>` equals `<val>`.                                                 |
| `untiln pc <core> <val>`         | Run noisily until PC in `<core>` equals `<val>`.                                                  |
| `until insn <core> <val>`        | Run silently until the instruction at PC in `<core>` equals `<val>`.                              |
| `untiln insn <core> <val>`       | Run noisily until the instruction at PC in `<core>` equals `<val>`.                               |
| `until mem [core] <addr> <val>`  | Run silently until memory at `<addr>` (virtual if `[core]` given, else physical) becomes `<val>`. |
| `untiln mem [core] <addr> <val>` | Run noisily until memory at `<addr>` becomes `<val>`.                                             |
| `while reg <core> <reg> <val>`   | Run while `<reg>` in `<core>` equals `<val>`.                                                     |
| `while pc <core> <val>`          | Run while PC in `<core>` equals `<val>`.                                                          |
| `while mem [core] <addr> <val>`  | Run while memory at `<addr>` (virtual if `[core]` given, else physical) equals `<val>`.           |

### Annotated Interactive Session

```text
: pc 0
0x00000000000103b0
: until pc 0 103d0
: reg 0
zero: 0x0000000000000000  ra: 0x0000000000000001  sp: 0x0000000000000002  gp: 0x0000000000000003
...
: reg 0 a0
0x000000000000000a
: reg 0 mstatus
0x0000000a00000000
: mem 100b0
0x0000000000000000
: r 5
(steps 5 instructions noisily)
: q
```
