"""Prova 3, metodo 1 (Python). Per ogni prova:
- ram_mib: media nell'attesa di usage - cache - swap cache inutile + zram (come exp3 dopo la revisione);
- ram per minuto; swap in/out per minuto (MiB) dalla macchina (solo il container va in swap);
- cpu_s: CPU del solo container (cpuacct.usage) dall'inizio dell'attesa all'ultimo campione (attesa + ritorno);
- pronto_s: dalla fine dell'attesa (R: ricarica del browser; N, S, F: file serviti).
Poi la densità C0 (attesa W, quota di attesa 0,9, server 8 vCPU / 30 GiB al 90%) con u = 0,1 e la soglia u*.
Scrive prove.csv (una riga per prova) per il controllo in awk."""
import glob, json, statistics as st, sys
cart = sys.argv[1]
per = {}
with open(f"{cart}/prove.csv", "w") as out:
    for f in sorted(glob.glob(f"{cart}/*.json")):
        d = json.load(open(f)); c = d["campioni"]; W = d["eventi"]["fine_attesa_s"]; k = d["condizione"]
        A = d["altro_mib"] * 2**20
        ram = lambda x: (x[6] - x[2] - max(0, min(x[8], x[6] - x[1] - x[2] - A)) + x[4]) / 2**20
        att = [x for x in c if 0 <= x[0] < W]
        minuti = [st.mean(ram(x) for x in att if 60 * m <= x[0] < 60 * (m + 1)) for m in range(int(W // 60))]
        def swap_min(m):
            s = [x for x in att if 60 * m <= x[0] < 60 * (m + 1)]
            return ((s[-1][11] - s[0][11]) + (s[-1][12] - s[0][12])) * 4096 / 2**20
        r = dict(ram=st.mean(ram(x) for x in att), minuti=minuti, swap_min=[swap_min(m) for m in range(int(W // 60))],
                 cpu=(c[-1][10] - c[0][10]) / 1e9, t=d["pronto_s"], W=W)
        per.setdefault(k, []).append(r)
        out.write(f"{k},{d['ripetizione']},{r['ram']:.3f},{r['cpu']:.4f},{r['t']},{W}\n")

ordine = ["N", "S-libero", "F-pigro", "R-tardi"]
print(f"{'cond':9} n | RAM attesa MiB | RAM per minuto | swap MiB per minuto | CPU container s | pronto s mediana/max")
M = {}
for k in ordine:
    if k not in per: continue
    v = per[k]
    M[k] = dict(ram=st.mean(x["ram"] for x in v), cpu=st.mean(x["cpu"] for x in v), W=v[0]["W"])
    mm = [st.mean(x["minuti"][i] for x in v) for i in range(len(v[0]["minuti"]))]
    sm = [st.mean(x["swap_min"][i] for x in v) for i in range(len(v[0]["swap_min"]))]
    print(f"{k:9} {len(v):2} | {M[k]['ram']:6.1f} | {' '.join(f'{a:5.1f}' for a in mm)} | {' '.join(f'{a:5.1f}' for a in sm)} | "
          f"{M[k]['cpu']:6.2f} | {st.median(x['t'] for x in v):5.2f} / {max(x['t'] for x in v):5.2f}")

if "N" in M:
    RN, W, q = M["N"]["ram"], M["N"]["W"], 0.9
    lav = W * (1 - q) / q
    RS, CS = 30 * 1024 * 0.9, 8 * 0.9
    def cap(k, u):
        ciclo = lav + W
        ram = (M[k]["ram"] * W + RN * lav) / ciclo
        core = (M[k]["cpu"] + u * lav) / ciclo
        return min(RS / ram, CS / core)
    print(f"\nDensità (attesa {W:.0f} s, quota 0,9, lavoro {lav:.1f} s, RAM in lavoro = N {RN:.0f} MiB), sandbox per server:")
    for u in (0.05, 0.1, 0.2):
        print(f"  u={u}: " + ", ".join(f"{k} {cap(k, u):.0f}" for k in M))
    def pareggio(a, b):  # u più alto con cap(a) > cap(b), per bisezione su [0, 2]
        if cap(a, 0) <= cap(b, 0): return 0.0
        lo, hi = 0.0, 2.0
        if cap(a, hi) > cap(b, hi): return hi
        for _ in range(60):
            m = (lo + hi) / 2
            lo, hi = (m, hi) if cap(a, m) > cap(b, m) else (lo, m)
        return lo
    print("\nRegola (PIANO.md): R vale se con u = 0,1 supera sia S-libero sia F-pigro.")
    if all(k in M for k in ("R-tardi", "S-libero", "F-pigro")):
        ok = cap("R-tardi", 0.1) > cap("S-libero", 0.1) and cap("R-tardi", 0.1) > cap("F-pigro", 0.1)
        print(f"  R-tardi {cap('R-tardi', 0.1):.0f}, S-libero {cap('S-libero', 0.1):.0f}, F-pigro {cap('F-pigro', 0.1):.0f} -> "
              f"{'VALE' if ok else 'NON VALE'}")
        for b in ("S-libero", "F-pigro"):
            print(f"  soglia u* (R-tardi meglio di {b} se u < u*): {pareggio('R-tardi', b):.3f} core")
