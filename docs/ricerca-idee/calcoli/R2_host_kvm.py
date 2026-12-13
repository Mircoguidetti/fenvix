"""R2 — Quanti host KVM hanno i provider medi UE27, e quanto valgono per noi; prezzi per GB dei provider letti al giro 13.

Cosa vendiamo e a chi: software sull'host KVM che sposta su NVMe la RAM fredda delle VM, venduto ai provider di VPS/cloud
medi (20-249 addetti) dell'UE27. Si contano solo gli host fisici che fanno girare VPS/cloud KVM del provider stesso.

Modo A (dalla flotta): N_prov x server per provider x quota di server che sono host KVM di VPS/cloud.
  N_prov = 250-380 provider medi UE27 con VPS e flotta >50 server [calcolo O2_provider_medi, due modi].
  Flotta: tra chi ha >50 server, 16% ha 51-200 server e 17% oltre 200 [fonte: O2037, sondaggio WebPros, 446 provider]
          -> quote 16/33 e 17/33.
  Server per provider: 51-200 -> 75-150 (IPOTESI, dentro la fascia); >200 -> 300-1.000 (IPOTESI; ancora: Infomaniak,
          330 addetti, ~6.000 server nel solo D4 [fonte: R2078] e' sopra la fascia "media", quindi 1.000 e' un tetto).
  Quota host KVM VPS/cloud: 0,30-0,60 (IPOTESI: il resto sono hosting condiviso, dedicati affittati, storage, rete;
          netcup: i best seller sono web hosting e vServer [fonte: R2075]).
Modo B (dai ricavi): N_prov x fatturato medio per impresa J63.1 20-249 addetti x quota del fatturato da VPS/cloud KVM
          / ricavo annuo per host.
  Fatturato J63.1 UE27 2023: 20-49 addetti 10.500 M EUR, 50-249 addetti 28.753,23 M EUR [Eurostat SBS_SC_OVW,
          R2_dati/eurostat_sbs_J631_turnover_2023.json]; imprese 1.663 + 969 [O2_dati/eurostat_sbs_J631_2023.json].
  Quota VPS/cloud KVM del fatturato: 0,15-0,35 (IPOTESI).
  Ricavo per host = 512 GB x 0,85 venduti x prezzo per GB-mese x 12; prezzo 1,50-3,00 EUR/GB-mese (Hetzner CX23 1,50,
          Aruba 1,57, netcup 2,06, Hostinger 2,53, IONOS 3,00 [calcolo M1]).
Valore per noi: host x 637-1.911 EUR/anno per host (nostra quota 25%, righe Hetzner CX23 e IONOS M+ di M1, fredda 25-35%).
"""
import json, pathlib
H = pathlib.Path(__file__).resolve().parent
def eurostat(path):
    d = json.load(open(path)); dims = d["id"]; size = d["size"]
    idx = {k: d["dimension"][k]["category"]["index"] for k in dims}
    inv = {k: {v: kk for kk, v in idx[k].items()} for k in dims}
    st = [1] * len(size)
    for i in range(len(size) - 2, -1, -1):
        st[i] = st[i + 1] * size[i + 1]
    out = {}
    for key, val in d["value"].items():
        k = int(key); c = []
        for s in st:
            c.append(k // s); k %= s
        out[(inv["geo"][c[dims.index("geo")]], inv["size_emp"][c[dims.index("size_emp")]])] = val
    return out
T = eurostat(H / "R2_dati/eurostat_sbs_J631_turnover_2023.json")
E = eurostat(H / "O2_dati/eurostat_sbs_J631_2023.json")
fat = T[("EU27_2020", "20-49")] + T[("EU27_2020", "50-249")]
imp = E[("EU27_2020", "20-49")] + E[("EU27_2020", "50-249")]
fat_medio = fat / imp  # M EUR
print("Dati Eurostat J63.1 UE27 2023")
print(f"  fatturato 20-249 addetti: {fat:.2f} M EUR; imprese: {imp}; fatturato medio: {fat_medio:.2f} M EUR")

Nlo, Nhi = 250, 380
q1, q2 = 16 / 33, 17 / 33
A_lo = Nlo * (q1 * 75 + q2 * 300) * 0.30
A_hi = Nhi * (q1 * 150 + q2 * 1000) * 0.60
print("Modo A (flotta)")
print(f"  server medi per provider: {q1*75+q2*300:.1f} - {q1*150+q2*1000:.1f}")
print(f"  host KVM VPS/cloud: {A_lo:,.0f} - {A_hi:,.0f}")

ric = lambda p: 512 * 0.85 * p * 12
r_lo, r_hi = ric(1.50), ric(3.00)
B_lo = Nlo * fat_medio * 1e6 * 0.15 / r_hi
B_hi = Nhi * fat_medio * 1e6 * 0.35 / r_lo
print("Modo B (ricavi)")
print(f"  ricavo per host: {r_lo:,.0f} - {r_hi:,.0f} EUR/anno")
print(f"  host per provider: {fat_medio*1e6*0.15/r_hi:,.0f} - {fat_medio*1e6*0.35/r_lo:,.0f}")
print(f"  host KVM VPS/cloud: {B_lo:,.0f} - {B_hi:,.0f}")
lo, hi = max(A_lo, B_lo), min(A_hi, B_hi)
print(f"Sovrapposizione dei due modi: {lo:,.0f} - {hi:,.0f} host")
print(f"Valore per noi a tappeto (637-1.911 EUR/host/anno): {lo*637/1e6:.1f} - {hi*1911/1e6:.1f} M EUR/anno")
print(f"Primi 10-20 clienti da 50-300 host: {10*50*637/1e3:.0f} - {20*300*1911/1e3:,.0f} k EUR/anno")

print("Prezzi per GB-mese letti al giro 13 (EUR, IVA esclusa salvo dove scritto)")
righe = [
    ("Aruba VPS H.2-4 (4 GB) [R2007]", 5.49, 4),
    ("OVH VPS-1 Milano (4 GB, 'da') [R2007]", 3.81, 4),
    ("Servereasy BL1 (4 GB; IVA non indicata) [R2007]", 8.00, 4),
    ("Keliweb Value rinnovo (4 GB) [R2007]", 39.90, 4),
    ("Seeweb Shared CPU 4G 0,048/h x 730 [R2007]", 0.048 * 730, 4),
    ("Seeweb High Memory ECS1HM 0,434/h x 730 (128 GB) [R2006]", 0.434 * 730, 128),
    ("Infomaniak a16_ram64 prima (64 GB, 730,5 h, EUR) [R2015]", 65.23, 64),
    ("Infomaniak a16_ram64 dal 1/1/2027 (64 GB) [R2015]", 183.16, 64),
]
for n, eur, gb in righe:
    print(f"  {n}: {eur:.2f} EUR/mese -> {eur/gb:.2f} EUR/GB-mese")
g = 2300 * 0.85
print(f"Host Infomaniak tipo (2,3 TB RAM [R2015]) all'85% venduto: {g*65.23/64*12:,.0f} EUR/anno prima, {g*183.16/64*12:,.0f} dopo")
