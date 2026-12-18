"""Prova N5 passo 1 (CONTROLLO.md N5, rilievo 3 di controllo-piano/gstack/02-plan-eng-review.md).

Domanda: un registro sul clock fatto da un registro del chip (divisore) legge il valore di inizio ciclo (come FNX-IR
con un'abilitazione) o quello nuovo (come fa Verilator con questo div.v; lo standard lascia libero l'ordine)? Si confronta Verilator con due modelli a un clock:
  V: b_next = sale ? a_k     : b     (FNX-IR "ingenuo": abilitazione, valori di inizio ciclo)
  N: b_next = sale ? a_{k+1} : b     (valori dopo il fronte veloce: lo stato nuovo)
dove sale = (dv_k == 0 and dv_{k+1} == 1). Ingressi d casuali (seme fisso). Uso: python3 -I prova.py BANCO N [SEME]
"""
import random
import subprocess
import sys

banco, n = sys.argv[1], int(sys.argv[2])
seme = int(sys.argv[3]) if len(sys.argv) > 3 else 5
rnd = random.Random(seme)
ds = [rnd.randrange(256) for _ in range(n)]
out = subprocess.run([banco], input="\n".join(map(str, ds)) + "\n", capture_output=True, text=True, check=True).stdout
vl = [tuple(map(int, r.split()[1:])) for r in out.strip().split("\n")]


def modello(nuovo):
    dv = a = b = c = 0
    righe = []
    for d in ds:
        dv1, a1 = dv ^ 1, (a + d) & 255
        sale = dv == 0 and dv1 == 1
        if sale:
            b, c = (a1 if nuovo else a), d   # c legge l'ingresso: uguale nei due modelli
        dv, a = dv1, a1
        righe.append((dv, a, b, c))
    return righe


for nome, m in (("V (inizio ciclo, FNX-IR con abilitazione)", modello(False)), ("N (stato nuovo)", modello(True))):
    diff_b = sum(1 for x, y in zip(vl, m) if x[2] != y[2])
    diff_c = sum(1 for x, y in zip(vl, m) if x[3] != y[3])
    diff_a = sum(1 for x, y in zip(vl, m) if x[:2] != y[:2])
    print(f"{nome}: cicli {len(vl)}, differenze su b {diff_b}, su c {diff_c}, su dv/a {diff_a}")
print("primi 6 cicli Verilator (k dv a b c):")
for k, r in enumerate(vl[:6]):
    print(k, *r)
