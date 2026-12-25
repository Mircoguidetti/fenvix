#!/usr/bin/env python3
"""Proof by induction, one query per property instead of one for all. Usage: ind.py JOB [-j N] [-k K] [-t seconds] [-1 seconds of the first round] [-s solver] [--show net,net] [name ...]

1. Base: sby, bounded check of every property of the job from the reset, K + 1 cycles.
2. Step: from any K consecutive states where EVERY property and every assumption of the job holds, each property holds in the next state too.
   Both together prove every property for any number of cycles. The queries of step 2 are independent, so they run in parallel; they all start from
   the same hypothesis. About the state being proved the i_* properties (the inner invariants) assume nothing but the environment; the a_* properties
   (what the outside sees) may also use the i_* ones in that same state: they are proved apart, never from an a_* of the same state, so there is no circle.
   A few i_* also use other i_* of the same state, listed by the job (`uses`): the script checks that there is no circle there either.
Runs itself again under the Python of OSS CAD Suite, whose smtio.py does the talking with the solver. Results: results/induction/JOB.tsv"""
import hashlib, os, re, resource, shutil, signal, subprocess, sys, time
from pathlib import Path

suite = Path(shutil.which("yosys-smtbmc")).resolve().parent.parent
if "FV_INNER" not in os.environ:
    os.environ["FV_INNER"] = "1"
    os.execv(str(suite / "bin" / "tabbypy3"), ["tabbypy3", *sys.argv])
sys.path.insert(0, str(suite / "share/yosys/python3"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import multiprocessing as mp
import run as R


def make_solver(smt2, top, k, solver, limit):
    from smtio import SmtIo, SmtOpts

    class Smt(SmtIo):
        def p_read(self):                        # the original gives back "" forever when the solver is dead
            data = super().p_read()
            if data == "":
                raise EOFError("the solver died")
            return data

        def __del__(self):                       # the original kills the whole group of processes, us included
            if self.p is not None:
                self.p.kill(); self.p = None
    so = SmtOpts(); so.solver = solver; so.unroll = solver in ("bitwuzla", "yices"); so.timeinfo = False; so.timeout = limit; so.logic = "QF_ABV" if solver == "yices" else None
    smt = Smt(opts=so)
    for line in smt2.read_text().splitlines():
        smt.write(line)
    for s in range(k + 1):
        smt.write(f"(declare-fun s{s} () |{top}_s|)")
        smt.write(f"(assert (|{top}_u| s{s}))"); smt.write(f"(assert (|{top}_h| s{s}))"); smt.write(f"(assert (not (|{top}_is| s{s})))")
        if s:
            smt.write(f"(assert (|{top}_t| s{s-1} s{s}))")
    return smt


ANY = "(any)"                                   # with a fault: one question for all the properties together


def alarm(*_):
    raise TimeoutError("stuck")


def guard():
    """In every worker: a solver that dies can leave smtio.py reading forever, with a string that grows. A limit on the memory, and an alarm (see prove)."""
    resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))
    signal.signal(signal.SIGALRM, alarm)


def prove(a):
    if a[5].startswith("local:"):               # first within one state, without the step: what follows from the properties of `uses` alone. If it does not, the usual way
        b = list(a); b[2], b[3], b[5], b[8], b[11], b[12] = 0, "bitwuzla", a[5][6:], [], ((), a[11][1]), a[12] and (a[12][0].lstrip("+"), a[12][1])
        signal.alarm(a[4] + 90); r = prove_with(b); signal.alarm(0)
        if r[1] == "proved":
            return r
        a = (*a[:5], a[5][6:], *a[6:])
    """The solvers one after the other: 30 seconds for each of them but the last, which has all the time (8 seconds in the second round, where bitwuzla is almost always the one)."""
    solvers, total = a[3].split(",") if not a[-1] else ["bitwuzla"], 0
    for x in solvers:
        signal.alarm(a[4] + 90)
        res = prove_with((*a[:3], x, a[4] if x == solvers[-1] else min(30, a[4]) if a[4] <= 75 else 8, *a[5:]))
        signal.alarm(0)
        total += res[2]
        if res[1] in ("proved", "NOT INDUCTIVE"):
            break
    return res[0], res[1], total, res[3], res[4]


