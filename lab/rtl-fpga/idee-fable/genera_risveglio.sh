#!/bin/bash
# ROM dei carichi del test del risveglio (docs/rtl-fpga/idee-fable/PIANO-RISVEGLIO.md): per ogni carico C0..C8 il
# programma (casi/risveglio/main.c + start.S) è compilato per girare a 0x80008000 e messo dietro al caricatore
# (rom.S) nella ROM a 0x10000. Stesse opzioni di fase1/rocket/prova/compila.sh 64fpu (più -DCn).
# Uso: bash genera_risveglio.sh USCITA   ->  USCITA/Cn/rom.img
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
SRC="$QUI/casi/risveglio"
LDROM="$QUI/../fase1/rocket/prova/link.ld"
OUT=${1:?cartella di uscita}
OPZ="--target=riscv64 -march=rv64imafdc -mabi=lp64 -mcmodel=medany -O2 -ffreestanding -nostdlib -fno-builtin \
-ffp-contract=off -fno-math-errno -msmall-data-limit=0"
for C in C0 C1 C2 C3 C4 C5 C6 C7 C8; do
  D="$OUT/$C"; mkdir -p "$D"
  EXTRA=""; [ "$C" = C6 ] && EXTRA="-DNA=200"
  clang $OPZ -D$C $EXTRA -c "$SRC/start.S" -o "$D/start.o"
  clang $OPZ -D$C $EXTRA -c "$SRC/main.c" -o "$D/main.o"
  ld.lld -m elf64lriscv -e _start_ram -T "$SRC/link_ram.ld" "$D/start.o" "$D/main.o" -o "$D/carico.elf"
  llvm-objcopy -O binary "$D/carico.elf" "$D/payload.bin"
  clang $OPZ -I "$D" -Wa,-I"$D" -c "$SRC/rom.S" -o "$D/rom.o"
  ld.lld -m elf64lriscv -T "$LDROM" "$D/rom.o" -o "$D/rom.elf"
  llvm-objcopy -O binary "$D/rom.elf" "$D/rom.img"
  echo "$C $(stat -c %s "$D/payload.bin") byte di carico, $(stat -c %s "$D/rom.img") byte di ROM"
done
