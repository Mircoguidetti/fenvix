#!/bin/bash
# Misura di Verilator su una macchina GitHub Actions (PIANO.md). Strumenti esterni e file del repo usati così come sono.
# Uso: bash misura.sh USCITA   (cartella dei risultati; strumenti in $DEST, predefinito $HOME/strumenti)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
RTL=$(cd "$QUI/.." && pwd)
USCITA=$(mkdir -p "$1" && cd "$1" && pwd)
export DEST=${DEST:-$HOME/strumenti}
CHIP=${CHIP:-"pico piccolo grande 64"}
R=$USCITA/istruzioni-verilator.txt
: > "$R"

# 1. la macchina
{
  echo "# macchina (MISURATO, $(date -u +%FT%TZ))"
  echo "immagine: ${ImageOS:-?} ${ImageVersion:-?}; runner: ${RUNNER_NAME:-?}"
  grep -m1 'model name' /proc/cpuinfo
  lscpu | grep -E '^(Architecture|CPU\(s\)|Model name|Thread|Core|Socket|CPU max MHz|CPU MHz|L1d|L2|L3|Hypervisor|Virtualization)'
  free -g | head -2
  uname -r
  g++ --version | head -1
} | tee "$USCITA/macchina.txt"

# 2. strumenti (installa.sh e installa-rocket.sh così come sono)
t0=$(date +%s)
bash "$RTL/installa.sh" > "$USCITA/installa.log" 2>&1 || { tail -30 "$USCITA/installa.log"; exit 1; }
bash "$RTL/installa-rocket.sh" > "$USCITA/installa-rocket.log" 2>&1 || { tail -30 "$USCITA/installa-rocket.log"; exit 1; }
source "$DEST/ambiente.sh"
echo "strumenti: $(( $(date +%s) - t0 )) s (MISURATO)" | tee -a "$USCITA/macchina.txt"
verilator --version | tee -a "$USCITA/macchina.txt"

# 3. FIRRTL del Rocket a 64 core: stesso comando di fase1/rocket/misura_core.sh (elabora), senza il tetto di memoria
F64=$HOME/lavoro/fir64
if [[ " $CHIP " == *" 64 "* ]] && [ ! -f "$F64/FnxRocketTop.fir" ]; then
  rm -rf "$F64" && mkdir -p "$F64"
  t0=$(date +%s)
  (cd "$DEST/src-rocket/rc" && FNX_CORE=64 FNX_BOOTROM="$DEST/src-rocket/rom-prova64/rom.img" \
    "$DEST/jdk17/jdk-17.0.13+11/bin/java" -Xmx8g \
    -cp "$DEST/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar:$DEST/src-rocket/fnx-classi" \
    freechips.rocketchip.diplomacy.Main --dir "$F64" --top fenvix.FnxRocketTop --config fenvix.FnxMultiProvaConfig) \
    > "$USCITA/elabora64.log" 2>&1 || { tail -30 "$USCITA/elabora64.log"; exit 1; }
  echo "elaborazione 64 core: $(( $(date +%s) - t0 )) s (MISURATO)" | tee -a "$USCITA/macchina.txt"
fi
export FNX_FIR_64=$F64

# 4. la misura, programma della fase 2 così com'è
for c in $CHIP; do
  L=$HOME/lavoro/$c
  extra=()
  [ "$c" = 64 ] && extra=(--lavori 3)
  t0=$(date +%s)
  python3 "$RTL/fase2/numeri/istruzioni_verilator.py" "$c" --lavoro "$L" --uscita "$R" "${extra[@]}" \
    > "$USCITA/corsa-$c.log" 2>&1 || { echo "corsa $c fallita"; tail -30 "$USCITA/corsa-$c.log"; }
  echo "corsa $c: $(( $(date +%s) - t0 )) s (MISURATO)" | tee -a "$USCITA/macchina.txt"
  if [ -f "$L/rocket.sv" ]; then
    SHA=$(sha256sum "$L/rocket.sv" | cut -d' ' -f1)
    # S3: il 64 core della fase 2 aveva 5d28d25a5a77259a...; se lo sha è diverso la prova dello stesso lavoro sono le
    # istruzioni per ciclo nel rapporto (il sed sui localizzatori @[...] non cambia il Verilog: RISULTATI.md)
    echo "rocket.sv $c: sha256 $SHA; senza localizzatori $(sed 's| *// *@\[[^]]*\]||g; s| *@\[[^]]*\]||g' "$L/rocket.sv" | sha256sum | cut -c1-16)" | tee -a "$USCITA/macchina.txt"
    if [ "$c" = 64 ]; then
      if [[ "$SHA" == 5d28d25a5a77259a* ]]; then E="uguale"; else E="DIVERSO (vedi le istruzioni per ciclo nel rapporto)"; fi
      echo "  sha del 64 core $E rispetto alla fase 2" | tee -a "$USCITA/macchina.txt"
    fi
  fi
done

# 4b. più thread (PIANO-MULTITHREAD.md): stessi chip e main, --threads N di Verilator, impronta uguale a 1 thread
MT=$USCITA/multithread.txt
: > "$MT"
declare -A CICLI_MT=([grande]=200000 [64]=6000)   # corse di circa 0,7 s e 4,6 s a un thread (rilievo 3)
for c in ${MT_CHIP:-grande 64}; do
  python3 "$QUI/multithread.py" "$c" --lavoro "$HOME/lavoro/$c" --thread ${THREADS:-2 4} ${CICLI_MT[$c]:+--cicli "${CICLI_MT[$c]}"} \
    --uscita "$MT" \
    > "$USCITA/multithread-$c.log" 2>&1 || { echo "multithread $c fallita"; tail -30 "$USCITA/multithread-$c.log"; }
done
cat "$MT"
# righe intere della misura a un thread (gli artefatti non si scaricano da tutte le macchine)
cat "$R"
python3 -I "$QUI/riassunto_mt.py" "$MT" "$USCITA/macchina.txt" | tee "$USCITA/rapporto-mt.txt"
awk -f "$QUI/riassunto_mt.awk" "$MT" | tee -a "$USCITA/rapporto-mt.txt"

# 5. rapporto noi/Verilator (due modi)
python3 -I "$QUI/rapporto.py" "$R" | tee "$USCITA/rapporto.txt"
awk -f "$QUI/rapporto.awk" "$R" | tee -a "$USCITA/rapporto.txt"
# il job fallisce se un chip non ha passato tutti i controlli (rilievo 4 del revisore)
[ "$(grep -c '^ESITO tutti i controlli passati' "$R")" -eq "$(echo $CHIP | wc -w)" ]
[ "$(grep -c '^ESITO multithread impronte uguali' "$MT")" -eq "$(echo ${MT_CHIP:-grande 64} | wc -w)" ]
