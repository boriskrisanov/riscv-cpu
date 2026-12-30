# Usage:
#   make lint                  lint the default top module
#   make lint TOP=full_adder   lint a different module
#   make check                 check for latches with Yosys
#   make stats                 print cell counts and logic depth from Yosys (also takes TOP)
#   make sim TOP=full_adder    build and run tb/full_adder_tb.sv (also runs make programs)
#   make programs              assemble test/programs/*.s into build/test_programs/*.hex
#   make diagrams              draw each module in src/ to build/diagrams/<module>.svg
#   make clean                 remove generated files

# Module to lint or simulate
TOP ?= cpu

# Order matters: files that define shared parameters and types go first
SRCS := src/fetch.sv \
		src/load_store.sv \
		src/alu.sv \
		src/register_file.sv \
		src/cpu.sv \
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

# Diagrams: one per module declared in SRCS
DIAGRAM_DIR := build/diagrams
MODULES     := $(shell sed -n 's/^ *module  *\([A-Za-z0-9_]*\).*/\1/p' $(SRCS))
DIAGRAMS    := $(MODULES:%=$(DIAGRAM_DIR)/%.svg)

STATS_DIR := build/stats/$(TOP)

.PHONY: lint check stats sim programs diagrams clean

lint:
	verilator --lint-only $(LINT_FLAGS) --top-module $(TOP) $(SRCS)

# Catches latches in always_comb that Verilator can miss
check:
	yosys -q -p "read_verilog -sv -defer $(SRCS); hierarchy -top $(TOP); proc"

# The full longest path is saved in $(STATS_DIR)/longest_path.txt
stats:
	@mkdir -p $(STATS_DIR)
	@yosys -q -p "read_verilog -sv -defer $(SRCS); hierarchy -top $(TOP); proc; opt; tee -q -o $(STATS_DIR)/blocks.txt stat"
	@yosys -q -p "read_verilog -sv -defer $(SRCS); synth -top $(TOP) -flatten; tee -q -o $(STATS_DIR)/gates.txt stat; tee -q -o $(STATS_DIR)/longest_path.txt ltp -noff"
	@echo "##### High-level blocks, per module #####"
	@cat $(STATS_DIR)/blocks.txt
	@echo "##### Generic gates, flattened #####"
	@cat $(STATS_DIR)/gates.txt
	@echo "##### Longest combinational path, in gates #####"
	@grep "Longest topological path" $(STATS_DIR)/longest_path.txt

# Sssembly error stops everything before build and tests
sim: programs $(SIM)
	./$(SIM)

$(SIM): $(SRCS) $(TB) Makefile
	mkdir -p $(OBJDIR)
	verilator $(SIM_FLAGS) --Mdir $(OBJDIR) --top-module $(TOP)_tb $(SRCS) $(TB)

programs: $(PROGRAMS)

# Don't keep the output of a failed step, or the next run would treat it as up to date
.DELETE_ON_ERROR:

# as accepts undefined labels and leaves them for a linker, so check for them here
$(PROG_DIR)/%.o: test/programs/%.s
	mkdir -p $(PROG_DIR)
	$(RISCV)as -march=rv32i -mabi=ilp32 $< -o $@
	@undefined=$$($(RISCV)nm -u -j $@); if [ -n "$$undefined" ]; then \
		echo "$<: Error: undefined labels:" $$undefined >&2; exit 1; fi

$(PROG_DIR)/%.bin: $(PROG_DIR)/%.o
	$(RISCV)objcopy -O binary -j .text $< $@

# One 32-bit hex word per line, for $readmemh
$(PROG_DIR)/%.hex: $(PROG_DIR)/%.bin
	od -An -v -t x4 -w4 $< | tr -d ' ' > $@

# Keep the intermediate .o and .bin files
.SECONDARY: $(PROGRAMS:.hex=.o) $(PROGRAMS:.hex=.bin)

# -k: if one module fails, still draw the rest
diagrams:
	@$(MAKE) --no-print-directory -k $(DIAGRAMS)

# Submodules stay as boxes, since the design isn't flattened
$(DIAGRAM_DIR)/%.json: $(SRCS)
	mkdir -p $(DIAGRAM_DIR)
	yosys -q -p "read_verilog -sv -defer $(SRCS); hierarchy -top $*; proc; opt; memory_collect; opt_clean; write_json $@"

$(DIAGRAM_DIR)/%.svg: $(DIAGRAM_DIR)/%.json
	netlistsvg $< -o $@

.SECONDARY: $(DIAGRAMS:.svg=.json)

clean:
	rm -rf build *.fst
