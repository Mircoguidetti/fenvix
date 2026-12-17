#!/bin/bash
# Compila il programma di prova di Gemmini (clang 18 di sistema, come fase1/rocket/prova/compila.sh); esce rom.img.
# Uso: compila.sh CARTELLA DIM   (DIM = 8 per Gemmini piccolo, 16 per Gemmini di serie)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
OUT=$1
DIM=$2
mkdir -p "$OUT"
OPZ="--target=riscv64 -march=rv64imac -mabi=lp64 -mcmodel=medany -O2 -ffreestanding -nostdlib -fno-builtin -DDIM=$DIM"
clang $OPZ -DPILA=0x80010000 -c "$QUI/start.S" -o "$OUT/start.o"
clang $OPZ -c "$QUI/main.c" -o "$OUT/main.o"
ld.lld -m elf64lriscv -T "$QUI/../../fase1/rocket/prova/link.ld" "$OUT/start.o" "$OUT/main.o" -o "$OUT/prova.elf"
# rom.img si riscrive solo se cambia: installa-gemmini.sh rigenera i FIRRTL solo quando la ROM è più nuova
llvm-objcopy -O binary "$OUT/prova.elf" "$OUT/rom.img.nuova"
if cmp -s "$OUT/rom.img.nuova" "$OUT/rom.img"; then rm "$OUT/rom.img.nuova"; else mv "$OUT/rom.img.nuova" "$OUT/rom.img"; fi
echo "$OUT/rom.img $(stat -c %s "$OUT/rom.img") byte"
