#!/bin/bash
# Passo 3 del piano: celle di corsia.v con Yosys 0.72 (yowasp-yosys==0.72.0.0.post1310, in
# /home/claude/strumenti/venv-yosys) per UltraScale+ (synth_xilinx -family xcup: gli stessi blocchi della VU47P), come
# n4-memoria/a2/sintesi_a2.sh. Yosys non piazza e non misura i tempi: conta celle. Il WASM di Yosys vede solo la
# cartella in cui gira: si lavora in una copia in $D (predefinito /tmp/corsia-sintesi).
# Uso: bash sintesi.sh   (scrive risultati/sintesi-*.stat e risultati/sintesi.txt)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); D=${D:-/tmp/corsia-sintesi}; Y=${YOSYS:-/home/claude/strumenti/venv-yosys/bin/yowasp-yosys}
mkdir -p "$D" "$QUI/risultati"; cp "$QUI/corsia.v" "$D/"; cd "$D"
# nome S A NCOP LF
VARIANTI="g8_n4_l2 8 8 4 2
g8_n2_l2 8 8 2 2
g8_n32_l2 8 8 32 2
g8_n4_l4 8 8 4 4
g4_n4_l2 4 4 4 2"
{ $Y -V
echo "$VARIANTI" | while read -r nome s a n l; do
  rm -f "$nome.stat" "$nome.log"
  $Y -l "$nome.log" -p "read_verilog -sv corsia.v; chparam -set S $s -set A $a -set NCOP $n -set LF $l corsia; synth_xilinx -family xcup -top corsia; tee -q -o $nome.stat stat" > /dev/null 2>&1
  grep -q 'cells' "$nome.stat" || { echo "ERRORE: $nome senza statistiche" >&2; exit 1; }
  cp "$nome.stat" "$QUI/risultati/sintesi-$nome.stat"
  echo "# $nome: S=$s A=$a NCOP=$n LF=$l"
  grep -E '^ +[0-9]+ +[A-Z][A-Z0-9_]+$' "$nome.stat"
done; } > "$QUI/risultati/sintesi.txt"
cat "$QUI/risultati/sintesi.txt"
