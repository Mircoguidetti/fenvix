#!/bin/bash
# Secondo metodo, indipendente da analisi.py (jq + sort + awk): rifà i numeri principali di ogni prova.
#   RAM: integrale a trapezi di usage del padre tra t0_rigioco e t1_rigioco (GiB*s), RAM liberata contro la mediana di N.
#   Lavoro: riferimento per azione = mediana delle N (stessa scala), escluse le azioni con codice d'uscita diverso tra
#   le N, con errore in una N o mancanti in una N; rallentamento = somma/somma - 1; p99 del ritardo (interpolazione
#   lineare, come analisi.py).
# Uso: bash analisi.sh CARTELLA_RISULTATI > analisi_awk.out
set -euo pipefail
C=$1
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
for d in "$C"/*/; do
  [ -f "$d/meta.json" ] && [ -f "$d/campioni.csv" ] || continue
  id=$(basename "$d")
  read -r cond par sc t0 t1 < <(jq -r '[.condizione,.parametro,.scala,.t0_rigioco,.t1_rigioco]|@tsv' "$d/meta.json")
  ram=$(awk -F, -v t0="$t0" -v t1="$t1" '$2=="padre" && $1>=t0 && $1<=t1 {
          if (n) s += (u + $3) / 2 * ($1 - t); t = $1; u = $3; n++ } END { printf "%.6f", s / 1073741824 }' "$d/campioni.csv")
  printf '%s\t%s\t%s\t%s\t%s\n' "$id" "$cond" "$par" "$sc" "$ram" >> "$T/prove.tsv"
  for f in "$d"/passi_*.json; do
    jq -r --arg id "$id" '.instance_id as $i | .passi[] | .n as $n | .azioni | to_entries[] |
      [$id, ($i + "#" + ($n|tostring) + "#" + (.key|tostring)), .value.durata_s, (.value.exit_code|tostring),
       (if .value.errore then 1 else 0 end)] | @tsv' "$f" >> "$T/azioni.tsv"
  done
done
for sc in $(cut -f4 "$T/prove.tsv" | sort -u); do
  echo "== scala $sc"
  awk -F'\t' -v sc="$sc" '$4==sc && $2=="N" {print $1}' "$T/prove.tsv" > "$T/n_ids"
  nN=$(wc -l < "$T/n_ids")
  ramN=$(awk -F'\t' -v sc="$sc" '$4==sc && $2=="N" {print $5}' "$T/prove.tsv" | sort -g |
         awk '{v[NR]=$1} END {print (NR%2 ? v[(NR+1)/2] : (v[NR/2]+v[NR/2+1])/2)}')
  # riferimento: per ogni azione presente in tutte le N, con lo stesso exit e senza errore, mediana della durata
  awk -F'\t' -v nN="$nN" 'NR==FNR {n[$1]=1; next} ($1 in n) {
        c[$2]++; d[$2]=d[$2] " " $3; if (!($2 in e)) e[$2]=$4; else if (e[$2]!=$4) x[$2]=1; if ($5==1) x[$2]=1 }
      END { for (k in c) if (c[k]==nN && !(k in x)) { m=split(substr(d[k],2), v, " ");
              # ordinamento a inserzione dei valori della mediana
              for (i=2;i<=m;i++){t=v[i];j=i-1;while(j>0 && v[j]+0>t+0){v[j+1]=v[j];j--}v[j+1]=t}
              med=(m%2 ? v[(m+1)/2] : (v[m/2]+v[m/2+1])/2); print k "\t" med } }' \
      "$T/n_ids" "$T/azioni.tsv" | sort > "$T/rif.tsv"
  echo "N: $nN ripetizioni, RAM $(printf '%.1f' "$ramN") GiB*s (mediana), azioni di riferimento $(wc -l < "$T/rif.tsv")"
  printf 'prova\tcond\tparam\tRAM_lib%%\trall%%\tp99_s\n'
  awk -F'\t' -v sc="$sc" '$4==sc {print}' "$T/prove.tsv" | sort -k2,2 -k3,3 | while IFS=$'\t' read -r id cond par s ram; do
    awk -F'\t' -v id="$id" '$1==id {print $2 "\t" $3}' "$T/azioni.tsv" | sort > "$T/a.tsv"
    join -t $'\t' "$T/rif.tsv" "$T/a.tsv" | awk -F'\t' '{print $3 - $2 "\t" $2 "\t" $3}' > "$T/r.tsv"
    rall=$(awk -F'\t' '{a+=$3; b+=$2} END {printf "%.1f", 100*(a/b-1)}' "$T/r.tsv")
    p99=$(cut -f1 "$T/r.tsv" | sort -g | awk '{v[NR]=$1} END {k=(NR-1)*0.99; i=int(k); j=(i+1<NR?i+1:i);
          printf "%.3f", v[i+1] + (v[j+1]-v[i+1])*(k-i)}')
    printf '%s\t%s\t%s\t%.1f\t%s\t%s\n' "$id" "$cond" "$par" "$(awk -v r="$ram" -v n="$ramN" 'BEGIN{print 100*(1-r/n)}')" "$rall" "$p99"
  done
done
