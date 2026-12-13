"""Quanto tempo e quante righe ha richiesto il codice già scritto (dalla cronologia git).
Conta, per ogni file di codice del prototipo: righe oggi, primo e ultimo commit, numero di commit."""
import subprocess, json, sys
FILE = ["lab/exp9-densita-vera/script/fenvixd.py", "lab/exp9-densita-vera/script/banco.py",
        "lab/exp12-aggancio-sdk/fenvix_hooks.py", "lab/exp14-fatta-in-casa/script/banco_h.py",
        "lab/exp14-fatta-in-casa/script/esegui_h.py"]
def g(*a): return subprocess.run(["git", *a], capture_output=True, text=True).stdout.strip()
out = {}
for f in FILE:
    date = g("log", "--follow", "--format=%aI", "--", f).splitlines()
    try: righe = sum(1 for _ in open(f))
    except FileNotFoundError: continue
    out[f] = {"righe": righe, "commit": len(date), "primo": date[-1] if date else None, "ultimo": date[0] if date else None}
json.dump(out, sys.stdout, indent=1)
