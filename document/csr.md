# RISC-V CSR Reference (Zicsr-accessible)

In RISC-V, all Control and Status Registers (CSRs) live inside a **12-bit address space (`csr[11:0]`)**, allowing up to 4,096 registers. Any CSR you have privilege to access can be read or modified with the **Zicsr** instructions (`CSRRW`, `CSRRS`, `CSRRC`, and their immediate variants `CSRRWI`, `CSRRSI`, `CSRRCI`).

This document lists every **standard** CSR defined by the ratified RISC-V Unprivileged / Privileged ISA specifications and their ratified extensions (Zicntr, Zihpm, F/D/Q/Zfinx, V, H, S, Sstc, Smaia/Ssaia, Smcsrind/Sscsrind, Smstateen/Ssstateen, Sscofpmf, Smcntrpmf, Smcdeleg, Smrnmi, Smepmp, Zkr, Zcmt, Zicfiss, Ssqosid, Smctr/Ssctr, Sdtrig/Sdext), together with:

- the **value seen when the CSR (or its feature) is not implemented**, and
- the **exception raised when an unimplemented CSR is accessed**, and
- a **detailed description of each CSR's purpose and bit fields** (see [§9](#9-detailed-csr-descriptions)).

---

## 0. Address & Privilege Encoding

- the **value seen when the CSR (or its feature) is not implemented**, and
- the **exception raised when an unimplemented CSR is accessed**, and
- a **detailed description of each CSR's purpose and bit fields** (see [§9](#9-detailed-csr-descriptions)).

---

## 0. Address & Privilege Encoding

The top 4 bits of the 12-bit CSR address (`csr[11:8]`) determine access rules:

- **`csr[11:10]`**: `00`, `01`, or `10` = **Read/Write (RW)**; `11` = **Read-Only (RO)**.
- **`csr[9:8]`**: Lowest privilege level allowed to access the register (`00` = User, `01` = Supervisor, `10` = Hypervisor/VS, `11` = Machine).

| `csr[11:8]` | Standard (RW / RO)                      | Custom ranges                    |
| ----------- | --------------------------------------- | -------------------------------- |
| `0x0`       | URW `0x000`–`0x0FF`                     | –                                |
| `0x4`       | URW `0x400`–`0x4FF`                     | –                                |
| `0x8`       | –                                       | URW `0x800`–`0x8FF`              |
| `0xC`       | URO `0xC00`–`0xCBF`                     | URO `0xCC0`–`0xCFF`              |
| `0x1`/`0x5` | SRW `0x100`–`0x1FF`, `0x500`–`0x5BF`    | SRW `0x5C0`–`0x5FF`              |
| `0x9`       | SRW `0x900`–`0x9BF`                     | SRW `0x9C0`–`0x9FF`              |
| `0xD`       | SRO `0xD00`–`0xDBF`                     | SRO `0xDC0`–`0xDFF`              |
| `0x2`/`0x6` | HRW `0x200`–`0x2FF`, `0x600`–`0x6BF`    | HRW `0x6C0`–`0x6FF`              |
| `0xA`       | HRW `0xA00`–`0xABF`                     | HRW `0xAC0`–`0xAFF`              |
| `0xE`       | HRO `0xE00`–`0xEBF`                     | HRO `0xEC0`–`0xEFF`              |
| `0x3`/`0x7` | MRW `0x300`–`0x3FF`, `0x700`–`0x79F`; Debug `0x7A0`–`0x7BF` | MRW `0x7C0`–`0x7FF` |
| `0xB`       | MRW `0xB00`–`0xBBF`                     | MRW `0xBC0`–`0xBFF`              |
| `0xF`       | MRO `0xF00`–`0xFBF`                     | MRO `0xFC0`–`0xFFF`              |

Any address in these ranges that is **not** listed in the tables below is reserved: accessing it raises an **illegal-instruction exception**.

---

## 1. Legend & General Access-Fault Rules

### 1.1 Legend

| Abbreviation | Meaning |
| ------------ | ------- |
| **ILL**      | Illegal-instruction exception — `mcause`/`scause` = **2**; `xtval` = faulting instruction bits (or 0 if `xtval` does not capture them). |
| **VI**       | Virtual-instruction exception — `mcause`/`scause` = **22**. Only exists with the H extension; raised in VS/VU-mode (V=1) for an access that would have been legal with V=0. |
| **RO-0**     | CSR *exists* but is hard-wired read-only zero: reads return `0`, writes are silently ignored, **no trap**. |
| **— (trap)** | CSR does not exist; there is no value to read — any access raises the listed exception. |
| **Req.**     | **M** = mandatory for every hart; **M\*** = mandatory, but the spec explicitly allows a zero/RO-0 implementation; **Cond** = mandatory when the listed extension/mode is implemented; **Opt** = optional. |

### 1.2 When does a Zicsr access trap?

| # | Condition | Exception |
|---|-----------|-----------|
| 1 | CSR address not implemented / reserved | **ILL** |
| 2 | Current privilege < `csr[9:8]` (e.g. U-mode reading `mstatus`) | **ILL** (if V=1 and access would be legal in HS/U with V=0 → **VI**; M-level CSRs from V=1 always **ILL**) |
| 3 | Write attempted to a read-only CSR (`csr[11:10]=11`) | **ILL** |
| 4 | RV32-only CSR (`...h` upper halves) accessed on RV64 | **ILL** |
| 5 | Odd `pmpcfgN` accessed on RV64 | **ILL** |
| 6 | Debug-mode-only CSR (`0x7B0`–`0x7BF`) accessed outside Debug Mode | **ILL** |
| 7 | Feature gated off: `mstatus.FS=Off` (FP CSRs), `mstatus.VS=Off` (vector CSRs), counter-enable bits (`mcounteren`/`scounteren`/`hcounteren`), `mstateen*`/`hstateen*`/`sstateen*`, `mstatus.TVM` (`satp`), `menvcfg.STCE`, `xenvcfg.SSE`, `mseccfg.USEED/SSEED` | **ILL** (or **VI** when blocked only by an H-level control such as `hcounteren`, `hstateen`, `henvcfg`, `hstatus.VTVM`) |

**What counts as a write?** `CSRRW`/`CSRRWI` *always* write (even if `rd = x0`). `CSRRS`/`CSRRC` write only if `rs1 ≠ x0` (the register index, not its value); `CSRRSI`/`CSRRCI` write only if `uimm ≠ 0`. Therefore `csrr rd, <RO-csr>` (= `csrrs rd, csr, x0`) is legal, while `csrw <RO-csr>, rs1` traps.

**WARL fields** inside an implemented CSR never trap: unsupported field values are simply not retained (they read back as a legal value, often 0).

---

## 2. Unprivileged / User-Level CSRs (U-Mode)

