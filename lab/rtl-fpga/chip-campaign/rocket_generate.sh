#!/bin/bash
# The Rocket with 64 cores of our tests (FnxMultiProvaConfig, installa-rocket.sh) with the random program of rocket_program.py in its boot ROM.
# It needs about 9 GB of memory: run it alone.
# Usage: rocket_generate.sh   -> $DEST/src-rocket/gen-campaign/FnxRocketTop.fir   (run installa-rocket.sh first)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
DEST=${DEST:-/home/claude/strumenti}
source "$DEST/ambiente.sh"
D=$DEST/src-rocket/gen-campaign; ROM=$DEST/src-rocket/rom-campaign
rm -rf "$D" "$ROM"; mkdir -p "$D" "$ROM"
python3 "$HERE/rocket_program.py" "$ROM/program.S" 64
clang --target=riscv64 -march=rv64imafd -mabi=lp64 -c "$ROM/program.S" -o "$ROM/program.o"
ld.lld -m elf64lriscv -T "$HERE/../fase1/rocket/prova/link.ld" "$ROM/program.o" -o "$ROM/program.elf"
llvm-objcopy -O binary "$ROM/program.elf" "$ROM/rom.img"
echo "$ROM/rom.img $(stat -c %s "$ROM/rom.img") bytes"
cd "$DEST/src-rocket/rc"
FNX_CORE=64 FNX_BOOTROM="$ROM/rom.img" "$DEST/jdk17/jdk-17.0.13+11/bin/java" -Xmx8g -cp "$DEST/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar:$DEST/src-rocket/fnx-classi" \
  freechips.rocketchip.diplomacy.Main --dir "$D" --top fenvix.FnxRocketTop --config fenvix.FnxMultiProvaConfig > "$D/log.txt" 2>&1
