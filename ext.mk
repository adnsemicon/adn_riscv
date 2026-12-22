HAS_SUBMODULES = 1

RISCV64_GCC ?= riscv64-unknown-elf-gcc
RISCV64_OBJCOPY ?= riscv64-unknown-elf-objcopy
RISCV64_NM ?= riscv64-unknown-elf-nm
RISCV64_OBJDUMP ?= riscv64-unknown-elf-objdump
SPIKE ?= spike

MARCH := rv64g
MABI  := lp64d


export ADN_RISCV=$(CURDIR)
export REPO_NAME_EXP=ADN_RISCV

export ADN_COMMON=$(REPO_ROOT)/submodule/adn_common

.PHONY: compile_all_submodules
compile_all_submodules:
	@make -s compile_submodule SUB=adn_common

# @make -s __PRE_SIMULATE__ TOP=$(TOP) TEST=$(TEST) COUNT=$(COUNT)
.PHONY: __PRE_SIMULATE__
__PRE_SIMULATE__:
ifeq ($(TOP), adn_riscv_core_tb)
	@make -s gen_prog TEST=$(TEST)
else
	@true
endif

# @make -s __POST_SIMULATE__ TOP=$(TOP) TEST=$(TEST) COUNT=$(COUNT)
.PHONY: __POST_SIMULATE__
__POST_SIMULATE__:
	@true

# SKIP SPIKE BOOTROM
SSB := 1

.PHONY: gen_prog
gen_prog:
	@make -s $(BUILD_DIR)
	@rm -rf build/prog.*
	@$(eval TEST_PATH := $(shell find asm -type f -name "*${TEST}*"))
	@if [ -z "${TEST_PATH}" ]; then echo -e "\033[1;31mTest file ${TEST} not found!\033[0m"; exit 1; fi
	@if [ $$(echo "${TEST_PATH}" | wc -w) -gt 1 ]; then echo -e "\033[1;31mMultiple test files found for ${TEST}:\n${TEST_PATH}\033[0m"; exit 1; fi
	@echo -e "\033[1;33m#\033[0m Compiling test program ${TEST_PATH}"
	@${RISCV64_GCC} -march=$(MARCH) -mabi=$(MABI) -nostdlib -nostartfiles -o build/prog.elf ${TEST_PATH}
	@${RISCV64_OBJCOPY} -O verilog build/prog.elf build/prog.hex
	@${RISCV64_NM} -n build/prog.elf > build/prog.sym
	@${RISCV64_OBJDUMP} -d -M numeric,no-aliases build/prog.elf > build/prog.dis
	@echo -e "until insn 0 0\nquit" > $(BUILD_DIR)/spike_cmd
	@echo -e "\033[1;33m#\033[0m Running test on spike ${TEST_PATH}"
	@${SPIKE} --log-commits -d --debug-cmd=build/spike_cmd --isa=$(MARCH) -m0x2000:0x800000 build/prog.elf &> build/spike_commits
	@echo -e "\033[1;33m#\033[0m Sorting spike commits"
	@sed -i "/warning: tohost and fromhost/d" $(BUILD_DIR)/spike_commits
ifeq ($(SSB),1)
	@sed -i "/core   0: 3 0x00000000000010/d" $(BUILD_DIR)/spike_commits
endif
	@mkdir -p $(BUILD_DIR)/commits
