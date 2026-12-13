# N2 - Batterie in Italia: quante sono, quanto vale il ricavo in piu' per MW, quanto vale il mercato.
# Cosa si conta: (1) batterie per taglia (dati Terna elaborati da ANIE, fine 2025);
# (2) ricavo in piu' per MW all'anno se un software migliora la gestione, in due modi:
#     A) percentuale del ricavo totale per MW; B) punti di "capture rate" sullo spread a 4 ore;
# (3) quanto resta a noi: quota del ricavo in piu' contro la commissione degli ottimizzatori;
# (4) quanto vale tutto il mercato italiano (batterie grandi non MACSE e C&I).
# Fonti: N2001 (ANIE/Terna, conteggi), N2019 (Modo, indice 95.500-149.000 EUR/MW/anno, TB4 Nord 110.000),
# N2028 (Modo, flotta reale gen-ago 2026: media 108.000, Nord 81.000, Sardegna 141.000, MB Sardegna 55.000, Nord 6.000),
# N2027 (Modo, 1,9 GW grandi a fine 2025, Enel oltre 85%), N2030 (27 GWh MACSE non assegnati), N2038 (Entrix 3 GW al 2029),
# N2005 (enspired 90:10), N2006 (Sympower 3-10%), N2004 (Ember spread 7h PUN 2025 ~48 EUR/MWh).
# IPOTESI (segnate, NON verificate): miglioramento u = 2%, 5%, 10% del ricavo; punti di capture dc = 2, 5, 10;
# nostra quota del ricavo in piu' 30%; durata media 4 h per convertire GWh in GW; per il C&I: 250 cicli/anno,
# rendimento 85%, spread 48 EUR/MWh catturato al 100% (tetto alto).

# (1) Conteggi ANIE, fine 2025 [N2001]: (numero, MW, MWh) per fascia di capacita'
fasce = {
    "<=5kWh": (49283, 159, 219), "5-10kWh": (322662, 1534, 2683), "10-15kWh": (335375, 2033, 4121),
    "15-20kWh": (109803, 853, 1883), "20-25kWh": (35048, 352, 774), "25-50kWh": (28755, 395, 935),
    "50-100kWh": (2785, 95, 192), "100-500kWh": (619, 48, 96), "500-1000kWh": (9, 3, 6),
    ">1000kWh": (65, 1890, 7011),
}
tot = [sum(v[i] for v in fasce.values()) for i in range(3)]
print(f"(1) Totale: {tot[0]} sistemi, {tot[1]} MW, {tot[2]} MWh (ANIE dice 884.404 / 7.362 / 17.920)")
grandi100 = [sum(fasce[k][i] for k in ("100-500kWh", "500-1000kWh", ">1000kWh")) for i in range(3)]
print(f"    Sistemi >=100 kWh: {grandi100[0]} ({grandi100[1]} MW, {grandi100[2]} MWh)")
ci100 = [sum(fasce[k][i] for k in ("100-500kWh", "500-1000kWh")) for i in range(3)]
print(f"    di cui tra 100 kWh e 1 MWh (C&I 'veri'): {ci100[0]} sistemi, {ci100[2]} MWh")
print(f"    Quota della capacita' nei sistemi >1 MWh: {fasce['>1000kWh'][2]/tot[2]*100:.1f}%")
seg_ci = (67216, 894, 2004)  # segmento C&I 20 kWh-1 MWh [N2001]
print(f"    Segmento C&I ANIE: {seg_ci[0]} sistemi, media {seg_ci[2]/seg_ci[0]*1000:.1f} kWh per sistema")

# (2A) percentuale del ricavo
ricavi = {"indice Nord H1 2026": 95500, "media flotta gen-ago 2026": 108000, "indice Sardegna H1 2026": 149000}
print("(2A) Ricavo in piu' = ricavo x u  [EUR/MW/anno]")
for nome, r in ricavi.items():
    print("    " + nome + ": " + ", ".join(f"u={int(u*100)}% -> {r*u:,.0f}" for u in (0.02, 0.05, 0.10)))

# (2B) punti di capture sullo spread a 4 ore del Nord + bilanciamento
tb4 = 110000
print("(2B) Ricavo in piu' = TB4 x punti di capture  [EUR/MW/anno]")
for dc in (2, 5, 10):
    print(f"    dc={dc} punti -> {tb4*dc/100:,.0f}")
print("    Bilanciamento: un miglioramento del 5-10% su MB vale "
      f"Nord {6000*0.05:,.0f}-{6000*0.10:,.0f}, Sardegna {55000*0.05:,.0f}-{55000*0.10:,.0f}")

# (3) noi: 30% del ricavo in piu' contro commissione dell'ottimizzatore sul totale
r = 108000
print("(3) A noi, per MW/anno, con ricavo 108.000")
for u in (0.02, 0.05, 0.10):
    print(f"    30% del ricavo in piu' (u={int(u*100)}%): {r*u*0.30:,.0f}")
for f in (0.03, 0.10):
    print(f"    commissione ottimizzatore {int(f*100)}% del totale: {r*f:,.0f}")

# (4) mercato
gw_oggi_nonenel = 1.9 * 0.15  # tetto: Enel oltre 85% [N2027]
gw_scen = {"non-Enel oggi (<=0,15 x 1,9 GW)": gw_oggi_nonenel, "obiettivo Entrix 2029": 3.0,
           "27 GWh MACSE non assegnati / 4 h": 27 / 4}
print("(4) Monte commissioni (MEUR/anno) = GW x 1000 x 108.000 x f")
for nome, gw in gw_scen.items():
    a = gw * 1000 * r * 0.03 / 1e6
    b = gw * 1000 * r * 0.10 / 1e6
    c = gw * 1000 * r * 0.05 * 0.30 / 1e6
    print(f"    {nome}: {gw:.2f} GW -> commissioni 3%={a:.1f}, 10%={b:.1f}; noi 30% di u=5%: {c:.1f}")
# C&I: tetto lordo dell'arbitraggio su tutte le batterie 100 kWh-1 MWh
mwh = ci100[2]
arb = mwh * 250 * 0.85 * 48
print(f"    C&I 100 kWh-1 MWh: {mwh} MWh x 250 cicli x 0,85 x 48 EUR = {arb:,.0f} EUR/anno lordi in tutta Italia")
print(f"    noi 30% di un miglioramento del 10% su quel tetto: {arb*0.10*0.30:,.0f} EUR/anno")