| Address         | Name                         | Access | Extension / Condition | Req.  | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | ---------------------------- | ------ | --------------------- | ----- | ---------------------- | ----------------------- | ----- |
| `0x001`         | `fflags`                     | URW    | F (or Zfinx)          | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.FS = Off` |
| `0x002`         | `frm`                        | URW    | F (or Zfinx)          | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.FS = Off` |
| `0x003`         | `fcsr`                       | URW    | F (or Zfinx)          | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.FS = Off` |
| `0x008`         | `vstart`                     | URW    | V / Zve*              | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.VS = Off` |
| `0x009`         | `vxsat`                      | URW    | V / Zve*              | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.VS = Off` |
| `0x00A`         | `vxrm`                       | URW    | V / Zve*              | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.VS = Off` |
| `0x00F`         | `vcsr`                       | URW    | V / Zve*              | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.VS = Off` |
| `0x011`         | `ssp`                        | URW    | Zicfiss               | Cond  | — (trap)               | ILL                     | ILL/VI when `xenvcfg.SSE = 0` |
| `0x015`         | `seed`                       | URW    | Zkr                   | Cond  | — (trap)               | ILL                     | Must use a *write* form (`csrrw`); read-only access (`csrrs x0`) → ILL. U/S access gated by `mseccfg.USEED/SSEED` |
| `0x017`         | `jvt`                        | URW    | Zcmt                  | Cond  | — (trap)               | ILL                     | Gated by `mstateen0.JVT` / `hstateen0.JVT` (ILL / VI) |
| `0xC00`         | `cycle`                      | URO    | Zicntr                | Cond  | — (trap)               | ILL                     | Gated by `mcounteren.CY`/`scounteren.CY` (ILL), `hcounteren.CY` (VI) |
| `0xC01`         | `time`                       | URO    | Zicntr                | Cond  | — (trap)               | ILL                     | Often trapped (ILL) and emulated by M-mode from memory-mapped `mtime`. Gated by `xcounteren.TM` |
| `0xC02`         | `instret`                    | URO    | Zicntr                | Cond  | — (trap)               | ILL                     | Gated by `xcounteren.IR` |
| `0xC03`–`0xC1F` | `hpmcounter3`–`hpmcounter31` | URO    | Zihpm                 | Cond  | `0` if Zihpm present but counter RO-0; — (trap) if Zihpm absent | ILL (Zihpm absent) / none (RO-0) | Gated by `xcounteren.HPMn` |
| `0xC20`         | `vl`                         | URO    | V / Zve*              | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.VS = Off` |
| `0xC21`         | `vtype`                      | URO    | V / Zve*              | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.VS = Off` |
| `0xC22`         | `vlenb`                      | URO    | V / Zve*              | Cond  | — (trap)               | ILL                     | Also ILL when `mstatus.VS = Off` |
| `0xC80`         | `cycleh`                     | URO    | Zicntr, RV32 only     | Cond  | — (trap)               | ILL                     | ILL on RV64 |
| `0xC81`         | `timeh`                      | URO    | Zicntr, RV32 only     | Cond  | — (trap)               | ILL                     | ILL on RV64 |
| `0xC82`         | `instreth`                   | URO    | Zicntr, RV32 only     | Cond  | — (trap)               | ILL                     | ILL on RV64 |
| `0xC83`–`0xC9F` | `hpmcounter3h`–`hpmcounter31h` | URO  | Zihpm, RV32 only      | Cond  | same as `hpmcounterN`  | ILL (absent / RV64)     | |

---

## 3. Supervisor-Level CSRs (S-Mode)

All CSRs in this section **do not exist (→ ILL)** if S-mode is not implemented. From VS-mode, most `s*` CSRs are transparently redirected to their `vs*` counterparts.

| Address         | Name                   | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | ---------------------- | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x100`         | `sstatus`              | SRW    | S                     | Cond | — (trap)               | ILL                     | Restricted view of `mstatus` |
| `0x104`         | `sie`                  | SRW    | S                     | Cond | — (trap)               | ILL                     | View of `mie` |
| `0x105`         | `stvec`                | SRW    | S                     | Cond | — (trap)               | ILL                     | |
| `0x106`         | `scounteren`           | SRW    | S                     | Cond | — (trap)               | ILL                     | Bits may be RO-0 |
| `0x10A`         | `senvcfg`              | SRW    | S                     | Cond | — (trap)               | ILL                     | |
| `0x10C`–`0x10F` | `sstateen0`–`sstateen3`| SRW    | Ssstateen             | Cond | — (trap)               | ILL                     | ILL/VI if blocked by `mstateen`/`hstateen` bit 63 |
| `0x114`         | `sieh`                 | SRW    | Ssaia, RV32 only      | Cond | — (trap)               | ILL                     | |
| `0x120`         | `scountinhibit`        | SRW    | Smcdeleg/Ssccfg       | Cond | — (trap)               | ILL                     | |
| `0x140`         | `sscratch`             | SRW    | S                     | Cond | — (trap)               | ILL                     | |
| `0x141`         | `sepc`                 | SRW    | S                     | Cond | — (trap)               | ILL                     | |
| `0x142`         | `scause`               | SRW    | S                     | Cond | — (trap)               | ILL                     | |
| `0x143`         | `stval`                | SRW    | S                     | M\* (with S) | `0` if RO-0       | ILL if no S-mode        | Spec allows `stval` to be RO-0 |
| `0x144`         | `sip`                  | SRW    | S                     | Cond | — (trap)               | ILL                     | View of `mip` |
| `0x14D`         | `stimecmp`             | SRW    | Sstc                  | Cond | — (trap)               | ILL                     | ILL if `menvcfg.STCE=0` or `mcounteren.TM=0`; VI via `henvcfg.STCE`/`hcounteren.TM` |
| `0x14E`         | `sctrctl`              | SRW    | Ssctr                 | Cond | — (trap)               | ILL                     | |
| `0x14F`         | `sctrstatus`           | SRW    | Ssctr                 | Cond | — (trap)               | ILL                     | |
| `0x150`         | `siselect`             | SRW    | Sscsrind / Ssaia      | Cond | — (trap)               | ILL                     | |
| `0x151`         | `sireg`                | SRW    | Sscsrind / Ssaia      | Cond | — (trap)               | ILL                     | |
| `0x152`         | `sireg2`               | SRW    | Sscsrind              | Cond | — (trap)               | ILL                     | |
| `0x153`         | `sireg3`               | SRW    | Sscsrind              | Cond | — (trap)               | ILL                     | |
| `0x154`         | `siph`                 | SRW    | Ssaia, RV32 only      | Cond | — (trap)               | ILL                     | |
| `0x155`         | `sireg4`               | SRW    | Sscsrind              | Cond | — (trap)               | ILL                     | |
| `0x156`         | `sireg5`               | SRW    | Sscsrind              | Cond | — (trap)               | ILL                     | |
| `0x157`         | `sireg6`               | SRW    | Sscsrind              | Cond | — (trap)               | ILL                     | |
| `0x15C`         | `stopei`               | SRW    | Ssaia + IMSIC         | Cond | — (trap)               | ILL                     | |
| `0x15D`         | `stimecmph`            | SRW    | Sstc, RV32 only       | Cond | — (trap)               | ILL                     | |
| `0x15F`         | `sctrdepth`            | SRW    | Ssctr                 | Cond | — (trap)               | ILL                     | |
| `0x180`         | `satp`                 | SRW    | S                     | Cond | — (trap); `0` (RO-0) allowed if only Bare mode | ILL      | ILL when `mstatus.TVM=1` in S-mode; VI when `hstatus.VTVM=1` in VS-mode |
| `0x181`         | `srmcfg`               | SRW    | Ssqosid               | Cond | — (trap)               | ILL                     | Gated by `mstateen0.SRMCFG` |
| `0x5A8`         | `scontext`             | SRW    | Sdtrig                | Opt  | — (trap)               | ILL                     | |
| `0xDA0`         | `scountovf`            | SRO    | Sscofpmf              | Cond | — (trap)               | ILL                     | |
| `0xDB0`         | `stopi`                | SRO    | Ssaia                 | Cond | — (trap)               | ILL                     | |

---

## 4. Hypervisor & Virtual-Supervisor CSRs (HS / VS-Mode)

All CSRs in this section **do not exist (→ ILL)** if the H extension is not implemented. When H *is* implemented, accessing any of them from VS/VU-mode raises **VI** (not ILL).

### 4.1 Hypervisor CSRs

| Address         | Name                     | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | ------------------------ | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x600`         | `hstatus`                | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x602`         | `hedeleg`                | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x603`         | `hideleg`                | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x604`         | `hie`                    | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x605`         | `htimedelta`             | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x606`         | `hcounteren`             | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x607`         | `hgeie`                  | HRW    | H                     | Cond | `0` if GEILEN = 0 (RO-0) | ILL if no H           | |
| `0x608`         | `hvien`                  | HRW    | H + Ssaia             | Cond | — (trap)               | ILL                     | |
| `0x609`         | `hvictl`                 | HRW    | H + Ssaia             | Cond | — (trap)               | ILL                     | |
| `0x60A`         | `henvcfg`                | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x60C`–`0x60F` | `hstateen0`–`hstateen3`  | HRW    | H + Ssstateen         | Cond | — (trap)               | ILL                     | |
| `0x612`         | `hedelegh`               | HRW    | H, RV32 only          | Cond | — (trap)               | ILL                     | |
| `0x613`         | `hidelegh`               | HRW    | H + Ssaia, RV32 only  | Cond | — (trap)               | ILL                     | |
| `0x615`         | `htimedeltah`            | HRW    | H, RV32 only          | Cond | — (trap)               | ILL                     | |
| `0x618`         | `hvienh`                 | HRW    | H + Ssaia, RV32 only  | Cond | — (trap)               | ILL                     | |
| `0x61A`         | `henvcfgh`               | HRW    | H, RV32 only          | Cond | — (trap)               | ILL                     | |
| `0x61C`–`0x61F` | `hstateen0h`–`hstateen3h`| HRW    | H + Ssstateen, RV32   | Cond | — (trap)               | ILL                     | |
| `0x643`         | `htval`                  | HRW    | H                     | M\* (with H) | `0` if RO-0    | ILL if no H             | May be RO-0 |
| `0x644`         | `hip`                    | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x645`         | `hvip`                   | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x646`         | `hviprio1`               | HRW    | H + Ssaia             | Cond | `0` (RO-0 allowed)     | ILL if no H/Ssaia       | |
| `0x647`         | `hviprio2`               | HRW    | H + Ssaia             | Cond | `0` (RO-0 allowed)     | ILL if no H/Ssaia       | |
| `0x64A`         | `htinst`                 | HRW    | H                     | M\* (with H) | `0` if RO-0    | ILL if no H             | May be RO-0 |
| `0x655`         | `hviph`                  | HRW    | H + Ssaia, RV32 only  | Cond | — (trap)               | ILL                     | |
| `0x656`         | `hviprio1h`              | HRW    | H + Ssaia, RV32 only  | Cond | `0` (RO-0 allowed)     | ILL                     | |
| `0x657`         | `hviprio2h`              | HRW    | H + Ssaia, RV32 only  | Cond | `0` (RO-0 allowed)     | ILL                     | |
| `0x680`         | `hgatp`                  | HRW    | H                     | Cond | — (trap)               | ILL                     | ILL in HS-mode when `mstatus.TVM=1` |
| `0x6A8`         | `hcontext`               | HRW    | H + Sdtrig            | Opt  | — (trap)               | ILL                     | |
| `0xE12`         | `hgeip`                  | HRO    | H                     | Cond | `0` if GEILEN = 0 (RO-0) | ILL if no H           | |

### 4.2 Virtual-Supervisor CSRs

