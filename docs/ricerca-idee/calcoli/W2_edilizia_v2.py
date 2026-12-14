"""W2 - idea B (pratiche edilizie), versione 2 dopo la revisione (giro 1). METODO 1 (questo file).
Righe "cosa vendiamo e a chi":
 B-progettisti: pre-controllo della pratica e ricostruzione dello stato legittimo, venduto a tecnici e reti di
   tecnici (es. servizi di verifica pre-rogito); paga il tecnico o il committente.
 B-comuni: triage delle domande di condono riattivate (solo se la legge passa); paga il Comune.
COSA SI CONTA:
 (1) quanto pesano i permessi di costruire (PdC) sul totale dei titoli: dati del Comune di Bologna 2017-2025 (W3013 r.100).
 (2) condoni: persone a tempo pieno necessarie, per ogni bozza (ore per pratica = IPOTESI, nessuna fonte).
 (3) verifiche di conformita' pre-rogito: compravendite OMI 2025 (W3026 r.311) x prezzi pubblici dei servizi
     (CRIF RES 450 EUR + IVA, W3023 r.44-45; Immodoc 99+391 = 490 EUR, W3022 r.238). Quota di compravendite che
     fa la verifica: NON VERIFICATA -> si da' il tetto (100%) e il valore per ogni 10%.
"""
# (1) peso dei PdC
bo = {"CILA": 50905, "SCIA": 25847, "PdC": 718}          # W3013 r.100, Bologna 2017-2025
tot = 77470
print(f"(1) Bologna 2017-2025: PdC = {bo['PdC']/tot*100:.2f}% dei titoli; CILA {bo['CILA']/tot*100:.1f}%; SCIA {bo['SCIA']/tot*100:.1f}%"
      f"; somma tipi = {sum(bo.values()):,} su {tot:,} (differenza {tot-sum(bo.values()):,} = altri titoli)")
# (2) condoni: per ogni bozza, finestra minima in anni dalla prima domanda all'ultima scadenza (lavoro spalmato
# perfettamente = minimo teorico di persone).
pratiche = {"stima Sole 24 Ore 3,0 M (W2021 r.55)": 3.0e6, "Sogeea 2019 4,26 M (W2021 r.53)": 4.261e6}
quota_vincolata = 0.25    # "circa un quarto delle istanze" (W3001 r.224, giornale: dato non ufficiale)
bozze = {  # (anni per le pratiche semplici, anni per le complesse) dalla prima domanda all'ultima scadenza
  "W2021 9/12: domande 30/4/27, semplici 31/10/27 (0,5 a), vincolate 30/4/28 (1 a)": (0.5, 1.0),
  "bozza MIT: termine max 31/12/2028 (W3003 r.117)": (20/12, 20/12),
  "accordo 13/12: domande per tutto il 2027, semplici 12 mesi, complesse 24 mesi (W3011 r.118; W3010)": (2.0, 3.0),
}
ore_h = (2, 8); ore_anno = 1600
for nb, (a_s, a_c) in bozze.items():
    for kp, n in pratiche.items():
        lo = n*(1-quota_vincolata)*ore_h[0]/(ore_anno*a_s) + n*quota_vincolata*ore_h[0]/(ore_anno*a_c)
        hi = n*(1-quota_vincolata)*ore_h[1]/(ore_anno*a_s) + n*quota_vincolata*ore_h[1]/(ore_anno*a_c)
        print(f"(2) {nb} | {kp}: {lo:,.0f} - {hi:,.0f} persone (se TUTTE riattivate; ogni 10% riattivato = {lo/10:,.0f}-{hi/10:,.0f})")
# (3) verifiche pre-rogito
ntn = 766757
prezzi = {"CRIF RES base, IVA esclusa": 450, "Immodoc, IVA inclusa": 490, "CRIF RES fascia 900 EUR": 900}
for k, p in prezzi.items():
    print(f"(3) {ntn:,} compravendite x {p} EUR ({k}) = {ntn*p/1e6:,.0f} M EUR/anno se tutte (tetto); ogni 10% = {ntn*p/1e7:,.1f} M")
# (3b) parte del mercato che si paga GIA' oggi (prova: CRIF RES, W3023 r.66-72: "la RTI viene sempre richiesta dal
# notaio per tutti gli immobili oggetto di compravendita in Emilia-Romagna e in Toscana" - frase del venditore).
er, tos = 68348, 51566            # NTN 2025, W3026 r.4537 e r.4548
rti = (450, 450+200)              # CRIF RES: base 450 + accesso agli atti 200 EUR (IVA esclusa), W3023
print(f"(3b) Emilia-Romagna + Toscana: {er+tos:,} compravendite x {rti[0]}-{rti[1]} EUR = "
      f"{(er+tos)*rti[0]/1e6:,.0f}-{(er+tos)*rti[1]/1e6:,.0f} M EUR/anno gia' spesi (se la frase del venditore e' vera)")
