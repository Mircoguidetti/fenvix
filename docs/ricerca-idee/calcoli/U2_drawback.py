#!/usr/bin/env python3
"""U2 - Idea A: recupero dazi (duty drawback) per importatori USA medi.
Versione 2 (dopo la revisione esterna giro 1, rilievi R6, R7, R8, R12).

COSA VENDIAMO E A CHI (riga obbligatoria prima dei numeri): software che abbina importazioni ed
esportazioni e calcola il drawback, per importatori-esportatori USA (o per i broker che li servono).
Ogni numero fuori da questa riga non si conta.

COSA SI CONTA: dazi doganali USA rimborsabili con il drawback che oggi NON vengono chiesti, all'anno.
NON si contano: rimborsi IEEPA (annullati e rimborsati a parte, CAPE), dazi AD/CVD.
Section 232: drawback quasi chiuso dal 6/4/2026 (solo via manufacturing per merci di paesi partner,
[U2033:205]) -> mostro sempre DUE casi: con e senza la 232 nella base.

DATI (fonte: file e riga):
- Dazi FY2025 195 mld$ [U2032:81]; di cui ~90 mld$ IEEPA [U2032:97];
  Section 232 = "over a quarter" dell'aumento di 118 mld$ [U2032:120] -> almeno 29,5 mld$.
- Dazi netti FY2018 41,3 mld$ [U2034:87] (uguale al dato Tesoro J3044: 41,30).
- UFFICIALE: drawback chiesto nel 2018 = 1.250.507.327 $; media 2011-2018 = 896 M$/anno
  [U4022:131-142, DHS OIG-20-07, dati CBP]. Sostituisce il "~1 mld$" di stampa [U2024:156] (R7).
- Stima di SPECIALISTI (non ufficiale): 3-4 mld$/anno non chiesti (2018-2020) [U2024:156].
- UFFICIALE: riesportazioni USA 2025 (merce estera riesportata) 420.840 M$ [U4023:2315, Census];
  importazioni di beni 2025, base Census, 3.414.511 M$ [U4023:376].
- UFFICIALE: tutti i rimborsi doganali FY2025 = 7,49 mld$ (drawback + ogni altro rimborso) [J3044,
  Tesoro MTS Tab. 4, file J3-dati/fy.csv della scheda J3].
"""

DAZI_FY25 = 195.0
IEEPA_FY25 = 90.0
S232_FY25 = 118.0 / 4          # "over a quarter" di 118 -> minimo 29,5
DAZI_18 = 41.3
CHIESTO_18_UFF = 1.250507327   # OIG/CBP, anno solare 2018
NC_SPEC = (3.0, 4.0)           # specialisti
REEXP_25 = 420.840
IMP_25 = 3414.511
RIMBORSI_TUTTI_FY25 = 7.491734828

BASI = {"con 232 (195-90)": DAZI_FY25 - IEEPA_FY25,
        "senza 232 (195-90-29,5)": DAZI_FY25 - IEEPA_FY25 - S232_FY25}


def metodo1():
    print("== Metodo 1: stima di SPECIALISTI 2018-2020 (3-4 mld$ non chiesti su 41,3) scalata sulla base di oggi ==")
    print("   (NON conferma i numeri dei venditori: usa una stima di specialisti, non un dato ufficiale)")
    out = {}
    for nome, b in BASI.items():
        lo, hi = (b * x / DAZI_18 for x in NC_SPEC)
        out[nome] = (lo, hi)
        print(f"  base {nome:26s} {b:6.1f} mld$ -> non chiesto {lo:4.1f}-{hi:4.1f} mld$/anno")
    return out


def metodo2():
    print("== Metodo 2 (indipendente: altra base dati): rimborsabile sulle RIESPORTAZIONI (Census)")
    print("   meno il CHIESTO (OIG/CBP), invece della stima degli specialisti ==")
    print("   Copre solo il drawback 'merce non usata riesportata'; NON copre manifattura e sostituzione")
    print("   (quindi tende a sottostimare); k = quota delle riesportazioni che ha pagato dazi all'aliquota")
    print("   media (IPOTESI: 0,5 o 1; zone franche, depositi, merce esente la abbassano: non verificato).")
    out = {}
    for nome, b in BASI.items():
        t = b / IMP_25
        chiesto = b * CHIESTO_18_UFF / DAZI_18
        for k in (0.5, 1.0):
            pot = REEXP_25 * t * 0.99 * k
            nc = pot - chiesto
            out[(nome, k)] = nc
            print(f"  {nome:26s} aliquota media {t:5.2%} k={k:.1f}: rimborsabile {pot:5.2f}, "
                  f"chiesto (quota uff. 2018 {CHIESTO_18_UFF/DAZI_18:.2%}) {chiesto:4.2f} -> non chiesto {nc:5.2f} mld$")
    print(f"  Controllo: tutti i rimborsi doganali FY2025 = {RIMBORSI_TUTTI_FY25:.2f} mld$ [J3044] = tetto massimo del drawback")
    print(f"  pagato nel FY2025; con il tetto come 'chiesto', il non chiesto (con 232, k=1) scende a "
          f"{REEXP_25*(BASI['con 232 (195-90)']/IMP_25)*0.99 - RIMBORSI_TUTTI_FY25:5.2f} mld$.")
    return out


def commissioni(m1, m2):
    print("== Commissioni possibili nel mercato (10-30%), solo per dimensione: per NOI la % nella forma")
    print("   'prepariamo noi + broker firma' e' vietata (R2, 19 CFR 111.36(b), HQ 113715 in H097816) ==")
    for nome in BASI:
        vals = [*m1[nome], m2[(nome, 0.5)], m2[(nome, 1.0)]]
        lo, hi = min(vals), max(vals)
        print(f"  {nome:26s} non chiesto {lo:4.1f}-{hi:4.1f} mld$ -> commissioni 10-30%: {lo*0.10:4.2f}-{hi*0.30:4.2f} mld$/anno")


def fondatore():
    print("== Cliente singolo (solo aritmetica; il NUMERO di clienti possibili nella fascia 50-500 k$ NON e' noto) ==")
    for rec in (50_000, 150_000, 500_000):
        print(f"  recupero {rec:>8,}$/anno: 20% = {rec*0.20:>8,.0f}$ (vietato per noi nella forma scritta); "
              f"canone fisso esempio 10 k$ = {10_000/rec:5.1%} del recupero")


if __name__ == "__main__":
    a = metodo1(); print(); b = metodo2(); print(); commissioni(a, b); print(); fondatore()
