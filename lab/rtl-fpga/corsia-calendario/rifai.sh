#!/usr/bin/env bash
# Rifà tutte le corse del calendario vero della corsia. File .fnx in /tmp, come luce-giro4/corsia/rifai.sh (sha256
# controllati uguali a quelli del giro 4; lo sha è scritto in ogni .json). Rocket a 64 core: /tmp/gen/rocket64.fnx dal
# FIRRTL di n4-memoria/generati (converti.py firrtl, vedi README.md).
# Uso: [FILTRO=regex] ./rifai.sh [PROCESSI]
set -euo pipefail
cd "$(dirname "$0")"
PY=/home/claude/strumenti/venv/bin/python
TUTTE=gruppo:isa,gruppo:fuso,separati:isa,separati:fuso
PIENO="--varianti $TUTTE --migliora 30 --affina 150 --pazienza 15"
R64="--varianti gruppo:isa,separati:isa --migliora 10"      # 7 GB per FPGA: va lanciato da solo (memoria)
LUNGO="--varianti gruppo:isa,separati:isa --migliora 30 --affina 30 --pazienza 8 --migliora-affina 10"
DAGRUPPO="--varianti gruppo:isa --migliora 10 --affina 40 --pazienza 15 --da-gruppo"
GRANDE="--varianti gruppo:isa,separati:isa --migliora 10 --affina 30 --pazienza 8 --migliora-affina 2"
corri() {  # nome chip F k Lf salto nf opzioni...
  local nome=$1 chip=$2 F=$3 k=$4 Lf=$5 s=$6 nf=$7; shift 7
  echo "# $(date -Is) $chip F $F k $k Lf $Lf salto $s nf $nf $*" > "risultati/$nome.log"
  local e=0
  "$PY" calendario_corsia.py "$chip" "$F" "$k" "risultati/$nome.json" --Lf "$Lf" --salto "$s" --nf "$nf" --registri "$@" \
    >> "risultati/$nome.log" 2>&1 || e=$?
  if [ "$e" = 0 ]; then echo "# $(date -Is) fine" >> "risultati/$nome.log"
  else echo "# $(date -Is) ERRORE $e" >> "risultati/$nome.log"; rm -f "risultati/$nome.json"; return 1; fi
}
export -f corri; export PY
cat <<L | grep -E -- "${FILTRO:-.}" | xargs -P "${1:-3}" -L 1 bash -c 'corri "$@"' _
sr1_k64_Lf2_s2 /tmp/sr1/dt.fnx 1 64 2 2 8 $PIENO
sr1_k64_Lf4_s4 /tmp/sr1/dt.fnx 1 64 4 4 8 $PIENO
sr1_k64_Lf2_s2_nf16 /tmp/sr1/dt.fnx 1 64 2 2 16 $PIENO
br1_k64_Lf2_s2 /tmp/br1/dt.fnx 1 64 2 2 8 $PIENO
br1_k64_Lf4_s4 /tmp/br1/dt.fnx 1 64 4 4 8 $PIENO
br1_k128_Lf2_s2 /tmp/br1/dt.fnx 1 128 2 2 8 $PIENO
br1_k128_Lf4_s4 /tmp/br1/dt.fnx 1 128 4 4 8 $PIENO
m16_k128_Lf2_s2 /tmp/multi16/multi.fnx 1 128 2 2 8 $PIENO
m16_k128_Lf4_s4 /tmp/multi16/multi.fnx 1 128 4 4 8 $PIENO
m1_k16_Lf2_s2 /tmp/multi1/multi.fnx 1 16 2 2 8 $PIENO
m1_k4_Lf2_s2 /tmp/multi1/multi.fnx 1 4 2 2 8 $PIENO
br6_k256_Lf2_s2 /tmp/br6/dt.fnx 1 256 2 2 8 $GRANDE
br6_k256_Lf4_s4 /tmp/br6/dt.fnx 1 256 4 4 8 $GRANDE
br6_k256_Lf2_s2_lungo /tmp/br6/dt.fnx 1 256 2 2 8 $LUNGO
r64_f8_k256_Lf2_s2 /tmp/gen/rocket64.fnx 8 256 2 2 8 $R64
sr1_k64_Lf2_s2_dagruppo /tmp/sr1/dt.fnx 1 64 2 2 8 $DAGRUPPO
br1_k128_Lf2_s2_dagruppo /tmp/br1/dt.fnx 1 128 2 2 8 $DAGRUPPO
L
echo fatto   # (se una corsa fallisce xargs finisce le altre ed esce con errore, e set -e ferma lo script: vedi '# ... ERRORE' nei .log)
