# UE7 - esoneri contributivi non usati (giro 16). Ogni dato ha la fonte nel commento.
# Cosa vendiamo e a chi: software per consulenti del lavoro/uffici paghe che trova esoneri
# contributivi spettanti e non usati e prepara il recupero sui flussi UniEmens.
# Si contano SOLO le agevolazioni a favore del datore di lavoro (non quelle per il lavoratore).

# (1) Tabella 1.16 Rapporto INPS XXV 2026 [UE7020], milioni di euro
t2024 = dict(giovani=1876.6, donne=102.4, tempo_ind=0.4, deco_sud=3748.1, sud_pmi_gi=0.0,
             over50_donne=108.4, altri_incentivi=223.7)
t2025 = dict(giovani=1699.2, donne=46.4, tempo_ind=0.4, deco_sud=343.7, sud_pmi_gi=1377.8,
             over50_donne=125.4, altri_incentivi=233.2)
tot_datore = {2024: 22677.0, 2025: 20881.3}
for anno, t in ((2024, t2024), (2025, t2025)):
    s = sum(t.values())
    print(f"(1) {anno}: esoneri 'a requisiti' per assunzione/lavoratore = {s:.1f} M EUR "
          f"su {tot_datore[anno]:.1f} M EUR di agevolazioni a favore dei datori ({100*s/tot_datore[anno]:.1f}%)")

# (2) valore medio per beneficiario 2025 [UE7020]
print(f"(2) Esonero giovani 2025: {1700e6/392e3:.0f} EUR per beneficiario/anno (1.700 M / 392 mila)")
print(f"    Decontribuzione Sud PMI 2025: {1377.8e6/1.15e6:.0f} EUR per lavoratore/anno (1.377,8 M / 1,15 mln)")

# (3) indizio del non usato
tu = 0.63   # tasso di utilizzo incentivi giovani 2025 [UE7046], platea approssimata = tutti i giovani assunti a T.I. (sovrastima)
manc = t2025['giovani'] * (1/tu - 1)
print(f"(3) Giovani: se TU=63% e i non utilizzatori valessero come gli utilizzatori (IPOTESI, tetto alto): "
      f"{manc:.0f} M EUR/anno non usati")
print(f"    Bonus Donne: {7874} assunzioni vs {35700} previste = {100*7874/35700:.1f}% [UE7046]")

# (4) scenari: quota del non usato davvero recuperabile a posteriori (IPOTESI) e fee 20% (MainStreet [UE7006])
for q in (0.05, 0.10, 0.25):
    rec = manc * q
    print(f"(4) recuperabile {int(q*100)}% (IPOTESI): {rec:.0f} M EUR/anno; fee 20% = {rec*0.20:.1f} M EUR/anno")

# (5) consulenti del lavoro [UE7026, UE7027]
iscritti = 26308; vol_medio = 123621
print(f"(5) volume d'affari totale stimato CdL = {iscritti*vol_medio/1e9:.2f} mld EUR/anno "
      f"(26.308 iscritti x 123.621 EUR; STP contate come iscritti, IPOTESI)")
for q in (0.05, 0.10, 0.25):
    print(f"    fee pool per iscritto, scenario {int(q*100)}%: {manc*q*0.20*1e6/iscritti:.0f} EUR/anno")

# (6) massimi per lavoratore, misure 2026 [UE7018, UE7035]
print(f"(6) Bonus giovani 2026 max: {500*24} EUR (24 mesi, molto svantaggiati), {500*12} EUR (12 mesi); ZES {650*24} EUR")
print(f"    Bonus donne 2026 max: {650*24} EUR; ZES {800*24} EUR")
print(f"    arretrati gen-giu 2026 per 1 giovane a 500 EUR/mese: {6*500} EUR, recuperabili solo nei flussi lug-ago-set 2026 [UE7035]")

# (7) atti che cambiano le regole, gen 2024 - giu 2026 (elenco nel file UE7 .md)
leggi = ["DL 4/2024 18/01/2024", "DL 60/2024 07/05/2024", "L 95/2024 (conversione DL 60, data non letta)", "Dec. UE C(2024)4512 25/06/2024",
         "L 207/2024 30/12/2024", "DI 03/04/2025 bonus giovani", "DL 62/2026 30/04/2026"]
inps = ["msg 2239 14/06/2024", "circ 82 17/07/2024", "msg 2844 13/08/2024", "circ 90 12/05/2025",
        "msg 3344 06/11/2025", "circ 10 03/02/2026", "circ 55 14/05/2026", "circ 56 14/05/2026",
        "circ 57 14/05/2026", "msg 1966 11/06/2026", "msg 1968 11/06/2026", "msg 1970 11/06/2026"]
n = len(leggi) + len(inps); mesi = 30  # gen 2024 .. giu 2026 compresi
print(f"(7) atti contati: {len(leggi)} normativi + {len(inps)} INPS = {n}; uno ogni {mesi/n:.1f} mesi (minimo, elenco non completo)")
