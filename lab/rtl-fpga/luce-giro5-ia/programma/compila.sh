#!/bin/bash
# Luce giro 5: compila il programma di prova di Gemmini con N e DIM dati (copia di ../../gemmini/programma/compila.sh,
# che resta com'è; start.S, gemmini_isa.h e link.ld sono presi da lì senza copie). Esce CARTELLA/rom.img.
# Uso: compila.sh CARTELLA DIM N [NH]   (Gemmini 32 × 32: DIM 32, N 32; con NH: NH tile, start_multi.S e main_multi.c)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
G=$QUI/../../gemmini/programma
OUT=$1; DIM=$2; N=$3; NH=${4:-}
START=$G/start.S; MAIN=$QUI/main.c
if [ -n "$NH" ]; then START=$QUI/start_multi.S; MAIN=$QUI/main_multi.c; fi
mkdir -p "$OUT"
OPZ="--target=riscv64 -march=rv64imac -mabi=lp64 -mcmodel=medany -O2 -ffreestanding -nostdlib -fno-builtin -DDIM=$DIM -DN=$N ${NH:+-DNH=$NH} -I$G"
clang $OPZ -DPILA=0x80010000 -c "$START" -o "$OUT/start.o"
clang $OPZ -c "$MAIN" -o "$OUT/main.o"
ld.lld -m elf64lriscv -T "$QUI/../../fase1/rocket/prova/link.ld" "$OUT/start.o" "$OUT/main.o" -o "$OUT/prova.elf"
llvm-objcopy -O binary "$OUT/prova.elf" "$OUT/rom.img.nuova"
if cmp -s "$OUT/rom.img.nuova" "$OUT/rom.img"; then rm "$OUT/rom.img.nuova"; else mv "$OUT/rom.img.nuova" "$OUT/rom.img"; fi
echo "$OUT/rom.img $(stat -c %s "$OUT/rom.img") byte"
