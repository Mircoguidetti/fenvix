#!/bin/sh
# Secondo calcolo indipendente (awk) per i gruppi di coord_campione.csv; confronto con coord_gruppi.csv (Python).
# Uso: ./verifica_coord.sh > verifica_coord.out
cd "$(dirname "$0")"
CSV=dati/kit50/LoadProfile_30IPs_2017.csv
# q scelto sul 2016 per ogni N e leva (versione "solo il passato (q dal 2016)")
qdi() { awk -F, -v N="$1" -v L="$2" 'NR==1{for(i=1;i<=NF;i++)h[$i]=i;next}
  $h["N"]==N && $h["leva"]==L && $h["versione"]=="solo il passato (q dal 2016)" {print $h["q"]}' coord_risultati.csv; }
tail -n +2 coord_campione.csv | while IFS=, read N G MEMBRI; do
  q1=$(qdi "$N" "spostamento 10% entro 2h"); q2=$(qdi "$N" "spostamento 20% entro 4h")
  q3=$(qdi "$N" "batteria 0.5 kWh/kW");      q4=$(qdi "$N" "batteria 1.0 kWh/kW")
  R=$(mawk -v membri="$MEMBRI" -v spost="0.10:2,0.20:4" -v batt="0.5,1" \
        -v onl="s:0.10:2:$q1,s:0.20:4:$q2,b:0.5:$q3,b:1:$q4" -f verifica_coord.awk "$CSV")
  echo "N=$N gruppo=$G awk: $R"
  # confronto con Python (coord_gruppi.csv): picco annuo (e somma picchi mensili dove l'awk la calcola)
  echo "$R" | awk -v N="$N" -v G="$G" '
    BEGIN { while ((getline l < "coord_gruppi.csv") > 0) { split(l, c, ",")
              if (c[1] == N && c[4] == G) { k = c[2] "/" c[3]; pa[k] = c[7]; pm[k] = c[10]; na = c[6]; nm = c[9] } } }
    { n = split($0, P, " \\| ")
      split(P[1], a, " "); d(na, a[2], "naturale annuo"); d(nm, a[3], "naturale mesi")
      split(P[2], a, " "); d(pa["spostamento 10% entro 2h/conosce il futuro"], a[3], "spost 10% 2h futuro annuo")
                           d(pm["spostamento 10% entro 2h/conosce il futuro"], a[4], "spost 10% 2h futuro mesi")
      split(P[3], a, " "); d(pa["spostamento 20% entro 4h/conosce il futuro"], a[3], "spost 20% 4h futuro annuo")
                           d(pm["spostamento 20% entro 4h/conosce il futuro"], a[4], "spost 20% 4h futuro mesi")
      split(P[4], a, " "); d(pa["batteria 0.5 kWh/kW/conosce il futuro"], a[3], "batt 0,5 futuro annuo")
      split(P[5], a, " "); d(pa["batteria 1.0 kWh/kW/conosce il futuro"], a[3], "batt 1 futuro annuo")
      split(P[6], a, " "); d(pa["spostamento 10% entro 2h/solo il passato (q dal 2016)"], a[3], "spost 10% 2h passato annuo")
                           d(pm["spostamento 10% entro 2h/solo il passato (q dal 2016)"], a[4], "spost 10% 2h passato mesi")
      split(P[7], a, " "); d(pa["spostamento 20% entro 4h/solo il passato (q dal 2016)"], a[3], "spost 20% 4h passato annuo")
                           d(pm["spostamento 20% entro 4h/solo il passato (q dal 2016)"], a[4], "spost 20% 4h passato mesi")
      split(P[8], a, " "); d(pa["batteria 0.5 kWh/kW/solo il passato (q dal 2016)"], a[3], "batt 0,5 passato annuo")
                           d(pm["batteria 0.5 kWh/kW/solo il passato (q dal 2016)"], a[4], "batt 0,5 passato mesi")
      split(P[9], a, " "); d(pa["batteria 1.0 kWh/kW/solo il passato (q dal 2016)"], a[3], "batt 1 passato annuo")
                           d(pm["batteria 1.0 kWh/kW/solo il passato (q dal 2016)"], a[4], "batt 1 passato mesi") }
    function d(py, aw, nome,   r) { r = (py - aw) / py; if (r < 0) r = -r
      printf "   %-28s python %10.4f  awk %10.4f  diff rel %.1e\n", nome, py, aw, r
      if (r > mx) mx = r }
    END { printf "   MASSIMA DIFFERENZA RELATIVA %.1e\n", mx }'
done
