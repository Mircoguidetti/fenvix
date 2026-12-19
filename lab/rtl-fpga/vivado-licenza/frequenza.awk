# Secondo modo (awk, senza regex di Python): stessi conti di frequenza.py, leggendo i campi separati da "|".
BEGIN { FS = "|"; T = 1.6 }
$2 == "totali_tempi" { split($4, a, "="); split($6, b, "="); ps = T - a[2]; pi = T - b[2]; p = (ps > pi) ? ps : pi
  printf "%s: setup %.3f ns (%.1f MHz), impulso %.3f ns (%.1f MHz), frequenza %.1f MHz\n", $3, ps, 1000/ps, pi, 1000/pi, 1000/p }
$2 == "util" && $5 ~ /CLB LUTs/ { lut[$3] = $6 + 0 }
$2 == "util" && $5 ~ /LUT as Memory/ { mem[$3] = $6 + 0 }
END { for (t in lut) printf "%s: LUT di logica %d\n", t, lut[t] - mem[t]
  m = 0; for (i = 1; i <= 54; i++) m += (0.8064 + 300*0.08/730 + 0.005) / 60
  printf "costo della corsa (STIMATO, 54 min): %.4f $ = %.2f EUR con IVA\n", m, m/1.0855*1.22 }
