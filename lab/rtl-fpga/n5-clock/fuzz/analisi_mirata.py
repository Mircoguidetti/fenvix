"""Conti della prova mirata del 22/12/2026 (prova_mirata.py) da uno o più esiti.jsonl.

Uso: python3 -I analisi_mirata.py NOME=CARTELLA [NOME=CARTELLA ...] [--confronta NOME_A NOME_B]
Per ogni corsa: esiti in tutto e per forma principale (famiglia vicine: V1, V2, V3; famiglia mem: memoria nel top
o in un sotto-modulo), più i casi accettati per ogni scelta del generatore (quante volte una forma a rischio è
arrivata al confronto con Verilator). Con --confronta: caso per caso fra due corse dello stesso seme (stesso testo):
quanti cambiano esito e come (per esempio uguale -> fermato = fermata nuova, DIVERSO -> fermato = errore tolto).
"""
import collections
import json
import sys


def leggi(cartella):
    return {d["caso"]: d for d in (json.loads(x) for x in open(f"{cartella}/esiti.jsonl") if x.strip())}


def gruppo(d):
    f = d.get("forma") or ["?"]
    if d.get("famiglia") in ("vicine", "bersaglio", "bersaglio2"):
        return f[0]
    return "sotto-modulo" if "sotto" in f else "top"


def main(argv):
    corse, confronti = {}, []
    i = 0
    while i < len(argv):
        if argv[i] == "--confronta":
            confronti.append((argv[i + 1], argv[i + 2]))
            i += 3
            continue
        nome, cartella = argv[i].split("=", 1)
        corse[nome] = leggi(cartella)
        i += 1
    for nome, esiti in corse.items():
        tot = collections.Counter(d["esito"] for d in esiti.values())
        print(f"== {nome}: {len(esiti)} casi: " + ", ".join(f"{k} {v}" for k, v in sorted(tot.items())))
        per = collections.defaultdict(collections.Counter)
        for d in esiti.values():
            per[gruppo(d)][d["esito"]] += 1
        for g in sorted(per):
            print(f"   {g}: " + ", ".join(f"{k} {v}" for k, v in sorted(per[g].items())))
        acc = collections.Counter()
        for d in esiti.values():
            if d["esito"] == "accettato_uguale":
                for f in set(d.get("forma") or []):
                    acc[f] += 1
        print("   scelte del generatore nei casi accettati (quante volte arrivate al confronto): " +
              ", ".join(f"{k} {v}" for k, v in sorted(acc.items())))
        motivi = collections.Counter(d.get("msg", "")[:90] for d in esiti.values() if d["esito"] == "fermato")
        print("   motivi di fermata più frequenti: " + " | ".join(f"{v}x {k}" for k, v in motivi.most_common(6)))
        for d in sorted(esiti.values(), key=lambda x: x["caso"]):
            if d["esito"] in ("accettato_DIVERSO", "errore"):
                print(f"   {d['esito']} caso {d['caso']} {d.get('forma')}: {d.get('msg', '')[:200]}")
    for a, b in confronti:
        ea, eb = corse[a], corse[b]
        comuni = sorted(set(ea) & set(eb))
        cambi = collections.Counter()
        esempi = collections.defaultdict(list)
        for k in comuni:
            x, y = ea[k]["esito"], eb[k]["esito"]
            if x != y:
                chiave = (gruppo(ea[k]), x, y)
                cambi[chiave] += 1
                esempi[chiave].append(k)
        print(f"== confronto {a} -> {b}: {len(comuni)} casi comuni, {sum(cambi.values())} cambiano esito")
        for (g, x, y), v in sorted(cambi.items()):
            print(f"   {g}: {x} -> {y}: {v} (casi {esempi[(g, x, y)][:8]})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
