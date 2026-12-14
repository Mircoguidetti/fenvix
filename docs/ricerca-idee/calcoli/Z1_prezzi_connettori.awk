# Z1 - stesso conto di Z1_prezzi_connettori.py fatto in un secondo modo:
# Merge sommando account per account (non con la formula), Apideck ricavando il prezzo
# per consumatore dagli scaglioni (consumatori ipotizzati 25,50,100,...) e confrontandolo con la pagina.
# Fonti: Z1050 (Merge), Z1051 (Apideck), Z1026 (Plaid), Z1030 (Zapier).
BEGIN {
  print "== 1. Merge Launch: somma account per account =="
  split("10 25 100 500", N, " ")
  for (i = 1; i <= 4; i++) {
    tot = 0
    for (a = 1; a <= N[i]; a++) { if (a <= 10) tot += 65; else tot += 65 }   # 650/10 = 65 per i primi 10
    printf "account=%4d  anno=%10.2f $  per account/anno=%7.2f $\n", N[i], 12*tot, 12*tot/N[i]
  }
  print ""
  print "== 2. Apideck: prezzo/consumatore = prezzo / consumatori (consumatori dallo scaglione) =="
  split("599 999 1299 1799 2199 2499 2850 4250", P, " ")
  split("25 50 100 150 200 250 300 500", C, " ")
  split("23.96 19.98 12.99 11.99 10.99 10.00 9.50 8.50", S, " ")
  for (i = 1; i <= 8; i++) {
    pc = P[i] / C[i]
    printf "consumatori=%4d prezzo=%5d $/mese  calcolato=%6.2f $  scritto=%6.2f $  scarto=%5.2f $  anno/consumatore=%7.2f $\n", C[i], P[i], pc, S[i], pc - S[i], 12*pc
  }
  print "(lo scaglione da 3600 $/mese non ha il prezzo per consumatore nella pagina: escluso)"
  print ""
  print "== 3. Crescita (stime Sacra) =="
  printf "Plaid:  %5.1f%%\n", (546/390 - 1) * 100
  printf "Zapier: %5.1f%%\n", (310/230 - 1) * 100
}
