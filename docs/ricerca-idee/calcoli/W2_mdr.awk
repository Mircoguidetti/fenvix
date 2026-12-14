# Rifatto in awk, metodo diverso: si calcola la spesa per anno moltiplicando per ogni anno separatamente
# e si prende min/max dei prodotti invece del prodotto dei min/max.
BEGIN{
 n["2024"]=27830-19368; n["2025"]=31101-27830
 for(y in n){ printf "anno %s: domande %d, spesa min %.0f M, max %.0f M, johner %.1f M\n", y, n[y], n[y]*7140/1e6, n[y]*45600/1e6, n[y]*4900/1e6 }
 split("10 40",o," "); split("255 406.25",t," ")
 for(i=1;i<=2;i++)for(j=1;j<=2;j++) printf "giro evitato %d h x %.2f = %.0f EUR\n", o[i], t[j], o[i]*t[j]
 # metodo 2: somma ore FTE per FTE non serve; usa ore totali
 h=4897*1600*0.4; printf "cap NB: %.0f - %.0f M EUR\n", h*255/1e6, h*406.25/1e6
}
