#!/usr/bin/env python3
"""H1: composizione dei lotti YC 2025 e 2026 (fonti H038-H045, dati yc-oss, copia della directory YC).

Cosa si conta: numero di aziende per lotto, e quante aziende toccano certi temi.
Metodo 1: campo "tags" e "subindustry" della directory YC (etichette scelte dalle aziende).
Metodo 2 (indipendente): parole chiave cercate nel testo (one_liner + long_description).
Uso: python3 -I H1_yc_lotti.py
"""
import collections
import json
import pathlib
import re

F = pathlib.Path(__file__).resolve().parent.parent / "fonti"
LOTTI = [("W25", "H042-yc-w2025"), ("X25", "H043-yc-x2025"), ("S25", "H044-yc-s2025"), ("F25", "H045-yc-f2025"),
         ("W26", "H038-yc-w2026"), ("X26", "H039-yc-x2026"), ("S26", "H040-yc-s2026"), ("F26", "H041-yc-f2026")]

# Metodo 2: temi e parole chiave (minuscole, regex)
TEMI = {
    "agenti AI (qualsiasi)": r"\bagent(s|ic)?\b",
    "infra per agenti (sandbox/browser/runtime)": r"sandbox|browser infra|headless browser|agent runtime|microvm|computer[- ]use",
    "costo AI/token/GPU (risparmio)": r"(token|inference|gpu|llm|ai)[ -](cost|spend|bill)|cut (your )?(ai|llm|gpu|inference) (cost|bill)|cheaper inference",
    "costo cloud/infra (FinOps)": r"cloud (cost|spend|bill)|finops|kubernetes cost|aws (bill|cost)",
    "sanita: fatturazione/rimborsi/denials": r"revenue cycle|medical billing|denial|prior auth|claims? (processing|denial)|payer",
    "governo/pubblica amm.": r"\bgovernment\b|govtech|city hall|municipal|public sector|permits?\b",
    "difesa": r"\bdefen[cs]e\b|military|national security|dod\b",
    "robotica/fisico": r"\brobot",
    "data center/energia": r"data ?center|power grid|\bgrid\b|transformer|energy",
    "sicurezza AI/agenti": r"(ai|agent|llm) security|prompt injection|agent identity|secure (ai|agents)",
    "code review/test/CI": r"code review|\bci\b|continuous integration|test(ing)? automation|\bqa\b",
    "valutazioni/osservabilita LLM": r"\bevals?\b|evaluation|observability",
    "post-training/modelli propri": r"post-train|fine-tun|reinforcement learning|rl environment",
    "assicurazioni": r"insurance|insurer|underwrit",
    "contabilita/finanza ops": r"accounting|bookkeep|accounts payable|\berp\b|audit",
    "manifattura/supply chain": r"manufactur|supply chain|procurement|factory",
}


def carica(nome):
    t = (F / f"{nome}.txt").read_text()
    return json.loads(t[t.index("---\n") + 4:], strict=False)


def main():
    righe = []
    totali = {}
    tag_per_lotto = {}
    for sigla, nome in LOTTI:
        d = carica(nome)
        totali[sigla] = len(d)
        c = collections.Counter()
        for a in d:
            for t in a.get("tags", []) or []:
                c[t] += 1
            c["SUB:" + (a.get("subindustry") or "")] += 1
        tag_per_lotto[sigla] = c
        k = collections.Counter()
        for a in d:
            testo = ((a.get("one_liner") or "") + " " + (a.get("long_description") or "")).lower()
            for tema, rx in TEMI.items():
                if re.search(rx, testo):
                    k[tema] += 1
        righe.append((sigla, k))
    print("Aziende per lotto:", totali)
    print("\nMetodo 2 (parole chiave nel testo): numero di aziende e % del lotto")
    print("tema".ljust(45) + "".join(s.rjust(10) for s, _ in LOTTI))
    for tema in TEMI:
        print(tema.ljust(45) + "".join(f"{k[tema]:>4}({100*k[tema]/totali[s]:>3.0f}%)" for s, k in righe))
    print("\nMetodo 1 (etichette YC): prime 25 etichette nel 2026 (somma dei 4 lotti) contro 2025")
    c26 = sum((tag_per_lotto[s] for s in ["W26", "X26", "S26", "F26"]), collections.Counter())
    c25 = sum((tag_per_lotto[s] for s in ["W25", "X25", "S25", "F25"]), collections.Counter())
    n26 = sum(totali[s] for s in ["W26", "X26", "S26", "F26"])
    n25 = sum(totali[s] for s in ["W25", "X25", "S25", "F25"])
    print(f"aziende 2025={n25} 2026={n26}")
    for t, v in c26.most_common(40):
        print(f"{t:45} 2026={v:4} ({100*v/n26:4.1f}%)  2025={c25[t]:4} ({100*c25[t]/n25:4.1f}%)")
    print("\nEtichette selezionate (metodo 1):")
    for t in ["AI Assistant", "Developer Tools", "Infrastructure", "Healthcare", "Health Tech", "GovTech", "Defense",
              "Robotics", "Hard Tech", "Insurance", "Fintech", "Security", "Cybersecurity", "Climate", "Energy",
              "Compliance", "AIOps", "DevSecOps", "Cloud Computing", "Manufacturing", "Supply Chain", "Legal",
              "Construction", "Data Engineering", "Finance and Accounting", "Medical Billing"]:
        print(f"{t:30} 2026={c26[t]:4} ({100*c26[t]/n26:4.1f}%)  2025={c25[t]:4} ({100*c25[t]/n25:4.1f}%)")


if __name__ == "__main__":
    main()
