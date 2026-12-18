# Secondo modo del punto 4 (indipendente da velocita.py): stessi rapporti con awk, media geometrica via somma dei log.
# Uso: awk -F';' -f calcoli/velocita.awk dati/velocita-commerciale-verilator.csv dati/tempi-commerciale-verilator.csv
FNR==1 {f++; next}
f==1 { a=$5/$7; nd[$2]++; sd[$2]+=log(a); n1++; s1+=log(a); if(!m1||a<m1)m1=a; if(a>M1)M1=a
       if ($8!="") { b=$5/$8; n8++; s8+=log(b); if(!m8||b<m8)m8=b; if(b>M8)M8=b
                     c=$8/$7; sv+=log(c); ng[$2]++; sg[$2]+=log(c) } }
f==2 && $1 ~ /^ESSENT/ { e=$5/$4; ne++; se+=log(e); if(!me||e<me)me=e; if(e>Me)Me=e }
END {
  printf "GEM comm/V1: %d righe min %.3f geo %.3f max %.3f\n", n1, m1, exp(s1/n1), M1
  printf "GEM comm/V8: %d righe min %.3f geo %.3f max %.3f\n", n8, m8, exp(s8/n8), M8
  for (d in nd) printf "GEM comm/V1 design %s: %d righe geo %.3f\n", d, nd[d], exp(sd[d]/nd[d])
  for (d in ng) printf "GEM V8/V1 design %s: %d righe geo %.3f\n", d, ng[d], exp(sg[d]/ng[d])
  gv=exp(sv/n8); printf "GEM V8/V1 geo %.3f\n", gv
  printf "ESSENT comm/V1: %d righe min %.3f geo %.3f max %.3f\n", ne, me, exp(se/ne), Me
  printf "ESSENT comm/V8 stimato: min %.3f geo %.3f max %.3f\n", me/gv, exp(se/ne)/gv, Me/gv
}
