VIM ?= vim
VIM_FLAGS := --clean -Nu NONE -n -es

.PHONY: test test-compile

test:
	$(VIM) $(VIM_FLAGS) -S test/run.vim

test-compile:
	COMPILE_MODE_TEST_COMPILE_ONLY=1 $(VIM) $(VIM_FLAGS) -S test/run.vim
