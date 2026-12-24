"""the circuits of the generators of the project where clocks_of takes a reset or an enable for a clock, with the clocks a customer would give (clk, clk2, clk3)
python3 -I given.py KINDS SECONDS JOBS [CLOCKS]"""
import sys, os, random, tempfile, collections, shutil, time, re; sys.path.insert(0,"/tmp/rev_g11_a"); import mine
sys.path.insert(0, mine.R + "traduttore-radice/front"); sys.path.insert(0, "/tmp/rev_g11_a/gen"); import fuzz, tree, netlist, check, importlib
from concurrent.futures import ProcessPoolExecutor
CLK = sys.argv[4] if len(sys.argv) > 4 else "clk=2,clk2=6@1,clk3=10@3"; D = "/tmp/rev_g11_a/c/given"; os.makedirs(D, exist_ok=True)
def work(j):
    s, k = j; end = None
    if k in ("wild", "mom2"): g = importlib.import_module(k); name = f"{k}_{s}"; text = g.module(name, random.Random(f"{k}{s}"))
    else: k, name, text = fuzz.circuit(s, k)
    f = f"{D}/{name}_{k}.sv"; open(f, "w").write(text); d = tempfile.mkdtemp(dir=mine.W)
    try: tree.verilator([f], name, d); t = tree.load(d); cl, rs = netlist.clocks_of(t)
    except tree.Stop as e: cl = {"?"}
    except tree.NoReference: os.remove(f); return s, k, ("noref", "", 0)
    finally: shutil.rmtree(d, ignore_errors=True)
    have = [x for x in CLK.split(",") if re.search(r"\b" + x.split("=")[0] + r"\b", text[text.index(f"module {name}("):].split(");")[0])]
    if not cl - {"clk", "clk2", "clk3"}: os.remove(f); return s, k, ("usual", "", 0)
    a = check.apart(60, [f], name, ["rst_n"], ",".join(have))
    if a[0] in ("same", "stop"): os.remove(f)
    return s, k, a
if __name__ == "__main__":
    kinds = sys.argv[1].split(","); sec = int(sys.argv[2]); J = int(sys.argv[3]); ST = "/tmp/rev_g11_a/log/given.seed"; s = int(open(ST).read()) if os.path.exists(ST) else 991000000; s0 = s
    from concurrent.futures import wait, FIRST_COMPLETED
    end = time.time() + sec; c = collections.Counter(); run = set(); st = collections.Counter()
    with ProcessPoolExecutor(J) as p, open("/tmp/rev_g11_a/log/given.txt", "a") as log:
        while time.time() < end or run:
            while time.time() < end and len(run) < J + 1: run.add(p.submit(work, (s, kinds[s % len(kinds)]))); s += 1
            if not run: break
            done, run = wait(run, return_when=FIRST_COMPLETED)
            for x in done:
                q, k, a = x.result(); c[a[0]] += 1; log.write(f"{q} {k} | {a[0]}: {a[1][:300]}\n")
                if a[0] == "stop": st[re.sub(r"^\S*[\d.]\S*: |line \d+: |\d+", "", a[1])[:90]] += 1
                if a[0] not in ("same", "stop", "usual", "noref"): print(q, k, a[0], a[1][:400], flush=True)
    open(ST, "w").write(str(s)); print("SEEDS", s0, s - 1, dict(c), dict(st))
