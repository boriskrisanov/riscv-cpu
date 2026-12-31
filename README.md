# RISC-V Processor
This project is a SystemVerilog implementation of a RISC-V processor supporting the RV32I instruction set. In its current state, the processor uses a single-cycle design and implements all non-system (`ECALL`, `EBREAK`) RV32I instructions, passing `riscv-tests`.

The project is under active development and there are plans to improve the microarchitecture, build/verification tools, and documentation, as well as implement some RISC-V instruction set extensions.

<p align="center">
  <img src="docs/cpu.svg" alt="Top level block diagram" width="800"><br>
  <em>Block diagram of top-level module <code>cpu.sv</code>, generated with <code>yosys</code> and <code>netlistsvg</code></em>
</p>

## Project goals/roadmap
- [x] RV32I base instructions
- [x] Pass `riscv-tests` for RV32I
- [ ] Improve verification flow, add C test programs
- [ ] Pipelining
- [ ] Performance counters and benchmarks
- [ ] `M` extension (multiplication and division)
- [ ] `F`/`D` extensions (floating point)
- [ ] Exceptions
- [ ] Branch prediction
- [ ] L1 instruction and data caches
- [ ] Test on an FPGA
- Possibly more

## Building and verification

### Requirements
- [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build), which includes Verilator and Yosys. The project was tested with Verilator 5.055 and Yosys 0.72.
- The RISC-V GNU toolchain. On Ubuntu: `sudo apt install gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf`
- Optional: [`netlistsvg`](https://github.com/nturley/netlistsvg) (for diagrams)

### Getting the code
`riscv-tests` is included as a submodule, so clone with:

```bash
git clone --recurse-submodules https://github.com/boriskrisanov/riscv-cpu.git
cd riscv-cpu
```

If you've already cloned without it, run `git submodule update --init`.

### Running the tests
```bash
make sim            # Run the testbench and the programs in test/programs
make riscv-tests    # Run riscv-tests
```

`make sim` checks register and memory contents after each program. `make riscv-tests` runs 41 of the 43 tests in the `rv32ui` suite. The other two are skipped because they cover optional features: `fence_i` (the `Zifencei` extension) and `ma_data` (misaligned memory accesses).

### Other commands
| Command | Description |
|---|---|
| `make lint` | Check the source with Verilator |
| `make check` | Check for inferred latches with Yosys |
| `make stats` | Show gate counts and the longest combinational path |
| `make diagrams` | Generate a block diagram of each module in `build/diagrams` |
| `make clean` | Remove generated files |
