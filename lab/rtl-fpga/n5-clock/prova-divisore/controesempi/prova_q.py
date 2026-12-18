"""Buco del controllo Q5 nel convertitore di oggi (trovato dal revisore esterno, giro 2): q.v ha `r2 = r1` (bloccante)
letto da un altro blocco passando da un filo. Il convertitore lo accetta; si confronta l'interprete FNX-IR con
Verilator. Uso: python3 -I prova_q.py BANCO_Q FILE.fnx [SEME]"""
import os
import random
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "fase1", "fnxir"))
import fnx  # noqa: E402
import interprete  # noqa: E402

banco, file_fnx = sys.argv[1], sys.argv[2]
seme = int(sys.argv[3]) if len(sys.argv) > 3 else 7
it = interprete.Interprete(fnx.leggi_testo(open(file_fnx).read()))
rnd = random.Random(seme)
a = [rnd.randrange(2) for _ in range(10000)]
out = subprocess.run([banco], input="\n".join(map(str, a)) + "\n", capture_output=True, text=True,
                     check=True).stdout.split("\n")
d = 0
for k, x in enumerate(a):
    it.imposta({"a": x})
    it.valuta()
    it.fronte()
    o = it.valuta()
    if (o["r_o"], o["y_o"]) != tuple(map(int, out[k].split()[1:])):
        d += 1
print(f"seme {seme}: cicli 10000, differenze interprete FNX-IR contro Verilator {d}")
