#!/bin/bash
# Compila il programma di prova di Rocket (S8h, S8j) con il clang 18 di sistema; esce rom.img.
# Uso: compila.sh [cartella] [32|64|64fpu]  (64fpu: come 64 con la FPU e il tratto -DFPU; 32: Rocket piccolo, rv32imac, pila nella DTIM; 64: Rocket grande, rv64imac,
# pila in cima ai 64 KB di memoria principale)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
OUT=${1:-$QUI/build}
BIT=${2:-32}
mkdir -p "$OUT"
if [ "$BIT" = 64fpu ]; then
  # L4 (idee-fable/LAVORO-COMUNE.md): Rocket grande con il tratto in virgola mobile di main.c
  OPZ="--target=riscv64 -march=rv64imafdc -mabi=lp64 -mcmodel=medany -O2 -ffreestanding -nostdlib -fno-builtin \
-ffp-contract=off -fno-math-errno -msmall-data-limit=0 -DFPU"
  PILA=0x80010000; LD=elf64lriscv
elif [ "$BIT" = 64 ]; then
  OPZ="--target=riscv64 -march=rv64imac -mabi=lp64 -mcmodel=medany -O2 -ffreestanding -nostdlib -fno-builtin"
  PILA=0x80010000; LD=elf64lriscv
else
  OPZ="--target=riscv32 -march=rv32imac -mabi=ilp32 -O2 -ffreestanding -nostdlib -fno-builtin"
  PILA=0x80004000; LD=elf32lriscv
fi
clang $OPZ -DPILA=$PILA -c "$QUI/start.S" -o "$OUT/start.o"
clang $OPZ -c "$QUI/main.c" -o "$OUT/main.o"
ld.lld -m $LD -T "$QUI/link.ld" "$OUT/start.o" "$OUT/main.o" -o "$OUT/prova.elf"
llvm-objcopy -O binary "$OUT/prova.elf" "$OUT/rom.img"
echo "$OUT/rom.img $(stat -c %s "$OUT/rom.img") byte"
