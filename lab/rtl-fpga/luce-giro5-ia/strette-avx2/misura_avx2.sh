#!/bin/bash
# Misura della strada AVX2: per ogni corsa, uno dopo l'altro sullo stesso core (taskset), stessi cicli:
#   vl_noavx    Verilator -march=native -mno-avx512f (vl3_noavx512/vl), GLIBC_TUNABLES senza AVX-512
#   vl_native   Verilator -march=native (vl3/vl, quello di ieri)
#   tile_b8     lotti di oggi B = 8 con AVX-512 (tile/lotti_b8)
#   strette_b8  parole strette B = 8 con AVX-512 (strette/lotti_b8)
#   gen_b4      parole strette B = 4 generiche, -mno-avx512f (strette/lotti_noavx_gen4), GLIBC_TUNABLES
#   avx2_b4     parole strette AVX2 B = 4, -mno-avx512f (strette_avx2/lotti_avx2_b4), GLIBC_TUNABLES
#   avx2_b8     parole strette AVX2 B = 8, -mno-avx512f (strette_avx2/lotti_avx2_b8), GLIBC_TUNABLES
# Lotti con 16 corsie. Due modi nella stessa corsa: "interno" = numero stampato dal banco (Verilator: cicli al
# secondo; lotti: cicli*corsie al secondo); "esterno" = tempo del processo intero preso da fuori (date +%s.%N),
# come ../misura_esterna.sh: Verilator (CICLI + 8) / t, lotti (CICLI + 11) × 16 / t.
# Uso: bash misura_avx2.sh CARTELLA_CHIP CICLI CORSE CORE USCITA      (poi calcola.py)
set -euo pipefail
C=$1; c=$2; corse=$3; core=$4; out=$5
NOAVX="glibc.cpu.hwcaps=-AVX512F,-AVX512VL,-AVX512BW,-AVX512DQ,-AVX512CD"
echo "# $(basename "$C"): $corse corse, taskset -c $core, $c cicli, lotti 16 corsie. MISURATO $(date -u +%d/%m/%Y\ %H:%M) UTC." >> "$out"
uno() { # nome eseguibile glibc(si/no) tipo(vl/lotti)
  local nome=$1 e=$C/$2 g=$3 tipo=$4 t0 t1 s
  local env=(); [ "$g" = no ] && env=(env GLIBC_TUNABLES=$NOAVX)
  t0=$(date +%s.%N)
  if [ "$tipo" = vl ]; then
    s=$("${env[@]}" taskset -c "$core" "$e" "$c" | awk '/cicli al secondo/{print $NF}')
  else
    s=$("${env[@]}" taskset -c "$core" "$e" "$c" 16 "$(dirname "$e")/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  fi
  t1=$(date +%s.%N)
  python3 -c "import sys; c, s, a, b = int(sys.argv[1]), float(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4]); n = c + 8 if sys.argv[5] == 'vl' else (c + 11) * 16; print(f'{s:.1f} {n / (b - a):.1f}')" "$c" "$s" "$t0" "$t1" "$tipo"
}
for r in $(seq "$corse"); do
  riga="corsa $r"
  for x in "vl_noavx vl3_noavx512/vl no vl" "vl_native vl3/vl si vl" "tile_b8 tile/lotti_b8 si lotti" \
           "strette_b8 strette/lotti_b8 si lotti" "gen_b4 strette/lotti_noavx_gen4 no lotti" \
           "avx2_b4 strette_avx2/lotti_avx2_b4 no lotti" "avx2_b8 strette_avx2/lotti_avx2_b8 no lotti"; do
    set -- $x
    [ -x "$C/$2" ] || continue   # avx2_b8 si compila solo dove serve (prepara_avx2.sh, BS)
    v=$(uno "$1" "$2" "$3" "$4")
    riga="$riga | $1 ${v% *} ${v#* }"
  done
  echo "$riga" >> "$out"
done
tail -n "$corse" "$out"
