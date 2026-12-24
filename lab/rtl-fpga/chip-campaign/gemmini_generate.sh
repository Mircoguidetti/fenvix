#!/bin/bash
# Rocket + Gemmini 16 x 16 (FnxGemminiProvaConfig, gemmini/installa-gemmini.sh) with the random program of gemmini_program.c in its boot ROM.
# Usage: gemmini_generate.sh   -> $DEST/src-gemmini/gen-campaign/p.fir   (run installa-rocket.sh and gemmini/installa-gemmini.sh first)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
DEST=${DEST:-/home/claude/strumenti}
source "$DEST/ambiente.sh"
G=$DEST/src-gemmini; D=$G/gen-campaign; ROM=$G/rom-campaign
rm -rf "$D" "$ROM"; mkdir -p "$D" "$ROM"
FLAGS="--target=riscv64 -march=rv64imac -mabi=lp64 -mcmodel=medany -O2 -ffreestanding -nostdlib -fno-builtin -msmall-data-limit=0"
clang $FLAGS -DPILA=0x80010000 -c "$HERE/../gemmini/programma/start.S" -o "$ROM/start.o"
clang $FLAGS -I"$HERE/../gemmini/programma" -c "$HERE/gemmini_program.c" -o "$ROM/main.o"
ld.lld -m elf64lriscv -T "$HERE/../fase1/rocket/prova/link.ld" "$ROM/start.o" "$ROM/main.o" -o "$ROM/program.elf"
llvm-objcopy -O binary "$ROM/program.elf" "$ROM/rom.img"
echo "$ROM/rom.img $(stat -c %s "$ROM/rom.img") bytes"
cd "$D"
FNX_BOOTROM="$ROM/rom.img" "$DEST/jdk17/jdk-17.0.13+11/bin/java" -Xmx10g -Xss16m -cp "$DEST/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar:$G/classi:$DEST/src-rocket/fnx-classi" \
  freechips.rocketchip.diplomacy.Main --dir "$D" --top fenvix.FnxRocketTop --config fenvix.FnxGemminiProvaConfig > "$D/log.txt" 2>&1
python3 "$HERE/../gemmini/prepara_fir.py" "$D/FnxRocketTop.fir" "$D/FnxRocketTop.anno.json" "$D/p.fir" "$D/p.anno.json"
