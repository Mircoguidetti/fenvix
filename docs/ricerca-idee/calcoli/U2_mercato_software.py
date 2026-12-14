#!/usr/bin/env python3
"""U2 - Idea A, varianti a software (V1a, V2). Versione 4, dopo la revisione esterna giro 3 (rilievi M2, M3).
Versione 3: dopo il giro 2 (rilievi A3, M1, M2).

COSA VENDIAMO E A CHI (riga obbligatoria prima dei numeri):
- V1a: licenza di software (pilot a prezzo fisso, poi canone) a importatori-esportatori USA che presentano il
  drawback DA SE' (own account); il loro personale sceglie metodo e regole, il software le esegue.
- V2: software ai broker doganali, prezzo fisso per pratica di drawback.
COSA SI CONTA: soldi pagati A NOI (pratiche x prezzo, oppure clienti x canone). NON si contano i rimborsi
(sono soldi dell'importatore) ne' le commissioni dei broker (sono soldi del broker).
I rimborsi servono solo in due punti, scritti come tali: (1) tetto di quanto spendono oggi i clienti per il
servizio drawback (controllo dall'alto); (2) limite basso del drawback NON chiesto, che e' la sola fonte di
pratiche NUOVE per V1a.

DATI (file:riga):
- GAO-20-182 (via U2024:165): oltre 35.000 pratiche ACE (TFTEA) dal 24/2/2018 (U4022:113) al 23/8/2019.
- CBP, stima ufficiale del carico di lavoro (Paperwork Reduction Act), notizia del 19/1/2018:
  Form 7551 "Drawback Entry": 2.516 dichiaranti, 20,205 pratiche ciascuno, 50.836 pratiche/anno [U6015:151-165];
  notizia 2014: 6.000 dichiaranti, 120.000 pratiche/anno [U6016:93-95]. (Regime pre-TFTEA; "dichiaranti" =
  chi presenta, broker e importatori insieme: la quota di chi fa da se' NON e' nota.)
- Prezzo a pratica verificato: CargoWise 9,95 $ per "Formal Procedure" (import, FTZ, drawback) [U4016:217-224].
  Altri prezzi (100 $, 1.000 $) sono IPOTESI.
- Licenze: 25.000-150.000+ $/anno "depending on transaction volume" [U4026:107, pagina di un venditore].
- Chiesto 2018: 1.250.507.327 $ [U4022:139]. GAO: 35.000 pratiche per circa 2 mld $ [U2024:165].
- Commissioni dei broker sul drawback: 10-30% [U2019; U2033:77; U4026:107 dice 15-30%].
- Tetto ufficiale: tutti i rimborsi doganali FY2025 7.491.734.828,79 $ [J3044, J3-dati/fy.csv].
- Riesportazioni Census: 2025 420.840 M$, 2023 329.063 M$ [U4023:2315]; oro non monetario esportato 2025
  51.688 M$ [U4023:2312]; importazioni 2025 3.414.511 M$ [U4023:376].
- Zone franche (FTZ) 2023: esportazioni 148,8 mld $ [U6008:151-152, 388; colonne 2019-2023 a U6008:368].
- Depositi doganali (bonded warehouses): NESSUN dato trovato -> restano dentro k.
- Basi dazi senza IEEPA: 105 (con 232) e 75,5 mld $ (senza 232) [U2032:81, 97, 120].
- (Versione 4) CBP, regola finale "Modernized Drawback", 2/8/2018, analisi per le piccole imprese [RM003]:
  9.919 richiedenti unici previsti nel 2018, di cui 4.129 su carta [RM003:3359-3360]; il 5% dei richiedenti
  elettronici "anticipated to modify their ACE drawback systems" = 290 (IPOTESI CBP, non conteggio)
  [RM003:3327-3329, 3352-3362]; costo per loro: 90.000 $ una volta = 9.000 $/anno sui 10 anni [RM003:3332-3334];
  gli altri 5.500 "acquire add-on drawback software" a 1.500 $ una volta [RM003:3339-3341].
  Lettura mia (non verificata): i 290 sono i richiedenti con un proprio sistema di invio in ACE, cioe' il gruppo
  piu' vicino ai clienti di V1a.
- Riga V1a (versione 4): si contano SOLO i richiedenti che presentano da se' con un proprio sistema. NON si
  contano: i 2.516 dichiaranti PRA (comprendono i broker), i 9.919 richiedenti (in gran parte usano un broker).
"""