| Address         | Name                     | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | ------------------------ | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x200`         | `vsstatus`               | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x204`         | `vsie`                   | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x205`         | `vstvec`                 | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x214`         | `vsieh`                  | HRW    | H + Ssaia, RV32 only  | Cond | — (trap)               | ILL                     | |
| `0x240`         | `vsscratch`              | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x241`         | `vsepc`                  | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x242`         | `vscause`                | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x243`         | `vstval`                 | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x244`         | `vsip`                   | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0x24D`         | `vstimecmp`              | HRW    | H + Sstc              | Cond | — (trap)               | ILL                     | |
| `0x24E`         | `vsctrctl`               | HRW    | H + Ssctr             | Cond | — (trap)               | ILL                     | |
| `0x250`         | `vsiselect`              | HRW    | H + Sscsrind/Ssaia    | Cond | — (trap)               | ILL                     | |
| `0x251`         | `vsireg`                 | HRW    | H + Sscsrind/Ssaia    | Cond | — (trap)               | ILL                     | |
| `0x252`         | `vsireg2`                | HRW    | H + Sscsrind          | Cond | — (trap)               | ILL                     | |
| `0x253`         | `vsireg3`                | HRW    | H + Sscsrind          | Cond | — (trap)               | ILL                     | |
| `0x254`         | `vsiph`                  | HRW    | H + Ssaia, RV32 only  | Cond | — (trap)               | ILL                     | |
| `0x255`         | `vsireg4`                | HRW    | H + Sscsrind          | Cond | — (trap)               | ILL                     | |
| `0x256`         | `vsireg5`                | HRW    | H + Sscsrind          | Cond | — (trap)               | ILL                     | |
| `0x257`         | `vsireg6`                | HRW    | H + Sscsrind          | Cond | — (trap)               | ILL                     | |
| `0x25C`         | `vstopei`                | HRW    | H + Ssaia + IMSIC     | Cond | — (trap)               | ILL                     | |
| `0x25D`         | `vstimecmph`             | HRW    | H + Sstc, RV32 only   | Cond | — (trap)               | ILL                     | |
| `0x280`         | `vsatp`                  | HRW    | H                     | Cond | — (trap)               | ILL                     | |
| `0xEB0`         | `vstopi`                 | HRO    | H + Ssaia             | Cond | — (trap)               | ILL                     | |

---

## 5. Machine-Level CSRs (M-Mode)

Any access from a lower privilege mode (S/HS/U/VS/VU) raises **ILL** (never VI).

### 5.1 Machine Information Registers

| Address | Name         | Access | Req. | Value if unimplemented | Access if unimplemented | Notes |
| ------- | ------------ | ------ | ---- | ---------------------- | ----------------------- | ----- |
| `0xF11` | `mvendorid`  | MRO    | M\*  | **`0`** (non-commercial / not implemented) | No trap (must be readable) | Write → ILL |
| `0xF12` | `marchid`    | MRO    | M\*  | **`0`**                | No trap                 | Write → ILL |
| `0xF13` | `mimpid`     | MRO    | M\*  | **`0`**                | No trap                 | Write → ILL |
| `0xF14` | `mhartid`    | MRO    | M    | **`0`** (at least one hart must be 0) | No trap  | Write → ILL |
| `0xF15` | `mconfigptr` | MRO    | M\*  | **`0`** (no config structure) | No trap          | Write → ILL |

### 5.2 Machine Trap Setup

| Address         | Name                      | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | ------------------------- | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x300`         | `mstatus`                 | MRW    | –                     | M    | n/a (always present); fields of absent features are RO-0 (e.g. `FS`, `VS`, `SPP`, `MPRV`, `TVM`) | No trap | |
| `0x301`         | `misa`                    | MRW    | –                     | M\*  | **`0`** ("misa not implemented") | No trap (must be readable) | WARL; may be fully RO |
| `0x302`         | `medeleg`                 | MRW    | S-mode                | Cond | — (trap)               | ILL                     | Should not exist without S-mode |
| `0x303`         | `mideleg`                 | MRW    | S-mode                | Cond | — (trap)               | ILL                     | Should not exist without S-mode |
| `0x304`         | `mie`                     | MRW    | –                     | M    | n/a; unimplemented bits RO-0 | No trap           | |
| `0x305`         | `mtvec`                   | MRW    | –                     | M    | n/a; may be hard-wired (RO) | No trap            | |
| `0x306`         | `mcounteren`              | MRW    | U-mode                | Cond | — (trap)               | ILL                     | Should not exist without U-mode |
| `0x308`         | `mvien`                   | MRW    | Smaia + S             | Cond | — (trap)               | ILL                     | |
| `0x309`         | `mvip`                    | MRW    | Smaia + S             | Cond | — (trap)               | ILL                     | |
| `0x30A`         | `menvcfg`                 | MRW    | U-mode                | Cond | — (trap)               | ILL                     | Does not exist without U-mode |
| `0x30C`–`0x30F` | `mstateen0`–`mstateen3`   | MRW    | Smstateen             | Cond | — (trap)               | ILL                     | |
| `0x310`         | `mstatush`                | MRW    | RV32 only             | M (RV32) | n/a on RV32 (may be all RO-0) | ILL on RV64   | |
| `0x312`         | `medelegh`                | MRW    | S-mode, RV32 only     | Cond | — (trap)               | ILL                     | |
| `0x313`         | `midelegh`                | MRW    | Smaia, RV32 only      | Cond | — (trap)               | ILL                     | |
| `0x314`         | `mieh`                    | MRW    | Smaia, RV32 only      | Cond | — (trap)               | ILL                     | |
| `0x318`         | `mvienh`                  | MRW    | Smaia, RV32 only      | Cond | — (trap)               | ILL                     | |
| `0x319`         | `mviph`                   | MRW    | Smaia, RV32 only      | Cond | — (trap)               | ILL                     | |
| `0x31A`         | `menvcfgh`                | MRW    | U-mode, RV32 only     | Cond | — (trap)               | ILL                     | |
| `0x31C`–`0x31F` | `mstateen0h`–`mstateen3h` | MRW    | Smstateen, RV32 only  | Cond | — (trap)               | ILL                     | |

### 5.3 Machine Counter Setup

| Address         | Name                          | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | ----------------------------- | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x320`         | `mcountinhibit`               | MRW    | –                     | Opt  | — (trap); hart behaves as if `0` | ILL           | Bits of unimplemented counters RO-0 |
| `0x321`         | `mcyclecfg`                   | MRW    | Smcntrpmf             | Cond | — (trap)               | ILL                     | |
| `0x322`         | `minstretcfg`                 | MRW    | Smcntrpmf             | Cond | — (trap)               | ILL                     | |
| `0x323`–`0x33F` | `mhpmevent3`–`mhpmevent31`    | MRW    | –                     | M\*  | **`0`** (RO-0 is a legal implementation) | No trap | |
| `0x721`         | `mcyclecfgh`                  | MRW    | Smcntrpmf, RV32 only  | Cond | — (trap)               | ILL                     | |
| `0x722`         | `minstretcfgh`                | MRW    | Smcntrpmf, RV32 only  | Cond | — (trap)               | ILL                     | |
| `0x723`–`0x73F` | `mhpmevent3h`–`mhpmevent31h`  | MRW    | Sscofpmf, RV32 only   | Cond | — (trap)               | ILL                     | |

### 5.4 Machine Trap Handling

| Address | Name       | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| ------- | ---------- | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x340` | `mscratch` | MRW    | –                     | M    | n/a                    | No trap                 | |
| `0x341` | `mepc`     | MRW    | –                     | M    | n/a                    | No trap                 | |
| `0x342` | `mcause`   | MRW    | –                     | M    | n/a                    | No trap                 | |
| `0x343` | `mtval`    | MRW    | –                     | M\*  | **`0`** (may be RO-0)  | No trap                 | |
| `0x344` | `mip`      | MRW    | –                     | M    | n/a; unimplemented bits RO-0 | No trap           | |
| `0x34A` | `mtinst`   | MRW    | H                     | Cond | — (trap); may be RO-0 when H present | ILL       | |
| `0x34B` | `mtval2`   | MRW    | H                     | Cond | — (trap); may be RO-0 when H present | ILL       | |
| `0x34E` | `mctrctl`  | MRW    | Smctr                 | Cond | — (trap)               | ILL                     | |
| `0x350` | `miselect` | MRW    | Smcsrind / Smaia      | Cond | — (trap)               | ILL                     | |
| `0x351` | `mireg`    | MRW    | Smcsrind / Smaia      | Cond | — (trap)               | ILL                     | |
| `0x352` | `mireg2`   | MRW    | Smcsrind              | Cond | — (trap)               | ILL                     | |
| `0x353` | `mireg3`   | MRW    | Smcsrind              | Cond | — (trap)               | ILL                     | |
| `0x354` | `miph`     | MRW    | Smaia, RV32 only      | Cond | — (trap)               | ILL                     | |
| `0x355` | `mireg4`   | MRW    | Smcsrind              | Cond | — (trap)               | ILL                     | |
| `0x356` | `mireg5`   | MRW    | Smcsrind              | Cond | — (trap)               | ILL                     | |
| `0x357` | `mireg6`   | MRW    | Smcsrind              | Cond | — (trap)               | ILL                     | |
| `0x35C` | `mtopei`   | MRW    | Smaia + IMSIC         | Cond | — (trap)               | ILL                     | |
| `0xFB0` | `mtopi`    | MRO    | Smaia                 | Cond | — (trap)               | ILL                     | |

### 5.5 Machine Memory Protection & Security

