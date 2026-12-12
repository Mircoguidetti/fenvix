"""Tetto di mercato per Fenvix (idea agenti), 12 dicembre 2026.

Cosa vendiamo e a chi (una riga): un componente software che libera la RAM delle sandbox
degli agenti AI mentre l'agente aspetta il modello, venduto a chi possiede o paga a consumo
quella RAM (piattaforme di sandbox, app builder e agenti che ospitano in proprio).

Cosa si conta: quanti dollari all'anno potremmo incassare con il modello "pilot, poi
percentuale del risparmio verificato" se TUTTE le piattaforme di sandbox gestite con ricavi
pubblici ci comprassero (quota 100%). Non si contano: token dei modelli, GPU, sandbox nel
browser (Bolt), "sandboxing" di cybersicurezza.

Due metodi indipendenti:
  M1 dall'alto: ricavi delle piattaforme -> costo dei server -> parte legata alla RAM.
  M2 dal basso: sandbox avviate al giorno (E2B) -> GiB-ore -> costo server per GiB-ora.
Lo stesso conto (scenario centrale) è rifatto in awk in tetto_mercato.awk.

Fonti dei numeri: docs/mercato/ricerca/*.md (etichette [docs]/[vendor claim]/[press]/[paper]).
"""

SCENARI = ("basso", "centrale", "alto")

# ---- Ingressi comuni ----
# Quota del tempo in cui la sandbox aspetta il modello. Ambar (arXiv 2611.35212): 72% e 81%
# [paper]. "basso" = 50% perché parte delle attese è già coperta da pause di piattaforma.
ATTESA = {"basso": 0.50, "centrale": 0.72, "alto": 0.81}
# Parte della RAM che liberiamo IN PIU' durante l'attesa. Non misurata in sandbox vere
# (è la prova 1). Riferimenti: DSec -21,2% [paper]; nostra prova giocattolo -78,5% [misurato];
# Ambar: processi del task 2,5-6% della RAM del container [paper].
LIBERABILE = {"basso": 0.20, "centrale": 0.40, "alto": 0.60}
# Percentuale del risparmio che incassiamo. Cast AI ~15-20% [docs Cast AI].
COMMISSIONE = {"basso": 0.15, "centrale": 0.175, "alto": 0.20}

# ---- M1: dall'alto ----
# Ricavi annui delle sandbox gestite: Modal 300 M$ [vendor claim] + E2B 120 M$ [vendor/press];
# "alto" aggiunge Daytona ~100 M$ [terzi, arr.club].
RICAVI = {"basso": 420e6, "centrale": 420e6, "alto": 520e6}
# Costo dei server sul ricavo = 1 - margine lordo. Margini stimati 30-60% [terzi].
COSTO_SU_RICAVO = {"basso": 0.40, "centrale": 0.55, "alto": 0.70}
# Parte del costo server che scala con la RAM (la RAM è il collo di bottiglia: Ambar, CPU
# idle >90%). Ipotesi nostra [stima].
QUOTA_RAM = {"basso": 0.50, "centrale": 0.75, "alto": 1.00}

# ---- M2: dal basso ----
# Sandbox E2B avviate al giorno: 1 miliardo tra ottobre e novembre 2026 => ~33 M/giorno
# [calcolo da vendor claim]. "basso" usa il ritmo giugno-ottobre (~8 M/giorno).
AVVII_GIORNO_E2B = {"basso": 8.3e6, "centrale": 33e6, "alto": 33e6}
# Vita media di una sandbox (minuti): RapidNative media ~10 [vendor]; DSec mediana 15-17 [paper].
VITA_MIN = {"basso": 5, "centrale": 10, "alto": 17}
# GiB per sandbox: E2B base 0,5 GiB [docs]; Ambar mediana 0,4-0,6 GB [paper]; Vercel 4 GB [docs].
GIB = {"basso": 0.5, "centrale": 1.0, "alto": 2.0}
# Costo server per GiB-ora quando la RAM è il collo di bottiglia: server intero / sua RAM.
# Hetzner AX162 614 EUR/mese, 128 GB [docs] -> ~0,0078 $/GB-h (cambio 1,18 non verificato).
# "basso" = solo la RAM (upgrade Hetzner 0,0032 $/GiB-h [docs]).
COSTO_GIBH = {"basso": 0.0032, "centrale": 0.0078, "alto": 0.0097}
# E2B sul totale dei ricavi pubblici delle sandbox: 120 / (420 o 520).
SCALA_MERCATO = {"basso": 420 / 120, "centrale": 420 / 120, "alto": 520 / 120}


def m1(s):
    risparmio = RICAVI[s] * COSTO_SU_RICAVO[s] * QUOTA_RAM[s] * ATTESA[s] * LIBERABILE[s]
    return risparmio, risparmio * COMMISSIONE[s]


def m2(s):
    gibh_anno = AVVII_GIORNO_E2B[s] * VITA_MIN[s] / 60 * GIB[s] * 365
    risparmio_e2b = gibh_anno * ATTESA[s] * LIBERABILE[s] * COSTO_GIBH[s]
    risparmio = risparmio_e2b * SCALA_MERCATO[s]
    return gibh_anno, risparmio, risparmio * COMMISSIONE[s]


def piccolo_builder():
    # RapidNative: 700-1.250 $/mese di sandbox [vendor claim]. Quanto incasseremmo da lui.
    # Solo se paga la RAM a consumo; con RAM "riservata" (E2B, Daytona, Vercel) il suo conto
    # non scende affatto [docs].
    out = []
    for spesa in (700, 1250):
        quota_ram = 0.77  # esempio Vercel: RAM = 77% del conto [docs]
        risparmio = spesa * quota_ram * ATTESA["centrale"] * LIBERABILE["centrale"]
        out.append((spesa, risparmio, risparmio * COMMISSIONE["centrale"]))
    return out


if __name__ == "__main__":
    print("M1 dall'alto (quota di mercato 100%)")
    for s in SCENARI:
        r, f = m1(s)
        print(f"  {s:9s} risparmio {r/1e6:7.2f} M$/anno  nostro incasso {f/1e6:6.2f} M$/anno")
    print("M2 dal basso (quota di mercato 100%)")
    for s in SCENARI:
        g, r, f = m2(s)
        print(f"  {s:9s} GiB-ore E2B {g/1e9:5.2f} mld  risparmio {r/1e6:7.2f} M$/anno  "
              f"nostro incasso {f/1e6:6.2f} M$/anno")
    print("Piccolo app builder (RapidNative), solo se paga la RAM a consumo")
    for spesa, r, f in piccolo_builder():
        print(f"  spesa {spesa:5d} $/mese  risparmio {r:6.0f} $/mese  nostro incasso {f:5.0f} $/mese")
