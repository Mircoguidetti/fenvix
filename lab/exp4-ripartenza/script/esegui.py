"""Prova 2: tutte le prove in ordine casuale (seme fisso 4). Riprende da dove si è fermato."""
import os, random, subprocess, sys, time
REP = {"N": 10, "S-zram-lz4": 20, "S-disco": 20, "F-zram-lz4": 20, "F-disco": 20, "R-anticipato": 20}
REP2 = {"S-disco-pigro": 10}  # aggiunto dopo la revisione esterna: lo swap di Kubernetes non rilegge prima
if len(sys.argv) > 2 and sys.argv[2] == "pigro":
    REP = REP2
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
ordine = [(c, r) for c, n in REP.items() for r in range(n)]
random.Random(4).shuffle(ordine)
qui = os.path.dirname(os.path.abspath(__file__))
for i, (c, r) in enumerate(ordine):
    if os.path.exists(f"{OUT}/{c}_{r:02d}.json"):
        continue
    for tentativo in range(3):
        p = subprocess.run([sys.executable, "-I", f"{qui}/prova.py", c, str(r), OUT, "12"], capture_output=True, text=True)
        if p.returncode == 0:
            break
        with open(f"{OUT}/errori.log", "a") as f:
            f.write(f"{time.strftime('%H:%M:%S')} {c} {r} tentativo {tentativo}\n{p.stderr[-2000:]}\n")
    if p.returncode != 0:
        with open(f"{OUT}/fallite.txt", "a") as f:
            f.write(f"{c} {r}\n")
    print(time.strftime('%H:%M:%S'), i + 1, len(ordine), p.stdout.strip() or f"ERRORE {c} {r}", flush=True)
