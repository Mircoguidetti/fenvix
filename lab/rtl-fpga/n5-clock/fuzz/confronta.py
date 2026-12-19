"""Confronto di due corse della prova a caso sugli stessi casi (stesso seme): per ogni caso accettato e DIVERSO nella
corsa A (per esempio con un convertitore di prima di una correzione), l'esito nella corsa B (convertitore di oggi) e
il motivo della fermata. Uso: python3 -I confronta.py A/esiti.jsonl B/esiti.jsonl
"""
import collections
import json
import re
import sys


def leggi(file):
    return {d["caso"]: d for d in (json.loads(x) for x in open(file) if x.strip())}


def motivo(msg):
    m = re.search(r"\(([^()]*?)(?: \(e,|\(Q5|$)", msg[90:] if len(msg) > 90 else msg)
    for chiave in ("perde il `<=`", "tolto da circt-verilog", "usato come espressione", "`++` o `--`",
                   "una variabile non sua", "nominata anche fuori", "nominata nella funzione"):
        if chiave in msg:
            return chiave
    return (m.group(1) if m else msg)[:60]


def main(argv):
    a, b = leggi(argv[0]), leggi(argv[1])
    diversi = sorted(k for k, d in a.items() if d["esito"] == "accettato_DIVERSO")
    conta = collections.Counter((b[k]["esito"], motivo(b[k].get("msg", ""))) if k in b else ("mancante", "")
                                for k in diversi)
    print(f"casi accettati e DIVERSI in A: {len(diversi)}: {diversi}")
    for (esito, mot), n in sorted(conta.items(), key=lambda x: -x[1]):
        print(f"  in B: {esito} ({mot}): {n}")
    nuovi = sorted(k for k, d in b.items() if d["esito"] == "accettato_DIVERSO")
    print(f"casi accettati e DIVERSI in B: {len(nuovi)}: {nuovi}")


if __name__ == "__main__":
    main(sys.argv[1:])
