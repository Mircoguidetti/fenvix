#!/usr/bin/env python3
"""W4 - Blacksmith: calcoli del giro W (14/12/2026).
Cosa vendiamo e a chi (riga obbligatoria): minuti di runner CI gestiti (macchine noleggiate, es. Hetzner),
a team software che oggi pagano minuti CI a GitHub/GitLab/Bitbucket o a Blacksmith e simili.
Ogni numero ha la fonte (ID in fonti/). Rifatto in modo indipendente in W4_calcoli.awk.
"""
EURUSD = 1.0820          # BCE 11/12/2026 [W4053]
MIN_MESE = 30 * 24 * 60  # minuti in un mese di 30 giorni

print("== 1. Coerenza dei ricavi di Blacksmith ==")
arr_feb25 = 1.0e6        # TechCrunch [W4016]
arr_set25 = 3.5e6        # TechCrunch [W4016] (Sacra dice ~4M [W4001])
obiettivo_fine25 = 2 * arr_set25  # "aiming to double that figure by year's end" [W4016] (obiettivo, non dato)
crescita_gen_ott26 = 17  # "ARR has grown 17x" da gennaio [W4020][W4012]
for nome, base in [("ARR gen-26 = ARR set-25 (min)", arr_set25), ("ARR gen-26 = obiettivo fine-25", obiettivo_fine25)]:
    print(f"{nome}: base {base/1e6:.1f} M$ -> ott-26 = {base*crescita_gen_ott26/1e6:.1f} M$")
sacra_lug26 = 50e6       # stima Sacra [W4001]
print(f"Stima Sacra luglio 2026: {sacra_lug26/1e6:.0f} M$ (sotto il minimo implicito di ottobre: coerente con crescita)")
jobs_sett = 90e6         # job settimanali ott-26 [W4020]
for arr in (arr_set25 * 17, sacra_lug26, obiettivo_fine25 * 17):
    print(f"ARR {arr/1e6:6.1f} M$ -> ricavo medio per job = {arr/52/jobs_sett*100:.2f} centesimi")

print("\n== 2. Prezzo al minuto, Linux x64 (USD/min) ==")
listini = {  # (2 vCPU, 8 vCPU, 32 vCPU)
    "GitHub hosted [W4022]":      (0.006, 0.022, 0.082),
    "Blacksmith [W4003][W4051]":  (0.004, 0.016, 0.064),
    "GitLab.com hosted [W4033][W4034]": (10/1000*1, 10/1000*3, 10/1000*12),
    "Buildkite hosted [W4037]":   (0.008, 0.032, None),
    "Ubicloud standard [W4028]":  (0.00125, 0.005, 0.01875),  # 32 -> 30 vCPU
    "WarpBuild [W4030]":          (0.004, 0.016, 0.064),
    "Namespace 2vCPU/8GB ecc. overage [W4027]": (0.006, 0.024, 0.096),  # 8vCPU/32GB, 32/128
    "Depot [W4026]":              (0.006, None, None),
}
for k, v in listini.items():
    print(f"{k:45s} " + "  ".join("   -   " if x is None else f"{x:.5f}" for x in v))
print(f"GitLab 32 vCPU / GitHub 32 = {0.12/0.082:.2f}x ; GitLab 2 vCPU / Blacksmith 2 vCPU = {0.01/0.004:.2f}x")

print("\n== 3. Margine con macchine noleggiate: Hetzner AX102 (16 core/32 thread, 128 GB) ==")
ax102_eur, ax102_setup_eur = 259.0, 129.0   # [W4042]
costo_mese = ax102_eur * EURUSD + ax102_setup_eur * EURUSD / 24  # setup spalmato su 24 mesi
slot = 16                                 # 32 vCPU / 2 vCPU e 128 GB / 8 GB [W4006]
ricavo_pieno = slot * 0.004 * MIN_MESE    # tutti gli slot venduti al prezzo Blacksmith 2 vCPU
print(f"costo macchina/mese = {costo_mese:.1f} $ ; ricavo a uso 100% = {ricavo_pieno:.1f} $")
print(f"uso di pareggio = {costo_mese/ricavo_pieno*100:.1f}%")
for u in (0.10, 0.20, 0.35):
    r = ricavo_pieno * u
    print(f"uso {u*100:4.0f}% -> ricavo {r:7.1f} $  margine lordo (solo macchina) {(r-costo_mese)/r*100:5.1f}%")
print("Blacksmith dichiara: 10%->~35%, 20%->~70%, 35%->85%+ [W4017]")
# stesso conto a prezzo GitLab (2 vCPU $0.01/min)
ricavo_gl = slot * 0.010 * MIN_MESE
print(f"a listino GitLab: ricavo pieno {ricavo_gl:.1f} $ ; pareggio {costo_mese/ricavo_gl*100:.1f}% d'uso")

print("\n== 4. GPU: Hetzner GEX45 (RTX PRO 4000, 24 GB) contro GitHub GPU 4-core ==")
gex_eur, gex_setup = 214.0, 209.0          # [W4052]
c_gpu = gex_eur * EURUSD + gex_setup * EURUSD / 24
gh_gpu = 0.052                              # $/min Linux 4-core GPU [W4022]
r_gpu = gh_gpu * MIN_MESE
print(f"costo/mese {c_gpu:.1f} $ ; ricavo a listino GitHub, uso 100% = {r_gpu:.1f} $ ; pareggio {c_gpu/r_gpu*100:.1f}% d'uso")

print("\n== 5. Esempio di bolletta di un team GitLab (non e' un mercato) ==")
minuti = 100_000   # minuti di job al mese, ipotesi d'esempio dichiarata
for taglia, fatt in (("small 2vCPU", 1), ("large 8vCPU", 3), ("2xlarge 32vCPU", 12)):
    print(f"{taglia:15s}: {minuti*fatt/1000*10:8.0f} $/mese su GitLab.com")
