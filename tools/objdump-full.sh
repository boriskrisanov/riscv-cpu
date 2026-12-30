#!/usr/bin/env bash
# Disassemble an object file with real instructions and x0-x31 register names
set -euo pipefail

if [ $# -ne 1 ]; then
    echo "Usage: $0 <file.o>" >&2
    exit 1
fi

riscv64-unknown-elf-objdump -d -M no-aliases,numeric "$1"