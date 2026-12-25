#!/usr/bin/env python3
"""How many of the public designs are medium? Draws them at random and measures them without any choice of ours.

  python3 sample.py draw LIST.md     writes sample.tsv: every GitHub design of the chapter "Designs & Generators" of the list
                                     (github.com/aolofsson/awesome-opensource-hardware, commit in the file), in random order, seed 20261224
  python3 sample.py draw-cores LIST  the second list, sample2.tsv (then SAMPLE=sample2 for the commands below)
  python3 sample.py list-github      the names for the third list, github.tsv: public projects in Verilog or SystemVerilog with 20 stars or more (GitHub search, needs gh)
  python3 sample.py draw-github      240 of them in random order: sample3.tsv (then SAMPLE=sample3)
  SAMPLE=chosen: chosen.tsv, names picked by us because they should be large; no share can be read from them
  python3 sample.py part K N         measures one design every N from the K-th and prints the rows (github workflow chip-sample, all the designs)
  python3 sample.py gather LOG ...   puts the rows of the logs into results/sample.tsv
  python3 sample.py one ORDER ...    measures only these designs of the list
Rules, written before the draw: a design is left out only if it is already in chips.tsv, if it does not download, or if it has no .v or .sv file outside
its test folders. No choice of ours in the measure: the tops are the modules that no other file names; from the one with the most text under it, up to sixteen are tried until
three are read; when one is not read, the modules that it names are tried too. Each takes only the files it needs, and the largest one that Yosys reads (directly, through sv2v, or with its slang plugin)
gives the row. Then the size is taken as for the 25 (cells.py).
The first version read all the files of a repository together with `hierarchy -auto-top`: a single unreadable file stopped it, so it was changed (24/12/2026)
because of how many designs it could not read, not because of the sizes it gave. For the same reason the third reader, slang, was added later the same day:
only the designs that nobody had read were measured again. Then the reviews found that 55 of the 120 OpenCores branches also hold files of two other projects:
those files are now left out (foreign.tsv), the modules under an unreadable top are tried, and both lists were measured
again from the start."""
import concurrent.futures
import hashlib
import json
import os
import random
import re
import resource
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cells  # noqa: E402

SRC = os.environ.get("CHIPS", "/home/claude/chips") + "/sample"
WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work") + "/sample"
SV2V = os.environ.get("SV2V", "/home/claude/chips/tools/sv2v-Linux/sv2v")
SKIP = re.compile(r"(^|/|_|-)(tb|tbs|test|tests|testbench|testbenches|bench|benches|sim|sims|simulation|dv|verif|verification|formal|uvm|stim|unisims|simprims|sim_lib|altera_mf|model|models|cocotb)(/|_|-|\.|$)", re.I)
SAFE = re.compile(r"[\w./+@-]+")      # the paths go into a Yosys script: a name with a new line could carry a command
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


def draw_cores(path):
    """second list: the OpenCores projects that github.com/fabriziotappero/ip-cores keeps one for each branch. path: the output of git ls-remote --heads"""
    with open(path) as f: rows = [l.split() for l in f if l.strip()]
    found = {name.split("refs/heads/")[1]: commit for commit, name in rows}
    order = sorted(x for x in found if not x.startswith(("testing-verification", "main", "master"))); whole = len(order); random.Random(20261224).shuffle(order)
    with open(os.path.join(HERE, "sample2.tsv"), "w") as f:
        f.write(f"# the first 120 of {whole} branches of fabriziotappero/ip-cores\norder\tproject\tcommit\n" + "".join(f"{i}\tfabriziotappero/ip-cores@{x}\t{found[x]}\n" for i, x in enumerate(order[:120], 1)))
    print(whole, "projects")


