# Usage:
#   make lint                  lint the default top module
#   make lint TOP=full_adder   lint a different module
#   make check                 check for latches with Yosys
#   make sim TOP=full_adder    build and run tb/full_adder_tb.sv (also runs make programs)
#   make programs              assemble test/programs/*.s into build/test_programs/*.hex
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

# Test programs: test/programs/<name>.s -> build/test_programs/<name>.{o,bin,hex}
RISCV    := riscv64-unknown-elf-
PROG_DIR := build/test_programs
PROGRAMS := $(patsubst test/programs/%.s,$(PROG_DIR)/%.hex,$(wildcard test/programs/*.s))

.PHONY: lint check sim programs clean

lint:
	verilator --lint-only $(LINT_FLAGS) --top-module $(TOP) $(SRCS)

# Catches latches in always_comb that Verilator can miss
check:
	yosys -q -p "read_verilog -sv -defer $(SRCS); hierarchy -top $(TOP); proc"

sim: $(SIM) programs
	./$(SIM)

$(SIM): $(SRCS) $(TB) Makefile
	mkdir -p $(OBJDIR)
	verilator $(SIM_FLAGS) --Mdir $(OBJDIR) --top-module $(TOP)_tb $(SRCS) $(TB)

programs: $(PROGRAMS)

$(PROG_DIR)/%.o: test/programs/%.s
	mkdir -p $(PROG_DIR)
	$(RISCV)as -march=rv32i -mabi=ilp32 $< -o $@

$(PROG_DIR)/%.bin: $(PROG_DIR)/%.o
	$(RISCV)objcopy -O binary -j .text $< $@

# One 32-bit hex word per line, for $readmemh
$(PROG_DIR)/%.hex: $(PROG_DIR)/%.bin
	od -An -v -t x4 -w4 $< | tr -d ' ' > $@

# Keep the intermediate .o and .bin files
.SECONDARY: $(PROGRAMS:.hex=.o) $(PROGRAMS:.hex=.bin)

clean:
	rm -rf build *.fst