GAO_PRATICHE, GAO_GIORNI = 35_000, 545          # 24/2/2018 -> 23/8/2019
CBP18_DICH, CBP18_PRAT = 2_516, 50_836
CBP14_DICH, CBP14_PRAT = 6_000, 120_000
PREZZO_VERIF = 9.95
PREZZI_IPOT = (100.0, 1_000.0)
LIC = (25_000, 150_000)
CHIESTO18 = 1.250507327e9
GAO_DOLLARI = 2.0e9
FEE = (0.10, 0.30)
TETTO = 7.49173482879            # mld $
REEXP25, REEXP23 = 420.840, 329.063
ORO25 = 51.688
FTZ_EXP23 = 148.8
IMP25 = 3414.511
BASI = {"con 232": 105.0, "senza 232": 75.5}
DAZI18, NC_SPEC = 41.3, (3.0, 4.0)


def pratiche():
    print("== 1. Pratiche di drawback all'anno, due modi indipendenti ==")
    a = GAO_PRATICHE / GAO_GIORNI * 365
    print(f"  Modo 1 (GAO, conteggio ACE 2018-19): {GAO_PRATICHE} / {GAO_GIORNI} giorni x 365 = {a:,.0f} pratiche/anno")
    print(f"  Modo 2 (CBP, stima ufficiale 2018): {CBP18_DICH} dichiaranti x 20,205 = {CBP18_PRAT:,} pratiche/anno "
          f"(nel 2014: {CBP14_PRAT:,} da {CBP14_DICH:,} dichiaranti)")
    usd = GAO_DOLLARI / GAO_GIORNI * 365
    print(f"  Il Modo 1 e' un CONTEGGIO: vale {usd/1e9:.2f} mld$/anno = {usd/CHIESTO18:.0%} del chiesto 2018; quindi copre")
    print("  circa tutto il drawback (tolto 'basso perche' valeva il vecchio regime': non provato, rilievo M2).")
    print(f"  Il Modo 2 e' una STIMA del carico di lavoro: {CBP18_PRAT/a:.2f} volte il Modo 1, differenza NON spiegata.")
    print("  Uso il Modo 1 come valore basso e il Modo 2 come alto; l'indipendenza e' tra fonti (GAO contro CBP).")
    return a, float(CBP18_PRAT)


def mercato_v2(lo, hi):
    print("\n== 2. V2: software ai broker a prezzo fisso per pratica (pratiche x prezzo) ==")
    print(f"  LIMITE BASSO CHE REGGE: {lo:,.0f} pratiche x {PREZZO_VERIF} $ (unico prezzo verificato) = "
          f"{lo*PREZZO_VERIF/1e6:.2f} M$/anno")
    print(f"  Con il Modo 2: {hi:,.0f} x {PREZZO_VERIF} $ = {hi*PREZZO_VERIF/1e6:.2f} M$/anno")
    for p in PREZZI_IPOT:
        print(f"  IPOTESI prezzo {p:,.0f} $: {lo*p/1e6:5.2f} - {hi*p/1e6:5.2f} M$/anno")
    return lo * PREZZO_VERIF, hi * PREZZI_IPOT[-1]


RICH18, CARTA18, QUOTA_SIST = 9_919, 4_129, 0.05     # RM003:3359-3362
COSTO_SIST, ANNI = 90_000, 10                         # RM003:3333-3334


def mercato_v1a():
    print("\n== 3. V1a: licenza all'importatore che fa da se' (clienti x canone) ==")
    print("  Riga: licenza di software di drawback a importatori-esportatori USA che presentano da se' con un")
    print("  proprio sistema. Buttati: 2.516 dichiaranti PRA (con i broker) e 9.919 richiedenti (molti con broker, quota non nota).")
    elet = RICH18 - CARTA18
    n = round(elet * QUOTA_SIST)
    print(f"  Clienti possibili, IPOTESI CBP 2018: ({RICH18:,} - {CARTA18:,}) x {QUOTA_SIST:.0%} = {n} richiedenti con un")
    print("  sistema ACE proprio (non e' un conteggio; nessuna seconda fonte trovata sul numero).")
    print(f"  Prezzo del venditore 25-150 k$/anno ('+', 'Mid-market platforms run lower', U4026:107): "
          f"{n*LIC[0]/1e6:.2f}-{n*LIC[1]/1e6:.2f} M$/anno se TUTTI comprassero")
    c = COSTO_SIST / ANNI
    print(f"  Prezzo da altra fonte (CBP: costo per adeguare un sistema proprio {COSTO_SIST:,} $ una volta = "
          f"{c:,.0f} $/anno): {n*c/1e6:.2f} M$/anno se TUTTI comprassero")
    print(f"  Le due letture differiscono di {LIC[0]/c:.1f}-{LIC[1]/c:.1f} volte: il mercato V1a e' tra pochi M$ e "
          "qualche decina di M$/anno al massimo; quota che comprerebbe da noi: NON nota.")
    print(f"  Esempio (non stima): 10 clienti x 25-150 k$ = {10*LIC[0]/1e6:.2f}-{10*LIC[1]/1e6:.2f} M$/anno")
    print(f"  Cliente singolo con recupero 150 k$/anno: costo CBP {c:,.0f} $/anno = {c/150_000:.1%} del recupero; "
          f"canone 25 k$ = {25_000/150_000:.1%}")
    return n


