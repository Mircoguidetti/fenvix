#!/usr/bin/env python3
"""Runs the formal checks. Usage: run.py [-j N] [--faults] [name filter ...]

Needs OSS CAD Suite in PATH. Works in $FV_BUILD (default /tmp/fv-build), outside the repository. Jobs and faults are in jobs.py.
A fault job breaks one line of the design (exact text, found exactly once), keeps ONLY the property that must see it, and must fail.
Results: one line per job, printed and appended to results/<checks|faults>.tsv."""
import fcntl, concurrent.futures as cf, os, re, subprocess, sys, time
from pathlib import Path
import jobs as J

HERE = Path(__file__).resolve().parent
LAB = HERE.parent
BUILD = Path(os.environ.get("FV_BUILD", "/tmp/fv-build"))


def replace_once(text, old, new, what):
    if text.count(old) != 1:
        raise SystemExit(f"{what}: text found {text.count(old)} times, not 1: {old!r}")
    return text.replace(old, new)


def run(job, fault=None):
    name = job["name"] + (f"--{fault['name']}" if fault else "")
    d = BUILD / name
    src = d / "src"
    src.mkdir(parents=True, exist_ok=True)
    names = []
    for f in job["files"]:
        path = LAB / f
        text = path.read_text()
        for old, new in job.get("copy", {}).get(path.name, []):
            text = replace_once(text, old, new, f"copy of {path.name}")
        if fault and fault["file"] == path.name:
            text = replace_once(text, fault["old"], fault["new"], f"fault {fault['name']}")
        (src / path.name).write_text(text)
        if path.suffix != ".svh":
            names.append(path.name)
    for fname, text in job.get("extra", {}).items():
        (src / fname).write_text(text)
    mode, depth = (fault or {}).get("mode", job["mode"]), (fault or {}).get("depth", job["depth"])
    engine = (fault or {}).get("engine", job["engine"])
    defs = " ".join(f"-D{k}={v}" for k, v in job.get("defs", {}).items())
    prm = "".join(f"chparam -set {k} {v} {job['top']}\n" for k, v in job.get("params", {}).items())
    keep = (fault or {}).get("expect") or job.get("only")
    only = "".join(f"chformal -assert -remove c:{k} c:*.{k} %u\n" for k in job.get("without", []))
    if keep:
        sel = " ".join(f"c:{k} c:*.{k} %u" + (" %u" if i else "") for i, k in enumerate(keep if isinstance(keep, list) else [keep]))
        only += f"select -assert-min 1 {sel}\nselect -set keep {sel}\nchformal -assert -remove c:* @keep %d\n"
    read = job.get("read", "read_verilog -sv")
    # stubs: their outputs become free inputs before anything is optimised, so that everybody sees the same value
    free = f"hierarchy -top {job['top']}\nproc\nsetundef -undriven -anyseq\n" if job.get("stubs") else ""
    script = (f"{read} {defs} -I. {' '.join(names)}\n{prm}{free}prep -flatten -top {job['top']}\n{only}"
              + "opt -full\nopt_clean -purge\nchtype -set $shift t:$shiftx\nsetundef -undriven -anyseq\nopt_clean -purge\n")
    if job.get("regs"):                          # memories as registers (the solver writer sees a false loop when a small table is read and shown at the same time)
        script += "memory_map -formal\nopt_clean -purge\n"       # -formal: a table which is never written holds any content, but always the same
    if job.get("zinit"):                         # registers and memories without a reset start at 0 (as they do in an FPGA), not at any value
        script += "memory_map\nopt -full\nsetundef -init -zero\nopt -full\nopt_clean -purge\n"
    sby = (f"[options]\nmode {mode}\n" + (f"depth {depth}\n" if mode != "prove" or "smtbmc" in engine else "")
           + ((fault or {}).get("options") or job.get("options", ""))
           + f"timeout {job.get('timeout', 1800)}\n[engines]\n{engine}\n[script]\n{script}\n[files]\n"
           + "".join(f"{p}\n" for p in sorted(src.iterdir())))
    (d / "job.sby").write_text(sby)
    t = time.time()
    p = subprocess.run(["sby", "-f", "-d", str(d / "work"), str(d / "job.sby")], capture_output=True, text=True)
    log = p.stdout + p.stderr
    (d / "log.txt").write_text(log)
    s = time.time() - t
    status = (re.findall(r"DONE \((\w+)", log) or ["ERROR"])[-1]
    seen = sorted(set(re.findall(r"failed assertion \S+?\.([\w\[\].]+) at", log)))
    unreached = sorted(set(re.findall(r"unreached cover statement \S+?\.(\w+) at", log, re.I)))
    deep = d / "work" / "engine_0" / "logfile.txt"
    frames = re.findall(r"^\s*(\d+) \+ :", deep.read_text(), re.M) if "bmc3" in engine and deep.exists() else []
    if fault:
        ok = status == "FAIL"
        note = f"must be seen by {fault['expect']}"
    else:
        ok = status == "PASS"
        note = " ".join(seen + (["UNREACHED"] + unreached if unreached else []))
        if status in ("UNKNOWN", "TIMEOUT", "ERROR"):
            st = frames or re.findall(r"(?:step|frame|k =)\s*(\d+)", log)
            note += f" last step {st[-1]}" if st else ""
    return dict(name=name, mode=mode, depth=depth, engine=engine, status=status, ok=ok, seconds=round(s, 1), note=note)


def main():
    a = sys.argv[1:]
    n, faults = 4, "--faults" in a
    if "-j" in a:
        i = a.index("-j"); n = int(a[i + 1]); del a[i:i + 2]
    a = [x for x in a if x != "--faults"]
    by = {j["name"]: j for j in J.JOBS}
    todo = ([(by[f["job"]], f) for f in J.FAULTS] if faults else [(j, None) for j in J.JOBS])
    todo = [(j, f) for j, f in todo if not a or any(x in j["name"] + (f"--{f['name']}" if f else "") for x in a)]
    out = HERE / "results" / ("faults.tsv" if faults else "checks.tsv")
    now = {f"{f['job']}--{f['name']}" for f in J.FAULTS} if faults else set(by)

    def save(new):                               # read again and written under a lock: more than one run at a time may be writing
        with open(BUILD / "results.lock", "w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            old = {x.split("\t")[0]: x for x in out.read_text().splitlines()[1:]} if out.exists() else {}
            old = {k: v for k, v in {**old, **new}.items() if k in now}            # a check that was taken away takes its line with it
            out.write_text("name\tmode\tdepth\tengine\tstatus\tseconds\tnote\n" + "\n".join(old[k] for k in sorted(old)) + "\n")
    bad = 0
    with cf.ThreadPoolExecutor(n) as ex:
        for r in cf.as_completed([ex.submit(run, j, f) for j, f in todo]):
            r = r.result()
            bad += not r["ok"]
            line = "\t".join(str(r[k]) for k in ("name", "mode", "depth", "engine", "status", "seconds", "note"))
            print("ok " if r["ok"] else "BAD", line, flush=True)
            save({r["name"]: line})
    print(f"{len(todo)} jobs, {bad} not as expected")
    return bad != 0


if __name__ == "__main__":
    sys.exit(main())
