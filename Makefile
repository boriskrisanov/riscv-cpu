# Usage:
#   make lint                  lint the default top module
#   make lint TOP=full_adder   lint a different module
#   make check                 check for latches with Yosys
#   make sim TOP=full_adder    build and run tb/full_adder_tb.sv
#   make clean                 remove generated files

# Module to lint or simulate
TOP ?= cpu

# Order matters: files that define shared parameters and types go first
SRCS := src/alu.sv \
		src/register_file.sv \
		src/cpu.sv \
        src/adder.sv \
		src/decoder.sv \

# Each module's testbench is tb/<module>_tb.sv, containing module <module>_tb
TB     := test/$(TOP)_tb.sv
OBJDIR := build/$(TOP)
SIM    := $(OBJDIR)/V$(TOP)_tb

LINT_FLAGS := -Wall -Wno-fatal -Wno-DECLFILENAME -Wno-EOFNEWLINE
SIM_FLAGS  := --binary --assert --trace-fst

.PHONY: lint check sim clean

lint:
	verilator --lint-only $(LINT_FLAGS) --top-module $(TOP) $(SRCS)

# Catches latches in always_comb that Verilator can miss
check:
	yosys -q -p "read_verilog -sv -defer $(SRCS); hierarchy -top $(TOP); proc"

sim: $(SIM)
	./$(SIM)

$(SIM): $(SRCS) $(TB) Makefile
	mkdir -p $(OBJDIR)
	verilator $(SIM_FLAGS) --Mdir $(OBJDIR) --top-module $(TOP)_tb $(SRCS) $(TB)

clean:
	rm -rf build *.fst
