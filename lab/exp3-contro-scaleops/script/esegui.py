"""Lancia tutte le prove in ordine casuale (seme fisso 3). Riprende da dove si è fermato: salta le prove già salvate."""
import os, random, subprocess, sys, time
COND = ["N", "S-zram-lz4", "S-zram-lzo-rle", "S-disco", "S-disco-pigro", "R-anticipato", "R-anticipato3", "R-tardi"]
REP = 10
OUT = sys.argv[1]
ordine = [(c, r) for c in COND for r in range(REP)]
random.Random(3).shuffle(ordine)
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
    print(time.strftime('%H:%M:%S'), i + 1, len(ordine), p.stdout.strip() or f"ERRORE {c} {r}", flush=True)
