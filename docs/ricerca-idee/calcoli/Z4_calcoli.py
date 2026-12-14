import datetime as dt, sys
d={}
for r in open(sys.argv[1]):
    if r.startswith('#') or not r.strip(): continue
    k,v,_=r.rstrip('\n').split('\t'); d[k]=float(v)
print("1. Ricavo medio per cliente (USD/anno)")
for n in ("vanta","drata","sprinto"):
    print(f"  {n}: {d[n+'_arr_usd']/d[n+'_clienti']:.0f}")
print("2. Vanta: ingegneri stimati =", round(d['vanta_dipendenti']*d['vanta_quota_ingegneria']))
print("3. Vanta integrazioni: crescita apr-dic 2023 =", (d['vanta_int_dic2023']-d['vanta_int_apr2023'])/8, "al mese")
print("   da fine 2022 a 2026: x", d['vanta_int_2026']/d['vanta_int_fine2022'])
priv=d['nis_soggetti_totali']-d['nis_pa_min']
print("4. Soggetti NIS non PA (massimo) =", int(priv))
print("   spesa software se tutti pagano 5.000 EUR/anno =", int(priv*d['sw_pmi_min']))
print("   spesa software se tutti pagano 3.200 EUR/anno (Cyberday) =", int(priv*d['cyberday_min']))
print("   con l'1% dei soggetti (clienti) =", int(priv*0.01), "-> a 5.000 e 40.000 EUR:", int(priv*0.01*d['sw_pmi_min']), int(priv*0.01*d['sw_pmi_max']))
for t in ("importante","essenziale"):
    c=d['ore_'+t+'_de']*d['tariffa_oraria_de']+d['costi_mat_'+t+'_de']
    print(f"5. Costo annuo stimato (DE) soggetto {t}: ore {d['ore_'+t+'_de']*d['tariffa_oraria_de']:.0f} + materiali {d['costi_mat_'+t+'_de']:.0f} = {c:.0f} EUR")
print("6. OGS: EUR/anno =", round(d['ogs_importo_nis2']/d['ogs_mesi']*12,2))
v=d['formalize_riduzione_carico']*d['ore_importante_de']*d['tariffa_oraria_de']
print("7. Valore del -20% di carico su un soggetto importante (DE) =", round(v,2), "EUR/anno; ore risparmiate =", d['formalize_riduzione_carico']*d['ore_importante_de'])
# date atti ACN
atti=[("Det. specifiche di base (apr 2025)",dt.date(2025,4,14)),("Linee guida ACN",dt.date(2025,9,4)),
("Det. 379887 e 379907/2025",dt.date(2025,12,19)),("Det. 127434 e 127437/2026",dt.date(2026,4,13)),
("FAQ ACN aggiornate",dt.date(2026,7,14)),("Consultazione misure rafforzate",dt.date(2026,9,18)),("Det. 314287/2026",dt.date(2026,10,20))]
print("8. Atti/interventi ACN datati 2025-2026:", len(atti))
for i in range(1,len(atti)):
    print(f"   {atti[i-1][0]} -> {atti[i][0]}: {(atti[i][1]-atti[i-1][1]).days} giorni")
gg=[(atti[i][1]-atti[i-1][1]).days for i in range(1,len(atti))]
print("   intervallo medio giorni =", round(sum(gg)/len(gg),1))
port=[dt.date(2025,12,19),dt.date(2026,4,13),dt.date(2026,10,20)]
print("9. Regole del portale sostituite: 379887 -> 127437 dopo", (port[1]-port[0]).days, "giorni; 127437 -> 314287 dopo", (port[2]-port[1]).days, "giorni")
fin=[(dt.date(2027,1,1),dt.date(2027,2,28)),(dt.date(2027,4,15),dt.date(2027,5,31)),(dt.date(2027,5,1),dt.date(2027,6,30))]
print("10. Finestre annuali portale ACN (giorni, estremi inclusi):", [ (b-a).days+1 for a,b in fin], "totale", sum((b-a).days+1 for a,b in fin))