# INTEGER REGISTER
	@(grep ") x1  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x1_commits
	@sed -i "s/.*) x1  0x//g" $(BUILD_DIR)/commits/x1_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x1_commits
	@(grep ") x2  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x2_commits
	@sed -i "s/.*) x2  0x//g" $(BUILD_DIR)/commits/x2_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x2_commits
	@(grep ") x3  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x3_commits
	@sed -i "s/.*) x3  0x//g" $(BUILD_DIR)/commits/x3_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x3_commits
	@(grep ") x4  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x4_commits
	@sed -i "s/.*) x4  0x//g" $(BUILD_DIR)/commits/x4_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x4_commits
	@(grep ") x5  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x5_commits
	@sed -i "s/.*) x5  0x//g" $(BUILD_DIR)/commits/x5_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x5_commits
	@(grep ") x6  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x6_commits
	@sed -i "s/.*) x6  0x//g" $(BUILD_DIR)/commits/x6_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x6_commits
	@(grep ") x7  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x7_commits
	@sed -i "s/.*) x7  0x//g" $(BUILD_DIR)/commits/x7_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x7_commits
	@(grep ") x8  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x8_commits
	@sed -i "s/.*) x8  0x//g" $(BUILD_DIR)/commits/x8_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x8_commits
	@(grep ") x9  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x9_commits
	@sed -i "s/.*) x9  0x//g" $(BUILD_DIR)/commits/x9_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x9_commits
	@(grep ") x10 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x10_commits
	@sed -i "s/.*) x10 0x//g" $(BUILD_DIR)/commits/x10_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x10_commits
	@(grep ") x11 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x11_commits
	@sed -i "s/.*) x11 0x//g" $(BUILD_DIR)/commits/x11_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x11_commits
	@(grep ") x12 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x12_commits
	@sed -i "s/.*) x12 0x//g" $(BUILD_DIR)/commits/x12_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x12_commits
	@(grep ") x13 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x13_commits
	@sed -i "s/.*) x13 0x//g" $(BUILD_DIR)/commits/x13_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x13_commits
	@(grep ") x14 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x14_commits
	@sed -i "s/.*) x14 0x//g" $(BUILD_DIR)/commits/x14_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x14_commits
	@(grep ") x15 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x15_commits
	@sed -i "s/.*) x15 0x//g" $(BUILD_DIR)/commits/x15_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x15_commits
	@(grep ") x16 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x16_commits
	@sed -i "s/.*) x16 0x//g" $(BUILD_DIR)/commits/x16_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x16_commits
	@(grep ") x17 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x17_commits
	@sed -i "s/.*) x17 0x//g" $(BUILD_DIR)/commits/x17_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x17_commits
	@(grep ") x18 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x18_commits
	@sed -i "s/.*) x18 0x//g" $(BUILD_DIR)/commits/x18_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x18_commits
	@(grep ") x19 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x19_commits
	@sed -i "s/.*) x19 0x//g" $(BUILD_DIR)/commits/x19_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x19_commits
	@(grep ") x20 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x20_commits
	@sed -i "s/.*) x20 0x//g" $(BUILD_DIR)/commits/x20_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x20_commits
	@(grep ") x21 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x21_commits
	@sed -i "s/.*) x21 0x//g" $(BUILD_DIR)/commits/x21_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x21_commits
	@(grep ") x22 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x22_commits
	@sed -i "s/.*) x22 0x//g" $(BUILD_DIR)/commits/x22_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x22_commits
	@(grep ") x23 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x23_commits
	@sed -i "s/.*) x23 0x//g" $(BUILD_DIR)/commits/x23_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x23_commits
	@(grep ") x24 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x24_commits
	@sed -i "s/.*) x24 0x//g" $(BUILD_DIR)/commits/x24_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x24_commits
	@(grep ") x25 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x25_commits
	@sed -i "s/.*) x25 0x//g" $(BUILD_DIR)/commits/x25_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x25_commits
	@(grep ") x26 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x26_commits
	@sed -i "s/.*) x26 0x//g" $(BUILD_DIR)/commits/x26_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x26_commits
	@(grep ") x27 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x27_commits
	@sed -i "s/.*) x27 0x//g" $(BUILD_DIR)/commits/x27_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x27_commits
	@(grep ") x28 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x28_commits
	@sed -i "s/.*) x28 0x//g" $(BUILD_DIR)/commits/x28_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x28_commits
	@(grep ") x29 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x29_commits
	@sed -i "s/.*) x29 0x//g" $(BUILD_DIR)/commits/x29_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x29_commits
	@(grep ") x30 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x30_commits
	@sed -i "s/.*) x30 0x//g" $(BUILD_DIR)/commits/x30_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x30_commits
	@(grep ") x31 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x31_commits
	@sed -i "s/.*) x31 0x//g" $(BUILD_DIR)/commits/x31_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/x31_commits
# FLOAT REGISTER
	@(grep ") f0  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f0_commits
	@sed -i "s/.*) f0  0x//g" $(BUILD_DIR)/commits/f0_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f0_commits
	@(grep ") f1  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f1_commits
	@sed -i "s/.*) f1  0x//g" $(BUILD_DIR)/commits/f1_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f1_commits
	@(grep ") f2  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f2_commits
	@sed -i "s/.*) f2  0x//g" $(BUILD_DIR)/commits/f2_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f2_commits
	@(grep ") f3  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f3_commits
	@sed -i "s/.*) f3  0x//g" $(BUILD_DIR)/commits/f3_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f3_commits
	@(grep ") f4  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f4_commits
	@sed -i "s/.*) f4  0x//g" $(BUILD_DIR)/commits/f4_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f4_commits
	@(grep ") f5  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f5_commits
	@sed -i "s/.*) f5  0x//g" $(BUILD_DIR)/commits/f5_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f5_commits
	@(grep ") f6  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f6_commits
	@sed -i "s/.*) f6  0x//g" $(BUILD_DIR)/commits/f6_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f6_commits
	@(grep ") f7  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f7_commits
	@sed -i "s/.*) f7  0x//g" $(BUILD_DIR)/commits/f7_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f7_commits
	@(grep ") f8  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f8_commits
	@sed -i "s/.*) f8  0x//g" $(BUILD_DIR)/commits/f8_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f8_commits
	@(grep ") f9  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f9_commits
	@sed -i "s/.*) f9  0x//g" $(BUILD_DIR)/commits/f9_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f9_commits
	@(grep ") f10 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f10_commits
	@sed -i "s/.*) f10 0x//g" $(BUILD_DIR)/commits/f10_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f10_commits
	@(grep ") f11 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f11_commits
	@sed -i "s/.*) f11 0x//g" $(BUILD_DIR)/commits/f11_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f11_commits
	@(grep ") f12 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f12_commits
	@sed -i "s/.*) f12 0x//g" $(BUILD_DIR)/commits/f12_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f12_commits
	@(grep ") f13 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f13_commits
	@sed -i "s/.*) f13 0x//g" $(BUILD_DIR)/commits/f13_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f13_commits
	@(grep ") f14 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f14_commits
	@sed -i "s/.*) f14 0x//g" $(BUILD_DIR)/commits/f14_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f14_commits
	@(grep ") f15 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f15_commits
	@sed -i "s/.*) f15 0x//g" $(BUILD_DIR)/commits/f15_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f15_commits
	@(grep ") f16 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f16_commits
	@sed -i "s/.*) f16 0x//g" $(BUILD_DIR)/commits/f16_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f16_commits
	@(grep ") f17 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f17_commits
	@sed -i "s/.*) f17 0x//g" $(BUILD_DIR)/commits/f17_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f17_commits
	@(grep ") f18 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f18_commits
	@sed -i "s/.*) f18 0x//g" $(BUILD_DIR)/commits/f18_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f18_commits
	@(grep ") f19 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f19_commits
	@sed -i "s/.*) f19 0x//g" $(BUILD_DIR)/commits/f19_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f19_commits
	@(grep ") f20 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f20_commits
	@sed -i "s/.*) f20 0x//g" $(BUILD_DIR)/commits/f20_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f20_commits
	@(grep ") f21 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f21_commits
	@sed -i "s/.*) f21 0x//g" $(BUILD_DIR)/commits/f21_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f21_commits
	@(grep ") f22 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f22_commits
	@sed -i "s/.*) f22 0x//g" $(BUILD_DIR)/commits/f22_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f22_commits
	@(grep ") f23 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f23_commits
	@sed -i "s/.*) f23 0x//g" $(BUILD_DIR)/commits/f23_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f23_commits
	@(grep ") f24 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f24_commits
	@sed -i "s/.*) f24 0x//g" $(BUILD_DIR)/commits/f24_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f24_commits
	@(grep ") f25 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f25_commits
	@sed -i "s/.*) f25 0x//g" $(BUILD_DIR)/commits/f25_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f25_commits
	@(grep ") f26 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f26_commits
	@sed -i "s/.*) f26 0x//g" $(BUILD_DIR)/commits/f26_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f26_commits
	@(grep ") f27 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f27_commits
	@sed -i "s/.*) f27 0x//g" $(BUILD_DIR)/commits/f27_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f27_commits
	@(grep ") f28 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f28_commits
	@sed -i "s/.*) f28 0x//g" $(BUILD_DIR)/commits/f28_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f28_commits
	@(grep ") f29 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f29_commits
	@sed -i "s/.*) f29 0x//g" $(BUILD_DIR)/commits/f29_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f29_commits
	@(grep ") f30 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f30_commits
	@sed -i "s/.*) f30 0x//g" $(BUILD_DIR)/commits/f30_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f30_commits
	@(grep ") f31 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f31_commits
	@sed -i "s/.*) f31 0x//g" $(BUILD_DIR)/commits/f31_commits
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/f31_commits
# MEMORY
	@(grep ") mem 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/memory
	@sed -i "s/.*) mem 0x//g" $(BUILD_DIR)/commits/memory
	@sed -i "s/ 0x\(..\)$$/ 0 \1/g" $(BUILD_DIR)/commits/memory
	@sed -i "s/ 0x\(....\)$$/ 1 \1/g" $(BUILD_DIR)/commits/memory
	@sed -i "s/ 0x\(........\)$$/ 2 \1/g" $(BUILD_DIR)/commits/memory
	@sed -i "s/ 0x\(................\)$$/ 3 \1/g" $(BUILD_DIR)/commits/memory
