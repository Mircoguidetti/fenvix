# Z9 - controllo indipendente dei calcoli (awk). Stessi dati di partenza, scritti a mano, formule rifatte.
function m(y1,mo1,y2,mo2){ return (y2-y1)*12 + (mo2-mo1) }
BEGIN{
  print "## 1. ARR Arize"
  # metodo A: punti medi delle guide nuova e vecchia, ricalcolati (non il 34 gia' arrotondato)
  nuova=(2393+2413)/2; vecchia=(2359+2379)/2; a=nuova-vecchia+6
  printf "  A: (%.0f - %.0f) + 6 = %.0f M$\n", nuova, vecchia, a
  # metodo B: base FY26 dalla crescita a cambi costanti (17,5-18,5%) tolto l'effetto cambi di 20 M$
  base=(nuova+20)/(1+0.18); b=0.02*base
  printf "  B: base FY26 (cambi costanti) = %.0f M$; 2%% = %.1f M$\n", base, b
  printf "  prezzo 915: %.1fx - %.1fx ; cassa 815: %.1fx - %.1fx\n", 915/a, 915/b, 815/a, 815/b
  print "## 2. Mesi ai leader"
  split("100 81 63 49 23 36 36 30 30", dummy, " ")
  n=0
  v[++n]=m(2017,1,2025,5); v[++n]=m(2020,1,2026,10); v[++n]=m(2021,1,2026,4); v[++n]=m(2022,10,2026,11)
  v[++n]=m(2023,1,2024,12); v[++n]=m(2023,1,2026,1); v[++n]=m(2023,1,2026,1); v[++n]=m(2023,8,2026,2); v[++n]=m(2023,1,2025,7)
  for(i=1;i<=n;i++) for(j=i+1;j<=n;j++) if(v[j]<v[i]){t=v[i];v[i]=v[j];v[j]=t}
  printf "  ordinati:"; for(i=1;i<=n;i++) printf " %d", v[i]; printf "\n"
  printf "  minimo %d, mediana %d, massimo %d\n", v[1], v[int((n+1)/2)], v[n]
  print "## 3. Prezzi"
  printf "  Datadog %.2f $/1000 span; Langfuse %.2f $/1000 unita'; rapporto %.0fx\n", 160000/100000, 8000/100000, (160/100000)/(8/100000)
  print "## 4. Multipli"
  printf "  LangChain %.1fx ; Braintrust %.2fx\n", 1250/16, 800/150
  print "## 5. PA italiana"
  tot=0; for(k=1;k<=120;k++) tot+=3.2
  printf "  totale %.0f M EUR; 1%% %.1f; 3%% %.1f; 5%% %.1f\n", tot, tot/100, tot*3/100, tot*5/100
  print "## 6. SecNumCloud"
  printf "  sovrapprezzo dentro 55 M EUR: %.1f - %.1f M EUR\n", 55-55/1.2, 55-55/1.5
  print "## 7. C5:2026"
  printf "  %.2f sottocriteri/criterio; mesi a giugno 2027: %d\n", 462/168, m(2026,12,2027,6)
}
