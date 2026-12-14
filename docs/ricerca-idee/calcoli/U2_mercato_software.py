#!/usr/bin/env python3
"""U2 - Idea A, varianti a software (V1a, V2). Versione 3, dopo la revisione esterna giro 2 (rilievi A3, M1, M2).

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
    print("  Il Modo 1 conta solo le pratiche TFTEA in ACE nel periodo di passaggio (il vecchio regime era ancora")
    print("  ammesso fino al 23/2/2019, U4022:99): e' basso. Uso il Modo 1 come limite basso, il Modo 2 come alto.")
    return a, float(CBP18_PRAT)


def mercato_v2(lo, hi):
    print("\n== 2. V2: software ai broker a prezzo fisso per pratica (pratiche x prezzo) ==")
    print(f"  LIMITE BASSO CHE REGGE: {lo:,.0f} pratiche x {PREZZO_VERIF} $ (unico prezzo verificato) = "
          f"{lo*PREZZO_VERIF/1e6:.2f} M$/anno")
    print(f"  Con il Modo 2: {hi:,.0f} x {PREZZO_VERIF} $ = {hi*PREZZO_VERIF/1e6:.2f} M$/anno")
    for p in PREZZI_IPOT:
        print(f"  IPOTESI prezzo {p:,.0f} $: {lo*p/1e6:5.2f} - {hi*p/1e6:5.2f} M$/anno")
    return lo * PREZZO_VERIF, hi * PREZZI_IPOT[-1]


def mercato_v1a():
    print("\n== 3. V1a: licenza all'importatore che fa da se' (clienti x canone) ==")
    print("  Numero di importatori che presentano il drawback da se': NON trovato. Tetto: tutti i dichiaranti CBP 2018.")
    print(f"  Tetto (tutti i {CBP18_DICH:,} dichiaranti, compresi i broker): {CBP18_DICH*LIC[0]/1e6:.0f}-"
          f"{CBP18_DICH*LIC[1]/1e6:.0f} M$/anno (irrealistico: e' solo un tetto)")
    for n in (10, 50):
        print(f"  Esempio {n} clienti: {n*LIC[0]/1e6:.2f}-{n*LIC[1]/1e6:.2f} M$/anno")
    print("  Limite basso che regge: non determinabile (nessun dato sui dichiaranti in proprio).")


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
