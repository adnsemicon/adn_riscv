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
	@sed -i "/core   0: 3 0x00000000000010/d" $(BUILD_DIR)/spike_commits # REMOVE SPIKE BOOTROM
	@(grep ") x1  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x1_commits
	@(grep ") x2  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x2_commits
	@(grep ") x3  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x3_commits
	@(grep ") x4  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x4_commits
	@(grep ") x5  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x5_commits
	@(grep ") x6  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x6_commits
	@(grep ") x7  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x7_commits
	@(grep ") x8  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x8_commits
	@(grep ") x9  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x9_commits
	@(grep ") x10 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x10_commits
	@(grep ") x11 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x11_commits
	@(grep ") x12 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x12_commits
	@(grep ") x13 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x13_commits
	@(grep ") x14 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x14_commits
	@(grep ") x15 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x15_commits
	@(grep ") x16 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x16_commits
	@(grep ") x17 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x17_commits
	@(grep ") x18 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x18_commits
	@(grep ") x19 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x19_commits
	@(grep ") x20 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x20_commits
	@(grep ") x21 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x21_commits
	@(grep ") x22 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x22_commits
	@(grep ") x23 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x23_commits
	@(grep ") x24 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x24_commits
	@(grep ") x25 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x25_commits
	@(grep ") x26 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x26_commits
	@(grep ") x27 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x27_commits
	@(grep ") x28 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x28_commits
	@(grep ") x29 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x29_commits
	@(grep ") x30 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x30_commits
	@(grep ") x31 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_x31_commits
	@(grep ") f0  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f0_commits
	@(grep ") f1  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f1_commits
	@(grep ") f2  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f2_commits
	@(grep ") f3  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f3_commits
	@(grep ") f4  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f4_commits
	@(grep ") f5  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f5_commits
	@(grep ") f6  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f6_commits
	@(grep ") f7  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f7_commits
	@(grep ") f8  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f8_commits
	@(grep ") f9  0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f9_commits
	@(grep ") f10 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f10_commits
	@(grep ") f11 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f11_commits
	@(grep ") f12 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f12_commits
	@(grep ") f13 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f13_commits
	@(grep ") f14 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f14_commits
	@(grep ") f15 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f15_commits
	@(grep ") f16 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f16_commits
	@(grep ") f17 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f17_commits
	@(grep ") f18 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f18_commits
	@(grep ") f19 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f19_commits
	@(grep ") f20 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f20_commits
	@(grep ") f21 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f21_commits
	@(grep ") f22 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f22_commits
	@(grep ") f23 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f23_commits
	@(grep ") f24 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f24_commits
	@(grep ") f25 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f25_commits
	@(grep ") f26 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f26_commits
	@(grep ") f27 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f27_commits
	@(grep ") f28 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f28_commits
	@(grep ") f29 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f29_commits
	@(grep ") f30 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f30_commits
	@(grep ") f31 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/reg_f31_commits
	@sed -i "s/.* 0x//g" $(BUILD_DIR)/reg_*
