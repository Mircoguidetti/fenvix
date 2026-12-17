# Secondo modo, indipendente: stessi dati in righe, somme in awk.
BEGIN { FS=";"; M=13.5; R=33.5/66; F41=3 }
function pos(x) { return x < 0 ? 0 : x }
$1=="margine" { printf "%s | 8 h/g | %.2f-%.2f g | margine che resta %.2f..%.2f g\n", $2, $3/8, $4/8, M-$4/8, M-$3/8
                printf "%s | ritmo fase 2 | %.2f-%.2f g | margine che resta %.2f..%.2f g\n", $2, $3*R, $4*R, M-$4*R, M-$3*R }
$1=="critico" { printf "critico: %s | %d-%d h\n", $2, $3, $4; a+=$3; b+=$4 }
$1=="oltre"   { o=1; oa=$3; ob=$4 }
END {
  printf "critici totale | %d-%d h | 8 h/g: %.2f-%.2f g | ritmo fase 2: %.2f-%.2f g (al massimo, se nessuno sta in un margine)\n", a, b, a/8, b/8, a*R, b*R
  if (o) printf "parte 1 oltre i 3 g prima di spostare F4.2 (la fine si sposta solo oltre 10 g) | 8 h/g: %.2f-%.2f g | ritmo fase 2: %.2f-%.2f g\n", pos(oa/8-F41), pos(ob/8-F41), pos(oa*R-F41), pos(ob*R-F41)
}
