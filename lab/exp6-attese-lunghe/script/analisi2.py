"""Prova 3, metodo 2 (indipendente da analisi.py, legge solo i JSON; chiesto dalla revisione esterna).
Cosa conta:
- RAM in attesa, due letture: (a) "prudente" = usage - page cache + zram (la swap cache resta contata come RAM);
  (b) "solo processi" = rss + memoria del kernel (altro) + zram. Media pesata sul tempo (trapezi), non media dei campioni.
- CPU per ciclo = CPU del container (cpuacct) + CPU spesa dall'host per pageout e svuotamento (cpu_host_s, se c'è).
- Densità: il più grande n intero con n * RAM media del ciclo <= 90% di 30 GiB e n * core medi del ciclo <= 90% di 8 vCPU.
  Ciclo = attesa W + lavoro W*(1-q)/q con q = 0,9; nel lavoro RAM = N (due scelte: N medio o N del primo minuto)
  e CPU = u core.
Uso: python3 -I analisi2.py cartella [cartella ...]   (le condizioni di una cartella dopo sostituiscono le precedenti)"""
import glob, json, sys


def integra(pt):  # media pesata sul tempo con i trapezi
    area = sum((t1 - t0) * (a + b) / 2 for (t0, a), (t1, b) in zip(pt, pt[1:]))
    return area / (pt[-1][0] - pt[0][0])


dati = {}
for cart in sys.argv[1:]:
    nuove = {}
    for f in glob.glob(f"{cart}/*.json"):
        d = json.load(open(f))
        nuove.setdefault(d["condizione"], []).append(d)
    dati.update(nuove)

MiB = 2 ** 20
ris = {}
for k, prove in dati.items():
    righe = []
    for d in prove:
        W = d["eventi"]["fine_attesa_s"]
        A = d["altro_mib"] * MiB
        cs = [x for x in d["campioni"] if 0 <= x[0] <= W]
        a = integra([(x[0], (x[6] - x[2] + x[4]) / MiB) for x in cs])
        b = integra([(x[0], (x[1] + A + x[4]) / MiB) for x in cs])
        m1 = integra([(x[0], (x[6] - x[2] + x[4]) / MiB) for x in cs if x[0] < 60])
        cpu = (d["campioni"][-1][10] - d["campioni"][0][10]) / 1e9 + d["eventi"].get("cpu_host_s", 0.0)
        righe.append((a, b, m1, cpu, d["pronto_s"], W))
    n = len(righe)
    med = lambda i: sum(r[i] for r in righe) / n
    t = sorted(r[4] for r in righe)
    ris[k] = dict(n=n, a=med(0), b=med(1), m1=med(2), cpu=med(3), W=righe[0][5], t50=t[n // 2] if n % 2 else (t[n // 2 - 1] + t[n // 2]) / 2,
                  t95=t[min(n - 1, int(0.95 * n))], tmax=t[-1])

print("cond      n | RAM prudente | RAM solo processi | CPU per ciclo s | pronto s mediana / p95 / max")
for k in ("N", "S-libero", "F-pigro", "R-tardi"):
    if k in ris:
        r = ris[k]
        print(f"{k:9} {r['n']:2} | {r['a']:8.1f} | {r['b']:8.1f} | {r['cpu']:6.2f} | {r['t50']:.3f} / {r['t95']:.3f} / {r['tmax']:.3f}")

if "N" in ris:
    W, q = ris["N"]["W"], 0.9
    lav = W * (1 - q) / q
    for nome, RN in (("N medio", ris["N"]["a"]), ("N primo minuto", ris["N"]["m1"])):
        for lettura in ("a", "b"):
            print(f"\nDensità, RAM in lavoro = {nome} ({RN:.0f} MiB), RAM in attesa = lettura {'prudente' if lettura == 'a' else 'solo processi'}:")
            for u in (0.05, 0.1, 0.2):
                riga = []
                for k in ("N", "S-libero", "F-pigro", "R-tardi"):
                    if k not in ris: continue
                    ram = (ris[k][lettura] * W + RN * lav) / (W + lav)
                    core = (ris[k]["cpu"] + u * lav) / (W + lav)
                    n = 0
                    while (n + 1) * ram <= 30 * 1024 * 0.9 and (n + 1) * core <= 8 * 0.9:
                        n += 1
                    riga.append(f"{k} {n}")
                print(f"  u={u}: " + ", ".join(riga))
