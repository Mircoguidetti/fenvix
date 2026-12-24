"""rifa' le prove dei rilievi: python3 -I riprova.py DA A  (righe di elenco.tsv) -> aggiunge a riprova.txt: mio giudice, loro check.py, loro check.py con FRONT_PLAIN=1"""
import subprocess, sys, os; H = "/tmp/rev_g11_b/"; C = "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front/check.py"
from concurrent.futures import ThreadPoolExecutor
def sh(a, env={}, t=40):
    try: r = subprocess.run(a, capture_output=True, text=True, timeout=t, env={**os.environ, **env}); return (r.stdout.strip().split("\n")[-1] or r.stderr.strip().split("\n")[-1])[:420]
    except subprocess.TimeoutExpired: return f"non finito in {t} s"
def one(l):
    t, top, c = l.split("\t"); f = f"{H}findings/{t}.sv"; k = [sys.executable, "-I"]
    return f"== {t} (TOP {top}, {c})\n  mio giudice : {sh(k + [H + 'jd.py', f, top, c, '300', '1'])}\n  check.py    : {sh(k + [C, f, top, '-', c]).replace(f, '')}\n  FRONT_PLAIN : {sh(k + [C, f, top, '-', c], {'FRONT_PLAIN': '1'}).replace(f, '')}\n"
ls = open(H + "findings/elenco.tsv").read().strip().split("\n")[int(sys.argv[1]):int(sys.argv[2])]
with ThreadPoolExecutor(2) as p:
    for x in p.map(one, ls): print(x, end=""); open(H + "findings/riprova.txt", "a").write(x)
