# Secondo modo: stessi numeri, calcolati in awk con un metodo diverso per le date (giorno giuliano)
function jd(y,m,d,  a,yy,mm){a=int((14-m)/12); yy=y+4800-a; mm=m+12*a-3; return d+int((153*mm+2)/5)+365*yy+int(yy/4)-int(yy/100)+int(yy/400)-32045}
BEGIN{FS="\t"}
/^#/ {next}
{v[$1]=$2}
END{
 printf "1. Ricavo medio per cliente (USD/anno)\n"
 printf "  vanta: %.0f\n  drata: %.0f\n  sprinto: %.0f\n", v["vanta_arr_usd"]/v["vanta_clienti"], v["drata_arr_usd"]/v["drata_clienti"], v["sprinto_arr_usd"]/v["sprinto_clienti"]
 printf "2. Vanta: ingegneri stimati = %.0f\n", v["vanta_dipendenti"]*v["vanta_quota_ingegneria"]
 # crescita: somma di 8 incrementi mensili uguali
 s=0; for(i=0;i<8;i++) s+= (v["vanta_int_dic2023"]-v["vanta_int_apr2023"])/8; printf "3. crescita mensile = %.2f (somma 8 mesi = %d)\n", s/8, s
 priv=v["nis_soggetti_totali"]; priv-=v["nis_pa_min"]
 printf "4. non PA = %d; a 5000 = %d; a 3200 = %d; 1%% = %d clienti -> %d / %d\n", priv, priv*v["sw_pmi_min"], priv*v["cyberday_min"], priv/100, priv/100*v["sw_pmi_min"], priv/100*v["sw_pmi_max"]
 printf "5. importante DE = %.0f; essenziale DE = %.0f\n", v["ore_importante_de"]*v["tariffa_oraria_de"]+v["costi_mat_importante_de"], v["ore_essenziale_de"]*v["tariffa_oraria_de"]+v["costi_mat_essenziale_de"]
 m=(2030-2026)*12 + (12-4) + 1
 printf "6. OGS mesi contati = %d; EUR/anno NIS2 = %.2f; controllo con il totale 60.000 (due servizi) = %.2f (la determina scrive 12.631,58)\n", m, v["ogs_importo_nis2"]*12/m, 60000*12/m
 printf "7. valore -20%% = %.2f EUR/anno\n", v["ore_importante_de"]*v["formalize_riduzione_carico"]*v["tariffa_oraria_de"]
 split("2025 4 14|2025 9 4|2025 12 19|2026 4 13|2026 7 14|2026 9 18|2026 10 20",A,"|")
 n=7; tot=0
 for(i=2;i<=n;i++){split(A[i-1],p," ");split(A[i],q," ");g=jd(q[1],q[2],q[3])-jd(p[1],p[2],p[3]); tot+=g; printf "8. intervallo %d: %d giorni\n", i-1, g}
 printf "   media = %.1f giorni\n", tot/(n-1)
 printf "10. finestre: %d %d %d\n", jd(2027,2,28)-jd(2027,1,1)+1, jd(2027,5,31)-jd(2027,4,15)+1, jd(2027,6,30)-jd(2027,5,1)+1
}
