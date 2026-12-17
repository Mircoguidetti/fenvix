#!/bin/bash
# Strumenti per Rocket + Gemmini (PIANO-GEMMINI.md, L1), a versione fissa, fuori dal repo, dopo installa.sh e
# installa-rocket.sh. Nessuno strumento esterno è modificato.
# Fa: Gemmini 25809f7 (quello fissato da Chipyard e020744), le sue classi compilate contro il jar di rocket-chip con il
# nostro sostituto di midas.targetutils (scala/MidasFinto.scala) e le nostre configurazioni (scala/FnxGemmini.scala),
# le due ROM del programma di prova (programma/, DIM 8 e 16) e tre FIRRTL già passati da prepara_fir.py:
#   gen-piccolo  Gemmini 8 × 8 (FnxGemminiPiccoloProvaConfig, ROM DIM 8)
#   gen-serie    Gemmini di serie 16 × 16 (FnxGemminiProvaConfig, ROM DIM 16)
#   gen-rocket128 Rocket grande con bus a 128 bit, senza Gemmini (FnxRocketSbus128ProvaConfig, ROM DIM 8: le
#                istruzioni RoCC non ci sono, serve solo come base per il compilatore)
# Uso: bash lab/rtl-fpga/gemmini/installa-gemmini.sh   (DEST come in installa.sh, predefinito /home/claude/strumenti)
set -euo pipefail
DEST=${DEST:-/home/claude/strumenti}
QUI=$(cd "$(dirname "$0")" && pwd)
source "$DEST/ambiente.sh"
J=$DEST/jdk17/jdk-17.0.13+11/bin/java
M=/root/.cache/coursier/v1/https/repo1.maven.org/maven2
SC=$M/org/scala-lang
CP_SCALA=$SC/scala-compiler/2.13.12/scala-compiler-2.13.12.jar:$SC/scala-library/2.13.12/scala-library-2.13.12.jar:$SC/scala-reflect/2.13.12/scala-reflect-2.13.12.jar
PLUGIN=$M/org/chipsalliance/chisel-plugin_2.13.12/6.7.0/chisel-plugin_2.13.12-6.7.0.jar
A=$DEST/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar
FNX=$DEST/src-rocket/fnx-classi
[ -f "$A" ] && [ -d "$FNX" ] || { echo "manca rocket-chip o fnx-classi: lanciare prima installa-rocket.sh"; exit 1; }
G=$DEST/src-gemmini
mkdir -p "$G"
[ -d "$G/g/.git" ] || git clone -q https://github.com/ucb-bar/gemmini "$G/g"
git -C "$G/g" checkout -q 25809f78323a729ef76fb68f3cedd8a24da2942b

CL=$G/classi
if [ ! -f "$CL/fenvix/FnxGemminiProvaConfig.class" ] || [ "$QUI/scala/FnxGemmini.scala" -nt "$CL/fenvix/FnxGemminiProvaConfig.class" ] \
   || [ "$QUI/scala/MidasFinto.scala" -nt "$CL/fenvix/FnxGemminiProvaConfig.class" ] \
   || [ "$A" -nt "$CL/fenvix/FnxGemminiProvaConfig.class" ] \
   || [ -n "$(find "$FNX" "$G/g/src/main/scala" -newer "$CL/fenvix/FnxGemminiProvaConfig.class" -print -quit)" ] \
   || [ "$0" -nt "$CL/fenvix/FnxGemminiProvaConfig.class" ]; then
  rm -rf "$CL" && mkdir -p "$CL"
  "$J" -Xss8m -cp "$CP_SCALA" scala.tools.nsc.Main -usejavacp -classpath "$A:$FNX" -Xplugin:"$PLUGIN" \
    -Ymacro-annotations -nowarn -d "$CL" "$QUI/scala/MidasFinto.scala" $(find "$G/g/src/main/scala" -name '*.scala' | sort)
  "$J" -cp "$CP_SCALA" scala.tools.nsc.Main -usejavacp -classpath "$A:$FNX:$CL" -Xplugin:"$PLUGIN" \
    -Ymacro-annotations -nowarn -d "$CL" "$QUI/scala/FnxGemmini.scala"
fi

bash "$QUI/programma/compila.sh" "$G/rom-g8" 8
bash "$QUI/programma/compila.sh" "$G/rom-g16" 16

genera() { # cartella config rom
  local D=$G/$1
  if [ ! -f "$D/p.fir" ] || [ "$G/$3/rom.img" -nt "$D/p.fir" ] || [ "$CL/fenvix/FnxGemminiProvaConfig.class" -nt "$D/p.fir" ] \
     || [ "$QUI/prepara_fir.py" -nt "$D/p.fir" ] || [ "$QUI/togli_plusarg.py" -nt "$D/p.fir" ] \
     || [ "$0" -nt "$D/p.fir" ]; then
    rm -rf "$D" && mkdir -p "$D"
    (cd "$D" && FNX_BOOTROM="$G/$3/rom.img" "$J" -Xmx12g -Xss16m -cp "$A:$CL:$FNX" freechips.rocketchip.diplomacy.Main \
      --dir "$D" --top fenvix.FnxRocketTop --config "fenvix.$2" > elabora.log 2>&1)
    python3 "$QUI/prepara_fir.py" "$D/FnxRocketTop.fir" "$D/FnxRocketTop.anno.json" "$D/p.fir" "$D/p.anno.json"
  fi
}
genera gen-piccolo FnxGemminiPiccoloProvaConfig rom-g8
genera gen-serie FnxGemminiProvaConfig rom-g16
genera gen-rocket128 FnxRocketSbus128ProvaConfig rom-g8
echo "strumenti per Gemmini pronti in $G"
