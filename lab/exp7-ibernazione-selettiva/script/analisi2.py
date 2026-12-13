"""Prova 4, metodo 2 (indipendente da analisi.py, legge solo i JSON).
Cosa conta:
- RAM "prudente" = usage - page cache + zram (la swap cache resta contata), media pesata sul tempo (trapezi),
  nella finestra della regola: da fine uscita in swap (N: 1 s) all'istante della modifica a metà attesa;
- la stessa sull'attesa intera;
- differenza S - H in % di N con intervallo dal test di permutazione (non bootstrap) e IC95 da percentili di
  differenze tra coppie a caso;
- quota del contorno liberata: (N - X) / memoria anonima del contorno prima dello swap (anon_prima_kib di S e H).
Uso: python3 -I analisi2.py cartella"""
import glob, json, random, sys

MiB = 2 ** 20


def integra(pt):
    if len(pt) < 2:
        return float("nan")
    return sum((t1 - t0) * (a + b) / 2 for (t0, a), (t1, b) in zip(pt, pt[1:])) / (pt[-1][0] - pt[0][0])


per = {}
for f in glob.glob(f"{sys.argv[1]}/*.json"):
    d = json.load(open(f))
    e = d["eventi"]
    W = e["fine_attesa_s"]
    ini, fin = max(1.0, e.get("pageout_fine_s", 1.0)), e["modifica_s"]
    val = lambda x: (x[6] - x[2] + x[4]) / MiB
    pre = integra([(x[0], val(x)) for x in d["campioni"] if ini <= x[0] <= fin])
    tutta = integra([(x[0], val(x)) for x in d["campioni"] if 0 <= x[0] <= W])
    per.setdefault((d["condizione"], int(d["attesa_s"])), []).append(
        dict(pre=pre, tutta=tutta, t=d["pronto_s"], ts=d["ts_ritorno"].get("ms", -1),
             pezzi=d["agente"].get("pezzi", -1), gap=d["agente"].get("maxgap_ms", -1),
             meta=d["anteprima_a_meta"].get("ms", -1), mod=d["modifica_vista"],
             contorno=(e["anon_prima_kib"][0] / 1024) if e.get("anon_prima_kib") else None))

media = lambda v: sum(v) / len(v)
mediana = lambda v: sorted(v)[len(v) // 2] if len(v) % 2 else (sorted(v)[len(v) // 2 - 1] + sorted(v)[len(v) // 2]) / 2
print("cond W   n | RAM prudente prima sonde / intera | ritorno mediana / p95 / max s | tsserver ms mediana / max | "
      "pezzi min | ritardo max ms | anteprima a metà ms mediana / max | modifica vista")
for k in sorted(per, key=lambda k: (k[1], "NSH".index(k[0]))):
    v = per[k]
    t = sorted(x["t"] for x in v)
    print(f"{k[0]:4} {k[1]:3} {len(v):2} | {media([x['pre'] for x in v]):6.1f} / {media([x['tutta'] for x in v]):6.1f} | "
          f"{mediana(t):.3f} / {t[min(len(t) - 1, int(0.95 * len(t)))]:.3f} / {t[-1]:.3f} | "
          f"{mediana([x['ts'] for x in v]):5.0f} / {max(x['ts'] for x in v):5.0f} | {min(x['pezzi'] for x in v):3} | "
          f"{max(x['gap'] for x in v):5.0f} | {mediana([x['meta'] for x in v]):6.0f} / {max(x['meta'] for x in v):6.0f} | "
          f"{sum(x['mod'] for x in v)}/{len(v)}")

rng = random.Random(2)
for W in (12, 60):
    if not all((c, W) in per for c in "NSH"):
        continue
    N = media([x["pre"] for x in per[("N", W)]])
    S = [x["pre"] for x in per[("S", W)]]
    H = [x["pre"] for x in per[("H", W)]]
    oss = 100 * (media(S) - media(H)) / N
    tutti, nS, conta = S + H, len(S), 0
    for _ in range(10000):
        rng.shuffle(tutti)
        if abs(100 * (media(tutti[:nS]) - media(tutti[nS:])) / N) >= abs(oss):
            conta += 1
    coppie = sorted(100 * (rng.choice(S) - rng.choice(H)) / N for _ in range(10000))
    contorno = media([x["contorno"] for c in "SH" for x in per[(c, W)]])
    agente = N - contorno
    print(f"\nW={W}: N {N:.1f} MiB; memoria anonima del contorno prima dello swap {contorno:.1f} MiB, il resto (agente e kernel) {agente:.1f} MiB")
    print(f"  S - H = {oss:.2f}% di N, p (permutazione) = {conta / 10000:.4f}, coppie a caso 2,5-97,5%: {coppie[250]:.1f} .. {coppie[9750]:.1f}")
    for c in "SH":
        X = media([x["pre"] for x in per[(c, W)]])
        print(f"  {c}: RAM {X:.1f} MiB, -{100 * (N - X) / N:.1f}% di N, contorno liberato {100 * (N - X) / max(1e-9, N - agente):.1f}%")
