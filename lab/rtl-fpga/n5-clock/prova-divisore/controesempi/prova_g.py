"""Modello S8c-bis composto (lettura = mux(r, v, q), next = mux(r, v, dato), r letto a inizio ciclo) contro Verilator."""
import random, subprocess, sys
banco, n, seme = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
rnd = random.Random(seme)
ins, ar = [], 0
for _ in range(n):
    if rnd.random() < 0.05:
        ar ^= 1
    ins.append((ar, rnd.randrange(256)))
out = subprocess.run([banco], input="".join(f"{a} {d}\n" for a, d in ins), capture_output=True, text=True, check=True).stdout
vl = [tuple(map(int, r.split()[1:])) for r in out.strip().split("\n")]
r1 = r2 = xq = wq = 0
fx = []
for a, d in ins:
    x_l = 0 if r2 else xq
    w_l = 9 if x_l else wq
    n_r1, n_r2 = a, r1
    n_xq = 0 if r2 else (d & 1)
    n_wq = 9 if x_l else (w_l + d) & 255
    r1, r2, xq, wq = n_r1, n_r2, n_xq, n_wq
    x_l = 0 if r2 else xq
    fx.append((r2, x_l, 9 if x_l else wq))
diff = [k for k, (p, q) in enumerate(zip(vl, fx)) if p != q]
print(f"seme {seme}: cicli {len(vl)}, differenze {len(diff)}")
for k in diff[:4]:
    print(f"  ciclo {k}: Verilator (r2 x w) {vl[k]}, modello {fx[k]}, prima {vl[k-1] if k else None}, ingressi {ins[max(0,k-1):k+1]}")
