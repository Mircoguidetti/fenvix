"""O2: estrae dai dati PeeringDB (scaricati il 13/12/2026 in O2_dati/) le organizzazioni UE27 che sembrano hosting
(parole chiave nel nome o nel sito), escluse route server/collector, enti di ricerca, governo, non profit.
Scrive O2_dati/peeringdb_hosting_ue27.tsv e un campione casuale (seed 7) di 50 nomi per misurare la precisione a mano.
Uso: python3 -I O2_peeringdb_estrai.py"""
import json, re, random, pathlib
D = pathlib.Path(__file__).resolve().parent / "O2_dati"
nets = json.load(open(D / "peeringdb_net_all.json"))["data"]
org = {x["id"]: x.get("country") or "" for x in json.load(open(D / "peeringdb_org_country.json"))["data"]}
EU = set("AT BE BG HR CY CZ DK EE FI FR DE GR IE IT LV LT LU MT NL PL PT RO SK SI ES SE".split())
KW = re.compile(r"host|server|cloud|vps|datacent|data cent|rechenzentrum|hosting|hébergement|hebergement|colo|iaas|compute", re.I)
ESCL_TIPI = {"Route Server", "Route Collector", "Educational/Research", "Government", "Non-Profit"}
ESCL_NOME = re.compile(r"route ?server|root-servers|root server", re.I)
sel = {}
for x in nets:
    if org.get(x["org_id"]) not in EU:
        continue
    testo = (x.get("name") or "") + " " + (x.get("website") or "")
    if x.get("info_type") in ESCL_TIPI or ESCL_NOME.search(testo) or not KW.search(testo):
        continue
    sel.setdefault(x["org_id"], x)
with open(D / "peeringdb_hosting_ue27.tsv", "w") as f:
    for oid, x in sorted(sel.items()):
        f.write(f"{oid}\t{org[oid]}\t{x['name']}\t{x.get('website') or ''}\t{x.get('info_type') or ''}\n")
random.seed(7)
camp = random.sample(sorted(sel.values(), key=lambda x: x["id"]), 50)
with open(D / "peeringdb_campione_precisione.tsv", "w") as f:
    for x in camp:
        f.write(f"{x['org_id']}\t{x['name']}\t{x.get('website') or ''}\t{x.get('info_type') or ''}\tDA_CLASSIFICARE\n")
tot_org = len(org); vuote = sum(1 for v in org.values() if not v)
print("organizzazioni hosting UE27 (parole chiave):", len(sel))
print("organizzazioni PeeringDB totali:", tot_org, "senza paese:", vuote, "quota:", round(vuote / tot_org, 3))
