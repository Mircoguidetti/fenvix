#!/usr/bin/env python3
"""How many of the public designs are medium? Draws them at random and measures them without any choice of ours.

  python3 sample.py draw LIST.md     writes sample.tsv: every GitHub design of the chapter "Designs & Generators" of the list
                                     (github.com/aolofsson/awesome-opensource-hardware, commit in the file), in random order, seed 20261224
  python3 sample.py part K N         measures one design every N from the K-th and prints the rows (github workflow chip-sample, all the designs)
  python3 sample.py gather LOG ...   puts the rows of the logs into results/sample.tsv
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
sys.path.insert(0, HERE)
import cells  # noqa: E402

SRC = os.environ.get("CHIPS", "/home/claude/chips") + "/sample"
WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work") + "/sample"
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


def measure(item, top=None, limit=600):
    """item: number in the order and project"""
    order, project = item; name = project.replace("/", "__"); repo = f"{SRC}/{name}"; d = f"{WORK}/{name}"; os.makedirs(d, exist_ok=True); os.makedirs(SRC, exist_ok=True)
    if not os.path.isdir(repo):
        try: r = subprocess.run(["git", "clone", "-q", "--depth", "1", "https://github.com/" + project, repo], capture_output=True, text=True, timeout=240, env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "GIT_LFS_SKIP_SMUDGE": "1"})
        except subprocess.TimeoutExpired: return [order, project, "", "not downloaded", "", "", "", "", "", "over 240 s"]
        if r.returncode: return [order, project, "", "not downloaded", "", "", "", "", "", r.stderr.strip()[-120:].replace("\n", " ")]
    commit = subprocess.run(["git", "-C", repo, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    files, modules, folders = [], set(), set()
    for place, dirs, names in os.walk(repo):
        dirs[:] = sorted(x for x in dirs if x != ".git")
        for n in sorted(names):
            p = os.path.join(place, n); r = os.path.relpath(p, repo)
            if n.endswith((".vh", ".svh", ".v", ".sv")): folders.add(place)
            if not n.endswith((".v", ".sv")) or SKIP.search(r) or os.path.islink(p): continue
            with open(p, errors="replace") as f: text = f.read()
            here = set(re.findall(r"^\s*(?:module|package|interface)\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M))
            if not here or here & modules or "$finish" in text and "initial" in text and "input" not in text: continue
            modules |= here; files.append((0 if re.search(r"^\s*package\s", text, re.M) else 1, p))
    if not files: return [order, project, commit, "no Verilog", "", "", "", "", "", ""]
    files = [p for _, p in sorted(files)]; whole = len(files); include = " ".join("-I" + x for x in sorted(folders)); dropped, turned = [], 0
    if whole > 1500: return [order, project, commit, "not measured", "", "", "", "", f"{whole} files", "more than 1500 files: it needs its own list"]
    # sv2v on everything first (packages shared by files), then file by file what Yosys refuses
    r = None
    if any(p.endswith(".sv") for p in files):
        try: r = subprocess.run([SV2V, "-DSYNTHESIS", *("-I" + x for x in sorted(folders)), *files], capture_output=True, text=True, timeout=200)
        except (subprocess.TimeoutExpired, OSError): pass      # OSError: too many files for one command
        if r and not r.returncode:
            with open(d + "/all.v", "w") as f: f.write(r.stdout)
            files = [d + "/all.v"]; turned = whole
    for _ in range(40):
        try:
            row, error = cells.measure(" ".join(f"read_verilog -sv -defer -DSYNTHESIS {include} {p};" for p in files) + " ", top, d, limit), ""; break
        except cells.Failed as e:
            error = str(e); bad = next((p for p in files if p + ":" in error), None)
            if not bad or len(files) == 1: break
            files.remove(bad); dropped.append(bad)
    note = f"{whole} files, {turned} through sv2v, {len(dropped)} dropped"
    if error: return [order, project, commit, "not measured", "", "", "", "", note, error.replace(repo, "").replace(d, "").replace("\t", " ")]
    with open(d + "/logic.log") as f: chosen = re.findall(r"Automatically selected (\S+) as design top module|^Top module:\s+(\S+)", f.read(), re.M)
    return [order, project, commit, row[1], row[0], row[2], row[3], "".join(chosen[0]) if chosen else "", note, ""]


def safe(item):
    try: return measure(item)
    except (OSError, subprocess.SubprocessError, UnicodeError) as e: return [*item, "", "not measured", "", "", "", "", "", repr(e)[:200].replace("\t", " ")]


def main():
    if sys.argv[1] == "draw": return draw(sys.argv[2])
    with open(os.path.join(HERE, "sample.tsv")) as f: items = [l.split("\t")[:2] for l in f.read().split("\n")[2:] if l]
    if sys.argv[1] == "gather":
        rows = sorted({tuple(l.rstrip("\n").split("ROW\t", 1)[1].split("\t")) for p in sys.argv[2:] for l in open(p) if "ROW\t" in l}, key=lambda r: int(r[0]))
        if [r[0] for r in rows] != [i[0] for i in items]: sys.exit(f"{len(rows)} rows for {len(items)} designs")
        with open(os.path.join(HERE, "results", "sample.tsv"), "w") as f:
            f.write("order\tproject\tcommit\tgroup\tcells\tlogic_cells\tmemory_bits\ttop\tfiles\terror\n" + "".join("\t".join(r) + "\n" for r in rows))
        return
    part, parts = int(sys.argv[2]), int(sys.argv[3])
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "3"))) as pool:
        for row in pool.map(safe, items[part::parts]): print("ROW\t" + "\t".join(map(str, row)), flush=True)


if __name__ == "__main__": main()
