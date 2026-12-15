#!/bin/bash
# Compila il firmware di prova con clang 18 di sistema (bersaglio riscv32, rv32i) e ld.lld; esce firmware.bin.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
OUT=${1:-$QUI/build}
mkdir -p "$OUT"
clang --target=riscv32 -march=rv32i -mabi=ilp32 -O2 -ffreestanding -nostdlib -fno-builtin -c "$QUI/start.S" -o "$OUT/start.o"
clang --target=riscv32 -march=rv32i -mabi=ilp32 -O2 -ffreestanding -nostdlib -fno-builtin -c "$QUI/main.c" -o "$OUT/main.o"
clang --target=riscv32 -march=rv32i -mabi=ilp32 -O0 -ffreestanding -nostdlib -fno-builtin -c "$QUI/aiuti.c" -o "$OUT/aiuti.o"
ld.lld -m elf32lriscv -T "$QUI/link.ld" "$OUT/start.o" "$OUT/main.o" "$OUT/aiuti.o" -o "$OUT/firmware.elf"
llvm-objcopy -O binary "$OUT/firmware.elf" "$OUT/firmware.bin"
echo "$OUT/firmware.bin $(stat -c %s "$OUT/firmware.bin") byte"
