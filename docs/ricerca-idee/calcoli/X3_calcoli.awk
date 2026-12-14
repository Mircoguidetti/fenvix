# Secondo modo (indipendente): conta in awk i titoli dei comunicati Knox con nome cliente.
# Uso: awk -f X3_calcoli.awk ../fonti/X3006-knox-intro.txt
{
  l=$0
  if (l ~ /^Knox/) next
  n=""
  if (match(l, / (Achieves|Earns|Brings) /) && l ~ /FedRAMP/) n=substr(l,1,RSTART-1)
  else if (match(l, / Partners with Knox Systems to (Pursue|Fast-Track|Achieve|Secure)/)) n=substr(l,1,RSTART-1)
  else if (match(l, / (Selects|Accelerates FedRAMP Authorization with) Knox/)) n=substr(l,1,RSTART-1)
  if (n!="" && length(n)<40) seen[n]=1
}
END {
  c=0; for (k in seen) c++
  printf "(a) clienti nominati: %d\n", c
  printf "(b) ricavo implicito $/anno: %d ; con >20 clienti: >= %d\n", c*500000, 20*500000
  printf "(c) risparmio anno1: %d-%d ; anni dopo: %d\n", 2000000-500000, 5000000-500000, 1000000-500000
  printf "(d) certificati BSI 42001 nel 2026: %d\n", 50-11
}