def list_github():
    """every public project, not a fork, that GitHub calls Verilog or SystemVerilog, with 20 stars or more. A search gives 1,000 names at most, so the stars are cut in slices"""
    found = {}
    for language in ("Verilog", "SystemVerilog"):
        for stars in ("20..24", "25..29", "30..39", "40..49", "50..69", "70..99", "100..199", ">=200"):
            page, total, got = 1, None, 0
            while total is None or got < total:
                r = subprocess.run(["gh", "api", "-X", "GET", "search/repositories", "-f", f"q=language:{language} stars:{stars} fork:false", "-F", "per_page=100", "-F", f"page={page}"], capture_output=True, text=True)
                if r.returncode: sys.exit(r.stderr[-300:])
                answer = json.loads(r.stdout); total = answer["total_count"]
                if total > 1000 or answer["incomplete_results"]: sys.exit(f"{language} {stars}: {total} names, not a whole answer")
                if not answer["items"]: break
                got += len(answer["items"]); page += 1; found.update({x["full_name"]: (language, x["stargazers_count"]) for x in answer["items"]}); time.sleep(2.5)
            print(language, stars, total, "names,", got, "read")
    with open(os.path.join(HERE, "github.tsv"), "w") as f:
        f.write(f"# GitHub search, {time.strftime('%d/%m/%Y')}: language Verilog or SystemVerilog, 20 stars or more, no forks\nproject\tlanguage\tstars\n" + "".join(f"{x}\t{found[x][0]}\t{found[x][1]}\n" for x in sorted(found)))
    print(len(found), "projects")


def draw_github():
    """third list: 240 projects of github.tsv, without the ones of the first list and of chips.tsv and names.tsv, which we already know. OpenHW Group is now called
    OpenHW Foundation: the same projects, under the two names"""
    def rows(name):
        with open(os.path.join(HERE, name)) as f: return f.read().split("\n")
    known = {l.split("\t")[1].lower() for l in rows("sample.tsv")[2:] if l} | {a.lower().removesuffix(".git") for a in re.findall(r"github\.com/([\w.-]+/[\w.-]+)", "\n".join(rows("chips.tsv") + rows("results/large.tsv")))}
    order = [l.split("\t")[0] for l in rows("github.tsv")[2:] if l]; whole = len(order); order = [x for x in order if x.lower().replace("openhwfoundation/", "openhwgroup/") not in known]; left = len(order)
    random.Random(20261225).shuffle(order)
    with open(os.path.join(HERE, "sample3.tsv"), "w") as f:
        f.write(f"# 240 of the {left} projects of github.tsv that we did not know ({whole} in all), seed 20261225\norder\tproject\n" + "".join(f"{i}\t{x}\n" for i, x in enumerate(order[:240], 1)))
    print(whole, "projects,", left, "not known yet")


def foreign():
    """git blobs of foreign.tsv: files of two other projects that the mirror of OpenCores has left in 55 of the 120 branches"""
    with open(os.path.join(HERE, "foreign.tsv")) as f: return {l.split("\t")[0] for l in f if l[0] != "#"}


