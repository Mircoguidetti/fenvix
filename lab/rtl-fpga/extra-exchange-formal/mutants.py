#!/usr/bin/env python3
"""Automatic faults: the usual operators and constants (SWAP) of fnx4_passo, fnx4_raccolta and fnx4_consegna is broken, one at a time (not the lines which load the tables: load_props.sv), and the proof for ever must break.
Usage: mutants.py {passo|raccolta|consegna} [-j N] [-t seconds per question] [--only name,name] [--outside [--deep]]
"seen": the proof by induction breaks (or the bounded check from the reset, 10 cycles). "NOT SEEN": everything is still proved: either the change does not change what the
module does, or a property is missing. Both must be looked at by hand. "no answer": time. Results: results/mutants-<module>.tsv.
--outside (after a first run): the faults seen only by the inner properties are asked again to the outer ones alone, from the reset; results/mutants-<module>-outside.tsv.
--deep: those which had no answer, again with more cycles (and short runs for passo)."""
import concurrent.futures as cf, json, os, re, signal, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
SWAP = [("&&", "||"), ("||", "&&"), ("==", "!="), ("!=", "=="), (" + ", " - "), (" - ", " + "), ("1'b1", "1'b0"), ("1'b0", "1'b1"), ("<= '0", "<= '1"), (" < ", " <= "), ("2'd1", "2'd2"), ("3'd1", "3'd2"), (" > ", " >= "), (" ^ ", " | ")]
SKIP = re.compile(r"^\s*(parameter|initial|input|output|\(\*|typedef|module|import)|\b(tr|dp|tc|da|ag)_we\b|unused|\$fatal|function automatic|^\s*for \(genvar")


def mutants(module):
    path = HERE.parent / "core-v4" / "rtl" / f"fnx4_{module}.sv"
    lines = path.read_text().splitlines(keepends=True)
    start = next(i for i, x in enumerate(lines) if x.startswith(");")) + 1
    out = []
    for i in range(start, len(lines)):
        code = lines[i].split("//")[0]
        if SKIP.search(code):
            continue
        hidden = [m.span() for m in re.finditer(r"for \([^;]*;[^;]*;[^)]*\)", code)]          # not the bounds of the loops
        places = [(m.start(), a, b) for a, b in SWAP for m in re.finditer(re.escape(a), code)] + [(m.start(), "!", "") for m in re.finditer(r"!(?!=)", code)]
        for at, a, b in sorted(places):
            if any(s <= at < e for s, e in hidden):
                continue
            new = lines[i][:at] + b + lines[i][at + len(a):]
            first = i                                                                        # enough lines before it to make the text the only one
            while "".join(lines).count("".join(lines[first:i + 1])) != 1:
                first -= 1
            pre = "".join(lines[first:i])
            out.append(dict(job=f"{module}-ind", name=f"m{i + 1}-{at}", file=path.name, old=pre + lines[i], new=pre + new, expect={"passo": "a_order", "raccolta": "a_step", "consegna": "a_one_way"}[module],
                            depth=10, engine="smtbmc yices", what=f"{a.strip()} -> {b.strip() or '(nothing)'}\t{lines[i].strip()[:110]}"))
    return out


def call(cmd, env, limit):
    """runs a program and all its children; what is left of them is stopped at the end (a child that stays keeps the pipe open for ever)"""
    p = subprocess.Popen(cmd, cwd=HERE, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, start_new_session=True)
    os.set_blocking(p.stdout.fileno(), False)
    end, text = time.time() + limit, b""
    while time.time() < end:
        code = p.poll()
        text += p.stdout.read() or b""
        if code is not None:
            break
        time.sleep(.1)
    try:
        os.killpg(p.pid, signal.SIGKILL)
    except ProcessLookupError:
        pass
    p.wait()
    return text.decode(errors="replace")


def one(f, env, limit):
    t = time.time()
    p = call([sys.executable, "-u", "ind.py", f["job"], "--fault", f["name"], "-j", "1", "-t", str(limit), "-s", "yices"], env, 2 * limit + 60)
    seen = [x for x in p.splitlines() if x.startswith("SEEN")]
    if seen:
        return f, "seen", seen[0][5:90], time.time() - t
    if "model ERROR" in p:
        return f, "does not compile", "", time.time() - t
    if "model FAIL" in p:
        return f, "seen", "from the reset", time.time() - t
    q = call([sys.executable, "-c", f"import run as R, jobs as J\nj = [x for x in J.JOBS if x['name'] == {f['job']!r}][0]; f = [x for x in J.FAULTS if x['name'] == {f['name']!r}][0]\n"
                        "r = R.run(dict(j, name=j['name'] + '-reset', mode='bmc', timeout=100), dict(f, expect=None, mode='bmc'))\nprint('R', r['status'], r['note'])"], env, 200)
    if "R FAIL" in q:
        return f, "seen", "from the reset: " + q.split("R FAIL")[1].strip()[:60], time.time() - t
    name = f"{f['job']}-{f['name']}"               # one question for all is too much: one for each property
    p = call([sys.executable, "-u", "ind.py", name, "-j", "1", "-t", str(2 * limit), "-s", "yices"], env, 900)
    (HERE / "results" / "induction" / f"{name}.tsv").unlink(missing_ok=True)
    left = re.findall(r"^(\S+) NOT INDUCTIVE", p, re.M)
    if left:
        return f, "seen", "by " + " ".join(left)[:80], time.time() - t
    return f, "NOT SEEN" if ", 0 not proved" in p else "no answer", " ".join(re.findall(r"^\S+: (.* not proved)", p, re.M)) or p.strip()[-80:].replace("\n", " "), time.time() - t


