#!/bin/bash
# Prova 14: secondo calcolo, indipendente da analisi_h.py (jq + awk, stesse regole del PIANO), per seme e costruttore.
# Uso: bash analisi_h2.sh GIRO2 CARTELLA     Stampa: seme costruttore contato picco effettivo S_eff K fascia
set -euo pipefail
G2=$1; D=$2
for seme in 0 1 2; do
  K=$(jq -r ".\"$seme\".K" "$G2/riassunto.json")
  if jq -e ".semi.\"$seme\".S_qui" "$D/riassunto_h.json" >/dev/null; then
    S=$(jq -r ".semi.\"$seme\".S_qui" "$D/riassunto_h.json"); SF=$(printf "%s/s%s_S_%02d.json" "$D" "$seme" "$S")
  else
    S=$(jq -r ".\"$seme\".S" "$G2/riassunto.json"); SF=$(printf "%s/s%s_S_%02d_prezzo.json" "$D" "$seme" "$([ "$S" -lt 4 ] && echo 4 || echo "$S")")
  fi
  SP=$(jq -r '.demone_cgroup.picco_mib // empty' "$SF" 2>/dev/null || true)
  for h in H1 H2; do
    V=$(jq -r ".semi.\"$seme\".$h // empty" "$D/riassunto_h.json")
    [ -z "$V" ] && continue
    if ! [[ "$V" =~ ^[0-9]+$ ]]; then echo "$seme $h $V"; continue; fi
    R=$(jq -r ".semi.\"$seme\".ripetizione // {} | if has(\"$h\") then (.$h | tostring) else \"assente\" end" "$D/riassunto_h.json")  # non "//": tratta false come assente
    C=$V; [ "$R" != "true" ] && [ "$R" != "assente" ] && C=$((V > 0 ? V - 1 : 0))
    HP=$(jq -r '.demone_cgroup.picco_mib // empty' "$(printf "%s/s%s_%s_%02d.json" "$D" "$seme" "$h" "$V")" 2>/dev/null || true)
    awk -v s="$seme" -v h="$h" -v c="$C" -v hp="$HP" -v S="$S" -v sp="$SP" -v k="$K" 'function ceil(x){return (x==int(x))?x:int(x)+1}
      function eff(n,p){ if (n<=0 || p=="") return "nd"; return n - ceil(p/(1024.0/n)) }
      BEGIN{ he=eff(c,hp); se=eff(S,sp); if (se=="nd") se=S;
        if (he=="nd") f="nessun dato"; else if (S-k<=4) f="non decide (S - K <= 4)";
        else if (he>se+2) f="H oltre S"; else if (he>=se-2) f="pari a S"; else if (he>k+2) f="tra K e S"; else f="come K o sotto";
        printf "%s %s contato=%s picco=%s effettivo=%s S_eff=%s K=%s %s\n", s, h, c, hp, he, se, k, f }'
  done
done