def blob(path):
    with open(path, "rb") as f: data = f.read()
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def modules(files):
    """for each file, its words without comments; for each module, its file (the first one that has it)"""
    words, owner = {}, {}
    for p in files:
        with open(p, errors="replace") as f: text = re.sub(r"//[^\n]*|/\*.*?\*/", "", f.read(), flags=re.S)
        names = re.findall(r"^\s*(?:module|package|interface)\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M)
        words[p] = (set(re.findall(r"[A-Za-z_]\w*", text)), len(text), set(re.findall(r"^\s*package\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M)), re.findall(r"^\s*module\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M))
        for m in names: owner.setdefault(m, p)
    return words, owner


def reached(words, owner, first):
    """files that a file needs"""
    keep, todo = set(), [first]
    while todo:
        p = todo.pop()
        if p in keep: continue
        keep.add(p); todo += [owner[w] for w in words[p][0] if w in owner and owner[w] not in keep]
    return keep


def try_top(top, files, folders, d, limit):
    """size of one top with only the files it needs: read as it is, or through sv2v"""
    include = " ".join("-I" + x for x in folders)
    try: return cells.measure(" ".join(f"read_verilog -sv -defer -DSYNTHESIS {include} {p};" for p in files) + " ", top, d, limit), "yosys"
    except cells.Failed as e: first = str(e)
    if "over " in first: raise cells.Failed(first)
    try:
        r = subprocess.run([SV2V, "-DSYNTHESIS", *("-I" + x for x in folders), *files], capture_output=True, text=True, timeout=120, preexec_fn=lambda: resource.setrlimit(resource.RLIMIT_DATA, (5 * 2 ** 30,) * 2))
        if not r.returncode:
            with open(d + "/all.v", "w") as f: f.write(r.stdout)
            return cells.measure(f"read_verilog -sv -defer {d}/all.v; ", top, d, limit), "sv2v, then yosys"
    except (subprocess.TimeoutExpired, OSError, cells.Failed): pass
    try: return cells.measure(cells.slang(files, ["-DSYNTHESIS"], ["-I" + x for x in folders], top, d, {}), top, d, limit), "slang, then yosys"
    except cells.Failed as e: raise cells.Failed(f"{first} / slang: {cells.reason(d + '/logic.log') or e}")


def measure(item, limit=int(os.environ.get("LIMIT", "300"))):
    """item: number in the order and project. The row is the largest top among the ones measured"""
    order, project = item; name = project.replace("/", "__"); address, _, branch = project.partition("@"); repo = f"{SRC}/{name}"; d = f"{WORK}/{name}"; os.makedirs(d, exist_ok=True); os.makedirs(SRC, exist_ok=True)
    if not os.path.isdir(repo):
        try: r = subprocess.run(["git", "clone", "-q", "--depth", "1", *(["--branch", branch] if branch else []), "https://github.com/" + address, repo], capture_output=True, text=True, timeout=240, env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "GIT_LFS_SKIP_SMUDGE": "1"})
        except subprocess.TimeoutExpired: return [order, project, "", "not downloaded", "", "", "", "", "", "over 240 s"]
        if r.returncode: return [order, project, "", "not downloaded", "", "", "", "", "", r.stderr.strip()[-120:].replace("\n", " ")]
        if os.path.exists(repo + "/.gitmodules"):      # what is missing stays missing: the error then says it
            try: subprocess.run(["git", "-C", repo, "submodule", "update", "-q", "--init", "--depth", "1", "--jobs", "4"], capture_output=True, timeout=300, env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "GIT_LFS_SKIP_SMUDGE": "1"})
            except subprocess.TimeoutExpired: pass
    commit = subprocess.run(["git", "-C", repo, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip(); files, refused, folders = [], [], set()
    for place, dirs, names in os.walk(repo):
        dirs[:] = sorted(x for x in dirs if x != ".git")
        for n in sorted(names):
            p = os.path.join(place, n)
            if n.endswith((".vh", ".svh", ".h", ".v", ".sv")) and SAFE.fullmatch(place): folders.update((place, os.path.dirname(place)) if n.endswith("h") and place != repo else (place,))
            if n.endswith((".v", ".sv")) and not SKIP.search(os.path.relpath(p, repo)) and not os.path.islink(p): (files if SAFE.fullmatch(p) else refused).append(p)
    if branch:
        other = foreign(); files = [p for p in files if blob(p) not in other]
    files.sort(key=lambda p: (p.count("/"), p)); words, owner = modules(files); called = {}
    files = [p for p in files if all(owner[m] == p for m in words[p][3])]      # a second copy of a module leaves with its file; the copy nearest to the root stays
    words, owner = modules(files)
    for p in files:
        for w in words[p][0]:
            if w in owner and owner[w] != p: called.setdefault(w, p)
    tops, borrowed = [], ()
    if os.path.exists(repo + "/.gitmodules"):      # the tops of a submodule belong to another project
        with open(repo + "/.gitmodules") as f: borrowed = tuple(f"{repo}/{x.strip()}/" for x in re.findall(r"^\s*path\s*=\s*(.*)$", f.read(), re.M))
    for m, p in owner.items():
        if p.startswith(borrowed) or m in called or m not in words[p][3] or sum(m == x for x in words[p][3]) != 1: continue
        need = reached(words, owner, p); tops.append((sum(words[x][1] for x in need), m, p, need))
    if not tops and refused: return [order, project, commit, "not measured", "", "", "", "", "", f"{len(refused)} files refused for the characters in their names"]
    if not tops: return [order, project, commit, "no Verilog", "", "", "", "", "", ""]
    best, errors, measured, left, seen = None, [], 0, list(tops), {t[1] for t in tops}
    end = time.time() + 5 * limit
    while left and measured < 3 and measured + len(errors) < 16 and time.time() < end:
        left.sort(key=lambda t: (-t[0], t[1])); _, m, p, need = left.pop(0)
        use = sorted(need, key=lambda x: (0 if words[x][2] else 1, files.index(x)))
        # packages that use other packages come after them
        rows = [x for x in use if words[x][2]]
        ordered = []
        while rows:
            x = next((x for x in rows if not any(owner[w] in rows and owner[w] != x for w in words[x][0] if w in owner and w in words[owner[w]][2])), rows[0])
            rows.remove(x); ordered.append(x)
        use = ordered + [x for x in use if not words[x][2]]
        near = sorted(folders, key=lambda x: (0 if any(os.path.dirname(u) == x for u in use) else 1, x))[:400]
        try: row, how = try_top(m, use, near, d, limit)
        except cells.Failed as e:
            errors.append(f"{m}: " + str(e).replace(repo, "").replace(d, "").replace("\t", " ")[:150])
            for w in sorted(words[p][0]):      # the wrapper of a board or of a maker's part stops the reading: what is under it is tried in its place
                if w in owner and w in words[owner[w]][3] and w not in seen and owner[w] != p:
                    seen.add(w); under = reached(words, owner, owner[w]); left.append((sum(words[x][1] for x in under), w, owner[w], under))
            continue
        measured += 1
        if not best or int(row[0].strip("~")) > int(best[0][0].strip("~")): best = (row, m, f"{len(use)} files, {how}")
    note = f"{len(tops)} tops, {measured} measured, {len(errors)} not read"
    if not best: return [order, project, commit, "not measured", "", "", "", "", note, " | ".join(errors)[:600]]
    return [order, project, commit, best[0][1], best[0][0], best[0][2], best[0][3], best[1], best[2] + "; " + note, " | ".join(errors)[:600]]


def safe(item):
    try: return measure(item)
    except (OSError, subprocess.SubprocessError, UnicodeError) as e: return [*item, "", "not measured", "", "", "", "", "", repr(e)[:200].replace("\t", " ")]


def main():
    if sys.argv[1] == "draw": return draw(sys.argv[2])
    if sys.argv[1] == "draw-cores": return draw_cores(sys.argv[2])
    if sys.argv[1] == "list-github": return list_github()
    if sys.argv[1] == "draw-github": return draw_github()
    which = os.environ.get("SAMPLE", "sample")
    with open(os.path.join(HERE, which + ".tsv")) as f: items = [l.split("\t")[:2] for l in f.read().split("\n")[2:] if l]
    if sys.argv[1] == "gather":
        found = [l.rstrip("\n").split("ROW\t", 1)[1].split("\t") for p in sys.argv[2:] for l in open(p) if "ROW\t" in l]
        rows = sorted({r[0]: r for r in found}.values(), key=lambda r: int(r[0]))      # the last log wins: a design measured again on its own
        if [r[0] for r in rows] != [i[0] for i in items]: sys.exit(f"{len(rows)} rows for {len(items)} designs")
        with open(os.path.join(HERE, "results", which + ".tsv"), "w") as f:
            f.write("order\tproject\tcommit\tgroup\tcells\tlogic_cells\tmemory_bits\ttop\tfiles\terror\n" + "".join("\t".join(r) + "\n" for r in rows))
        return
    if sys.argv[1] == "one": part, parts = 0, 1; items = [i for i in items if i[0] in sys.argv[2:]]
    else: part, parts = int(sys.argv[2]), int(sys.argv[3])
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "3"))) as pool:
        for row in pool.map(safe, items[part::parts]): print("ROW\t" + "\t".join(map(str, row)), flush=True)


if __name__ == "__main__": main()
