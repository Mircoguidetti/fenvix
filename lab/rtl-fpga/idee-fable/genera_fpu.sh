#!/bin/bash
# L4 (docs/rtl-fpga/idee-fable/LAVORO-COMUNE.md): ROM con il tratto in virgola mobile e FIRRTL di Rocket grande che la
# esegue, dopo installa.sh e installa-rocket.sh (stesse versioni, stessa configurazione FnxDefaultProvaConfig).
# Uso: bash lab/rtl-fpga/idee-fable/genera_fpu.sh   (DEST come in installa.sh)
set -euo pipefail
DEST=${DEST:-/home/claude/strumenti}
QUI=$(cd "$(dirname "$0")/.." && pwd)
A=src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar
[ -f "$DEST/$A" ] || { echo "manca $DEST/$A: lanciare prima installa-rocket.sh"; exit 1; }
export JAVA_HOME="$DEST/jdk17/jdk-17.0.13+11"
export PATH="$JAVA_HOME/bin:$DEST/src-dtc/dtc:$PATH"
bash "$QUI/fase1/rocket/prova/compila.sh" "$DEST/src-rocket/rom-prova64fpu" 64fpu
G="$DEST/src-rocket/gen-default-fpu"
if [ ! -f "$G/FnxRocketTop.fir" ]; then
  rm -rf "$G" && mkdir -p "$G"
  (cd "$DEST/src-rocket/rc" && FNX_BOOTROM="$DEST/src-rocket/rom-prova64fpu/rom.img" java -Xmx8g \
    -cp "$DEST/$A:$DEST/src-rocket/fnx-classi" freechips.rocketchip.diplomacy.Main \
    --dir "$G" --top fenvix.FnxRocketTop --config fenvix.FnxDefaultProvaConfig)
fi
echo "FIRRTL con la FPU: $G/FnxRocketTop.fir"
