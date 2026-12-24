"""Runs the circuits of this folder through front/check.py and keeps the score of every topic.

  python3 -I run.py [-j PROCESSES] [-w] [-Os, -hold, -threads or -newer] [TOPIC or TOPIC/CASE]...      all the topics if none is given; -w writes results.tsv
-Os, -hold, -threads and -newer use a copy of the judge with a change, see other_judge; their tables are results-Os.tsv and so on
A topic is a file cases/TOPIC.sv with many small circuits. Each one starts with a line
  //@ TOP RESET CLOCK          the last three arguments of check.py, for instance: //@ mul_signed - clk=2
and goes on up to the next one. Every circuit is given to check.py in a file of its own, OUT/TOPIC/TOP.sv (OUT: $HUNT_OUT or /tmp/translator-hunt)."""
import atexit
import concurrent.futures
import glob
import hashlib
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FRONT = os.path.join(HERE, "..", "traduttore-radice", "front")
OUT = os.environ.get("HUNT_OUT", "/tmp/translator-hunt")
LIMIT = 300   # seconds
# outcome -> what the line of check.py must look like; the first that matches wins
OUTCOMES = [("unwarned", r"DUE RISPOSTE SENZA AVVISO:"), ("two answers", r"VERILATOR HA DUE RISPOSTE:"), ("stopped", r"FERMATO:"), ("no reference", r"SENZA RIFERIMENTO:"),
            ("different", r"\| (\[[^\]]*\] )?DIFFERENZA"), ("partial", r"NOT COMPARED|compared only at"), ("equal", r"0 differenze")]
SILENT = {"different", "unwarned"}


def other_judge(kind):
    """a copy of the judge with a change: -Os compiles the C++ of Verilator with g++ -Os, as a customer does, in place of -O0 (there g++ may use that an `int` never overflows);
    -hold keeps the old value of an input 7 times out of 10, where the judge changes nearly all of them at every tick and hides a block that has not seen one of them change;
    -threads makes the model of the customer with two threads;
    -newer makes it with another Verilator, the command in $NEWER, and compares only the outputs with that one. The comparison of every variable with 5.054 is left out, except in the circuits where
    the judge does it a second time (values kept for later by a latch or a late write): there a difference would name a variable and not an output"""
    customer = ("check.py", "found = outputs_only([], None); again = []   # does", 'found = outputs_only([%s], None); again = []   # does'); own = 'os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator")'
    changes = {"-Os": [("bench.py", '"-fcoroutines", "-O0"', '"-fcoroutines", "-Os"')], "-hold": [("bench.py", "d[n] = chosen_value(r, w, ref.aims.get(n)) if", "d[n] = (ref.now[n] if k and r.random() < 0.7 else chosen_value(r, w, ref.aims.get(n))) if")],
               "-threads": [(*customer[:2], customer[2] % '"--threads", "2"')],
               "-newer": [("tree.py", f"    cmd = [{own}", f'    if public is None: open(os.path.join(folder, "NEWER"), "w").close()\n    cmd = [os.environ["NEWER"] if public is None else {own}'),   # the folder keeps the mark for the runtime
                          ("bench.py", "def runtime(cache):", "def runtime(cache, newer=False):"), ("bench.py", f'subprocess.run([{own}, "--getenv"', f'subprocess.run([os.environ["NEWER"] if newer else {own}, "--getenv"'),
                          ("bench.py", "= runtime(cache); run", '= runtime(cache, os.path.exists(os.path.join(folder, "NEWER"))); run'), ("check.py", "found, undefined = compare(ref); again = found\n", "found, undefined = [], 0; again = found\n")]}[kind]
    global FRONT
    top = os.path.join(OUT, f"judge{kind}-{os.getpid()}"); atexit.register(shutil.rmtree, top, True); root = os.path.normpath(os.path.join(FRONT, "..", ".."))   # a tree of links to the folders that front/ reads
    for folder, copied in (("", "traduttore-radice"), ("traduttore-radice", "front")):
        os.makedirs(os.path.join(top, folder))
        for name in os.listdir(os.path.join(root, folder)):
            if name != copied: os.symlink(os.path.join(root, folder, name), os.path.join(top, folder, name))
    copy = os.path.join(top, "traduttore-radice", "front"); shutil.copytree(FRONT, copy, ignore=shutil.ignore_patterns("__pycache__"))
    for file, old, new in changes:
        path = os.path.join(copy, file)
        with open(path) as h: text = h.read()
        if text.count(old) != 1: raise SystemExit(f"{file} has changed: it must have once: {old}")
        with open(path, "w") as h: h.write(text.replace(old, new))
    FRONT = copy


