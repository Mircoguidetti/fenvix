"""Metodo 1 (Python). Per ogni prova:
- ram_attesa_mib: media, nei campioni con 0 <= t < fine attesa, di (memoria del cgroup 'usage_in_bytes' + RAM usata
  dalla zram). La zram non è contata dentro il cgroup in cgroup v1, quindi va sommata a mano.
- pronto_s: secondi dalla fine dell'attesa a tutti i file dell'anteprima serviti (200).
- cpu_s: CPU di tutta la macchina (jiffies/100) dal primo all'ultimo campione (attesa + ritorno + 1 s);
  si confrontano i totali tra condizioni (N dà il fondo).
- swap_mib: (pswpin + pswpout) * 4 KiB.
Scrive anche campioni.csv (una riga per campione) per il metodo 2 (awk)."""
import glob, json, statistics as st, sys

cart = sys.argv[1]
righe, per = [], {}
with open(f"{cart}/campioni.csv", "w") as csv:
    for f in sorted(glob.glob(f"{cart}/*.json")):
        d = json.load(open(f))
        if len(d["campioni"][0]) < 10:
            continue  # formato vecchio (prove di funzionamento)
        W = d["eventi"]["fine_attesa_s"]
        c = d["campioni"]
        att = [x[6] + x[4] for x in c if 0 <= x[0] < W]
        ram = st.mean(att) / 2**20
        cpu = (c[-1][5] - c[0][5]) / 100
        sw = (d["pswpin"] + d["pswpout"]) * 4096 / 2**20
        per.setdefault(d["condizione"], []).append((ram, d["pronto_s"], cpu, sw))
        for x in c:
            csv.write(f"{d['condizione']},{d['ripetizione']},{W},{x[0]},{x[6]},{x[4]}\n")


def p95(v):  # rango più vicino
    v = sorted(v)
    return v[max(0, -(-95 * len(v) // 100) - 1)]


ord_ = ["N", "S-zram-lz4", "S-zram-lzo-rle", "S-disco", "S-disco-pigro", "R-anticipato", "R-anticipato3", "R-tardi"]
ris = {}
print(f"{'condizione':16} n  RAM_attesa_MiB(media,min,max)  pronto_s(mediana,p95)  CPU_s(media)  swap_MiB(media)")
for k in ord_:
    if k not in per:
        continue
    v = per[k]
    r = [x[0] for x in v]; p = [x[1] for x in v]; cp = [x[2] for x in v]; s = [x[3] for x in v]
    ris[k] = dict(ram=st.mean(r), p95=p95(p), med=st.median(p))
    print(f"{k:16} {len(v):2} {st.mean(r):7.1f} {min(r):7.1f} {max(r):7.1f}   {st.median(p):6.3f} {p95(p):6.3f}   "
          f"{st.mean(cp):6.2f}   {st.mean(s):7.1f}")

if "N" in ris:
    N = ris["N"]["ram"]
    print(f"\nRAM di N durante l'attesa: {N:.1f} MiB")
    for k, v in ris.items():
        print(f"  {k:16} libera {N - v['ram']:6.1f} MiB = {100 * (N - v['ram']) / N:5.1f}% di N")
    print("\nRegole decise prima (PIANO.md):")
    for r in ("R-anticipato", "R-anticipato3", "R-tardi"):
        if r not in ris:
            continue
        for s in ("S-zram-lz4", "S-zram-lzo-rle"):
            if s in ris:
                guad = 100 * (ris[s]["ram"] - ris[r]["ram"]) / N
                dt = ris[r]["p95"] - ris[s]["p95"]
                print(f"  {r} contro {s}: RAM in meno = {guad:.1f}% di N (serve >= 37%), "
                      f"p95 pronto più lento di {dt:+.3f} s (max +0.5) -> {'VINCE' if guad >= 37 and dt <= 0.5 else 'NON VINCE'}")
        for s in ("S-disco", "S-disco-pigro"):
            if s in ris:
                print(f"  {r} contro {s}: RAM {ris[r]['ram']:.1f} contro {ris[s]['ram']:.1f} MiB, "
                      f"p95 pronto {ris[r]['p95']:.3f} contro {ris[s]['p95']:.3f} s")
