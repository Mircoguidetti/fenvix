"""W2 - risposta alla revisione giro 2. METODO 1 (Python): numeri scritti a mano, letti dalle fonti.
Il METODO 2 (W2_giro2.awk) usa altre fonti o legge i numeri direttamente dal file della fonte.

Righe "cosa vendiamo e a chi":
 B-progettisti: agente che ricostruisce lo stato legittimo e prepara la RTI, venduto a tecnici e reti di tecnici
   che fanno RTI / verifiche di conformita' prima del rogito. Qui si conta la SPESA PER IL SERVIZIO RTI (tetto del
   lavoro su cui il tecnico userebbe il nostro agente), NON la spesa per un software.
 A (MDR): pre-verifica del fascicolo tecnico per fabbricanti PMI; si contano le valutazioni NB nuove all'anno.

COSA SI CONTA:
 (a) Bologna 2018: accessi agli atti per titolo edilizio (CILA+SCIA+PdC), W3015 r.81, r.90-111.
 (b) RTI: spesa in Emilia-Romagna + Toscana (NTN 2025, W3026 r.4537, r.4548) e pavimento "provincia di Bologna"
     (dove i notai chiedono la relazione per tutti gli atti dal 1/9/2017, RJ003 r.43-45): NTN comune 6.089
     (W3026 r.4903) + resto provincia 9.728 (W3026 r.5759). Prezzi delle RETI, IVA esclusa: Immodoc 490 IVA
     inclusa (W3022 r.38-39) -> 490/1,22; CRIF RES RTI 450+200 (W3023 r.44-45, r.82-86).
     Quota reale di compravendite con RTI fuori dalla provincia di Bologna: NON verificata -> tetto.
 (c) Indagine dei geometri (Cassa geometri, "Valore Geometra 2026", RP001 r.140, r.169): 1,29 M pratiche/anno,
     53% con difficolta' sullo stato legittimo, 132.000 bloccate.
 (d) MDR: finestra di 12 mesi DOPO tutte e due le scadenze del Reg. 2023/607 (domanda 26/5/2024, accordo
     26/9/2024): S#12 (31/10/2024) -> S#18 (31/10/2025). Tre serie W2005: domande, accordi scritti,
     certificati nuovi (QMS + prodotto). Spesa al listino 7.140-45.600 EUR (W2031, W2032).
 (e) MDR: prezzo ridotto TEF 2.300 EUR (W3032 r.119), pieno 23.000, esperimento Johner 4.900 (W2016) sulla finestra (d).
 (f) Condono 1985 Bologna: 56.000 domande, 90% chiuse entro il 1998 (W3013 r.85). Domande fino al 31/3/1986
     senza maggiorazione e fino al 30/6/1987 con maggiorazione (DL 264/1987 art.1, RP024 r.20-25):
     anni da 11,5 (30/6/1987 -> 31/12/1998) a 13 (1/1/1986 -> 31/12/1998).
 (g) Condoni 2027: persone a tempo pieno, finestre contate TUTTE dallo stesso inizio (1/1/2027 = entrata in vigore
     della legge di bilancio: IPOTESI) fino all'ultima scadenza di ogni bozza. Ore per pratica 2-8 = IPOTESI.
"""
# (a)
acc = 15919
cila, scia, pdc = 4526, 2538, 95
print(f"(a) Bologna 2018: titoli = {cila+scia+pdc:,}; accessi agli atti per titolo = {acc/(cila+scia+pdc):.2f}")

# (b)
er, tos = 68348, 51566
bo_prov = 6089 + 9728
prezzi_reti = {"Immodoc, netto IVA": 490/1.22, "CRIF RES RTI 450+200": 650}
for k, p in prezzi_reti.items():
    print(f"(b) {k} = {p:,.0f} EUR: ER+Toscana {er+tos:,} x p = {(er+tos)*p/1e6:,.1f} M EUR/anno (tetto); "
          f"provincia di Bologna {bo_prov:,} x p = {bo_prov*p/1e6:,.1f} M EUR/anno (pavimento)")

# (c)
tot_g, quota, blocc = 1.29e6, 0.53, 132000
print(f"(c) geometri: {tot_g*quota:,.0f} pratiche/anno con difficolta' sullo stato legittimo (la fonte dice 686.000 circa); "
      f"bloccate {blocc/tot_g*100:.1f}% delle pratiche")

# (d) valori letti in W2005 (ordine S#19..S#1; S#12 = 8o valore, S#18 = 2o valore)
dom = {"S12": 28512, "S18": 31863}
acc_s = {"S12": 17729, "S18": 21426}
qms = {"S12": 4015, "S18": 7069}
prod = {"S12": 2317, "S18": 3493}
serie = {"domande (nuove + modifiche)": dom["S18"]-dom["S12"],
         "accordi scritti": acc_s["S18"]-acc_s["S12"],
         "certificati nuovi QMS+prodotto": (qms["S18"]-qms["S12"]) + (prod["S18"]-prod["S12"])}
lo, hi = 7140, 45600
for k, n in serie.items():
    print(f"(d) 31/10/2024-31/10/2025, {k}: {n:,} -> spesa {n*lo/1e6:,.1f}-{n*hi/1e6:,.1f} M EUR/anno")
nmin, nmax = min(serie.values()), max(serie.values())
print(f"(d) intervallo delle tre serie: {nmin:,}-{nmax:,} valutazioni/anno -> {nmin*lo/1e6:,.1f}-{nmax*hi/1e6:,.1f} M EUR/anno; "
      f"rapporto max/min = {nmax/nmin:.2f}")
# (e)
print(f"(e) TEF a prezzo ridotto 2.300 EUR: {nmin*2300/1e6:.1f}-{nmax*2300/1e6:.1f} M EUR/anno; "
      f"a prezzo pieno 23.000 EUR: {nmin*23000/1e6:.1f}-{nmax*23000/1e6:.1f} M EUR/anno; "
      f"esperimento Johner 4.900 EUR: {nmin*4900/1e6:.1f}-{nmax*4900/1e6:.1f} M EUR/anno")
# (f)
for anni in (11.5, 12.75, 13):
    v = 56000*0.9/anni
    print(f"(f) {anni} anni: {v:,.0f} domande/anno; 1,0 M/anno = {1e6/v:.0f} volte; 1,42 M/anno = {1420333/v:.0f} volte")
# (g) anni dall'1/1/2027 all'ultima scadenza (semplici, complesse)
bozze = {"bozza 9/12 (semplici 31/10/2027, vincolate 30/4/2028)": (10/12, 16/12),
         "bozza MIT (tutte entro 31/12/2028)": (2.0, 2.0),
         "accordo 13/12 (domande nel 2027; +12 mesi semplici, +24 complesse)": (2.0, 3.0)}
for nb, (a_s, a_c) in bozze.items():
    for n in (3.0e6, 4.261e6):
        r = [n*0.75*h/(1600*a_s) + n*0.25*h/(1600*a_c) for h in (2, 8)]
        print(f"(g) {nb}, {n/1e6:.2f} M pratiche: {r[0]:,.0f}-{r[1]:,.0f} persone a tempo pieno (se tutte riattivate)")
