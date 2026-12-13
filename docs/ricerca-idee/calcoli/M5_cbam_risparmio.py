# M5 - CBAM: risparmio passando da valori predefiniti a dati effettivi verificati.
# Cosa si conta: certificati CBAM per tonnata importata e costo in euro, per un importatore
# italiano di barre/vergella turche (CN 7213/7214) e di clinker turco.
# Fonti: predefinito acciaio 2,310 e benchmark 1,364 [M5061, M5078]; maggiorazione 10/20/30%
# e fattore CBAM 0,975/0,95/0,515 [M5061, M5082]; prezzo Q3 2026 82,32 EUR [M5082];
# clinker: predefinito 1,410, benchmark 0,666, dato associazione 0,88 [M5082];
# EAF: benchmark colonna A 0,038 + precursore 0,065 [M5061, M5078] (da ricontrollare sul testo legale).
# IPOTESI (segnate): emissioni effettive EAF 0,3-0,5 t/t; prezzo costante 82,32 negli anni;
# quota del mercato servibile f = 10-30%; nostra quota del risparmio 15-20%.
P = 82.32
anni = {2026: (0.10, 0.975), 2027: (0.20, 0.95), 2030: (0.30, 0.515)}

def cert_default(dv, bm, mk, fat):
    return dv * (1 + mk) - fat * bm

def cert_actual(e, bm, fat):
    return max(e - fat * bm, 0.0)

print("ACCIAIO barre/vergella turche, EUR per tonnellata")
for a, (mk, fat) in anni.items():
    d = cert_default(2.310, 1.364, mk, fat) * P
    for e in (0.3, 0.5):
        x = cert_actual(e, 0.038 + 0.065, fat) * P
        print(f"{a} default={d:.2f} effettivo(e={e})={x:.2f} risparmio={d-x:.2f}")

print("CLINKER turco, EUR per tonnellata")
for a, (mk, fat) in anni.items():
    d = cert_default(1.410, 0.666, mk, fat) * P
    x = cert_actual(0.88, 0.666, fat) * P  # stima: il benchmark legale sul percorso effettivo puo' differire
    print(f"{a} default={d:.2f} effettivo(0,88)={x:.2f} risparmio={d-x:.2f}")

print("CLIENTE TIPO acciaio, e=0,5, anno 2027")
mk, fat = anni[2027]
s = (cert_default(2.310, 1.364, mk, fat) - cert_actual(0.5, 0.103, fat)) * P
for t in (5000, 15000):
    r = s * t
    print(f"{t} t: risparmio={r:,.0f} EUR; quota 15%={0.15*r:,.0f}; quota 20%={0.20*r:,.0f}")

print("POOL Italia (IPOTESI): 23,02 Mt importate [M5046]; f e risparmio/t ipotizzati")
for f in (0.10, 0.30):
    for sr in (40, 90):
        pool = 23.02e6 * f * sr
        print(f"f={f:.2f} s={sr} EUR/t pool={pool/1e6:,.1f} MEUR; quota 15%={0.15*pool/1e6:,.1f} MEUR")
