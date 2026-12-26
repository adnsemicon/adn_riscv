HAS_SUBMODULES = 1

RISCV64_GCC ?= riscv64-unknown-elf-gcc
RISCV64_OBJCOPY ?= riscv64-unknown-elf-objcopy
RISCV64_NM ?= riscv64-unknown-elf-nm
RISCV64_OBJDUMP ?= riscv64-unknown-elf-objdump
SPIKE ?= spike

PYTHON ?= python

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
S_DEBUG := 0

.PHONY: gen_prog
gen_prog:
	@make -s $(BUILD_DIR)
	@rm -rf build/prog.*
	@$(eval TEST_PATH := $(shell find asm -type f -name "*${TEST}*"))
	@if [ -z "${TEST_PATH}" ]; then echo -e "\033[1;31mTest file ${TEST} not found!\033[0m"; exit 1; fi
	@if [ $$(echo "${TEST_PATH}" | wc -w) -gt 1 ]; then echo -e "\033[1;31mMultiple test files found for ${TEST}:\n${TEST_PATH}\033[0m"; exit 1; fi
	@echo -e "\033[1;33m#\033[0m Compiling test program ${TEST_PATH}"
	@${RISCV64_GCC} -march=$(MARCH) -mabi=$(MABI) -nostdlib -nostartfiles -o build/prog.elf ${TEST_PATH} -I asm/include
	@${RISCV64_OBJCOPY} -O verilog build/prog.elf build/prog.hex
	@${RISCV64_NM} -n build/prog.elf > build/prog.sym
	@${RISCV64_OBJDUMP} -d -M numeric,no-aliases build/prog.elf > build/prog.dis
ifeq ($(S_DEBUG), 0)
	@echo -e "\033[1;33m#\033[0m Running test on spike ${TEST_PATH}"
	@echo -e "until insn 0 0\nquit" > $(BUILD_DIR)/spike_cmd
	@${SPIKE} --log-commits -d --debug-cmd=build/spike_cmd --isa=$(MARCH) -m0x2000:0x800000 build/prog.elf &> build/spike_commits
	@echo -e "\033[1;33m#\033[0m Sorting spike commits"
	@sed -i "/warning: tohost and fromhost/d" $(BUILD_DIR)/spike_commits
ifeq ($(SSB),1)
	@sed -i "/core   0: 3 0x00000000000010/d" $(BUILD_DIR)/spike_commits
endif
	@mkdir -p $(BUILD_DIR)/commits
# INTEGER REGISTER
	@for i in $$(seq 1 31); do \
		pad=$$( [ "$$i" -lt 10 ] && printf '  ' || printf ' ' ); \
		(grep ") x$${i}$${pad}0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/x$${i}_commits; \
	done
# FLOAT REGISTER
	@for i in $$(seq 0 31); do \
		pad=$$( [ "$$i" -lt 10 ] && printf '  ' || printf ' ' ); \
		(grep ") f$${i}$${pad}0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/f$${i}_commits; \
	done
# MEMORY
	@(grep ") mem 0x" $(BUILD_DIR)/spike_commits || true) > $(BUILD_DIR)/commits/memory
# FIXING
	@sed -i "s/.*) ... 0x//g" $(BUILD_DIR)/commits/*
	@sed -i "s/ .*//g" $(BUILD_DIR)/commits/*_commits
	@sed -i "s/^........\(........\)$$/\1/g" $(BUILD_DIR)/commits/f*_commits
	@sed -i "s/ 0x\(..\)$$/ 0 \1/g" $(BUILD_DIR)/commits/memory
	@sed -i "s/ 0x\(....\)$$/ 1 \1/g" $(BUILD_DIR)/commits/memory
	@sed -i "s/ 0x\(........\)$$/ 2 \1/g" $(BUILD_DIR)/commits/memory
	@sed -i "s/ 0x\(................\)$$/ 3 \1/g" $(BUILD_DIR)/commits/memory
	@sed -i '/ /!d' $(BUILD_DIR)/commits/memory
else
	@echo -e "\033[1;33m#\033[0m Running test on spike ${TEST_PATH} in debug mode"
	@${SPIKE} --log-commits -d --isa=$(MARCH) -m0x2000:0x800000 build/prog.elf
	@exit 0
endif
