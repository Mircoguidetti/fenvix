# Secondo modo di riassunto.py: mediana per chip fra le macchine, scritta da capo (ordinamento a inserzione).
BEGIN { FS = " \\| "; noi["pico"] = 394000; noi["piccolo"] = 203000; noi["grande"] = 171000; noi["64"] = 73000 }
$1 ~ /^(pico|piccolo|grande|64)$/ && $3 ~ /^[0-9]+$/ { n[$1]++; v[$1, n[$1]] = $3 + 0 }
END {
  split("pico piccolo grande 64", o, " ")
  for (k = 1; k <= 4; k++) {
    c = o[k]; m = n[c]
    for (i = 2; i <= m; i++) { x = v[c, i]; j = i - 1; while (j >= 1 && v[c, j] > x) { v[c, j + 1] = v[c, j]; j-- } v[c, j + 1] = x }
    med = (m % 2) ? v[c, (m + 1) / 2] : (v[c, m / 2] + v[c, m / 2 + 1]) / 2
    printf "%s macchine %d mediana %d noi/Verilator (t_x 2 us) %.3g\n", c, m, med, noi[c] / med
  }
}
