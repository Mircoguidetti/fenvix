"""Prova N5 passo 1, caso 2: reset asincrono preso da un registro del chip (sincronizzatore r1 -> r2).
Modello FNX-IR come S8c-bis (lettura = mux(r, v, q), next = mux(r, v, d)) con r = registro r2 di inizio ciclo.
Si confrontano dopo ogni fronte r2, x (valore visto: mux(r2, 5, q)) e y. Uso: python3 -I prova_rs.py BANCO N"""
import random
import subprocess
import sys

banco, n = sys.argv[1], int(sys.argv[2])
rnd = random.Random(int(sys.argv[3]) if len(sys.argv) > 3 else 7)
ins, ar = [], 0
for _ in range(n):
    if rnd.random() < 0.05:
        ar ^= 1
    ins.append((ar, rnd.randrange(256)))
out = subprocess.run([banco], input="".join(f"{a} {d}\n" for a, d in ins), capture_output=True, text=True,
                     check=True).stdout
vl = [tuple(map(int, r.split()[1:])) for r in out.strip().split("\n")]
r1, r2, xq, y = 0, 0, 0, 0
fx = []
for a, d in ins:
    x_letto = 5 if r2 else xq                      # lettura con il mux del reset asincrono
    n_r1, n_r2 = a, r1
    n_xq = 5 if r2 else (x_letto + d) & 255         # next = mux(r, v, d)
    n_y = x_letto
    r1, r2, xq, y = n_r1, n_r2, n_xq, n_y
    fx.append((r2, 5 if r2 else xq, y))
diff = sum(1 for p, q in zip(vl, fx) if p != q)
print(f"cicli {len(vl)}, cambi di arst {sum(1 for i in range(1, n) if ins[i][0] != ins[i-1][0])}, "
      f"cicli con r2 alto {sum(1 for p in vl if p[0])}, differenze FNX-IR contro Verilator {diff}")
for k, (p, q) in enumerate(zip(vl, fx)):
    if p != q:
        print(f"  ciclo {k}: Verilator (r2 x y) {p}, FNX-IR {q}, ingressi {ins[max(0, k-1):k+1]}")
