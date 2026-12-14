#!/usr/bin/env python3
"""Confronto automatico tra metodo 1 (S3_pareggio_D.out) e metodo 2 (S3_pareggio_D_awk.out).
Uso: python3 -I S3_pareggio_D_confronto.py (dalla cartella calcoli)."""
import os, re
qui = os.path.dirname(os.path.abspath(__file__))


def leggi(nome):
    righe = open(os.path.join(qui, nome)).read().splitlines()
    tab, par, blocco, sn, t3, d3 = {}, {}, None, None, {}, None
    for r in righe:
        m = re.match(r"\s+D=\s*(\d+) us: K'=\s*([\d.]+)%", r)
        if m:
            d3 = int(m.group(1))
            t3[(d3, "K'")] = [float(m.group(2))]
        m = re.match(r"\s{4}(\S.*?)\s+\(A\)=\s*(\d+)((?: \| X=[\d.]+:\s+\d+ \(\s*[\d.]+%\))+)$", r)
        if m and d3 is not None:
            gbs = [float(v) for v in re.findall(r"X=[\d.]+:\s+(\d+)", m.group(3))]
            t3[(d3, m.group(1).strip())] = [float(m.group(2))] + gbs
        m = re.match(r"\s+S_n = ([\d.]+) us", r)
        if m:
            sn = float(m.group(1))
        if r.strip().startswith("D (us):"):
            ds = [float(v) for v in r.split(":")[1].split()]
        if r.strip().startswith("X* P1"):
            for d, v in zip(ds, r.split(":")[1].split()):
                par[(sn, "X*", d)] = float(v)
        m = re.match(r"\s+P2 L_pool=\s*([\d.]+) us -> D\* =\s*([\d.]+)", r)
        if m:
            par[(sn, "D*", float(m.group(1)))] = float(m.group(2))
        if r.startswith("=="):
            blocco = r.split(":")[0] if "livelli" in r else r
            blocco = blocco.replace("== ", "").strip()
        m = re.match(r"^\s+(\d+)\s+([\d\s]+)$", r)
        if m and blocco:
            tab[(blocco, int(m.group(1)))] = [float(v) for v in m.group(2).split()]
    return tab, par, t3


t1, p1, c1 = leggi("S3_pareggio_D.out")
t2, p2, c2 = leggi("S3_pareggio_D_awk.out")
assert set(p1) == set(p2) and len(p1) == 28, (len(p1), len(p2))
assert set(t1) == set(t2) and len(t1) == 60, (len(t1), len(t2))
assert set(c1) == set(c2) and len(c1) == 24, (len(c1), len(c2))
ncol = len(next(iter(t1.values())))
dp = max(abs(p1[k] - p2[k]) for k in p1)
dg = max(abs(a - b) for k in t1 for a, b in zip(t1[k], t2[k]))
zeri = sum((a == 0) != (b == 0) for k in t1 for a, b in zip(t1[k], t2[k]))
print(f"Pareggi confrontati: {len(p1)}; scarto massimo {dp:.2f} us")
print(f"Celle GB confrontate: {len(t1)} righe x {ncol} colonne = {len(t1)*ncol}; scarto massimo {dg:.0f} GB")
print(f"Celle dove un metodo dice 0 e l'altro no: {zeri}")
kk = [k for k in c1 if k[1] == "K'"]
dk = max(abs(c1[k][0] - c2[k][0]) for k in kk)
ca = [k for k in c1 if k[1] != "K'"]
da = max(abs(c1[k][0] - c2[k][0]) for k in ca)
dg3 = max(abs(a - b) for k in ca for a, b in zip(c1[k][1:], c2[k][1:]))
z3 = sum((a == 0) != (b == 0) for k in ca for a, b in zip(c1[k][1:], c2[k][1:]))
print(f"Tabella 3 (caso 2, rallentamento fisso): K' su {len(kk)} valori di D, scarto massimo {dk:.1f} punti %;")
print(f"  (A) su {len(ca)} righe, scarto massimo {da:.0f} GB; pool su {len(ca)*4} celle, scarto massimo {dg3:.0f} GB;"
      f" celle 0 contro non 0: {z3}")
