#!/usr/bin/env python3
"""How many of the public designs are medium? Draws them at random and measures them without any choice of ours.

  python3 sample.py draw LIST.md     writes sample.tsv: every GitHub design of the chapter "Designs & Generators" of the list
                                     (github.com/aolofsson/awesome-opensource-hardware, commit in the file), in random order, seed 20261224
  python3 sample.py measure [N]      goes down that order until N (40) designs have Verilog or SystemVerilog; writes results/sample.tsv
Rules, written before the draw: a design is left out only if it is already in chips.tsv, if it does not download, or if it has no .v or .sv file outside
its test folders. Files that Yosys 0.60 cannot read go through sv2v, and if that fails too they are dropped and counted. The top is the one that
`hierarchy -auto-top` picks. Then `synth; stat`, as for the 25."""
import concurrent.futures
import os
import random
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.environ.get("CHIPS", "/home/claude/chips") + "/sample"
WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work") + "/sample"
YOSYS = [os.environ.get("YOSYS_PYTHON", "/home/claude/yosys-env/bin/python"), os.path.join(HERE, "yosys.py")]
SV2V = os.environ.get("SV2V", "/home/claude/chips/tools/sv2v-Linux/sv2v")
SKIP = re.compile(r"(^|/|_|-)(tb|tbs|test|tests|testbench|testbenches|bench|benches|sim|sims|simulation|dv|verif|verification|formal|uvm|model|models|cocotb)(/|_|-|\.|$)", re.I)
LEFT_OUT = ("AIB", "Analog Circuits", "Chip Packaging", "Boards")


