# Rifà i calcoli di Z7_calcoli.py in modo indipendente (awk con mktime, provato con mawk).
# Uso: awk -f Z7_calcoli.awk Z7_dati_rilasci_litellm.txt Z7_dati_dicembre_litellm.txt
function giorno(s,  a){ split(s,a,"-"); return mktime(a[1]" "a[2]" "a[3]" 12 0 0")/86400 }
FNR==1 { file++ }
file==1 && NF==2 { if (!($1 in visto)) { visto[$1]=1; anno[substr($2,1,4)]++ } }
file==2 && $1 !~ /^#/ && NF==2 { dic+=$2; gg[$1]=1 }
END {
  print "§1 mesi (giorni/30.4375)"
  printf "  LiteLLM: %.1f\n", (giorno("2026-12-13")-giorno("2023-07-27"))/30.4375
  printf "  Portkey: %.1f\n", (giorno("2026-05-29")-giorno("2023-08-01"))/30.4375
  printf "  Kong AI Gateway: %.1f\n", (giorno("2026-12-14")-giorno("2024-02-01"))/30.4375
  print "§2 versioni distinte per anno"
  for (a=2023;a<=2026;a++) printf "  %d: %d\n", a, anno[a]
  g = giorno("2026-12-13")-giorno("2026-01-01")+1
  printf "  2026 a settimana: %.1f\n", anno[2026]/g*7
  n=0; for (k in gg) n++
  printf "  dicembre: %d versioni, %d giorni con rilasci, %.2f al giorno\n", dic, n, dic/13
  print "§3 manutenzione"
  for (f=0.25; f<=0.51; f+=0.125) printf "  %.3f FTE = %d $\n", f, f*250000
  printf "  totale con infra 9000: %d ; con 18000: %d\n", 30000+9000+93750, 30000+18000+93750
  print "§4 preavvisi in settimane: 14->" 14/7 " 45->" sprintf("%.1f",45/7) " 60->" sprintf("%.1f",60/7) " 90->" sprintf("%.1f",90/7) " 180->" sprintf("%.1f",180/7)
  print "§5 Portkey M$/anno: " 500000*365/1e6 "; OpenRouter G$ spesa: " 160/0.05/1000 "; LiteLLM anno prima M$: " sprintf("%.1f",25/6) "; Langdock x" sprintf("%.1f",67/15.81)
}
