"""python3 -I run.py FOLDER [ONLY] : every .sv has a first line  // TOP RESET CLOCKS  (reset - none, '' auto) ; several lines '// ...' = several runs"""
import sys, os, re
from concurrent.futures import ThreadPoolExecutor
FRONT = os.environ.get("FRONT", "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
sys.dont_write_bytecode = True
sys.path.insert(0, FRONT)
import check
jobs = []
for f in sorted(os.listdir(sys.argv[1])):
    if not f.endswith((".sv", ".v")): continue
    if len(sys.argv) > 2 and not re.search(sys.argv[2], f): continue
    p = os.path.join(sys.argv[1], f)
    heads = []
    for l in open(p):
        m = re.match(r"// @ (\S+) (\S+) (\S+)\s*$", l)
        if m: heads.append(m.groups())
        else: break
    if not heads: heads = [(f.rsplit(".", 1)[0], None, None)]
    for h in heads: jobs.append((p, *h))
def one(j):
    p, top, reset, clock = j
    if reset is None: return j, check.apart(90, [p], top)
    return j, check.apart(90, [p], top, [] if reset == "-" else reset.split(","), clock)
with ThreadPoolExecutor(2) as pool:
    for (p, top, r, c), (o, t, s) in pool.map(one, jobs): print(f"{os.path.basename(p):28} {c or 'auto':18} {o:12} {t[:260]}", flush=True)
