HAS_SUBMODULES = 1

export ADN_RISCV=$(CURDIR)
export REPO_NAME_EXP=ADN_RISCV

export ADN_COMMON=$(REPO_ROOT)/submodule/adn_common

.PHONY: compile_all_submodules
compile_all_submodules:
	@make -s compile_submodule SUB=adn_common

# @make -s __PRE_SIMULATE__ TOP=$(TOP) TN=$(TN) TC=$(TC)
.PHONY: __PRE_SIMULATE__
__PRE_SIMULATE__:
	@true

# @make -s __POST_SIMULATE__ TOP=$(TOP) TN=$(TN) TC=$(TC)
.PHONY: __POST_SIMULATE__
__POST_SIMULATE__:
	@true
