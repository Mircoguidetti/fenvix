#!/usr/bin/env python3
"""O3 (giro 10): quante CVE del kernel toccano ogni ramo LTS in un anno, e quante restano
da portare a chi sta fermo sul kernel del BSP del fornitore del chip.

Cosa conta (modo 1, dai file JSON CVE 5 della CNA del kernel):
  - finestra: CVE pubblicate dal 2025-12-01 al 2026-11-30 compresi (12 mesi);
    data di pubblicazione = primo commit che ha aggiunto il file cve/published/*/<ID>.json
    nel repo git della CNA (git log --no-renames --diff-filter=A); controllo: il 15/8/2026 dà 848,
    come la fonte I5007.
  - per ogni ramo B (5.10, 5.15, 6.1, 6.6, 6.12, 6.18):
      fix_B   = la CVE ha una voce "unaffected" con lessThanOrEqual "B.*" (corretta in una B.x)
      open_B  = nessuna correzione in B, ma il difetto è entrato in mainline in una versione <= B
                e la correzione in mainline è in una versione > B (ramo toccato e non corretto).
                Non conta i difetti entrati solo con un backport stable (il JSON non li descrive:
                li conta il modo 2 a parte).
      toccate_B = fix_B + open_B
  - "da portare" per un BSP fermo al sottolivello s: le CVE della finestra corrette in B.x con x > s
    (arrivano unendo le stable, se le patch del fornitore lo permettono) + open_B (non c'è
    nessuna correzione stable: backport a mano o giudizio "non ci tocca").

Uso: python3 -I O3_cve_rami.py <cartella vulns> <file date>
  <file date> = righe "CVE-ID AAAA-MM-GG" (prodotto dal comando nel README dell'uscita).
"""
import json
import pathlib
import sys

INIZIO, FINE = "2025-12-01", "2026-11-30"
RAMI = ["5.10", "5.15", "6.1", "6.6", "6.12", "6.18"]
# BSP dei fornitori, sottolivello dell'ultimo rilascio pubblico (letto con git, vedi scheda O3)
BSP = [
    ("NXP lf-6.12.49-2.2.0 (11/2025, ultimo del ramo 6.12)", "6.12", 49),
    ("NXP lf-6.18.54-2.2.0 (11/2026)", "6.18", 54),
    ("NXP lf-6.6.y (testa del ramo)", "6.6", 52),
    ("ST v6.6-stm32mp-r3.1 (06/2026)", "6.6", 129),
    ("ST v6.18-stm32mp-r1 (10/2026)", "6.18", 37),
    ("TI 12.02.00.07 (11/2026)", "6.18", 63),
    ("Rockchip develop-6.1 (07/2026)", "6.1", 172),
    ("Rockchip develop-6.6 (09/2025)", "6.6", 89),
    ("Rockchip develop-6.12 (06/2026)", "6.12", 69),
    ("NXP lf-6.1.y = rel_imx_6.1.55_2.2.0 (base del DESK-MX9-L di DAVE, O3016)", "6.1", 55),
]


ULTIMO = {"6.1": 194, "6.6": 164, "6.12": 121, "6.18": 67}  # kernel.org releases.json del 6/12/2026 (O3039)


def mm(v):
    """'6.12.49' -> (6,12); '2.6.27' -> (2,6,27) (vecchio schema: mainline a 3 numeri)."""
    v = v.split("-")[0]
    p = [int(x) for x in v.split(".")]
    if p[0] == 2:
        return tuple(p[:3])
    return tuple(p[:2])


def key(b):
    return tuple(int(x) for x in b.split("."))


def main():
    base = pathlib.Path(sys.argv[1]) / "cve" / "published"
    date = dict(l.split() for l in open(sys.argv[2]) if l.strip())
    tot = 0
    fix = {b: 0 for b in RAMI}
    aperte = {b: 0 for b in RAMI}
    fixsub = {b: [] for b in RAMI}  # sottolivelli delle correzioni nella finestra
    for f in sorted(base.glob("*/*.json")):
        cid = f.stem
        d = date.get(cid)
        if d is None or not (INIZIO <= d <= FINE):
            continue
        tot += 1
        js = json.loads(f.read_text())
        intro, fixed, mainfix = [], {}, None
        for a in js["containers"]["cna"].get("affected", []):
            if a.get("defaultStatus") != "affected":
                continue
            for v in a.get("versions", []):
                if v["status"] == "affected" and "lessThan" not in v:
                    intro.append(v["version"])
                elif v["status"] == "unaffected" and v.get("lessThanOrEqual", "").endswith(".*"):
                    br = v["lessThanOrEqual"][:-2]
                    fixed[br] = int(v["version"].split(".")[2]) if v["version"].count(".") >= 2 else 0
                elif v["status"] == "unaffected" and v.get("versionType") == "original_commit_for_fix":
                    mainfix = v["version"]
        for b in RAMI:
            if b in fixed:
                fix[b] += 1
                fixsub[b].append(fixed[b])
            elif intro and mainfix:
                lo = min(mm(x) for x in intro if x != "0") if [x for x in intro if x != "0"] else (0,)
                if lo <= key(b) < mm(mainfix):
                    aperte[b] += 1
    print(f"Finestra {INIZIO} .. {FINE}: CVE del kernel pubblicate = {tot}")
    print("ramo | corrette nel ramo | toccate e senza correzione nel ramo | toccate in tutto")
    for b in RAMI:
        print(f"{b:5} | {fix[b]:5} | {aperte[b]:5} | {fix[b] + aperte[b]:5}")
    print()
    print("BSP fermo all'ultimo rilascio: CVE della finestra da portare")
    print("Rilasci stable che mancano a ogni BSP (ultimo stable del ramo - sottolivello del BSP):")
    for nome, b, s in BSP:
        print(f"  {nome}: {ULTIMO[b] - s}")
    print("BSP | corrette dopo il sottolivello del BSP | + senza correzione nel ramo | totale")
    for nome, b, s in BSP:
        dopo = sum(1 for x in fixsub[b] if x > s)
        t = dopo + aperte[b]
        print(f"{nome} | {dopo} | {aperte[b]} | {t} | dopo il filtro di configurazione: {round(t*0.10)}-{round(t*0.30)} (resta il 10% CIP [I5051] - 30% AWS [I5007]); di cui senza correzione stable: {round(aperte[b]*0.10)}-{round(aperte[b]*0.30)}")


if __name__ == "__main__":
    main()
