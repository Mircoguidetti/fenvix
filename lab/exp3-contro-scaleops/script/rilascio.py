"""Quanto e quanto in fretta la RAM torna davvero alla macchina (domanda di Mirco: 'quando spengo un programma la RAM
non torna subito'). Per ogni prova: MemAvailable della macchina all'inizio dell'attesa e media tra 6 e 8,5 s
(prima di ogni riaccensione o rilettura, che partono a 9 s o dopo); t80 = primo campione in cui l'aumento raggiunge l'80% di quello finale. Separa le prove S in cui
dopo l'uscita in swap restavano più di 32 MiB anonimi (controllo dell'analisi) per vedere se cambiano la RAM."""
import glob, json, statistics as st, sys
cart = sys.argv[1]
for c in ["N", "S-zram-lz4", "S-zram-lzo-rle", "S-disco", "S-disco-pigro", "R-anticipato", "R-anticipato3", "R-tardi"]:
    gruppi = {"tutte": [], "con residuo": []}
    for f in glob.glob(f"{cart}/{c}_*.json"):
        d = json.load(open(f)); W = d["eventi"]["fine_attesa_s"]
        att = [x for x in d["campioni"] if 0 <= x[0] < W]
        A = d["altro_mib"] * 2**20
        ram = st.mean(x[6] - x[2] - max(0, min(x[8], x[6] - x[1] - x[2] - A)) + x[4] for x in att) / 2**20
        ma = [x[7] for x in att]; base, fin = ma[0], st.mean(x[7] for x in att if 6 <= x[0] < 8.5)
        mf = st.mean(x[9] for x in att if 6 <= x[0] < 8.5) - att[0][9]
        t80 = next((x[0] for x in att if x[7] - base >= 0.8 * (fin - base)), None) if fin > base else None
        riga = (ram, (fin - base) / 2**20, t80 if t80 is not None else float("nan"), mf / 2**20)
        gruppi["tutte"].append(riga)
        if d["eventi"].get("anon_swap_dopo_kib", [0])[0] > 32 * 1024:
            gruppi["con residuo"].append(riga)
    for g, v in gruppi.items():
        if v:
            print(f"{c:15} {g:12} n={len(v):2}  RAM attesa {st.mean(a[0] for a in v):6.1f} MiB  "
                  f"MemAvailable macchina +{st.mean(a[1] for a in v):5.0f} MiB  t80 {st.mean(a[2] for a in v):5.2f} s  "
                  f"MemFree +{st.mean(a[3] for a in v):5.0f} MiB")
