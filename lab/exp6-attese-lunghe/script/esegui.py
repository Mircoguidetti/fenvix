"""Prova 3: attese di 300 s, 10 ripetizioni per condizione, ordine casuale (seme 6). Riprende da dove si è fermato."""
import os, random, subprocess, sys, time
REP = {"N": 10, "S-libero": 10, "F-pigro": 10, "R-tardi": 10}
OUT = sys.argv[1]
if len(sys.argv) > 2:  # ripetizione di alcune condizioni, es. "S-libero,F-pigro"
    REP = {c: REP[c] for c in sys.argv[2].split(",")}
os.makedirs(OUT, exist_ok=True)
ordine = [(c, r) for c, n in REP.items() for r in range(n)]
random.Random(6).shuffle(ordine)
qui = os.path.dirname(os.path.abspath(__file__))
for i, (c, r) in enumerate(ordine):
    if os.path.exists(f"{OUT}/{c}_{r:02d}.json"):
        continue
    for tentativo in range(3):
        p = subprocess.run([sys.executable, "-I", f"{qui}/prova.py", c, str(r), OUT, "300"], capture_output=True, text=True)
        if p.returncode == 0:
            break
        with open(f"{OUT}/errori.log", "a") as f:
            f.write(f"{time.strftime('%H:%M:%S')} {c} {r} tentativo {tentativo}\n{p.stderr[-2000:]}\n")
    if p.returncode != 0:
        with open(f"{OUT}/fallite.txt", "a") as f:
            f.write(f"{c} {r}\n")
    print(time.strftime('%H:%M:%S'), i + 1, len(ordine), p.stdout.strip() or f"ERRORE {c} {r}", flush=True)
