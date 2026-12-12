"""Metodo 1 (Python). Cosa si conta, per ogni prova:
- ram_mib (misura principale, dopo la revisione esterna): media, nei campioni con 0 <= t < fine attesa, di
  usage_in_bytes del cgroup - total_cache - swap cache inutile + RAM della zram, dove
  swap cache inutile = min(SwapCached, usage - rss - cache - altro) e altro = memoria del kernel misurata prima
  (revisione esterna dei risultati: SwapCached conta anche pagine tornate in RAM e in uso, che stanno già in rss).
  Esclusi: la cache dei file (cambia da prova a prova per motivi esterni al metodo) e la swap cache (pagine già
  scritte su disco che il kernel butta senza costo appena serve RAM; SwapCached è della macchina, ma solo il
  container di prova va in swap). Entrambe sono RAM che si libera gratis, quindi toglierle è a favore di S.
  Si mostra a parte la RAM con la cache (con cache).
- tempo_s: dalla fine dell'attesa a "pronto". Per R è la ricarica completa della pagina nel browser (il browser perde
  Vite e ricarica); per N e S la scheda resta viva, quindi è il tempo perché il server serva tutti i file.
- cpu_s: CPU di tutta la macchina (jiffies / 100, CLK_TCK = 100) dal primo all'ultimo campione.
- swap_mib: (pswpin + pswpout) * 4 KiB.
Scrive campioni.csv e prove.csv per il metodo 2 (awk)."""
import glob, json, os, statistics as st, sys

cart = sys.argv[1]
per, controlli = {}, []
csv = open(f"{cart}/campioni.csv", "w")
pcsv = open(f"{cart}/prove.csv", "w")
for f in sorted(glob.glob(f"{cart}/*.json")):
    d = json.load(open(f))
    c, ev, k = d["campioni"], d["eventi"], d["condizione"]
    W = ev["fine_attesa_s"]
    att = [x for x in c if 0 <= x[0] < W]
    if len(att) < 0.9 * W / 0.1 - 5:
        controlli.append(f"{f}: solo {len(att)} campioni nell'attesa")
    if "richiamo_fine_s" in ev and ev["richiamo_fine_s"] > W:
        controlli.append(f"{f}: rilettura finita dopo la fine dell'attesa ({ev['richiamo_fine_s']})")
    if "anon_swap_dopo_kib" in ev and k[0] in "SF" and ev["anon_swap_dopo_kib"][0] > 32 * 1024:
        controlli.append(f"{f}: dopo l'uscita in swap restano {ev['anon_swap_dopo_kib'][0] // 1024} MiB anonimi")
    A = d["altro_mib"] * 2**20
    sc = lambda x: max(0, min(x[8], x[6] - x[1] - x[2] - A))
    ram = st.mean(x[6] - x[2] - sc(x) + x[4] for x in att) / 2**20
    ramt = st.mean(x[6] + x[4] for x in att) / 2**20
    cpu = (c[-1][5] - c[0][5]) / 100
    sw = (d["pswpin"] + d["pswpout"]) * 4096 / 2**20
    per.setdefault(k, []).append(dict(ram=ram, ramt=ramt, t=d["pronto_s"], cpu=cpu, sw=sw,
                                       file=d["pronto_file_s"], ric=d["ricarica_s"]))
    for x in att:
        csv.write(f"{k},{d['ripetizione']},{x[0]},{x[6]},{x[2]},{x[8]},{x[4]},{x[1]},{A}\n")
    pcsv.write(f"{k},{d['ripetizione']},{d['pronto_s']}\n")
csv.close(); pcsv.close()

ord_ = ["N", "S-zram-lz4", "S-disco", "S-disco-pigro", "F-zram-lz4", "F-disco", "R-anticipato"]
fallite = {}
if os.path.exists(f"{cart}/fallite.txt"):
    for l in open(f"{cart}/fallite.txt"):
        fallite[l.split()[0]] = fallite.get(l.split()[0], 0) + 1
M = {}
print(f"{'condizione':15} n fall | RAM MiB media [min-max] | con cache | tempo s mediana / max | file s med | "
      f"ricarica s med | CPU s | swap MiB")
