#!/bin/bash
# Secondo modo del conto del knock-out fine (PIANO-KO-FINE.md passo 6), indipendente da ko_fine.py conto:
# (1) guadagno con 266 core e con i core liberi dalle righe "COMPILA" stampate durante le compilazioni (registro della
#     corsa, non il JSON): velocità = copie / VCPL, copie = n × (266 // k) o n / k, n = 1 (M1) o 2 (M2), il migliore;
#     base: intero per le varianti F1, intero_F2 per quelle F2 (Sp e Sp_vecchia contro intero);
# (2) operazioni senza const contate dal testo dei .fnx salvati (righe "%ID = OP", OP diverso da const).
# Uso: bash ko_fine_conto.sh DATI    (DATI/compila-corsa.txt e DATI/varianti/*.fnx)
set -euo pipefail
D=${1:?cartella dei dati}
awk '$1 == "COMPILA" && $5 == "sta" {
  nome = $2; M = $3; k = $4; vcpl = $6; n = (M == "M2") ? 2 : 1
  v266 = n * int(266 / k) / vcpl; vlib = n / (k * vcpl)
  if (v266 > b266[nome]) { b266[nome] = v266; w266[nome] = M " k=" k }
  if (vlib > blib[nome]) blib[nome] = vlib
}
END {
  for (x in b266) {
    base = (x ~ /F2$/) ? "intero_F2" : "intero"
    printf "%-16s C266 %.4f (%s)  C libero %.4f\n", x, b266[x] / b266[base], w266[x], blib[x] / blib[base]
  }
}' "$D/compila-corsa.txt" | sort
echo "operazioni senza const (dal testo dei .fnx):"
for f in "$D"/varianti/*.fnx; do
  printf "%-16s %s\n" "$(basename "$f" .fnx)" "$(awk '$1 ~ /^%[0-9]+$/ && $2 == "=" && $3 != "const" {n++} END {print n + 0}' "$f")"
done
