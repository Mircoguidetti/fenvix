# Rifatto in awk con metodo diverso: ore mensili disponibili per persona (1600/12) e conteggio per mese.
BEGIN{
 printf "Honolulu giorni: %.1f%% in meno\n", (73-32.5)/73*100
 printf "Honolulu cicli: %.1f%% in meno\n", (3.4-1.4)/3.4*100
 hm=1600/12
 split("4200000 3000000",n," "); split("2 8",h," ")
 for(i=1;i<=2;i++)for(j=1;j<=2;j++){ ore=n[i]*h[j]; printf "%d pratiche x %d h: %.0f persone per 6 mesi\n", n[i], h[j], ore/(hm*6) }
 for(j=1;j<=2;j++) printf "Torre del Greco %d h: %.0f persone\n", h[j], 10000*h[j]/(hm*6)
}