for k in ord_:
    if k not in per:
        continue
    v = per[k]
    g = lambda n: [x[n] for x in v]
    M[k] = dict(ram=st.mean(g("ram")), med=st.median(g("t")), max=max(g("t")), sw=st.mean(g("sw")))
    print(f"{k:15} {len(v):2} {fallite.get(k, 0):3}  | {st.mean(g('ram')):6.1f} [{min(g('ram')):6.1f}-{max(g('ram')):6.1f}] "
          f"| {st.mean(g('ramt')):6.1f} | {st.median(g('t')):6.3f} / {max(g('t')):6.3f} | {st.median(g('file')):6.3f} | "
          f"{st.median(g('ric')):6.3f} | {st.mean(g('cpu')):5.2f} | {st.mean(g('sw')):6.1f}")

print("\nControlli:", "nessun problema" if not controlli else "")
for x in controlli:
    print("  ", x)

if "N" in M:
    N = M["N"]["ram"]
    print(f"\nRAM di N durante l'attesa: {N:.1f} MiB. RAM liberata rispetto a N:")
    for k, v in M.items():
        print(f"  {k:15} {N - v['ram']:6.1f} MiB = {100 * (N - v['ram']) / N:5.1f}%")
    print("\nRegole decise prima (PIANO.md). Con n = 20 il 'p95' a rango più vicino è il 19° valore; qui si usa il "
          "massimo, più severo. R-anticipato3 è esplorativo e non entra nelle regole.")
    r = "R-anticipato"
    if r in M:
        for s in ("S-zram-lz4", "S-zram-lzo-rle"):
            if s in M:
                guad = 100 * (M[s]["ram"] - M[r]["ram"]) / N
                dt = M[r]["max"] - M[s]["max"]
                print(f"  {r} contro {s}: RAM in meno = {guad:.1f}% di N (serve >= 37%); tempo massimo "
                      f"{dt:+.3f} s (ammesso fino a +0.5) -> {'VINCE' if guad >= 37 and dt <= 0.5 else 'NON VINCE'}")
        s = "S-disco"
        if s in M:
            dram = 100 * (M[r]["ram"] - M[s]["ram"]) / N
            dt = M[r]["max"] - M[s]["max"]
            dsw = M[s]["sw"] - M[r]["sw"]
            ok = dram <= 5 and dt <= 0.5 and dsw >= 100
            print(f"  {r} contro {s}: RAM in più = {dram:+.1f}% di N (max +5%); tempo massimo {dt:+.3f} s (max +0.5); "
                  f"swap evitato {dsw:.0f} MiB per risveglio (serve >= 100) -> {'VINCE' if ok else 'NON VINCE'}")
    import random
    def boot(a, b, n=5000):  # intervallo 95% della differenza delle medie di RAM (a - b), in % di N
        rng = random.Random(1); va = [x["ram"] for x in per[a]]; vb = [x["ram"] for x in per[b]]; d = []
        for _ in range(n):
            d.append(100 * (st.mean(rng.choices(va, k=len(va))) - st.mean(rng.choices(vb, k=len(vb)))) / N)
        d.sort(); return d[int(0.025 * n)], d[int(0.975 * n)]
    print("\nRegole della prova 2 (PIANO.md di exp4, fissate prima; aggiunto dopo la revisione: intervallo bootstrap 95%,"
          " 'non deciso' se contiene la soglia):")
    for f, s in (("F-disco", "S-disco"), ("F-disco", "S-disco-pigro"), ("F-zram-lz4", "S-zram-lz4")):
        if f in M and s in M:
            g = 100 * (M[s]["ram"] - M[f]["ram"]) / N
            dt = M[f]["max"] - M[s]["max"]
            lo, hi = boot(s, f)
            v = "NON MIGLIORA" if dt > 0.2 or hi < 10 else ("MIGLIORA" if lo >= 10 else "NON DECISO")
            print(f"  {f} contro {s}: RAM in meno = {g:.1f}% di N [IC95 {lo:.1f}..{hi:.1f}] (serve >= 10%); "
                  f"tempo massimo {dt:+.3f} s (max +0.2) -> {v}")
    r = "R-anticipato"
    if r in M:
        for f in ("F-zram-lz4", "F-disco"):
            if f in M:
                g = 100 * (M[f]["ram"] - M[r]["ram"]) / N
                dt = M[r]["max"] - M[f]["max"]
                print(f"  {r} contro {f}: RAM in meno = {g:.1f}% di N; tempo massimo {dt:+.3f} s")
