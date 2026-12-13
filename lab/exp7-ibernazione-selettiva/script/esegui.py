"""Prova 4: N (10), S (20), H (20) per attese di 12 s e 60 s, ordine casuale (seme 7). Avvia il modello finto."""
import os, random, subprocess, sys, time
os.environ["no_proxy"] = os.environ["NO_PROXY"] = "127.0.0.1,localhost"  # le richieste locali non passano dal proxy
REP = {"N": 10, "S": 20, "H": 20}
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
qui = os.path.dirname(os.path.abspath(__file__))
modello = subprocess.Popen([sys.executable, "-I", f"{qui}/modello.py"])
time.sleep(1)
import urllib.request
urllib.request.urlopen("http://127.0.0.1:8098/stream?w=0.1", timeout=5).read()  # il modello finto risponde?
ATTESE = (12, 60)
if len(sys.argv) > 2:  # seconda tornata dopo la revisione, es. "N:10,S2:20,H-tardi:20" "60"
    REP = {c: int(n) for c, n in (x.split(":") for x in sys.argv[2].split(","))}
    ATTESE = tuple(int(w) for w in sys.argv[3].split(","))
ordine = [(c, w, r) for c, n in REP.items() for w in ATTESE for r in range(n)]
random.Random(7).shuffle(ordine)
try:
    for i, (c, w, r) in enumerate(ordine):
        if os.path.exists(f"{OUT}/{c}_{w}_{r:02d}.json"):
            continue
        for tentativo in range(3):
            p = subprocess.run([sys.executable, "-I", f"{qui}/prova.py", c, str(r), OUT, str(w)], capture_output=True, text=True)
            if p.returncode == 0:
                break
            with open(f"{OUT}/errori.log", "a") as f:
                f.write(f"{time.strftime('%H:%M:%S')} {c} {w} {r} tentativo {tentativo}\n{p.stderr[-2000:]}\n")
        if p.returncode != 0:
            with open(f"{OUT}/fallite.txt", "a") as f:
                f.write(f"{c} {w} {r}\n")
        print(time.strftime('%H:%M:%S'), i + 1, len(ordine), p.stdout.strip() or f"ERRORE {c} {w} {r}", flush=True)
finally:
    modello.terminate()
