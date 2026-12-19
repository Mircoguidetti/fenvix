#!/bin/bash
# Luce giro 5: genera il FIRRTL di un chip IA più grande (scala/FnxGemminiGrande.scala) come ../gemmini/installa-gemmini.sh
# (funzione genera), da fuori: le classi di quello script restano come sono, le nostre vanno in una cartella a parte.
# Prima: installa.sh, installa-rocket.sh, gemmini/installa-gemmini.sh. DEST come in installa.sh.
# Uso: bash genera.sh CONFIG CARTELLA DIM N [NH]   (argomenti di programma/compila.sh dopo la cartella)
#   bash genera.sh FnxGemmini32ProvaConfig gen-g32 32 32
#   bash genera.sh Fnx4Gemmini16ProvaConfig gen-4g16 16 16 4
set -euo pipefail
CONF=$1; NOME=$2; shift 2
[[ "$NOME" =~ ^[A-Za-z0-9_-][A-Za-z0-9._-]*$ ]] || { echo "nome di cartella non valido: $NOME"; exit 1; }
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
G=$DEST/src-gemmini
CL=$G/classi
[ -f "$CL/fenvix/FnxGemminiProvaConfig.class" ] || { echo "lanciare prima gemmini/installa-gemmini.sh"; exit 1; }
CL5=$G/classi-giro5
if [ ! -f "$CL5/fenvix/$CONF.class" ] || [ "$QUI/scala/FnxGemminiGrande.scala" -nt "$CL5/fenvix/$CONF.class" ]; then
rm -rf "$CL5" && mkdir -p "$CL5"
"$J" -cp "$CP_SCALA" scala.tools.nsc.Main -usejavacp -classpath "$A:$FNX:$CL" -Xplugin:"$PLUGIN" \
  -Ymacro-annotations -nowarn -d "$CL5" "$QUI/scala/FnxGemminiGrande.scala"
fi
bash "$QUI/programma/compila.sh" "$G/rom-$NOME" "$@"
D=$G/$NOME
cd "$G"   # Gemmini scrive gemmini_params.h nella cartella di lavoro
rm -rf "$D" && mkdir -p "$D"
python3 -I "$QUI/tempo.py" "$D/tempo.txt" elaborazione env FNX_BOOTROM="$G/rom-$NOME/rom.img" "$J" -Xmx12g -Xss16m \
  -cp "$A:$CL5:$CL:$FNX" freechips.rocketchip.diplomacy.Main \
  --dir "$D" --top fenvix.FnxRocketTop --config "fenvix.$CONF" > "$D/elabora.log" 2>&1 \
  || { tail -20 "$D/elabora.log"; exit 1; }
python3 "$QUI/../gemmini/prepara_fir.py" "$D/FnxRocketTop.fir" "$D/FnxRocketTop.anno.json" "$D/p.fir" "$D/p.anno.json"
cat "$D/tempo.txt"
ls -la "$D/p.fir" "$D/p.anno.json"