| Address         | Name                    | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | ----------------------- | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x3A0`–`0x3AF` | `pmpcfg0`–`pmpcfg15`    | MRW    | PMP (0/16/64 entries) | M\*  | **`0`** (unimplemented entries RO-0) | No trap in M-mode | RV64: odd `pmpcfg1,3,…,15` do not exist → ILL |
| `0x3B0`–`0x3EF` | `pmpaddr0`–`pmpaddr63`  | MRW    | PMP                   | M\*  | **`0`** (unimplemented entries RO-0) | No trap in M-mode | |
| `0x747`         | `mseccfg`               | MRW    | Smepmp / Zkr / Zicfilp / Smmpm … | Cond | — (trap)    | ILL                     | |
| `0x757`         | `mseccfgh`              | MRW    | as above, RV32 only   | Cond | — (trap)               | ILL                     | |

### 5.6 Resumable NMI (Smrnmi)

| Address | Name         | Access | Req. | Value if unimplemented | Access if unimplemented |
| ------- | ------------ | ------ | ---- | ---------------------- | ----------------------- |
| `0x740` | `mnscratch`  | MRW    | Cond | — (trap)               | ILL                     |
| `0x741` | `mnepc`      | MRW    | Cond | — (trap)               | ILL                     |
| `0x742` | `mncause`    | MRW    | Cond | — (trap)               | ILL                     |
| `0x744` | `mnstatus`   | MRW    | Cond | — (trap)               | ILL                     |

### 5.7 Machine Counters / Timers

| Address         | Name                             | Access | Extension / Condition | Req. | Value if unimplemented | Access if unimplemented | Notes |
| --------------- | -------------------------------- | ------ | --------------------- | ---- | ---------------------- | ----------------------- | ----- |
| `0xB00`         | `mcycle`                         | MRW    | –                     | M    | n/a                    | No trap (ILL on non-conforming cores that omit it) | |
| `0xB01`         | *(reserved — no `mtime` CSR)*    | –      | –                     | –    | — (trap)               | ILL                     | `mtime` is memory-mapped |
| `0xB02`         | `minstret`                       | MRW    | –                     | M    | n/a                    | No trap (ILL on non-conforming cores that omit it) | |
| `0xB03`–`0xB1F` | `mhpmcounter3`–`mhpmcounter31`   | MRW    | –                     | M\*  | **`0`** (RO-0 is legal) | No trap                | |
| `0xB80`         | `mcycleh`                        | MRW    | RV32 only             | M (RV32) | n/a                | ILL on RV64             | |
| `0xB82`         | `minstreth`                      | MRW    | RV32 only             | M (RV32) | n/a                | ILL on RV64             | |
| `0xB83`–`0xB9F` | `mhpmcounter3h`–`mhpmcounter31h` | MRW    | RV32 only             | M\* (RV32) | **`0`** (RO-0)   | ILL on RV64             | |

---

## 6. Debug & Trace CSRs (Sdtrig / Sdext)

| Address | Name         | Access          | Extension | Req. | Value if unimplemented | Access if unimplemented | Notes |
| ------- | ------------ | --------------- | --------- | ---- | ---------------------- | ----------------------- | ----- |
| `0x7A0` | `tselect`    | MRW             | Sdtrig    | Opt  | — (trap)               | ILL                     | Debuggers probe for triggers by accessing `tselect`; a trap means no trigger module |
| `0x7A1` | `tdata1`     | MRW             | Sdtrig    | Opt  | — (trap); `type = 0` ("no trigger") for an unimplemented trigger index | ILL | |
| `0x7A2` | `tdata2`     | MRW             | Sdtrig    | Opt  | — (trap)               | ILL                     | |
| `0x7A3` | `tdata3`     | MRW             | Sdtrig    | Opt  | — (trap)               | ILL                     | |
| `0x7A4` | `tinfo`      | MRW             | Sdtrig    | Opt  | — (trap); `1` (= "no trigger here") for unimplemented trigger index | ILL | |
| `0x7A5` | `tcontrol`   | MRW             | Sdtrig    | Opt  | — (trap)               | ILL                     | |
| `0x7A8` | `mcontext`   | MRW             | Sdtrig    | Opt  | — (trap)               | ILL                     | |
| `0x7AA` | `mscontext`  | MRW             | Sdtrig (deprecated) | Opt | — (trap)        | ILL                     | |
| `0x7B0` | `dcsr`       | DRW (Debug-only)| Sdext     | Cond | — (trap)               | ILL                     | ILL outside Debug Mode even when implemented |
| `0x7B1` | `dpc`        | DRW (Debug-only)| Sdext     | Cond | — (trap)               | ILL                     | ILL outside Debug Mode even when implemented |
| `0x7B2` | `dscratch0`  | DRW (Debug-only)| Sdext     | Opt  | — (trap)               | ILL                     | ILL outside Debug Mode even when implemented |
| `0x7B3` | `dscratch1`  | DRW (Debug-only)| Sdext     | Opt  | — (trap)               | ILL                     | ILL outside Debug Mode even when implemented |

---

## 7. Summary: CSRs That Must Be Readable Even When "Not Implemented"

These are the only standard CSRs for which the spec defines a **value** instead of a trap when the underlying feature is absent (M-mode access never traps):

| CSR(s)                                   | Value when not implemented |
| ---------------------------------------- | -------------------------- |
| `mvendorid`, `marchid`, `mimpid`         | `0`                        |
| `mhartid`                                | `0` (single-hart systems)  |
| `mconfigptr`                             | `0`                        |
| `misa`                                   | `0`                        |
| `mtval` (and `stval`, `htval`, `htinst`, `mtval2`, `mtinst` when their parent mode/extension exists) | `0` (RO-0) |
| `mhpmcounter3`–`31`(`h`), `mhpmevent3`–`31` | `0` (RO-0)              |
| `hpmcounter3`–`31`(`h`) (Zihpm present, counter RO-0) | `0` (if enabled by `xcounteren`) |
| `pmpcfg*`, `pmpaddr*` (unimplemented entries) | `0` (RO-0)            |
| `hgeie`, `hgeip` (GEILEN = 0)            | `0` (RO-0)                 |
| Bits/fields of unimplemented features inside implemented CSRs (`mstatus`, `mie`, `mip`, `xcounteren`, `mcountinhibit`, …) | `0` (RO-0) |

**Every other CSR raises an illegal-instruction exception (`mcause = 2`) when it is not implemented.** With the H extension, an access from VS/VU-mode that would be legal with V=0 raises a virtual-instruction exception (`mcause = 22`) instead.

---

## 8. Quick Zicsr Access Cheat Sheet

Standard instructions (`rd`, `rs1` = integer registers; `uimm` = 5-bit unsigned immediate):

| Instruction               | Reads CSR?       | Writes CSR?         | Operation |
| ------------------------- | ---------------- | ------------------- | --------- |
| `csrrw  rd, csr, rs1`     | only if `rd≠x0`  | always              | `rd ← csr; csr ← rs1` |
| `csrrs  rd, csr, rs1`     | always           | only if `rs1≠x0`    | `rd ← csr; csr ← csr \| rs1` |
| `csrrc  rd, csr, rs1`     | always           | only if `rs1≠x0`    | `rd ← csr; csr ← csr & ~rs1` |
| `csrrwi rd, csr, uimm`    | only if `rd≠x0`  | always              | `rd ← csr; csr ← uimm` |
| `csrrsi rd, csr, uimm`    | always           | only if `uimm≠0`    | `rd ← csr; csr ← csr \| uimm` |
| `csrrci rd, csr, uimm`    | always           | only if `uimm≠0`    | `rd ← csr; csr ← csr & ~uimm` |

Common pseudoinstructions: `csrr rd, csr` (= `csrrs rd, csr, x0`), `csrw csr, rs1` (= `csrrw x0, csr, rs1`), `csrs csr, rs1`, `csrc csr, rs1`, `csrwi`, `csrsi`, `csrci`.


---

## 9. Detailed CSR Descriptions

This section describes what each CSR is for, its main bit fields, and how software normally uses it. Bit positions are given as `[msb:lsb]`. "XLEN" is 32 on RV32 and 64 on RV64.

### 9.1 Floating-Point CSRs (F / D / Q / Zfinx)

#### `fflags` (`0x001`) — Floating-Point Accrued Exception Flags
Sticky flags set by FP instructions when an IEEE-754 exception occurs. Hardware only *sets* them; software must clear them. RISC-V never traps on FP exceptions, so software checks these flags instead.

| Bit | Name | Meaning |
| --- | ---- | ------- |
| 4   | `NV` | Invalid operation (e.g. `0/0`, `sqrt(-1)`, signaling NaN input) |
| 3   | `DZ` | Divide by zero |
| 2   | `OF` | Overflow |
| 1   | `UF` | Underflow |
| 0   | `NX` | Inexact (result was rounded) |

#### `frm` (`0x002`) — Floating-Point Dynamic Rounding Mode
Selects the rounding mode used by FP instructions whose `rm` field is `111` (DYN).

| Value | Mnemonic | Meaning |
| ----- | -------- | ------- |
| `000` | RNE | Round to nearest, ties to even |
| `001` | RTZ | Round towards zero |
| `010` | RDN | Round down (towards −∞) |
| `011` | RUP | Round up (towards +∞) |
| `100` | RMM | Round to nearest, ties to max magnitude |
| `101`, `110` | – | Reserved |
| `111` | DYN | Not valid in `frm` |

If `frm` holds a reserved value or `111`, any FP instruction that uses dynamic rounding raises an illegal-instruction exception.

#### `fcsr` (`0x003`) — Floating-Point Control and Status Register
Combines the two above so software can save or restore all FP control state in one access: `fcsr[7:5] = frm`, `fcsr[4:0] = fflags`. Upper bits are reserved (read as 0). Used by context-switch code and `fesetenv`/`fegetenv`.

### 9.2 Vector CSRs (V / Zve*)

#### `vstart` (`0x008`) — Vector Start Index
Index of the first element a vector instruction should process. Hardware writes it when a trap happens partway through a vector instruction, so the instruction can resume at the right element after the trap handler returns. Every vector instruction resets it to 0 when it completes. Software normally leaves it at 0. Only bits up to `log2(VLMAX)` need to be implemented (WARL).

#### `vxsat` (`0x009`) — Fixed-Point Saturation Flag
Bit 0 is set when a fixed-point instruction (e.g. `vsadd`) had to saturate its result. Sticky; software clears it. Same bit as `vcsr[0]`.

#### `vxrm` (`0x00A`) — Fixed-Point Rounding Mode
Bits `[1:0]` select rounding for fixed-point instructions: `00` = rnu (round to nearest, ties up), `01` = rne (round to nearest, ties to even), `10` = rdn (truncate), `11` = rod (round to odd). Same bits as `vcsr[2:1]`.

#### `vcsr` (`0x00F`) — Vector Control and Status
Combines `vxrm` (`[2:1]`) and `vxsat` (`[0]`) so both can be saved or restored with one access.

#### `vl` (`0xC20`) — Vector Length
Number of elements the next vector instructions will process. Read-only through Zicsr; it can only be changed by `vsetvli`/`vsetivli`/`vsetvl` and by fault-only-first loads (which shorten `vl` at the faulting element).

#### `vtype` (`0xC21`) — Vector Data Type
Describes how the vector registers are currently being used. Only `vset{i}vl{i}` can change it.

| Bits | Field | Meaning |
| ---- | ----- | ------- |
| `XLEN-1` | `vill` | Set if the last `vset*` asked for an unsupported setting; vector instructions then raise ILL |
| 7 | `vma` | Mask-agnostic: masked-off elements may be overwritten with 1s |
| 6 | `vta` | Tail-agnostic: tail elements may be overwritten with 1s |
| `[5:3]` | `vsew` | Element width: 8/16/32/64 bits |
| `[2:0]` | `vlmul` | Register grouping LMUL: 1/8 … 8 |

#### `vlenb` (`0xC22`) — Vector Register Length in Bytes
Constant value `VLEN/8`. Lets software size vector register spill buffers without knowing VLEN in advance.

### 9.3 Other Unprivileged CSRs

#### `ssp` (`0x011`) — Shadow Stack Pointer (Zicfiss)
Points to the top of the current shadow stack, a protected stack that holds only return addresses. Used by `sspush`, `sspopchk`, `ssrdp` and `ssamoswap` to detect return-address corruption (ROP attacks). Only accessible when shadow stacks are enabled by `menvcfg/senvcfg/henvcfg.SSE`.

#### `seed` (`0x015`) — Entropy Source (Zkr)
Gives 16 bits of raw entropy for seeding cryptographic random number generators. Each read consumes the sample, so it must be accessed with a read-write instruction (`csrrw rd, seed, x0`); the written value is ignored.

| Bits | Field | Meaning |
| ---- | ----- | ------- |
| `[31:30]` | `OPST` | `00` BIST (self-test), `01` WAIT (no entropy yet), `10` ES16 (entropy valid), `11` DEAD (unrecoverable failure) |
| `[15:0]`  | `entropy` | Entropy bits, valid only when `OPST = ES16` |

#### `jvt` (`0x017`) — Jump Vector Table (Zcmt)
Base address and mode of the table used by the compressed table-jump instructions `cm.jt` and `cm.jalt`. These replace common function calls with a 16-bit instruction to reduce code size. `BASE = jvt[XLEN-1:6]` (64-byte aligned), `MODE = jvt[5:0]` (`0` = jump-table mode; other values reserved).

### 9.4 Counters and Timers (Zicntr / Zihpm and Machine Counters)

#### `mcycle` (`0xB00`) / `cycle` (`0xC00`) — Cycle Counter
64-bit count of clock cycles the hart has run since some arbitrary time. `mcycle` is the M-mode writable counter; `cycle` is a read-only copy for lower modes, readable only if enabled in `mcounteren.CY` (and `scounteren.CY` / `hcounteren.CY`). Used for profiling and fine-grained timing. The count can change with clock frequency changes and stops when `mcountinhibit.CY = 1`.

#### `time` (`0xC01`) — Real-Time Counter
Read-only copy of the platform's memory-mapped `mtime` timer, which counts at a constant frequency regardless of CPU clock. Used for wall-clock timekeeping (`rdtime`). Many cores do not implement it in hardware; the access traps and M-mode firmware (e.g. OpenSBI) emulates it by reading `mtime`. In VS/VU-mode the value read is `time + htimedelta`. There is no `mtime` CSR: address `0xB01` is reserved.

#### `minstret` (`0xB02`) / `instret` (`0xC02`) — Instructions-Retired Counter
64-bit count of instructions the hart has completed (retired). `minstret` is writable in M-mode; `instret` is the read-only copy, enabled by the `IR` bits in the `xcounteren` registers. Divide `mcycle` by `minstret` to get CPI.

#### `mhpmcounter3`–`31` (`0xB03`–`0xB1F`) / `hpmcounter3`–`31` (`0xC03`–`0xC1F`) — Hardware Performance Monitor Counters
29 general-purpose 64-bit event counters. Each counts the event chosen by the matching `mhpmeventN` (cache misses, branch mispredicts, stalls, …; event numbers are implementation-defined). The `hpmcounterN` registers are read-only copies for lower modes, enabled by `xcounteren.HPMn`. Having all of them read-only zero is a legal implementation.

#### `cycleh`, `timeh`, `instreth`, `hpmcounterNh`, `mcycleh`, `minstreth`, `mhpmcounterNh` (`0xC80`–`0xC9F`, `0xB80`–`0xB9F`) — Upper Halves (RV32)
On RV32 each 64-bit counter is split into two 32-bit CSRs; these give bits `[63:32]`. To read a consistent 64-bit value, read high, then low, then high again, and retry if the two high reads differ.

#### `mcountinhibit` (`0x320`) — Machine Counter-Inhibit
Setting a bit stops the matching counter from incrementing, which saves power and lets software read several counters as a consistent snapshot. Bit 0 = `CY` (`mcycle`), bit 1 = reserved (`time` cannot be stopped), bit 2 = `IR` (`minstret`), bits 3–31 = `HPM3`–`HPM31`.

#### `mcyclecfg` (`0x321`), `minstretcfg` (`0x322`), `mcyclecfgh` (`0x721`), `minstretcfgh` (`0x722`) — Counter Privilege-Mode Filtering (Smcntrpmf)
Stop `mcycle`/`minstret` from counting in selected privilege modes so software can measure, for example, user-only cycles. Fields: `MINH` (bit 62), `SINH` (61), `UINH` (60), `VSINH` (59), `VUINH` (58). On RV32 these sit in the `h` registers.

#### `mhpmevent3`–`31` (`0x323`–`0x33F`) and `mhpmevent3h`–`31h` (`0x723`–`0x73F`) — HPM Event Selectors
Choose which event `mhpmcounterN` counts (`0` = none). With **Sscofpmf**, the top bits add:

| Bit | Field | Meaning |
| --- | ----- | ------- |
| 63 | `OF` | Overflow flag; when it gets set, a local counter-overflow interrupt (LCOFI, interrupt 13) is raised |
| 62 | `MINH` | Don't count in M-mode |
| 61 | `SINH` | Don't count in S/HS-mode |
| 60 | `UINH` | Don't count in U-mode |
| 59 | `VSINH` | Don't count in VS-mode |
| 58 | `VUINH` | Don't count in VU-mode |

On RV32 these upper bits live in `mhpmeventNh`.

#### `mcounteren` (`0x306`), `scounteren` (`0x106`), `hcounteren` (`0x606`) — Counter-Enable Registers
Control whether the next lower privilege mode can read `cycle`, `time`, `instret` and `hpmcounterN`. Bit 0 = `CY`, bit 1 = `TM`, bit 2 = `IR`, bits 3–31 = `HPMn`.
- `mcounteren`: M-mode controls S/HS access (and U-mode access if there is no S-mode).
- `scounteren`: S-mode controls U-mode access.
- `hcounteren`: the hypervisor controls VS/VU access.

A blocked access raises ILL (VI when blocked only by `hcounteren`, or by `scounteren` while in VU-mode). The OS uses this to hide timing information or to emulate counters.

#### `scountinhibit` (`0x120`) — Supervisor Counter-Inhibit (Smcdeleg)
An S-mode view of `mcountinhibit` for counters that M-mode has handed over to S-mode, so the OS can manage performance counters without calling into M-mode.

#### `scountovf` (`0xDA0`) — Supervisor Count Overflow (Sscofpmf)
Read-only bitmap of the `OF` bits of `mhpmevent3`–`31`, filtered by `mcounteren`. Lets the S-mode overflow interrupt handler (e.g. Linux `perf`) quickly see which counters overflowed.

### 9.5 Machine Information Registers

#### `mvendorid` (`0xF11`) — Vendor ID
JEDEC manufacturer ID of the core's vendor. `Bank = [31:7]` (number of `0x7F` continuation bytes) and `Offset = [6:0]` (final ID byte without parity). `0` means non-commercial or not implemented.

#### `marchid` (`0xF12`) — Architecture ID
Identifies the microarchitecture. Open-source designs registered with RISC-V International have the MSB clear; commercial designs have it set. `0` = not implemented.

#### `mimpid` (`0xF13`) — Implementation ID
Version of the processor implementation (for example an RTL revision or tape-out number). The encoding is vendor-defined. `0` = not implemented.

#### `mhartid` (`0xF14`) — Hart ID
Integer ID of the hardware thread running the code. IDs need not be contiguous, but one hart must have ID 0. Boot code uses it to pick the boot hart and to index per-hart data.

#### `mconfigptr` (`0xF15`) — Configuration Pointer
Physical address of a structure describing the platform and hart configuration (a discovery mechanism). `0` = no such structure.

### 9.6 Machine Trap Setup

#### `mstatus` (`0x300`) / `mstatush` (`0x310`, RV32) — Machine Status
The hart's main control and status register. Bits that belong to modes or extensions that aren't implemented read as 0.

| Bits | Field | Meaning |
| ---- | ----- | ------- |
| 1 / 3 | `SIE` / `MIE` | Global interrupt enable for S-mode / M-mode |
| 5 / 7 | `SPIE` / `MPIE` | Interrupt enable before the trap (restored by `sret`/`mret`) |
| 6 | `UBE` | U-mode data accesses are big-endian |
| 8 | `SPP` | Privilege before the trap into S-mode (0 = U, 1 = S) |
| `[10:9]` | `VS` | Vector state: Off/Initial/Clean/Dirty |
| `[12:11]` | `MPP` | Privilege before the trap into M-mode (U/S/M) |
| `[14:13]` | `FS` | FP state: Off/Initial/Clean/Dirty (Off disables FP instructions and CSRs) |
| `[16:15]` | `XS` | Combined state of other extensions (read-only) |
| 17 | `MPRV` | Do loads/stores with the privilege in `MPP` (for M-mode emulation code) |
| 18 | `SUM` | S-mode may access U-mode pages |
| 19 | `MXR` | Execute-only pages can be read |
| 20 | `TVM` | Trap S-mode accesses to `satp` and `sfence.vma` |
| 21 | `TW` | Trap `wfi` in lower modes |
| 22 | `TSR` | Trap `sret` in S-mode |
| 23 / 41 | `SPELP` / `MPELP` | Landing-pad expected state before the trap (Zicfilp) |
| 24 / 42 | `SDT` / `MDT` | Double-trap flags (Ssdbltrp / Smdbltrp) |
| `[33:32]` / `[35:34]` | `UXL` / `SXL` | XLEN of U-mode / S-mode (RV64) |
| 36 / 37 | `SBE` / `MBE` | S-mode / M-mode data accesses are big-endian |
| 38 | `GVA` | `mtval` holds a guest virtual address (H) |
| 39 | `MPV` | Virtualization mode before the trap (H) |
| `XLEN-1` | `SD` | Summary: set if FS, VS or XS is Dirty (state needs saving) |

On RV32, bits `[63:32]` (`SBE`, `MBE`, `GVA`, `MPV`, `MPELP`, `MDT`) are in `mstatush`. The OS uses `FS`/`VS` for lazy context switching: leave them Off, take the trap on first use, then save or restore only Dirty state.

#### `misa` (`0x301`) — Machine ISA
Reports the base ISA width and which standard extensions are supported. Writing it can switch extensions off if the core allows that.
- `MXL = [XLEN-1:XLEN-2]`: 1 = RV32, 2 = RV64, 3 = RV128.
- `Extensions = [25:0]`: bit 0 = `A`, 1 = `B`, 2 = `C`, 3 = `D`, 4 = `E`, 5 = `F`, 7 = `H`, 8 = `I`, 12 = `M`, 16 = `Q`, 18 = `S`, 20 = `U`, 21 = `V`, 23 = `X` (non-standard extensions present).

A value of 0 means the register is not implemented.

#### `medeleg` (`0x302`) / `medelegh` (`0x312`) — Machine Exception Delegation
Setting bit *N* sends exception cause *N* from S/U-mode straight to the S-mode handler instead of M-mode, so the OS handles page faults, `ecall`s from U-mode and similar without firmware involvement. `ecall` from M-mode (bit 11) can never be delegated.

#### `mideleg` (`0x303`) / `midelegh` (`0x313`) — Machine Interrupt Delegation
Setting bit *N* delegates interrupt *N* (e.g. `SSI` = 1, `STI` = 5, `SEI` = 9, `LCOFI` = 13) to S-mode. With H, the VS-level bits are read-only 1.

#### `mie` (`0x304`) / `mieh` (`0x314`) — Machine Interrupt Enable
Enables individual interrupt sources: `SSIE` 1, `VSSIE` 2, `MSIE` 3, `STIE` 5, `VSTIE` 6, `MTIE` 7, `SEIE` 9, `VSEIE` 10, `MEIE` 11, `SGEIE` 12, `LCOFIE` 13, and bits 16+ for platform or AIA interrupts. An interrupt is taken only if its bit is set in both `mie` and `mip` and it is globally enabled.

#### `mip` (`0x344`) / `miph` (`0x354`) — Machine Interrupt Pending
Same bit layout as `mie`, showing which interrupts are pending. `MTIP` is cleared by writing `mtimecmp`, `MSIP` by the CLINT/ACLINT, and `MEIP` by the PLIC/APLIC. `SSIP`, `STIP` and `SEIP` can be written by M-mode to inject interrupts into S-mode.

#### `mtvec` (`0x305`) — Machine Trap-Vector Base Address
Address of the M-mode trap handler. `BASE = [XLEN-1:2]` (4-byte aligned). `MODE = [1:0]`: `0` = Direct (all traps jump to `BASE`); `1` = Vectored (interrupts jump to `BASE + 4×cause`, exceptions to `BASE`). Some cores hard-wire it.

#### `menvcfg` (`0x30A`) / `menvcfgh` (`0x31A`) — Machine Environment Configuration
Controls features of the execution environment for modes below M.

| Bit(s) | Field | Meaning |
| ------ | ----- | ------- |
| 0 | `FIOM` | Fence of I/O implies memory (for emulated devices) |
| 2 | `LPE` | Landing pads (Zicfilp) enabled for S-mode |
| 3 | `SSE` | Shadow stacks (Zicfiss) enabled for S-mode |
| `[5:4]` | `CBIE` | Allow `cbo.inval` (Zicbom) |
| 6 | `CBCFE` | Allow `cbo.clean`/`cbo.flush` |
| 7 | `CBZE` | Allow `cbo.zero` (Zicboz) |
| `[33:32]` | `PMM` | Pointer masking mode (Ssnpm) |
| 59 | `DTE` | Double-trap enable (Ssdbltrp) |
| 60 | `CDE` | Counter delegation enable (Smcdeleg) |
| 61 | `ADUE` | Hardware updates of PTE A/D bits (Svadu) |
| 62 | `PBMTE` | Page-based memory types (Svpbmt) |
| 63 | `STCE` | Allow S-mode `stimecmp` (Sstc) |

#### `mstateen0`–`3` (`0x30C`–`0x30F`) / `mstateen0h`–`3h` (`0x31C`–`0x31F`) — Machine State Enable (Smstateen)
Stop lower modes from accessing extension state (CSRs, registers) that M-mode hasn't agreed to save on context switches. This closes covert channels and stops guests from using features the hypervisor doesn't support. Selected `mstateen0` bits: 0 = `C` (custom state), 1 = `FCSR` (Zfinx), 2 = `JVT`, 55 = `SRMCFG`, 56 = `P1P13`, 57 = `CONTEXT` (`scontext`/`hcontext`), 58 = `IMSIC`, 59 = `AIA`, 60 = `CSRIND`, 62 = `ENVCFG`, 63 = `SE0` (access to `hstateen0`/`sstateen0`).

#### `mvien` (`0x308`) / `mvienh` (`0x318`), `mvip` (`0x309`) / `mviph` (`0x319`) — Machine Virtual Interrupt Enable / Pending (Smaia)
Let M-mode inject "virtual" S-level interrupts into S-mode (including bits 13–63) without delegating the real interrupt source. Used to emulate interrupt controllers for an S-mode OS.

### 9.7 Machine Trap Handling

#### `mscratch` (`0x340`) — Machine Scratch
A spare register for M-mode software. Usually holds a pointer to the per-hart M-mode context. At trap entry, `csrrw sp, mscratch, sp` swaps in a safe stack without using any general-purpose register.

#### `mepc` (`0x341`) — Machine Exception PC
When a trap enters M-mode, holds the address of the instruction that was interrupted or that caused the exception. `mret` jumps back to `mepc`. Handlers add 4 to it to skip an `ecall` or an emulated instruction. Bit 0 is always 0, and bit 1 is also 0 when the C extension is absent.

#### `mcause` (`0x342`) — Machine Cause
Why the trap happened. Bit `XLEN-1` = **Interrupt** (1 = interrupt, 0 = exception); the lower bits hold the **Exception Code**:

| Code | Interrupt (bit `XLEN-1` = 1) | Exception (bit `XLEN-1` = 0) |
| ---- | --------------------------- | ---------------------------- |
| 0  | – | Instruction address misaligned |
| 1  | Supervisor software | Instruction access fault |
| 2  | Virtual supervisor software | **Illegal instruction** |
| 3  | Machine software | Breakpoint |
| 4  | – | Load address misaligned |
| 5  | Supervisor timer | Load access fault |
| 6  | Virtual supervisor timer | Store/AMO address misaligned |
| 7  | Machine timer | Store/AMO access fault |
| 8  | – | Environment call from U/VU-mode |
| 9  | Supervisor external | Environment call from HS-mode |
| 10 | Virtual supervisor external | Environment call from VS-mode |
| 11 | Machine external | Environment call from M-mode |
| 12 | Supervisor guest external | Instruction page fault |
| 13 | Local counter overflow (LCOFI) | Load page fault |
| 15 | – | Store/AMO page fault |
| 16 | – | Double trap |
| 18 | – | Software check (CFI violation) |
| 19 | – | Hardware error |
| 20 | – | Instruction guest-page fault |
| 21 | – | Load guest-page fault |
| 22 | – | **Virtual instruction** |
| 23 | – | Store/AMO guest-page fault |

#### `mtval` (`0x343`) — Machine Trap Value
Extra information about the exception: the faulting virtual address for misaligned accesses, access faults and page faults; the faulting instruction bits for illegal-instruction exceptions (if the core supports that); the PC for breakpoints; otherwise 0. May be read-only zero.

#### `mtinst` (`0x34A`) — Machine Trap Instruction (H)
A transformed (simplified) encoding of the instruction that trapped, so a hypervisor can emulate a guest's memory-mapped I/O access without decoding the instruction from guest memory. 0 = no information.

#### `mtval2` (`0x34B`) — Machine Second Trap Value (H)
For guest-page faults taken into M-mode, holds the guest physical address shifted right by 2.

#### `mctrctl` (`0x34E`), `sctrctl` (`0x14E`), `vsctrctl` (`0x24E`), `sctrstatus` (`0x14F`), `sctrdepth` (`0x15F`) — Control Transfer Records (Smctr/Ssctr)
Record recently taken branches, jumps, calls, returns and traps in a circular buffer, similar to Intel LBR, for profiling and debugging.
- `xctrctl`: enables recording per privilege mode and filters by transfer type.
- `sctrstatus`: holds the write pointer (`WRPTR`) and the `FROZEN` bit.
- `sctrdepth`: selects buffer depth (16 to 256 entries).
- Record entries themselves are read through `siselect`/`sireg*`.

#### `miselect` (`0x350`), `mireg`, `mireg2`–`mireg6` (`0x351`–`0x357`) — Machine Indirect Register Select / Alias (Smcsrind / Smaia)
A window for reaching large register sets without using up CSR addresses. Software writes an index to `miselect`, then reads or writes the selected register(s) through `mireg*`. Examples: AIA major-interrupt priority arrays (`iprio`), the M-level IMSIC interrupt file (`eidelivery`, `eithreshold`, `eip0`–`63`, `eie0`–`63`), and counter-delegation registers.

#### `mtopei` (`0x35C`) — Machine Top External Interrupt (Smaia + IMSIC)
Returns the identity and priority of the highest-priority pending and enabled M-level external interrupt from the IMSIC. `csrrw` claims it (clears its pending bit) in the same operation. Used by the M-mode external interrupt handler.

#### `mtopi` (`0xFB0`) — Machine Top Interrupt (Smaia)
Read-only. Gives the highest-priority pending and enabled interrupt for M-mode: `IID = [27:16]` (interrupt number), `IPRIO = [7:0]` (priority). Saves software from scanning `mip`.

### 9.8 Machine Memory Protection & Security

#### `pmpcfg0`–`15` (`0x3A0`–`0x3AF`) — PMP Configuration
Each register holds 8-bit configuration fields for 4 PMP entries (RV32) or 8 entries (RV64, which uses only even-numbered `pmpcfg`). Physical Memory Protection lets M-mode limit which physical addresses S/U-mode (and optionally M-mode) can read, write or execute.

| Bit | Field | Meaning |
| --- | ----- | ------- |
| 0 | `R` | Read allowed |
| 1 | `W` | Write allowed |
| 2 | `X` | Execute allowed |
| `[4:3]` | `A` | Address matching: `0` OFF, `1` TOR (top of range), `2` NA4 (naturally aligned 4 bytes), `3` NAPOT (naturally aligned power of 2) |
| 7 | `L` | Locked: entry can't be changed until reset, and also applies to M-mode |

#### `pmpaddr0`–`63` (`0x3B0`–`0x3EF`) — PMP Address
Physical address of each PMP entry shifted right by 2 (address bits `[PA-1:2]`). For NAPOT, the trailing 1 bits also encode the region size. Software works out how many address bits are implemented (the granularity) by writing all 1s and reading back.

#### `mseccfg` (`0x747`) / `mseccfgh` (`0x757`) — Machine Security Configuration
Security policy controls:
- `MML` (bit 0) and `MMWP` (bit 1): Smepmp machine-mode lockdown and whitelist policy (stops M-mode executing or accessing S/U memory).
- `RLB` (bit 2): rule-locking bypass.
- `USEED` / `SSEED` (bits 8/9): allow U-mode / S-mode access to `seed`.
- `MLPE` (bit 10): landing pads in M-mode.
- `PMM` (`[33:32]`): M-mode pointer masking.

### 9.9 Resumable NMI CSRs (Smrnmi)

These let a non-maskable interrupt be handled and then resumed, even when it arrives while an M-mode trap handler is running.
- **`mnscratch` (`0x740`)**: scratch register for the NMI handler.
- **`mnepc` (`0x741`)**: PC to return to with `mnret`.
- **`mncause` (`0x742`)**: cause of the NMI (implementation-defined code, with the Interrupt bit set).
- **`mnstatus` (`0x744`)**: `NMIE` (bit 3, NMIs enabled; cleared on NMI entry), `MNPV` (bit 7, previous virtualization mode), `MNPELP` (bit 9), and `MNPP` (`[12:11]`, previous privilege).

### 9.10 Supervisor Trap Setup & Handling

The supervisor CSRs mirror the machine ones, scoped to S-mode. They are what an OS kernel (Linux, etc.) uses directly.

#### `sstatus` (`0x100`) — Supervisor Status
A restricted view of `mstatus` showing only the fields S-mode may see: `SIE`, `SPIE`, `UBE`, `SPP`, `VS`, `FS`, `XS`, `SUM`, `MXR`, `SPELP`, `SDT`, `UXL`, `SD`. Writes change the same bits in `mstatus`. The kernel sets `SUM` around `copy_from_user`, and sets `SPP` and `SPIE` before an `sret` into user space.

#### `sie` (`0x104`) / `sieh` (`0x114`) — Supervisor Interrupt Enable
View of the delegated bits of `mie`: `SSIE` (1, software/IPI), `STIE` (5, timer), `SEIE` (9, external), `LCOFIE` (13, counter overflow). `sieh` holds bits 32–63 on RV32 with AIA.

#### `sip` (`0x144`) / `siph` (`0x154`) — Supervisor Interrupt Pending
Pending view of the delegated interrupts. `SSIP` can be written by S-mode (self-IPI or clearing an IPI). `STIP` is cleared by writing `stimecmp` (Sstc) or through an SBI call. `SEIP` reflects the external interrupt controller.

#### `stvec` (`0x105`) — Supervisor Trap-Vector Base Address
S-mode trap handler address, with the same `BASE`/`MODE` (Direct/Vectored) format as `mtvec`.

#### `senvcfg` (`0x10A`) — Supervisor Environment Configuration
S-mode controls for U-mode: `FIOM` (0), `LPE` (2, landing pads in U), `SSE` (3, shadow stacks in U), `CBIE` (`[5:4]`), `CBCFE` (6), `CBZE` (7, cache-block ops in U), `PMM` (`[33:32]`, U-mode pointer masking).

#### `sstateen0`–`3` (`0x10C`–`0x10F`) — Supervisor State Enable
S-mode controls over U-mode access to extension state (e.g. bit 0 = custom state, bit 2 = `JVT`). Same idea as `mstateen`.

#### `sscratch` (`0x140`) — Supervisor Scratch
Holds a pointer to the kernel's per-CPU or per-task data while user code runs. The kernel trap entry does `csrrw tp, sscratch, tp` to find its kernel stack.

#### `sepc` (`0x141`) — Supervisor Exception PC
Address of the instruction that was interrupted or that faulted, for traps taken into S-mode. `sret` returns there. Syscall handlers add 4 to skip the `ecall`.

#### `scause` (`0x142`) — Supervisor Cause
Trap cause for S-mode, in the same format as `mcause` (see the code table in §9.7).

#### `stval` (`0x143`) — Supervisor Trap Value
Faulting virtual address for page faults, access faults and misaligned accesses, or the instruction bits for illegal instructions. The page-fault handler uses it to find the faulting page. May be read-only zero.

#### `stimecmp` (`0x14D`) / `stimecmph` (`0x15D`) — Supervisor Timer Compare (Sstc)
The S-mode timer interrupt (`STIP`) is pending while `time ≥ stimecmp`. With this register the OS can program its timer directly instead of making an SBI call into M-mode, which cuts timer interrupt overhead.

#### `siselect` (`0x150`), `sireg`, `sireg2`–`sireg6` (`0x151`–`0x157`) — Supervisor Indirect Register Select / Alias
S-level version of `miselect`/`mireg*`. Gives access to the S-level IMSIC interrupt file, AIA priorities, CTR record entries and counter-delegation registers.

#### `stopei` (`0x15C`) — Supervisor Top External Interrupt
S-level IMSIC claim register: returns the highest-priority pending and enabled external interrupt, and claims it when written. Linux uses it in its IMSIC driver.

#### `stopi` (`0xDB0`) — Supervisor Top Interrupt
Read-only. Highest-priority pending and enabled S-level interrupt (`IID [27:16]`, `IPRIO [7:0]`).

#### `satp` (`0x180`) — Supervisor Address Translation and Protection
Controls virtual memory for S/U-mode. Writing it switches address spaces, usually followed by `sfence.vma`.

| RV32 field | RV64 field | Meaning |
| ---------- | ---------- | ------- |
| `MODE [31]` | `MODE [63:60]` | Translation scheme. RV32: 0 = Bare, 1 = Sv32. RV64: 0 = Bare, 8 = Sv39, 9 = Sv48, 10 = Sv57 |
| `ASID [30:22]` | `ASID [59:44]` | Address-space ID, so TLB entries of different processes can coexist |
| `PPN [21:0]` | `PPN [43:0]` | Physical page number of the root page table |

#### `srmcfg` (`0x181`) — Supervisor Resource Management Configuration (Ssqosid)
Tags the hart's memory requests with a Resource Control ID (`RCID`) and Monitoring Counter ID (`MCID`). Cache and memory controllers use these tags to share out capacity and bandwidth between workloads (QoS), similar to Intel RDT.

#### `scontext` (`0x5A8`) — Supervisor Context (Sdtrig)
A value the OS writes (e.g. the process ID) so that debug triggers can be set to fire only within a particular process.

### 9.11 Hypervisor CSRs (H Extension)

#### `hstatus` (`0x600`) — Hypervisor Status
Hypervisor-specific status and control.

| Bit(s) | Field | Meaning |
| ------ | ----- | ------- |
| 5 | `VSBE` | VS-mode data accesses are big-endian |
| 6 | `GVA` | `stval` holds a guest virtual address |
| 7 | `SPV` | Virtualization mode before the trap (`sret` returns to the guest if set) |
| 8 | `SPVP` | Guest privilege for `hlv`/`hsv` (hypervisor load/store as guest) |
| 9 | `HU` | Allow `hlv`/`hsv` in U-mode |
| `[17:12]` | `VGEIN` | Selects which guest external interrupt is routed to `VSEIP` |
| 20 | `VTVM` | Trap VS-mode `satp`/`sfence.vma` (→ VI) |
| 21 | `VTW` | Trap VS-mode `wfi` (→ VI) |
| 22 | `VTSR` | Trap VS-mode `sret` (→ VI) |
| `[33:32]` | `VSXL` | VS-mode XLEN (RV64) |
| `[49:48]` | `HUPMM` | Pointer masking for `hlv`/`hsv` |

#### `hedeleg` (`0x602`) / `hedelegh` (`0x612`) — Hypervisor Exception Delegation
Delegates exceptions that HS-mode received from a guest down to the guest's own VS-mode handler (e.g. guest page faults on guest virtual addresses, guest system calls).

#### `hideleg` (`0x603`) / `hidelegh` (`0x613`) — Hypervisor Interrupt Delegation
Delegates the VS-level interrupts (`VSSI` 2, `VSTI` 6, `VSEI` 10, and others with AIA) to VS-mode, so the guest handles them without the hypervisor stepping in.

#### `hie` (`0x604`) / `hip` (`0x644`) — Hypervisor Interrupt Enable / Pending
Enable and pending bits for the hypervisor-level interrupts: `VSSI` (2), `VSTI` (6), `VSEI` (10), `SGEI` (12, supervisor guest external interrupt).

#### `hvip` (`0x645`) — Hypervisor Virtual Interrupt Pending
Lets the hypervisor inject virtual interrupts into the guest by writing `VSSIP`, `VSTIP` and `VSEIP`.

#### `htimedelta` (`0x605`) / `htimedeltah` (`0x615`) — Hypervisor Time Delta
Offset added to `time` when the guest reads it (VS/VU-mode see `time + htimedelta`). Lets each VM have its own timebase, for example after migration.

#### `hgeie` (`0x607`) / `hgeip` (`0xE12`) — Hypervisor Guest External Interrupt Enable / Pending
One bit (1…GEILEN) per guest interrupt file in the IMSIC. `hgeip` shows which guest interrupt files have a pending interrupt; `hgeie` enables raising `SGEI` for them. Used to deliver device interrupts straight to a guest.

#### `hvien` (`0x608`) / `hvienh` (`0x618`), `hvictl` (`0x609`), `hviprio1`/`2` (`0x646`/`0x647`) and `hviprio1h`/`2h` (`0x656`/`0x657`), `hviph` (`0x655`) — Hypervisor Virtual Interrupt Controls (AIA)
Let the hypervisor inject and prioritise virtual interrupts (including bits 13–63) for VS-mode.
- `hvictl` can force a specific interrupt identity and priority to appear in `vstopi` (`VTI`, `IID`, `DPR`, `IPRIOM`, `IPRIO`), which is used to emulate an interrupt controller.
- `hviprio1`/`2` hold priorities for the standard VS interrupts.

#### `henvcfg` (`0x60A`) / `henvcfgh` (`0x61A`) — Hypervisor Environment Configuration
Same as `menvcfg`, but applies to VS/VU-mode: `FIOM`, `LPE`, `SSE`, `CBIE`, `CBCFE`, `CBZE`, `PMM`, `DTE`, `ADUE`, `PBMTE`, `STCE` (allow VS-mode `vstimecmp`).

#### `hstateen0`–`3` (`0x60C`–`0x60F`) / `hstateen0h`–`3h` (`0x61C`–`0x61F`) — Hypervisor State Enable
Hypervisor controls over guest (VS/VU) access to extension state. A blocked access raises VI so the hypervisor can emulate it.

#### `htval` (`0x643`) — Hypervisor Trap Value
For guest-page faults taken into HS-mode, holds the faulting guest physical address shifted right by 2. The hypervisor uses it to map or emulate the guest's memory.

#### `htinst` (`0x64A`) — Hypervisor Trap Instruction
Like `mtinst`: a transformed encoding of the trapping guest instruction, which speeds up MMIO emulation.

#### `hgatp` (`0x680`) — Hypervisor Guest Address Translation and Protection
Controls G-stage translation (guest physical to host physical). `MODE`: 0 = Bare, 8 = Sv39x4, 9 = Sv48x4, 10 = Sv57x4 on RV64; Sv32x4 on RV32. `VMID` = virtual machine ID (tags TLB entries per VM). `PPN` = root of the G-stage page table (16 KiB aligned).

#### `hcontext` (`0x6A8`) — Hypervisor Context (Sdtrig)
A VM identifier written by the hypervisor so that debug triggers can be set to fire only inside a particular guest.

### 9.12 Virtual-Supervisor CSRs (H Extension)

When V=1 (the guest is running), S-mode CSR accesses are automatically redirected to these VS copies. HS-mode accesses them directly to save or restore a guest's supervisor state on VM switches.

| CSR | Address | Purpose |
| --- | ------- | ------- |
| `vsstatus` | `0x200` | Guest's `sstatus` (its interrupt enable, `SPP`, `FS`/`VS`, `SUM`, `MXR`, …) |
| `vsie` / `vsieh` | `0x204` / `0x214` | Guest's `sie` (interrupt enables) |
| `vstvec` | `0x205` | Guest's trap-vector base address |
| `vsscratch` | `0x240` | Guest's `sscratch` |
| `vsepc` | `0x241` | Guest's exception PC |
| `vscause` | `0x242` | Guest's trap cause |
| `vstval` | `0x243` | Guest's trap value |
| `vsip` / `vsiph` | `0x244` / `0x254` | Guest's `sip` (interrupt pending) |
| `vstimecmp` / `vstimecmph` | `0x24D` / `0x25D` | Guest's timer compare (Sstc); `VSTIP` is pending while `time + htimedelta ≥ vstimecmp` |
| `vsctrctl` | `0x24E` | Guest's control-transfer-record control |
| `vsiselect`, `vsireg`, `vsireg2`–`6` | `0x250`–`0x257` | Guest's indirect register window (e.g. the guest IMSIC interrupt file) |
| `vstopei` | `0x25C` | Guest's IMSIC top-external-interrupt claim register |
| `vsatp` | `0x280` | Guest's `satp`: VS-stage translation (guest virtual to guest physical), with the same format as `satp` |
| `vstopi` | `0xEB0` | Guest's top pending interrupt (read-only) |

### 9.13 Debug & Trigger CSRs (Sdtrig / Sdext)

#### `tselect` (`0x7A0`) — Trigger Select
Index of the trigger that `tdata1`–`3`, `tinfo` and `tcontrol` currently refer to. Software finds the number of triggers by writing increasing indices and reading them back.

#### `tdata1` (`0x7A1`) — Trigger Data 1 (Control)
Configures the selected trigger. `type = [XLEN-1:XLEN-4]` (0 = none, 2 = `mcontrol`, 3 = `icount`, 4 = `itrigger`, 5 = `etrigger`, 6 = `mcontrol6`, 15 = disabled). `dmode = [XLEN-5]` (only Debug Mode can change it). The rest depends on the type. For `mcontrol6`: `action` (raise a breakpoint exception or enter Debug Mode), `match` (equal, NAPOT, ≥, <, …), `m`/`s`/`u`/`vs`/`vu` (which modes it fires in), `execute`/`store`/`load` (which accesses it fires on), `size`, `chain`.

#### `tdata2` (`0x7A2`) — Trigger Data 2
Value to compare against, usually an instruction or data address (hardware breakpoint or watchpoint), or data for data-value triggers.

#### `tdata3` (`0x7A3`) — Trigger Data 3 (`textra`)
Extra matching conditions: fire only when `mcontext`/`hcontext`, `scontext` or the ASID/VMID matches, so a trigger can be limited to one process or VM.

#### `tinfo` (`0x7A4`) — Trigger Info
Bitmask of which trigger `type`s the selected trigger supports (bit *N* = type *N*), plus the Sdtrig `version` in `[31:24]`. A value of 1 means "no trigger at this index".

#### `tcontrol` (`0x7A5`) — Trigger Control
`mte` (bit 3) is the M-mode trigger enable; `mpte` (bit 7) holds its value from before the trap. Hardware clears `mte` on a trap into M-mode so that breakpoints don't fire again inside the M-mode trap handler, and `mret` restores it.

#### `mcontext` (`0x7A8`) / `mscontext` (`0x7AA`, deprecated) — Machine Context
Context ID written by M-mode software (alias of `hcontext` when H is present) for context-matching triggers.

#### `dcsr` (`0x7B0`) — Debug Control and Status (Debug Mode only)
Controls behaviour around Debug Mode and reports why it was entered.

| Bit(s) | Field | Meaning |
| ------ | ----- | ------- |
| `[31:28]` | `debugver` | Debug spec version (4 = 0.13/1.0) |
| 17 | `ebreakvs` | `ebreak` in VS-mode enters Debug Mode |
| 16 | `ebreakvu` | `ebreak` in VU-mode enters Debug Mode |
| 15 | `ebreakm` | `ebreak` in M-mode enters Debug Mode instead of trapping |
| 13 | `ebreaks` | `ebreak` in S-mode enters Debug Mode |
| 12 | `ebreaku` | `ebreak` in U-mode enters Debug Mode |
| 11 | `stepie` | Allow interrupts during single-step |
| 10 | `stopcount` | Freeze counters in Debug Mode |
| 9 | `stoptime` | Freeze `time` in Debug Mode |
| `[8:6]` | `cause` | Why Debug Mode was entered: 1 `ebreak`, 2 trigger, 3 halt request, 4 single step, 5 reset-halt, 6 group |
| 5 | `v` | Virtualization mode before entering Debug Mode |
| 4 | `mprven` | `MPRV` takes effect in Debug Mode |
| 3 | `nmip` | An NMI is pending |
| 2 | `step` | Single-step: run one instruction, then re-enter Debug Mode |
| `[1:0]` | `prv` | Privilege before entering Debug Mode (restored by `dret`) |

#### `dpc` (`0x7B1`) — Debug PC (Debug Mode only)
Address of the next instruction to run when leaving Debug Mode with `dret`. Set by hardware on entry; the debugger may change it to redirect execution.

#### `dscratch0` / `dscratch1` (`0x7B2` / `0x7B3`) — Debug Scratch (Debug Mode only)
Scratch registers for the debug ROM or program buffer, used to save general-purpose registers while the debugger runs code on the hart.

### 9.14 Custom CSRs

The custom address ranges in §0 (e.g. `0x7C0`–`0x7FF` MRW, `0xBC0`–`0xBFF` MRW, `0xFC0`–`0xFFF` MRO, `0x800`–`0x8FF` URW, `0x5C0`–`0x5FF` SRW) are reserved for vendor-specific CSRs, such as cache or branch-predictor controls, power management, or custom accelerators. The standard specs give them no meaning. A core that doesn't implement a particular custom CSR must raise an **illegal-instruction exception** when it is accessed.
