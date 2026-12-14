# Revisione W2: secondo modo. Capacita per giorni lavorativi (220 g/anno x 7,2 h) invece di 1600 h/anno;
# MDR confrontato in euro (rapporto metodo2/metodo1) invece che in ore; FAERS per caso invece che totale.
BEGIN{
 s = 2840000+810000+611000; printf "B somma Sogeea %d\n", s
 hg = 7.2; gg_anno = 220
 split("6 20",m," "); split("3000000 4200000",n," ")
 for(i=1;i<=2;i++) for(j=1;j<=2;j++){ cap = m[i]/12*gg_anno*hg
   printf "B %d mesi, %d pratiche: %.0f - %.0f persone (cap. %.0f h/persona)\n", m[i], n[j], n[j]*2/cap, n[j]*8/cap, cap }
 printf "B Honolulu giorni rimasti %.3f, cicli rimasti %.3f\n", 32.5/73, 1.4/3.4
 # MDR: euro metodo 2 / euro metodo 1 (stessa tariffa)
 e2lo = 4897*1600*0.4*255; e2hi = 4897*1600*0.4*406.25
 printf "A metodo2 %.0f-%.0f M; metodo1 2024 %.1f-%.1f M; rapporto alto/alto %.1f, basso/basso %.1f\n", e2lo/1e6, e2hi/1e6, 8462*7140/1e6, 8462*45600/1e6, e2hi/(8462*45600), e2lo/(3271*7140)
 # FV: per caso
 split("3 4 8",h," "); for(k=1;k<=3;k++) printf "D costo per caso %d h: %d-%d EUR; totale %.0f-%.0f M\n", h[k], h[k]*30, h[k]*60, h[k]*30*2.5, h[k]*60*2.5
 printf "C %.1f MW/pratica; %.0f EUR/MW\n", 341000/6097, 1e11/830000
}
