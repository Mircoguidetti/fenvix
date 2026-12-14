# Secondo modo (awk) per "applicativi con 2 o piu righe (riconvalidati)" di UE6-mercato.py.
# Uso: awk -f calcoli/UE6-mercato-riconvalide.awk fonti/UE6011-accreditati-results.txt
# Chiave: fornitore (maiuscolo, senza spazi e trattini bassi) + applicativo (colonna 3, maiuscolo).
/^\|/ && !/^\|---/ && !/^\|Fornitore/ {
  l=$0; gsub(/\\\|/,"/",l); sub(/^[ \t]*\|/,"",l); sub(/\|[ \t]*$/,"",l)
  n=split(l,c,"|"); for(i=1;i<=n;i++){gsub(/^[ \t]+|[ \t]+$/,"",c[i])}
  f=toupper(c[1]); gsub(/[ _]/,"",f); k=f SUBSEP toupper(c[3]); cnt[k]++
}
END{ for(k in cnt){tot++; if(cnt[k]>1) r++}
  printf "applicativi (nome fornitore grezzo) con 2 o piu' righe (riconvalidati) %d su %d\n", r, tot }
