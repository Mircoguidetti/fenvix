"""Prova 4b (dopo la revisione della prova 4). Legge una o più cartelle di JSON (W = 60).
Cosa conta, per condizione:
- RAM "prudente" = usage - page cache + zram, media pesata sul tempo (trapezi) in due finestre:
  (a) prima delle sonde: da fine uscita in swap (N: 1 s) alla modifica di metà attesa;
  (b) attesa utile: da fine uscita in swap a W - 1,5 s (prima di ogni rilettura o scongelamento);
- tempo per tornare pronti dalla fine dell'attesa (mediana / p95 / max) e tsserver al ritorno;
- agente: RssAnon e RssFile a metà attesa (KiB), tempo del suo lavoro sulla memoria dopo il ritorno (ms);
- CPU dello swap ripetuto (S2, spesa dall'host) e del container (cpuacct) su tutta la prova;
- MiB scritti e letti dallo swap (pswpin + pswpout) su tutta la prova.
Uso: python3 -I analisi_b.py cartella [cartella ...]"""
import glob, json, sys

MiB = 2 ** 20


def integra(pt):
    return sum((t1 - t0) * (a + b) / 2 for (t0, a), (t1, b) in zip(pt, pt[1:])) / (pt[-1][0] - pt[0][0])


def q(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(p * len(v)))]


per = {}
for cart in sys.argv[1:]:
    for f in glob.glob(f"{cart}/*_60_*.json"):
        d = json.load(open(f))
        e = d["eventi"]
        W = e["fine_attesa_s"]
        ini = max(1.0, e.get("pageout_fine_s", 1.0))
        val = lambda x: (x[6] - x[2] + x[4]) / MiB
        c = d["campioni"]
        r = dict(a=integra([(x[0], val(x)) for x in c if ini <= x[0] <= e["modifica_s"]]),
                 b=integra([(x[0], val(x)) for x in c if ini <= x[0] <= W - 1.5]),
                 t=d["pronto_s"], ts=d["ts_ritorno"]["ms"], gap=d["agente"]["maxgap_ms"], pezzi=d["agente"]["pezzi"],
                 cpu=(c[-1][10] - c[0][10]) / 1e9 + e.get("swap_ripetuto", {}).get("cpu_s", 0.0),
                 anon=(e.get("agente_mem_kib_meta") or [0, 0, -1, -1])[2:] if len(e.get("agente_mem_kib_meta") or []) > 2 else None,
                 lav=(d.get("agente_lavoro") or {}).get("ms"),
                 io=(d["pswpin"] + d["pswpout"]) * 4096 / MiB)
        per.setdefault(d["condizione"], []).append(r)

ordine = ["N", "S", "S2", "S-tardi", "H", "H-tardi", "H-tardi-p"]
print("cond      n | RAM prima sonde | RAM attesa utile | pronto mediana / p95 / max s | tsserver ms mediana / max | "
      "agente pezzi min, ritardo max ms | agente RssAnon / RssFile MiB | lavoro agente ms mediana | CPU s | swap letto+scritto MiB")
M = {}
for k in ordine:
    if k not in per:
        continue
    v = per[k]
    m = lambda key: sum(x[key] for x in v) / len(v)
    M[k] = dict(a=m("a"), b=m("b"))
    an = [x["anon"] for x in v if x["anon"]]
    lav = [x["lav"] for x in v if x["lav"] is not None]
    print(f"{k:8} {len(v):2} | {m('a'):6.1f} | {m('b'):6.1f} | {q([x['t'] for x in v], .5):.3f} / {q([x['t'] for x in v], .95):.3f} / "
          f"{max(x['t'] for x in v):.3f} | {q([x['ts'] for x in v], .5):4.0f} / {max(x['ts'] for x in v):4.0f} | "
          f"{min(x['pezzi'] for x in v)}, {max(x['gap'] for x in v)} | "
          + (f"{sum(a[0] for a in an) / len(an) / 1024:5.1f} / {sum(a[1] for a in an) / len(an) / 1024:5.1f}" if an else "   -  /   -  ")
          + f" | {q(lav, .5) if lav else '-'} | {m('cpu'):5.2f} | {m('io'):5.0f}")
if "N" in M:
    N = M["N"]["a"]
    print(f"\nDifferenze in % di N ({N:.0f} MiB), finestra prima delle sonde / attesa utile:")
    for a, b in (("S", "H"), ("S2", "H"), ("S2", "H-tardi"), ("S-tardi", "H-tardi")):
        if a in M and b in M:
            print(f"  {a} - {b}: {100 * (M[a]['a'] - M[b]['a']) / N:5.1f}% / {100 * (M[a]['b'] - M[b]['b']) / N:5.1f}%  "
                  f"({M[a]['b'] - M[b]['b']:.0f} MiB nell'attesa utile)")
