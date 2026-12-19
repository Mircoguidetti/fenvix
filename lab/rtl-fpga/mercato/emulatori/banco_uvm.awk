# Secondo modo: stessa formula scritta di nuovo, soglia ricavata da ratio = 1
BEGIN { c1 = 2000000/(365*24); c2 = 5000000/(365*24)
  split("38.84 15.84", pp, " "); split("f2 + prezzo medio 23|solo f2", nn, "|"); split("0.76 1.58 2.43 5.22 11.46", s, " ")
  for (k=1;k<=2;k++) { for (i=1;i<=5;i++) printf "%s: S_c %.2f: emulatore/noi per test >= %.2f-%.2f\n", nn[k], s[i], s[i]*c1/pp[k]/10, s[i]*c2/pp[k]/10
    printf "%s: emulatore piu' caro di noi per ogni S_c >= %.2f (software 2 M$) / %.2f (5 M$)\n", nn[k], pp[k]*10/c1, pp[k]*10/c2 } }
