#!/usr/bin/env python3
"""U1 - risposta alla revisione (rilievo U1-1), METODO A: formula con soli numeri letti nelle fonti.
(Il metodo B e' una simulazione su profili veri: U1_gto_fee_sim.py. NB revisione giro 2 (G2-1): A e B sono due
modi di CALCOLO con la STESSA ipotesi sul parametro che decide (delta = phi, quota di picco tolta dal
coordinamento): non sono indipendenti su quel parametro. Fee in funzione di phi: U1_gto_fee_giro2.py.)

COSA SI CONTA (una riga): software di coordinamento per un gruppo GTO olandese (lo compra il
groepsgemachtigde); si conta SOLO il valore che dipende dal coordinamento, cioe' i kW di picco di
gruppo tolti OLTRE la diversita' naturale. La diversita' naturale (picco di gruppo < somma dei picchi)
non si conta nella fee: la ottiene il gruppo con il GTO e un EMS qualsiasi [R5001 r.5646-5654].

Due usi possibili dei kW tolti dal coordinamento (o l'uno o l'altro, NON sommati):
 (1) tariffa: kWcontract 2,29 + kWmax 3,57 EUR/kW/mese, Liander MS 2026 [U1022 r.116-125] = 70,32
     EUR/kW/anno; risparmio leggibile in fattura.
 (2) crescita: i kW tolti restano sotto il Groeps-GTV e li usa un'azienda che cresce o entra, senza
     chiedere capacita' nuova. Prezzo di 1 kW cosi':
     - prezzo pagato dai gestori per 1 kW di flessibilita' (2 ore): 60 EUR/kW/anno [U5007 r.29];
     - costo dell'alternativa per chi e' in lista: Liander FlexPlus, 300 kW in piu' chiedono una
       batteria da 600 kW / 2,4 MWh = 8 kWh per kW [U5008 r.29]; costo batteria 2,5-4,0 M EUR per
       2 MW / 8 MWh = 312-500 EUR/kWh, O&M 2,5%/anno, vita 10 anni [U5006 r.2439-2440] ->
       annuo = investimento x (1/10 + 0,025); con sussidio fino al 40% [U5008 r.34] il minimo scende.
       NB: lordo; non toglie il canone mensile che Liander paga per la meta' ceduta (non pubblico).

DATI:
- rapporto naturale r_nat = picco gruppo / somma picchi: 0,826 (= 1/1,21, "gelijktijdigheid" dei
  gestori [U1033 r.269; R5001 r.1977]; dati giudicati NON rappresentativi dall'ACM: un solo gestore, dati
  d'esempio [R5001 r.5670-5674]); 0,95 Bergeijk "nauwelijks lager" [R5011 r.303], detto da chi contestava
  la richiesta Enexis di cedere il 30-34% (parte interessata).
- delta = quanto il coordinamento abbassa il picco del gruppo: IPOTESI, non misurata su un gruppo.
  Valori di prova 5,2% e 7,1% presi da U5020 r.42-43, che pero' misurano ALTRO (corretto giro 2, G2-1):
  7,1% = calo del carico nei momenti di picco della RETE dei clienti TenneT in alta tensione con tariffe
  orarie; 5,2% = "fino a" 5,2% di domanda spostata, atteso dai gestori dal 2028. Non sono il calo del picco
  proprio di un gruppo di PMI. 15,3% = obiettivo di U1 (da 0,826 a 0,70), caso alto non verificato.
- hub: 7,9 aziende per iniziativa (3.800/480 [U1028 r.76-77]); 200 kW medi = IPOTESI (da un esempio,
  "Stel dat de groep ... 2,8 MW contracteert", 14 allacci [R5011 r.300, r.311]) o 400 kW (ipotesi U1);
  20 x 400 (caso alto). 500 hub = obiettivo 2030 [U1028 r.80]; solo "ruim de helft" punta al GTO [U1028 r.77].
- fee 25% (ipotesi U1).
"""
KW_ANNO = (2.29 + 3.57) * 12          # 70,32 EUR/kW/anno [U1022]
FEE, HUB = 0.25, 500
R_NAT = (0.826, 0.95)
DELTA = (0.052, 0.071, 0.153)
FLEX_GESTORE = 60.0                     # EUR/kW/anno [U5007]
BATT = [(c, 8 * c * (0.1 + 0.025)) for c in (312.5, 500.0)]   # EUR/kWh -> EUR/kW/anno [U5006, U5008]
BATT_SUSS = 8 * 312.5 * 0.6 * 0.125    # con 40% di sussidio [U5008 r.34]
HUBS = (("7,9 x 200 kW (medio fonti)", 7.9 * 200), ("7,9 x 400 kW", 7.9 * 400), ("20 x 400 kW (alto)", 20 * 400))

print(f"costo kW per kW/anno = {KW_ANNO:.2f} EUR")
print(f"1 kW di crescita vale: gestore {FLEX_GESTORE:.0f}; batteria evitata "
      f"{BATT[0][1]:.0f}-{BATT[1][1]:.0f} (con 40% sussidio min {BATT_SUSS:.0f}) EUR/kW/anno")
for nome, S in HUBS:
    print(f"\n== {nome}: somma picchi {S:,.0f} kW")
    for rn in R_NAT:
        nat = S * (1 - rn) * KW_ANNO
        print(f"  r_nat={rn}: risparmio naturale (GTO + EMS qualsiasi, NON nella fee) {nat:9,.0f} EUR/anno")
        for d in DELTA:
            kw = S * rn * d                       # kW tolti dal coordinamento
            tar = kw * KW_ANNO
            g_lo, g_hi = kw * FLEX_GESTORE, kw * BATT[1][1]
            print(f"    delta {d:5.1%}: {kw:5.0f} kW | (1) tariffa {tar:7,.0f} -> fee {FEE*tar:6,.0f}/hub,"
                  f" x{HUB} = {FEE*tar*HUB:10,.0f} | (2) crescita {g_lo:7,.0f}-{g_hi:8,.0f} -> fee x{HUB} ="
                  f" {FEE*g_lo*HUB:10,.0f}-{FEE*g_hi*HUB:11,.0f}")

# Confronto di prezzo (non e' valore): quanto costa un EMS di hub secondo la stima CE Delft per RVO.
# CE Delft: hub + groeps-TO 10-20 EUR/MWh; + energiesturing 20-60 EUR/MWh [U5006 r.2024-2025];
# hub di riferimento con 3000 ore a pieno carico [U5006 r.1898-1904]. Stima di costo, NON listino.
print("\n== Costo stimato da CE Delft (non e' un prezzo di listino), 3000 ore a pieno carico")
for nome, S in HUBS:
    mwh = S * 3000 / 1000
    print(f"  {nome}: {mwh:,.0f} MWh/anno; hub+GTO {10*mwh:,.0f}-{20*mwh:,.0f}; con sturing "
          f"{20*mwh:,.0f}-{60*mwh:,.0f}; solo la parte sturing {10*mwh:,.0f}-{40*mwh:,.0f} EUR/anno")
