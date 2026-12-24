"""The random circuits of the clock tests of the project (n5-clock/fuzz) through this translator: what passes today must pass.

  python3 -I regress.py [PART/PARTS] [JOBS] [FAMILY]
The circuits are written again from their seeds; what the translator of today makes of each one is read from n5-clock/fuzz/esiti and is not measured again.
Prints every circuit that is not equal to Verilator, then the totals."""
import collections
import json
import lzma
import os
import random
import re
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
FUZZ = os.path.join(HERE, "..", "..", "n5-clock", "fuzz")
sys.path[:0] = [HERE, FUZZ, os.path.join(FUZZ, "..", "fnxir2"), os.path.join(HERE, "..", "..", "fase1", "fnxir")]
import check  # noqa: E402
import fuzz_n5  # noqa: E402
import fuzz_nomi  # noqa: E402
import prova_mirata  # noqa: E402

# family: (results of today, seed, function that writes a circuit)
FAMILIES = {"mixed1": ("seme1_pianoC", 1, fuzz_n5.genera), "mixed2": ("seme2_pianoC", 2, fuzz_n5.genera), "names1": ("nomi_seme1_pianoC", 1, fuzz_nomi.genera_nomi),
            "names2": ("nomi_seme2_pianoC", 2, fuzz_nomi.genera_nomi), "mem": ("pm_nuovo_mem", 1, None), "vicine": ("pm_fix_vic", 1, None), "bersaglio": ("pm_fix_ber", 1, None),
            "bersaglio2": ("pm_fix4_b2", 1, None), "firmem": ("pm_nuovo_fm", 1, None)}


def circuit(family, k):
    """(text, clocks) of circuit k, as fuzz_n5.un_caso makes it"""
    _, seed, write = FAMILIES[family]; r = random.Random(seed * 1000003 + k)
    if write: text, used = write(r)
    else: text = prova_mirata.FAMIGLIE[family](r)[0]; used = {c for c in ("clka", "clkb") if re.search(rf"edge {c}\b", text)}
    return text, [c for c in r.choice(fuzz_n5.CALENDARI) if c.split("=")[0] in used]


def main(a):
    part, parts = map(int, (a[0] if a else "0/1").split("/")); jobs, start = [], time.time()
    for family, (name, _, _) in FAMILIES.items():
        if len(a) > 2 and a[2] != family: continue
        with lzma.open(os.path.join(FUZZ, "esiti", name + ".jsonl.xz"), "rt") as h: jobs += [(family, r["caso"], r["esito"], r["clock"]) for r in map(json.loads, h)]
    jobs = [j for k, j in enumerate(sorted(jobs)) if k % parts == part]; total, lost = collections.Counter(), 0
    with tempfile.TemporaryDirectory(prefix="regress_") as d, ThreadPoolExecutor(int(a[1]) if len(a) > 1 else os.cpu_count()) as pool:
        def one(job):
            family, k, _, clocks = job; text, mine = circuit(family, k); f = os.path.join(d, f"{family}_{k}.v")
            if mine != clocks: return "broken", f"the circuit is not the one of the results: clocks {mine}, not {clocks}", 0
            with open(f, "w") as h: h.write(text.replace("@SELF@", f))
            return check.apart(120, [f], "q", ["rst", "rst_n"], ",".join(clocks))
        for (family, k, today, _), (outcome, text, seconds) in zip(jobs, pool.map(one, jobs)):
            today = "passes today" if today == "accettato_uguale" else "stopped today"; total[today, outcome] += 1; bad = today == "passes today" and outcome != "same"; lost += bad
            if bad or outcome not in ("same", "stop"): print("CASE", family, k, "|", today, "|", f"{outcome}: {text[:300]}", f"| {seconds}s", flush=True)
    for (today, outcome), n in sorted(total.items()): print("COUNT", today, "|", outcome, n)
    print(f"COUNT all | {len(jobs)} circuits in {time.time() - start:.0f} s | passed today and not here: {lost}")
    return 1 if lost or any(o in check.FAILED for _, o in total) else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