OUT = {"passo": ("passo-bmc", 24, {}), "raccolta": ("raccolta-bmc", 18, {}), "consegna": ("consegna-bmc", 18, {"TW": 15, "TC": 2})}


DEEP = {"passo": ("passo-bmc", 36, {"SHORT": 1}), "raccolta": ("raccolta-bmc", 26, {}), "consegna": ("consegna-bmc", 26, {"TW": 15, "TC": 2})}


def outside(f, env, limit, OUT):
    """the same fault, from the reset, looked at only by the properties on what the module does for who stands outside (a_...)"""
    t = time.time(); name, depth, defs = OUT[f["job"].split("-")[0]]
    q = call([sys.executable, "-c", f"import run as R, jobs as J\nj = [x for x in J.JOBS if x['name'] == {name!r}][0]; f = [x for x in J.FAULTS if x['name'] == {f['name']!r}][0]\n"
                        f"r = R.run(dict(j, name=j['name'] + '-outside', mode='bmc', timeout={limit}, regs=True, engine={'btor btormc' if depth > 24 else 'smtbmc yices'!r}, depth={depth}, defs={defs!r}), dict(f, expect=None, mode='bmc', depth={depth}, engine={'btor btormc' if depth > 24 else 'smtbmc yices'!r}))\nprint('R', r['status'], r['note'])"], env, limit + 60)
    m = re.search(r"^R (\S+) ?(.*)", q, re.M)
    return f, ("seen" if m[1] == "FAIL" else f"not seen in {depth} cycles" if m[1] == "PASS" else "no answer") if m else "no answer", m[2].replace('must be seen by None', '').strip()[:90] if m else q.strip()[-90:].replace("\n", " "), time.time() - t


def main_outside(module, n, limit, env, todo, deep):
    """second question on the faults which only the inner properties (i_..., or without a name) saw: does somebody outside see them too?"""
    rows = [x.split("\t") for x in (HERE / "results" / f"mutants-{module}.tsv").read_text().splitlines()[1:]]
    inner = {r[0] for r in rows if r[1] == "seen" and not re.match(r"(from the reset|by (\S+ )*a_)", r[2].split(", not")[0])}
    out = HERE / "results" / f"mutants-{module}-outside.tsv"; done = {}
    if deep:                                        # only the ones left, with more cycles
        done = {x.split("\t")[0]: x for x in out.read_text().splitlines()[1:]}
        inner = {k for k, x in done.items() if x.split("\t")[1] != "seen"}
    with cf.ThreadPoolExecutor(n) as ex:
        for r in cf.as_completed([ex.submit(outside, f, env, limit, DEEP if deep else OUT) for f in todo if f["name"] in inner]):
            f, res, by, s = r.result()
            done[f["name"]] = f"{f['name']}\t{res}\t{by}\t{s:.0f}\t{f['what']}"
            if res != "seen":
                print(done[f["name"]], flush=True)
            out.write_text("line-column\tresult\tby\tseconds\tchange\tline\n" + "\n".join(done[k] for k in sorted(done, key=lambda k: [int(x) for x in k[1:].split("-")])) + "\n")
    print(f"{module}: {len(done)} faults seen only inside, " + ", ".join(f"{sum(x.split(chr(9))[1] == r for x in done.values())} {r}" for r in sorted({x.split(chr(9))[1] for x in done.values()})))
    return 0


def main():
    a, n, limit, only = sys.argv[1:], 4, 60, None
    for o in ("-j", "-t", "--only"):
        if o in a:
            i = a.index(o); v = a[i + 1]; del a[i:i + 2]
            if o == "-j": n = int(v)
            elif o == "-t": limit = int(v)
            else: only = v.split(",")
    todo = [m for m in mutants(a[0]) if not only or m["name"] in only]
    if "--list" in a:
        print(len(todo)); return 0
    build = Path(os.environ.get("FV_BUILD", "/tmp/fv-build")); build.mkdir(exist_ok=True)
    (build / f"mutants-{a[0]}-{os.getpid()}.json").write_text(json.dumps(todo))
    env = {**os.environ, "FV_MUTANTS": str(build / f"mutants-{a[0]}-{os.getpid()}.json")}
    if "--outside" in a:
        return main_outside(a[0], n, limit, env, todo, "--deep" in a)
    out = HERE / "results" / f"mutants-{a[0]}.tsv"
    done = {} if not only or not out.exists() else {x.split("\t")[0]: x for x in out.read_text().splitlines()[1:]}
    with cf.ThreadPoolExecutor(n) as ex:
        for r in cf.as_completed([ex.submit(one, f, env, limit) for f in todo]):
            f, res, by, s = r.result()
            done[f["name"]] = f"{f['name']}\t{res}\t{by}\t{s:.0f}\t{f['what']}"
            if res not in ("seen",):
                print(done[f["name"]], flush=True)
            out.write_text("line-column\tresult\tby\tseconds\tchange\tline\n" + "\n".join(done[k] for k in sorted(done, key=lambda k: [int(x) for x in k[1:].split("-")])) + "\n")
    print(f"{a[0]}: {len(done)} faults, " + ", ".join(f"{sum(x.split(chr(9))[1] == r for x in done.values())} {r}" for r in sorted({x.split(chr(9))[1] for x in done.values()})))
    return 0


if __name__ == "__main__":
    sys.exit(main())
