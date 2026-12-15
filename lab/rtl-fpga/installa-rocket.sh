#!/bin/bash
# Strumenti per generare Rocket (fase 1, S8 in docs/rtl-fpga/fase1/gstack/17-plan-eng-review-S8-rocket.md), a versione
# fissa, fuori dal repo, dopo installa.sh. Nessuno strumento esterno è modificato.
# Fa: JDK 17.0.13+11 (Temurin), mill 0.11.1, rocket-chip 052ab7b con i suoi sottomoduli, il jar di rocket-chip
# (`mill rocketchip[6.7.0].assembly`), dtc 1.7.2, le nostre classi (rocket/compila.sh), le due ROM del programma di
# prova (clang 18 di sistema) e i due FIRRTL delle prove con programma (Rocket piccolo e grande).
# Uso: bash lab/rtl-fpga/installa-rocket.sh     (DEST come in installa.sh, predefinito /home/claude/strumenti)
# Prova da zero e tempo (MISURATO): lab/rtl-fpga/fase1/risultati/installa-rocket.txt
set -euo pipefail
DEST=${DEST:-/home/claude/strumenti}
QUI=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$DEST/dl" "$DEST/jdk17" "$DEST/mill" "$DEST/src-rocket"
cd "$DEST"
# flex (per dtc) e il resto vengono da installa.sh
[ -x inst/bin/flex ] || { echo "manca $DEST/inst/bin/flex: lanciare prima lab/rtl-fpga/installa.sh"; exit 1; }
export PATH="$DEST/inst/bin:$PATH"

scarica() { # url file sha256
  [ -f "dl/$2" ] || curl -sSfL -o "dl/$2" "$1"
  echo "$3  dl/$2" | sha256sum -c -
}

# JDK 17 (Temurin 17.0.13+11)
scarica "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.13%2B11/OpenJDK17U-jdk_x64_linux_hotspot_17.0.13_11.tar.gz" \
  jdk17.tar.gz 8682892fc02965930b9022c066fa164dd6f458ef4a5dc262016aa28333b30f49
[ -x jdk17/jdk-17.0.13+11/bin/java ] || tar xzf dl/jdk17.tar.gz -C jdk17
export JAVA_HOME="$DEST/jdk17/jdk-17.0.13+11"
export PATH="$JAVA_HOME/bin:$PATH"

# mill 0.11.1 (la versione fissata da rocket-chip in overlay.nix, file unico)
scarica https://github.com/com-lihaoyi/mill/releases/download/0.11.1/0.11.1-assembly mill-0.11.1 \
  a86f83767d011d4657d555f984ef387b1811cfc62e520605fdf1fa326824ad71
[ -x mill/mill-0.11.1 ] || { cp dl/mill-0.11.1 mill/mill-0.11.1 && chmod +x mill/mill-0.11.1; }

# rocket-chip 052ab7b e i sottomoduli alle versioni che fissa lui
if [ ! -d src-rocket/rc/.git ]; then
  git clone -q https://github.com/chipsalliance/rocket-chip src-rocket/rc
fi
git -C src-rocket/rc checkout -q 052ab7b5bfc43d21022399bdb3561874286a3eaa
git -C src-rocket/rc submodule update -q --init dependencies/cde dependencies/chisel dependencies/diplomacy \
  dependencies/hardfloat
# (in una variabile: con pipefail, `grep -q` che chiude presto farebbe fallire git per SIGPIPE)
SOTTO=$(git -C src-rocket/rc submodule status)
for h in 52768c97a27b254c0cc0ac9401feb55b29e18c28 e3bcc90db37f1aec9f8048813f4f0666098d9bee \
         fe5e131d4fc8adec14a3ce4a4935bb5c0a269871 d93aa570806013dea479a92ba9bb33d1f2d4f69f; do
  [[ "$SOTTO" == *"$h"* ]] || { echo "sottomodulo diverso da $h"; exit 1; }
done
A=src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar
[ -f "$A" ] || (cd src-rocket/rc && "$DEST/mill/mill-0.11.1" -i 'rocketchip[6.7.0].assembly')

# dtc 1.7.2 (rocket-chip lo chiama per il device tree)
if [ ! -x src-dtc/dtc/dtc ]; then
  mkdir -p src-dtc
  [ -d src-dtc/dtc/.git ] || git clone -q https://github.com/dgibson/dtc src-dtc/dtc
  git -C src-dtc/dtc checkout -q 2d10aa2afe35527728db30b35ec491ecb6959e5c
  make -s -C src-dtc/dtc NO_PYTHON=1 NO_YAML=1 dtc > src-dtc/build.log 2>&1 || { tail -5 src-dtc/build.log; exit 1; }
fi
export PATH="$DEST/src-dtc/dtc:$PATH"

# nostre classi (FnxRocket.scala) e ROM del programma di prova
FNX_STRUMENTI="$DEST" bash "$QUI/fase1/rocket/compila.sh"
bash "$QUI/fase1/rocket/prova/compila.sh" "$DEST/src-rocket/rom-prova" 32
bash "$QUI/fase1/rocket/prova/compila.sh" "$DEST/src-rocket/rom-prova64" 64

# FIRRTL delle due prove con programma (cartella vuota: rocket-chip la vuole esistente e non riscrive i suoi file)
genera() { # cartella config rom
  [ -f "$DEST/src-rocket/$1/FnxRocketTop.fir" ] && return 0
  rm -rf "$DEST/src-rocket/$1" && mkdir -p "$DEST/src-rocket/$1"  # vuota: i file li scrive rocket-chip
  (cd "$DEST/src-rocket/rc" && FNX_BOOTROM="$DEST/src-rocket/$3/rom.img" java -Xmx8g \
    -cp "$DEST/$A:$DEST/src-rocket/fnx-classi" freechips.rocketchip.diplomacy.Main \
    --dir "$DEST/src-rocket/$1" --top fenvix.FnxRocketTop --config "fenvix.$2")
}
genera gen-tiny-prova2 FnxTinyProvaConfig rom-prova
genera gen-default-prova2 FnxDefaultProvaConfig rom-prova64

grep -q src-dtc ambiente.sh 2>/dev/null || echo "export PATH=\"$DEST/src-dtc/dtc:\$PATH\"" >> ambiente.sh
echo "strumenti per Rocket pronti in $DEST"