def ready(kind=""):
    """stops at once if the judge cannot even start: without this every circuit would look broken"""
    if not os.path.isfile(os.path.join(os.environ.get("FNX_STRUMENTI", ""), "inst", "bin", "verilator")): raise SystemExit("FNX_STRUMENTI does not lead to Verilator: source ambiente.sh first")
    if kind == "-newer" and not shutil.which(os.environ.get("NEWER", "")): raise SystemExit("-newer needs the command of another Verilator in $NEWER")


def cases(wanted, write=True):
    """[(topic, top, reset, clock, file)] of the circuits asked for, each one written in its own file; without write the text takes the place of the file"""
    out = []
    for path in sorted(glob.glob(os.path.join(HERE, "cases", "*.sv"))):
        topic = os.path.basename(path)[:-3]
        with open(path) as h: parts = re.split(r"^//@ *", h.read(), flags=re.M)[1:]
        for p in parts:
            head, _, body = p.partition("\n"); top, reset, clock = head.split()[:3]
            if wanted and topic not in wanted and f"{topic}/{top}" not in wanted: continue
            f = os.path.join(OUT, topic, top + ".sv")
            if write:
                os.makedirs(os.path.join(OUT, topic), exist_ok=True)
                own = f"{f}.{os.getpid()}"   # in one move: another run may be reading the same file
                with open(own, "w") as h: h.write(body)
                os.replace(own, f)
            out.append((topic, top, reset, clock, f if write else body))
    lost = set(wanted) - {x[0] for x in out} - {f"{x[0]}/{x[1]}" for x in out}
    if lost: raise SystemExit(f"no such topic or case: {', '.join(sorted(lost))}")
    names = [x[:2] for x in out]
    if len(set(names)) != len(names): raise SystemExit(f"names used twice: {sorted({x for x in names if names.count(x) > 1})}")
    return out


def mark(top, reset, clock, text): return hashlib.sha256(f"{top} {reset} {clock}\n{text}".encode()).hexdigest()[:12]


def now(): return {(t, p): mark(p, r, c, text) for t, p, r, c, text in cases(set(), write=False)}


def judge(case):
    topic, top, reset, clock, f = case
    try: r = subprocess.run([sys.executable, "-I", os.path.join(FRONT, "check.py"), f, top, reset, clock], capture_output=True, text=True, errors="replace", timeout=LIMIT)
    except subprocess.TimeoutExpired: return *case, "slow", f"more than {LIMIT} s"
    line = r.stdout.strip().partition(" ")[2]
    if r.returncode or not line: return *case, "broken", (r.stderr.strip().split("\n") or [""])[-1][:300]
    return *case, next((o for o, pattern in OUTCOMES if re.search(pattern, line)), "broken"), line


def main(a):
    jobs, write, kind, wanted = 4, False, "", []
    while a:
        x = a.pop(0)
        if x == "-j": jobs = int(a.pop(0))
        elif x == "-w": write = True
        elif x in ("-Os", "-hold", "-threads", "-newer"): kind = x; other_judge(x)
        else: wanted.append(x)
    ready(kind); start, todo, done = now(), cases(set(wanted)), []
    if now() != start: raise SystemExit("the circuits are changing: try again")
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        for r in pool.map(judge, todo):
            done.append(r)
            if r[5] != "equal" or "NOTE" in r[6]: print(f"{r[0]}/{r[1]}\t{r[5]}\t{r[6][:420]}", flush=True)
    kinds = [o for o, _ in OUTCOMES] + ["slow", "broken"]; topics = sorted({r[0] for r in done})
    print("\t".join(["topic", "tried", *kinds]))
    for t in [*topics, "all"]:
        rows = [r[5] for r in done if t in ("all", r[0])]; print("\t".join([t, str(len(rows)), *(str(rows.count(k)) for k in kinds)]))
    if write:
        path = os.path.join(HERE, f"results{kind}.tsv"); old = {}
        if os.path.exists(path):
            with open(path) as h: old = {tuple(l.split("\t")[:2]): l for l in h.read().split("\n")[1:] if l}
        texts = now()   # a circuit that has changed after its verdict leaves the table, also when it changes while this run goes on
        for r in done:
            if r[5] not in ("broken", "slow") or r[:2] not in old or old[r[:2]].split("\t")[4] != start[r[:2]]:   # a judge that fails does not take away a verdict on the same circuit
                old[r[:2]] = "\t".join([*r[:4], start[r[:2]], r[5], re.sub(r"\s+", " ", r[6])[:600]])
        old = {k: x for k, x in old.items() if x.split("\t")[4] == texts.get(k)}
        with open(path, "w") as h: h.write("topic\ttop\treset\tclock\tcircuit\toutcome\tline of check.py\n" + "".join(old[k] + "\n" for k in sorted(old)))
    lost = sum(r[5] in ("broken", "slow") for r in done)
    if lost: raise SystemExit(f"{lost} circuits without a verdict")


if __name__ == "__main__": main(sys.argv[1:])