def prove_with(a):
    """One property. The solver starts without the hypotheses; when it finds a counterexample, those that the counterexample breaks are added, and so on.
    "No counterexample" with some of the hypotheses is also true with all of them; a counterexample which breaks none is a real one (of the step)."""
    smt2, top, k, solver, limit, name, ids, show, everything, inner, uses, near, cases = a
    t = time.time()
    text, r, n, smt = "", "error", 0, None
    try:
        smt = make_solver(smt2, top, k, solver, limit)
        smt.write("(assert (or false " + " ".join(f"(not (|{top}_a {i}| s{k}))" for i in ids) + "))")
        left = [f"(|{top}_a {i}| s{s})" for s in range(k) for i in everything]
        left += [f"(|{top}_a {i}| s{k})" for i in (inner if name.split(".")[-1].startswith("a_") else uses)]
        for x in [f"(|{top}_a {i}| s{s})" for s in range(k) for i in near[0]] + [f"(|{top}_a {i}| s{k})" for i in near[1]]:
            left.remove(x); smt.write(f"(assert {x})")
        # `cases`: the query is split by the value of a signal in the state before: every value, then "none of them", so that nothing is left out
        todo = [None]
        if cases:
            net = cases[0].lstrip("+")          # "+net": its value in the state after
            e = smt.net_expr(top, f"s{k}" if net != cases[0] else "s0", [net])
            w = smt.net_width(top, [net])
            each = [f"(= {e} #b{v:0{w}b})" for v in cases[1]] if w > 1 else [e if v else f"(not {e})" for v in cases[1]]      # one bit is a Bool
            todo = each + ["(not (or " + " ".join(each) + "))"]
        while True:
            if todo[0]:
                smt.write("(push 1)"); smt.write(f"(assert {todo[0]})")
            r = smt.check_sat(["sat", "unsat", "unknown", "timeout"]) if time.time() - t < limit else "timeout"
            if r == "unsat" and len(todo) > 1:
                smt.write("(pop 1)"); todo.pop(0)
                continue
            if r != "sat":
                break
            broken = {x for x, v in zip(left, smt.get_list(left)) if v == "false"}
            if not broken:
                break
            n += len(broken)
            if todo[0]:
                smt.write("(pop 1)")
            for x in left:
                if x in broken:
                    smt.write(f"(assert {x})")
            left = [x for x in left if x not in broken]
        if r == "sat" and name == ANY:          # which ones
            text = ",".join(str(i) for i, v in zip(ids, smt.get_list([f"(|{top}_a {i}| s{k})" for i in ids])) if v == "false")
        elif r == "sat" and show:
            for net in show:
                try:
                    path = smt.get_path(top, net)
                    text += f"{net[-26:]:>26} " + " ".join(f"{smt.bv2hex(smt.get(smt.net_expr(top, f's{s}', path))):>10}" for s in range(k + 1)) + "\n"
                except BaseException:
                    text += f"{net[-26:]:>26} ?\n"
    except BaseException as e:
        r = f"error {e!r}"[:80]
    finally:
        if smt is not None and smt.p is not None:
            smt.p.kill(); smt.p.wait()
    return name, {"unsat": "proved", "sat": "NOT INDUCTIVE"}.get(r, r), time.time() - t, text, n