def draw(path):
    with open(path) as f: text = f.read()
    commit = subprocess.run(["git", "-C", os.path.dirname(os.path.abspath(path)), "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    chapter = re.search(r"^# Designs & Generators$(.*?)(?=^# )", text, re.M | re.S).group(1)
    with open(os.path.join(HERE, "chips.tsv")) as f: known = f.read().lower()
    found = {}
    for part in re.split(r"^## ", chapter, flags=re.M)[1:]:
        name = part.split("\n")[0].strip()
        if name in LEFT_OUT: continue
        for a in re.findall(r"github\.com/([\w.-]+/[\w.-]+)", part):
            a = re.sub(r"\.git$", "", a)
            if a.lower() not in {x.lower() for x in found} and f"github.com/{a.lower()}\t" not in known: found[a] = name
    order = sorted(found); random.Random(20261224).shuffle(order)
    with open(os.path.join(HERE, "sample.tsv"), "w") as f:
        f.write(f"# aolofsson/awesome-opensource-hardware {commit}\norder\tproject\tsection\n" + "".join(f"{i}\t{a}\t{found[a]}\n" for i, a in enumerate(order, 1)))
    print(len(order), "designs")


def yosys(script, log, limit):
    with open(log, "w") as f:
        try: return subprocess.run([*YOSYS, "-p", script], stdout=f, stderr=subprocess.STDOUT, timeout=limit).returncode
        except subprocess.TimeoutExpired: return "slow"


def tail(log):
    with open(log, errors="replace") as f: lines = [x for x in f.read().split("\n") if x]
    return next((x for x in lines if "ERROR" in x or "trap:" in x), lines[-1] if lines else "")[:200]


def measure(item):
    order, project = item; name = project.replace("/", "__"); repo = f"{SRC}/{name}"; d = f"{WORK}/{name}"; os.makedirs(d, exist_ok=True); os.makedirs(SRC, exist_ok=True)
    if not os.path.isdir(repo):
        try: r = subprocess.run(["git", "clone", "-q", "--depth", "1", "https://github.com/" + project, repo], capture_output=True, text=True, timeout=240, env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "GIT_LFS_SKIP_SMUDGE": "1"})
        except subprocess.TimeoutExpired: return [order, project, "", "not downloaded", "", "", "", "over 240 s"]
        if r.returncode: return [order, project, "", "not downloaded", "", "", "", r.stderr.strip()[-120:].replace("\n", " ")]
    commit = subprocess.run(["git", "-C", repo, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    files, modules, folders = [], set(), set()
    for top, dirs, names in os.walk(repo):
        dirs[:] = sorted(x for x in dirs if x != ".git")
        for n in sorted(names):
            p = os.path.join(top, n); r = os.path.relpath(p, repo)
            if n.endswith((".vh", ".svh", ".v", ".sv")): folders.add(top)
            if not n.endswith((".v", ".sv")) or SKIP.search(r) or os.path.islink(p): continue
            with open(p, errors="replace") as f: text = f.read()
            here = set(re.findall(r"^\s*(?:module|package|interface)\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M))
            if not here or here & modules or "$finish" in text and "initial" in text and "input" not in text: continue
            modules |= here; files.append((0 if re.search(r"^\s*package\s", text, re.M) else 1, p))
    if not files: return [order, project, commit, "no Verilog", "", "", "", ""]
    files = [p for _, p in sorted(files)]; whole = len(files); include = " ".join("-I" + x for x in sorted(folders)); dropped, turned = [], 0
    if whole > 1500: return [order, project, commit, "not measured", "", "", f"{whole} files", "more than 1500 files: it needs its own list"]
    # sv2v on everything first (packages shared by files), then file by file what Yosys refuses
    r = None
    if any(p.endswith(".sv") for p in files):
        try: r = subprocess.run([SV2V, "-DSYNTHESIS", *("-I" + x for x in sorted(folders)), *files], capture_output=True, text=True, timeout=200)
        except subprocess.TimeoutExpired: pass
        if r and not r.returncode:
            with open(d + "/all.v", "w") as f: f.write(r.stdout)
            files = [d + "/all.v"]; turned = whole
    for _ in range(40):
        code = yosys(" ".join(f"read_verilog -sv -defer -DSYNTHESIS {include} {p};" for p in files) + " hierarchy -auto-top; synth; tee -o " + d + "/stat.txt stat", d + "/log.txt", 900)
        if code == 0 or code == "slow": break
        bad = next((p for p in files if p + ":" in tail(d + "/log.txt")), None)
        if not bad or len(files) == 1: break
        files.remove(bad); dropped.append(bad)
    note = f"{whole} files, {turned} through sv2v, {len(dropped)} dropped"
    if code: return [order, project, commit, "not measured", "", "", note, "over 900 s" if code == "slow" else tail(d + "/log.txt").replace(repo, "").replace(d, "").replace("\t", " ")]
    with open(d + "/stat.txt") as f: text = f.read()
    with open(d + "/log.txt") as f: top = re.findall(r"Automatically selected (\S+) as design top module", f.read())
    cells = int(re.findall(r"^\s+(\d+) cells\s*$", text, re.M)[-1])
    return [order, project, commit, "small" if cells < 10000 else "medium" if cells <= 150000 else "large", cells, top[-1] if top else "", note, ""]


def main():
    if sys.argv[1] == "draw": return draw(sys.argv[2])
    wanted = int(sys.argv[2]) if len(sys.argv) > 2 else 40
    with open(os.path.join(HERE, "sample.tsv")) as f: items = [l.split("\t")[:2] for l in f.read().split("\n")[2:] if l]
    rows, good = [], 0
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "3"))) as pool:
        for start in range(0, len(items), 12):
            for row in pool.map(measure, items[start:start + 12]):
                if good >= wanted: break
                good += row[3] not in ("no Verilog", "not downloaded"); rows.append(row); print("\t".join(map(str, row)), flush=True)
            with open(os.path.join(HERE, "results", "sample.tsv"), "w") as f:
                f.write("order\tproject\tcommit\tgroup\tcells\ttop\tfiles\terror\n" + "".join("\t".join(map(str, r)) + "\n" for r in rows))
            if good >= wanted: break


main()
