"""Prova 4, metodo 1 (Python). Per ogni prova: RAM in attesa (usage - cache - swap cache inutile, come prova 1),
tempo di ritorno (tsserver + file serviti, dalla fine dell'attesa), agente (pezzi, ritardo massimo), richiesta
all'anteprima a metà attesa, modifica vista. Regole di PIANO.md (piano corretto). Scrive prove.csv per il controllo awk."""
import glob, json, random, statistics as st, sys
cart = sys.argv[1]
per = {}
with open(f"{cart}/prove.csv", "w") as out:
    for f in sorted(glob.glob(f"{cart}/*.json")):
        d = json.load(open(f)); c = d["campioni"]; W = d["eventi"]["fine_attesa_s"]; k = (d["condizione"], int(d["attesa_s"]))
        A = d["altro_mib"] * 2**20
        # regola: RAM prima delle sonde di metà attesa (revisione: le sonde svegliano S ma non H), cioè
        # tra la fine dell'uscita in swap e la modifica; per N la stessa finestra con l'orario della modifica
        t_ini = d["eventi"].get("pageout_fine_s", 1.0); t_fin = d["eventi"]["modifica_s"]
        ram_pre = st.mean((x[6] - x[2] - max(0, min(x[8], x[6] - x[1] - x[2] - A)) + x[4]) / 2**20
                          for x in c if max(t_ini, 1.0) <= x[0] < t_fin)
        att = [x for x in c if 0 <= x[0] < W]
        ram = st.mean((x[6] - x[2] - max(0, min(x[8], x[6] - x[1] - x[2] - A)) + x[4]) / 2**20 for x in att)
        a = d["agente"]; m = d["anteprima_a_meta"]
        r = dict(ram=ram_pre, ram_tutta=ram, t=d["pronto_s"], ts=d["ts_ritorno"]["ms"], pezzi=a.get("pezzi", -1), gap=a.get("maxgap_ms", -1),
                 meta=m.get("ms", -1), mod=d["modifica_vista"], cpu=(c[-1][10] - c[0][10]) / 1e9)
        per.setdefault(k, []).append(r)
        out.write(f"{k[0]},{k[1]},{d['ripetizione']},{ram_pre:.3f},{r['t']},{r['pezzi']},{r['gap']},{ram:.3f}\n")
print(f"{'cond':4} {'W':>3} n | RAM MiB prima delle sonde / attesa intera | ritorno s med/max | tsserver ms med | agente pezzi min / ritardo max ms | "
      f"anteprima a metà ms med | modifica vista | CPU s")
for k in sorted(per, key=lambda k: (k[1], "NSH".index(k[0]))):
    v = per[k]
    print(f"{k[0]:4} {k[1]:3} {len(v):2} | {st.mean(x['ram'] for x in v):6.1f} / {st.mean(x['ram_tutta'] for x in v):6.1f} | {st.median(x['t'] for x in v):5.3f} / "
          f"{max(x['t'] for x in v):5.3f} | {st.median(x['ts'] for x in v):5.0f} | {min(x['pezzi'] for x in v):3} / "
          f"{max(x['gap'] for x in v):5.0f} | {st.median(x['meta'] for x in v):6.0f} | "
          f"{sum(x['mod'] for x in v)}/{len(v)} | {st.mean(x['cpu'] for x in v):5.2f}")

def boot(a, b, N, n=5000):
    rng = random.Random(1); va = [x["ram"] for x in a]; vb = [x["ram"] for x in b]; d = []
    for _ in range(n):
        d.append(100 * (st.mean(rng.choices(va, k=len(va))) - st.mean(rng.choices(vb, k=len(vb)))) / N)
    d.sort(); return d[int(0.025 * n)], d[int(0.975 * n)]

print("\nRegole (PIANO.md, piano corretto):")
for W in (12, 60):
    if all((c, W) in per for c in "NSH"):
        N = st.mean(x["ram"] for x in per[("N", W)]); S = per[("S", W)]; H = per[("H", W)]
        g = 100 * (st.mean(x["ram"] for x in S) - st.mean(x["ram"] for x in H)) / N
        lo, hi = boot(S, H, N)
        pezzi_n = int(2 * W) - 1  # pezzi attesi: uno ogni 0,5 s per W secondi (revisione: non usare il minimo di N)
        agente_ok = all(x["pezzi"] >= pezzi_n and x["gap"] < 1000 for x in H)
        mod_ok = all(x["mod"] for x in H)
        dt = st.median(x["t"] for x in H) - st.median(x["t"] for x in S)
        print(f"  W={W}: H tiene {g:.1f}% di N in meno di S [IC95 {lo:.1f}..{hi:.1f}] (serve >= 5%); agente ok: {agente_ok}; "
              f"modifica vista: {mod_ok}; ritorno mediana {dt:+.3f} s (max +0.1)")
        if W == 60:
            v = ("VALE" if lo >= 5 and agente_ok and mod_ok and dt <= 0.1 else
                 "NON VALE" if hi < 5 or not agente_ok or not mod_ok or dt > 0.1 else "NON DECISO")
            print(f"  -> verdetto a 60 s: {v}")