def main():
    a = sys.argv[1:]
    opt = {"-j": "4", "-k": "1", "-t": "600", "-1": "75", "-s": "yices,bitwuzla", "--show": "", "--fault": "", "--hint": ""}
    for o in opt:
        if o in a:
            i = a.index(o); opt[o] = a[i + 1]; del a[i:i + 2]
    only, each = "--step-only" in a, "--each" in a      # --each: one query per copy of a property inside a loop
    a = [x for x in a if x not in ("--step-only", "-v", "--each")]
    job = dict([j for j in R.J.JOBS if j["name"] == a[0]][0])
    k = int(opt["-k"])
    top = job["top"]
    lines = []
    if opt["--fault"]:                          # the same step on a design with one of the faults of jobs.py: the property must stop being provable
        fault = [f for f in R.J.FAULTS if f["job"] == job["name"] and f["name"] == opt["--fault"]][0]
        job["name"] += "-step"
        r = R.run(dict(job, mode="bmc", depth=1, engine="smtbmc bitwuzla"), dict(fault, expect=None, mode="bmc", depth=1, engine="smtbmc bitwuzla"))
        only, job["name"] = True, f"{job['name']}--{fault['name']}"
        print("model", r["status"], r["seconds"], flush=True)
    if not only:
        b = dict(job, name=job["name"] + "-base", mode="bmc", depth=k + 2, engine="smtbmc --keep-going bitwuzla", timeout=1200)
        r = R.run(b)
        print("base", r["status"], r["seconds"], r["note"], flush=True)
        if r["status"] != "PASS":
            log = R.BUILD / b["name"] / "work" / "logfile.txt"
            print("\n".join(x[:200] for x in log.read_text().splitlines() if "ERROR" in x or "Assert failed" in x or "error:" in x)[:2500])
            return 1
        lines.append(f"(base, {k + 2} cycles)\tproved\t{r['seconds']}")
    smt2 = R.BUILD / (job["name"] + ("" if opt["--fault"] else "-base")) / "work" / "model" / "design_smt2.smt2"
    groups = {}
    bare = lambda g: re.sub(r"\[\d+\]", "", g)
    for m in re.finditer(r"^; yosys-smt2-assert (\d+) (\S+)", smt2.read_text(), re.M):
        groups.setdefault(m[2] if each else bare(m[2]), []).append(int(m[1]))
    wanted = {g: i for g, i in groups.items() if len(a) == 1 or any(re.search(x, g) for x in a[1:])}
    # what is proved is kept, by the hash of the whole model, of this program and of what the job says on the hypotheses (`uses` above all: otherwise two runs with
    # different `uses` could close a circle between them): a run that stopped goes on from where it was; any change starts again
    plan = repr([(x, job.get(x)) for x in ("uses", "near", "cases", "local")]).encode()
    cache = R.BUILD / "cache" / f"{hashlib.sha256(smt2.read_bytes() + plan + Path(__file__).read_bytes()).hexdigest()[:32]}-k{k}.tsv"
    cache.parent.mkdir(exist_ok=True)
    known = dict((x.split("\t")[0], x.split("\t")[1]) for x in cache.read_text().splitlines()) if cache.exists() and not each else {}
    inner = [i for g, v in groups.items() if g.split(".")[-1].startswith("i_") for i in v]
    # `uses` of the job: this property may use those others in the same state too. Sound because there is no circle: checked here
    uses = job.get("uses", {})
    names = {bare(g) for g in groups}
    def depth(g, seen=()):
        assert g in names and g not in seen and (not g.split(".")[-1].startswith("a_") or not seen), f"circle or unknown name: {g}"
        return [depth(u, seen + (g,)) for u in uses.get(g, []) if u != "*"]
    for g in uses:
        depth(g)
    # "*": all the inner properties but those that have a "*" themselves. No circle either, as nobody may name a property with "*"
    stars = {g for g in uses if "*" in uses[g]}
    assert not any(u in stars for g in uses for u in uses[g])
    uses = {g: sorted(x for x in names if x.split(".")[-1].startswith("i_") and x not in stars) if g in stars else v for g, v in uses.items()}
    used = lambda g: [n for u in uses.get(bare(g), []) for h, v in groups.items() if bare(h) == u for n in v]
    for g in [g for g in wanted if g in known]:
        lines.append(f"{g}\tproved\t{known[g]}")
    # `near` of the job: {name: (patterns in the state before, patterns in the same state)}: the hypotheses which are surely needed for this property, given to
    # the solver from the beginning. The patterns are for the full names; # is the number of the copy, @ that of the inner loop
    full = [(m[2], int(m[1])) for m in re.finditer(r"^; yosys-smt2-assert (\d+) (\S+)", smt2.read_text(), re.M)]
    def near(g):
        n = re.findall(r"\[(\d+)\]", g) or [r"\d+"]
        return tuple([i for h, i in full if any(re.fullmatch(x.replace("#", n[0]).replace("@", n[-1]), h) for x in p)] for p in job.get("near", {}).get(bare(g), ((), ())))
    def split(g):
        c = job.get("cases", {}).get(bare(g))
        return c and (c[0].replace("#", (re.findall(r"\[(\d+)\]", g) or [""])[0]), c[1])
    copies = {}
    for m in re.finditer(r"^; yosys-smt2-assert (\d+) (\S+)", smt2.read_text(), re.M):
        copies.setdefault(bare(m[2]), {}).setdefault(m[2], []).append(int(m[1]))
    if opt["--fault"]:                          # the property that must see the fault first; the others only if it is still provable (then the proof breaks in what it rests on)
        e = fault["expect"] if isinstance(fault["expect"], list) else [fault["expect"]]
        target = [g for g in wanted if g.split(".")[-1] in e]
        assert target, f"no property {e}"
        with mp.get_context("spawn").Pool(1, guard) as pool:
            def leave(code):                    # not through the pool's own way out, which now and then never ends
                sys.stdout.flush()
                for p in pool._pool:
                    p.kill()
                os._exit(code)
            every, limit = sorted(x for v in groups.values() for x in v), int(opt["-t"])
            def ask(name, ids, near):
                try:
                    return pool.apply_async(prove, [(smt2, top, k, opt["-s"], limit, name, ids, [], every, inner, [], near, None)]).get(limit + 150)
                except mp.TimeoutError:         # a worker that dies never answers, and the pool cannot be closed either
                    print("NOT SEEN (the solver died)"); leave(1)
            hint = [g for g in groups if opt["--hint"] and bare(g).split(".")[-1] in opt["--hint"].split(",")]
            for g in target + hint:             # the property meant for the fault, then the inner one where it is likely to be seen
                res = ask(g, wanted[g], ((), ()))
                if res[1] == "NOT INDUCTIVE":
                    print(f"SEEN by {g}" + ("" if g in target else f", not by {'/'.join(target)}")); leave(0)
            res = ask(ANY, every, (every, []))  # else the proof breaks in what it rests on
            broken = sorted({bare(h) for h, i in full if str(i) in res[3].split(",")})
            hit = [h for h in broken if h.split(".")[-1] in e]       # the target breaks too, but together with an inner one
            say = f"SEEN by {' '.join(hit)}, together with {' '.join(h for h in broken if h not in hit)}" if hit else f"SEEN by {' '.join(broken[:6])}, not by {'/'.join(target)}"
            print(say if res[1] == "NOT INDUCTIVE" else f"NOT SEEN ({res[1]})")
            leave(0)
    bad, last = 0, int(opt["-t"])
    first = min(last, int(opt["-1"]))
    # two rounds: a short one, then what is left with all the time, the properties inside a loop one copy at a time
    pool = mp.get_context("spawn").Pool(int(opt["-j"]), guard)
    if True:
        # local and with `near`: one copy at a time from the start, so that the equal registers are seen as such at once (CRC of 512 bits: nothing instead of minutes)
        alone = lambda g: bare(g) in job.get("local", ()) and bare(g) in job.get("near", {}) and len(copies.get(g, {})) > 1
        todo = [x for g, i in wanted.items() if g not in known for x in ([(c, n, first) for c, n in copies[g].items() if c not in known] if alone(g) else [(g, i, first)])]
        while todo:
            again = []
            for name, res, s, text, n in pool.imap_unordered(prove, [(smt2, top, k, opt["-s"], t, ("local:" if bare(g) in job.get("local", ()) else "") + g, i, [x for x in opt["--show"].split(",") if x], sorted(x for v in groups.values() for x in v), inner, used(g), near(g), split(g)) for g, i, t in todo]):
                if res not in ("proved", "NOT INDUCTIVE") and dict((g, t) for g, i, t in todo)[name] < last:
                    again += [(c, i, last) for c, i in (copies[name].items() if len(copies.get(name, {})) > 1 else [(name, wanted[name])]) if c not in known]
                    lines += [f"{c}\tproved\t{known[c]}" for c in copies.get(name, {}) if c in known]
                    continue
                if res != "proved":
                    bad += 1
                    print(f"{name} {res} {s:.1f}s\n{text}", flush=True, end="")
                elif s > 30 or "-v" in sys.argv:
                    print(f"{name} proved, slow {s:.1f}s", flush=True)
                lines.append(f"{name}\t{res}\t{s:.1f}")
                if res == "proved" and not each:
                    with cache.open("a") as f:
                        f.write(f"{name}\t{s:.1f}\n")
            if again:
                print(f"second round: {len(again)} queries", flush=True)
            todo = again
    for p in pool._pool:                        # not through the pool's own way out, which now and then never ends
        p.kill()
    print(f"{job['name']}: {len(wanted)} properties, {bad} not proved")
    if len(a) == 1 and not only:
        out = Path(__file__).resolve().parent / "results" / "induction"
        out.mkdir(exist_ok=True)
        (out / f"{job['name']}.tsv").write_text(f"property\tresult (k = {k}, {opt['-s']})\tseconds\n" + "\n".join([lines[0]] + sorted(lines[1:])) + "\n")
    sys.stdout.flush()
    os._exit(bad != 0)


if __name__ == "__main__":
    sys.exit(main())
