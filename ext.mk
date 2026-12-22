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

START_ADDR = $$(grep -w "_start" build/prog.sym | sed "s/ .*//g" | sed "s/^0*/0x0/g")

.PHONY: spike
spike:
	@make -s clean_build
	@$(eval TEST_PATH := $(shell find asm -type f -name "*${TEST}*"))
	@if [ -z "${TEST_PATH}" ]; then echo -e "\033[1;31mTest file ${TEST} not found!\033[0m"; exit 1; fi
	@if [ $$(echo "${TEST_PATH}" | wc -w) -gt 1 ]; then echo -e "\033[1;31mMultiple test files found for ${TEST}:\n${TEST_PATH}\033[0m"; exit 1; fi
	@make -s gen_prog TEST=$(TEST)
	@${SPIKE} -d --debug-cmd=asm/run_cmd --isa=$(MARCH) -m0x2000:0x800000 --pc=$(START_ADDR) build/prog.elf &> build/temp
# 	@${SPIKE} -d --isa=$(MARCH) -m0x2000:0x800000 --pc=$(START_ADDR) -l --log-commits build/prog.elf
	@sed -i "/tohost and fromhost/d" $(BUILD_DIR)/temp
	@${PYTHON} asm/extract.py > $(BUILD_DIR)/$$(basename $(TEST_PATH))
	@cat $(TEST_PATH) >> $(BUILD_DIR)/$$(basename $(TEST_PATH))
	@rm $(BUILD_DIR)/temp
