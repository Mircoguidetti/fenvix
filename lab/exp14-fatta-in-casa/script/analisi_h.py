"""Prova 14: calcolo dell'esito con le regole fissate prima nel PIANO ("Cosa si confronta"). Uso:
  python3 analisi_h.py GIRO2 CARTELLA
Per ogni seme e costruttore:
- K effettivo = K - ceil(picco del demone / (L / K)), con il picco dal cgroup del demone (memory.max_usage_in_bytes,
  cache e figli compresi); vale per H (punto al suo massimo) e per S (punto "_prezzo" al massimo del giro 2, o al
  massimo trovato qui se S non reggeva più);
- il massimo del miglior H conta solo se regge anche la ripetizione; se no si conta un gradino sotto (massimo - 1);
- fasce (lette dall'alto, vale la prima): H > S+2; S-2 <= H <= S+2; K+2 < H < S-2; H <= K+2. Un seme con S - K <= 4
  (giro 2) non decide. Una fascia vale per un costruttore se ci cade in almeno 2 semi su 3; altrimenti "misto".
- la conclusione segue il miglior costruttore, e lo si dichiara.
Il secondo calcolo indipendente è analisi_h2.sh."""
import json, math, sys

G2, D = sys.argv[1], sys.argv[2]
L = 1024.0
R2 = json.load(open(f"{G2}/riassunto.json"))
RH = json.load(open(f"{D}/riassunto_h.json"))


def picco(nome):
    try:
        return json.load(open(nome))["demone_cgroup"]["picco_mib"]
    except (OSError, KeyError, ValueError):
        return None


def effettivo(k, p):
    if not k or p is None:
        return None
    return k - math.ceil(p / (L / k))


def fascia(h, s, k):
    if h is None:
        return "nessun dato"
    if s - k <= 4:
        return "non decide (S - K <= 4)"
    if h > s + 2:
        return "H oltre S"
    if h >= s - 2:
        return "pari a S"
    if h > k + 2:
        return "tra K e S"
    return "come K o sotto"


esito = {"semi": {}, "costruttori": {}}
for seme, e in RH["semi"].items():
    k = R2[seme]["K"]
    s_max = e.get("S_qui", R2[seme]["S"])
    s_nome = f"{D}/s{seme}_S_{s_max:02d}.json" if "S_qui" in e else f"{D}/s{seme}_S_{max(R2[seme]['S'], 4):02d}_prezzo.json"
    s_eff = effettivo(s_max, picco(s_nome))
    riga = dict(K=k, S=s_max, S_picco_mib=picco(s_nome), S_eff=s_eff)
    for h in ("H1", "H2"):
        if h not in e:
            continue
        v = e[h]
        if not isinstance(v, int):
            riga[h] = v
            continue
        rip = e.get("ripetizione", {})
        if h in rip and rip[h] is not True:
            v = max(v - 1, 0)  # il massimo non ha retto la ripetizione: un gradino sotto
        p = picco(f"{D}/s{seme}_{h}_{e[h]:02d}.json")
        h_eff = effettivo(v, p)
        riga[h] = dict(massimo=e[h], contato=v, picco_mib=p, effettivo=h_eff,
                       fascia=fascia(h_eff, s_eff if s_eff is not None else s_max, k))
    esito["semi"][seme] = riga
for h in ("H1", "H2"):
    fasce = [r[h]["fascia"] for r in esito["semi"].values() if isinstance(r.get(h), dict)]
    conta = {f: fasce.count(f) for f in set(fasce)}
    buone = [f for f, n in conta.items() if n >= 2 and f not in ("nessun dato", "non decide (S - K <= 4)")]
    if fasce or any(h in r for r in esito["semi"].values()):
        esito["costruttori"][h] = dict(fasce=conta, esito=buone[0] if buone else "misto")
ordine = ["H oltre S", "pari a S", "tra K e S", "come K o sotto", "misto"]
validi = {h: x["esito"] for h, x in esito["costruttori"].items()}
esito["conclusione"] = (min(validi.items(), key=lambda t: ordine.index(t[1])) if validi else None)
esito["note"] = RH.get("note", []) + [f"squalificato {h}: {n}" for h, n in RH.get("squalificati", {}).items()]
json.dump(esito, open(f"{D}/esito_h.json", "w"), indent=1)
print(json.dumps(esito, indent=1, ensure_ascii=False))
