# Verifica indipendente (scritta da Claude principale, senza leggere analisi.py/awk) della tabella C, giro 4.
# Uso: for f in risultati/giro4/B_*/livelli.csv; do awk -F, -f verifica_indipendente.awk "$f"; done
# quota spostata = 1 - (anon+zswap_current)/media base ; rall = 1 - ops/media base ops
# regola: scorro i passi limitati in ordine, mi fermo al primo oltre soglia.
NR==1{next}
$6=="base"{nb++; mb+=$13+$11; ob+=$16; omax=(nb==1||$16>omax)?$16:omax; omin=(nb==1||$16<omin)?$16:omin; next}
{ m=1-($13+$11)/(mb/nb); r=1-$16/(ob/nb); car=$1; be=$2
  if($6=="finale"){fin=fin sprintf(" finale %.1f%%/%.1f%%", 100*m, 100*r); next}
  if(!s5 && r<=0.05){if(m>q5)q5=m} else s5=1
  if(!s10 && r<=0.10){if(m>q10)q10=m} else s10=1 }
END{printf "%-9s %-8s rumore %.1f%%  <=5%%: %.1f  <=10%%: %.1f %s\n", car, be, 100*(omax-omin)/(ob/nb), 100*q5, 100*q10, fin}
