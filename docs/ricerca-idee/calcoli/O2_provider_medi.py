"""O2 — Quanti provider medi di hosting con VPS/KVM esistono in Europa (UE27), in due modi.

Cosa si conta: aziende con sede UE27 che vendono VPS/cloud su host propri (KVM), nella fascia "media":
abbastanza grandi da avere decine o centinaia di host (non il rivenditore con 3 server), non i giganti
(>= 250 addetti: OVH, IONOS, Hetzner, Aruba...). Sono i possibili clienti del candidato 1.

Modo A (dall'alto, Eurostat SBS 2023, NACE J63.1 "data processing, hosting e attività connesse; portali web"):
  N_A = (imprese 20-49 addetti + imprese 50-249 addetti) * h * v * f
  h = quota di J63.1 che sono hosting di infrastruttura (J63.1 contiene anche elaborazione dati e portali): 0,25-0,50 IPOTESI
  v = quota di provider di hosting che vendono VPS: 0,61 [fonte O2037, sondaggio WebPros/CloudLinux, 446 provider]
  f = quota di questi con host KVM propri (non rivenditori di VPS altrui): 0,60-0,90 IPOTESI
Modo B (dal basso, PeeringDB, organizzazioni con rete propria registrata):
  N_B = K * p / r / (1 - q) * v * s
  K = organizzazioni UE27 con parole chiave di hosting nel nome/sito (esclusi route server, ricerca, governo, non profit)
  p = precisione misurata a mano su 50 nomi a caso (O2_dati/peeringdb_campione_precisione.tsv)
  r = richiamo misurato su provider noti (O2_dati/richiamo_noti_ue27.txt) presenti in PeeringDB con paese UE27
  q = quota di organizzazioni PeeringDB senza paese (si suppone che siano distribuite come le altre: IPOTESI)
  v = 0,61 come sopra [O2037]
  s = quota con flotta oltre 50 server: 0,33 (16% 51-200 + 17% oltre 200) [O2037]; per chi ha una rete propria
      la quota vera è probabilmente più alta (IPOTESI: si usa 0,33 come basso e 0,50 come alto)
"""
import json, re, pathlib
D = pathlib.Path(__file__).resolve().parent / "O2_dati"

def eurostat(f):
    d = json.load(open(D / f)); dims = d["id"]; size = d["size"]
    idx = {k: d["dimension"][k]["category"]["index"] for k in dims}
    inv = {k: {v: kk for kk, v in idx[k].items()} for k in dims}
    strides = [1] * len(size)
    for i in range(len(size) - 2, -1, -1):
        strides[i] = strides[i + 1] * size[i + 1]
    out = {}
    for key, val in d["value"].items():
        k = int(key); c = []
        for s in strides:
            c.append(k // s); k %= s
        out[(inv["geo"][c[dims.index("geo")]], inv["size_emp"][c[dims.index("size_emp")]])] = val
    return out

E = eurostat("eurostat_sbs_J631_2023.json")
e20, e50, e250 = E[("EU27_2020", "20-49")], E[("EU27_2020", "50-249")], E[("EU27_2020", "GE250")]
e10 = E[("EU27_2020", "10-19")]
with open(D / "eurostat_ue27_2023.tsv", "w") as f:
    f.write(f"10-19\t{e10}\n20-49\t{e20}\n50-249\t{e50}\nGE250\t{e250}\n")
v = 0.61
A_lo = (e20 + e50) * 0.25 * v * 0.60
A_hi = (e20 + e50) * 0.50 * v * 0.90
A_sens_lo = (e10 + e20 + e50) * 0.25 * v * 0.60
A_sens_hi = (e10 + e20 + e50) * 0.50 * v * 0.90

# Modo B
K = sum(1 for _ in open(D / "peeringdb_hosting_ue27.tsv"))
camp = [l.rstrip("\n").split("\t") for l in open(D / "peeringdb_campione_precisione.tsv")]
p = sum(1 for c in camp if c[4] == "SI") / len(camp)
nets = json.load(open(D / "peeringdb_net_all.json"))["data"]
org = {x["id"]: x.get("country") or "" for x in json.load(open(D / "peeringdb_org_country.json"))["data"]}
EU = set("AT BE BG HR CY CZ DK EE FI FR DE GR IE IT LV LT LU MT NL PL PT RO SK SI ES SE".split())
selez = {l.split("\t")[0] for l in open(D / "peeringdb_hosting_ue27.tsv")}
noti = [l.strip() for l in open(D / "richiamo_noti_ue27.txt") if l.strip() and not l.startswith("#")]
righe = []
for nome in noti:
    trov = [x for x in nets if nome in ((x.get("name") or "") + " " + (x.get("website") or "")).lower()
            and org.get(x["org_id"]) in EU]
    if not trov:
        righe.append((nome, "assente_o_senza_paese_UE", "-")); continue
    preso = any(str(x["org_id"]) in selez for x in trov)
    righe.append((nome, "presente_UE27", "SI" if preso else "NO"))
with open(D / "richiamo_esito.tsv", "w") as f:
    for r_ in righe:
        f.write("\t".join(r_) + "\n")
pres = [r_ for r_ in righe if r_[1] == "presente_UE27"]
r = sum(1 for r_ in pres if r_[2] == "SI") / len(pres)
q = sum(1 for v_ in org.values() if not v_) / len(org)
H = K * p / r / (1 - q)
B_lo = H * v * 0.33
B_hi = H * v * 0.50

print("Modo A (Eurostat SBS 2023, UE27, J63.1)")
print(f"  imprese 10-19: {e10}  20-49: {e20}  50-249: {e50}  >=250: {e250}")
print(f"  provider medi (20-249 addetti): {A_lo:.0f} - {A_hi:.0f}")
print(f"  sensibilità con 10-19 addetti: {A_sens_lo:.0f} - {A_sens_hi:.0f}")
print("Modo B (PeeringDB, UE27)")
print(f"  K={K}  precisione p={p:.2f} ({sum(1 for c in camp if c[4]=='SI')}/{len(camp)})  richiamo r={r:.2f} "
      f"({sum(1 for r_ in pres if r_[2]=='SI')}/{len(pres)})  senza paese q={q:.3f}")
print(f"  organizzazioni di hosting stimate H={H:.0f}")
print(f"  provider con VPS e flotta >50 server: {B_lo:.0f} - {B_hi:.0f}")