def controllo_soldi(lo_v2, hi_v2):
    print("\n== 4. Controllo dall'alto (modo indipendente: dai soldi, non dalle pratiche) ==")
    for nome, n in (("GAO", GAO_PRATICHE), ("CBP 2018", CBP18_PRAT)):
        dol = GAO_DOLLARI if nome == "GAO" else CHIESTO18
        m = dol / n
        print(f"  Pratica media ({nome}): {dol/1e9:.2f} mld$ / {n:,} = {m:,.0f} $; compenso del broker 10-30% = "
              f"{m*FEE[0]:,.0f}-{m*FEE[1]:,.0f} $ a pratica; 9,95 $ = {PREZZO_VERIF/(m*FEE[1]):.2%}-"
              f"{PREZZO_VERIF/(m*FEE[0]):.2%} del compenso")
    s18 = (CHIESTO18 * FEE[0] / 1e6, CHIESTO18 * FEE[1] / 1e6)
    st = (TETTO * 1e3 * FEE[0], TETTO * 1e3 * FEE[1])
    print(f"  Spesa dei clienti per il servizio drawback: 2018 {s18[0]:.0f}-{s18[1]:.0f} M$/anno; "
          f"tetto FY2025 (tutti i rimborsi 7,49 mld$) {st[0]:.0f}-{st[1]:.0f} M$/anno")
    print(f"  Il mercato V2 calcolato sopra ({lo_v2/1e6:.2f}-{hi_v2/1e6:.1f} M$) sta sotto la spesa 2018: "
          f"{'OK' if hi_v2/1e6 < s18[0] else 'NO'}")


def non_chiesto():
    print("\n== 5. Drawback NON chiesto (solo come fonte di pratiche NUOVE per V1a; NON e' il nostro mercato) ==")
    ftz25 = FTZ_EXP23 * REEXP25 / REEXP23
    print(f"  Zone franche: esportazioni 2023 {FTZ_EXP23} mld$ su riesportazioni 2023 {REEXP23:.1f} "
          f"({FTZ_EXP23/REEXP23:.1%}); scalate al 2025: {ftz25:.1f} mld$ (tutte tolte: piu' di quanto serve,")
    print("  perche' il 68% degli ingressi in FTZ e' merce nazionale [U6008:140] -> va bene per un limite BASSO).")
    netto = REEXP25 - ftz25 - ORO25
    print(f"  Riesportazioni con dazi possibili: {REEXP25:.1f} - {ftz25:.1f} (FTZ) - {ORO25:.1f} (oro, tutto) = {netto:.1f} mld$")
    print("  Depositi doganali: nessun dato -> k (quota che ha pagato dazi) 0,5-1, IPOTESI.")
    out = {}
    for nome, b in BASI.items():
        t = b / IMP25
        m1 = (b * NC_SPEC[0] / DAZI18, b * NC_SPEC[1] / DAZI18)
        ch18 = b * CHIESTO18 / 1e9 / DAZI18
        m2_alto = REEXP25 * t * 0.99 - ch18                    # come versione 2, k=1
        m2_basso = [netto * t * 0.99 * k - TETTO for k in (0.5, 1.0)]
        pareggio = TETTO / (netto * t * 0.99)
        lo2 = max(0.0, min(m2_basso))
        comune = (max(m1[0], lo2), min(m1[1], m2_alto))
        out[nome] = (m1, lo2, m2_alto, comune)
        print(f"  {nome}: aliquota {t:.2%}; M1 (specialisti) {m1[0]:.2f}-{m1[1]:.2f}; "
              f"M2 basso (FTZ e oro tolti, tetto 7,49 come chiesto) k=0,5 {m2_basso[0]:+.2f}, k=1 {m2_basso[1]:+.2f} "
              f"-> limite basso {lo2:.2f}; M2 alto {m2_alto:.2f}; k di pareggio {pareggio:.2f}")
        print(f"     parte comune M1 e M2: {comune[0]:.2f}-{comune[1]:.2f} mld$ (il minimo viene SOLO da M1, stima "
              f"di specialisti); limite basso con soli dati ufficiali: {lo2:.2f}")
    return out


if __name__ == "__main__":
    lo, hi = pratiche()
    a, b = mercato_v2(lo, hi)
    mercato_v1a()
    controllo_soldi(a, b)
    non_chiesto()
