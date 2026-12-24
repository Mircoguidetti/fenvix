"""A lot of circuits written by others, taken at random from a whole collection: one module per file, compared with Verilator.

  python3 -I sample.py COLLECTION/FOLDER[,COLLECTION/FOLDER] FROM-TO SEED WORK_FOLDER [PART/PARTS] [JOBS]
The files of the collection (the .v and .sv of the commit written in raccolte/raccolte.tsv) are put in an order that depends only on SEED, without the ones already
seen (raccolte/esiti) and without copies of the same file; the lot is made of the places FROM-TO of that order. Verilator alone says which modules of a file have
inputs and outputs, and one of them is chosen at random. CASE lines also give the fingerprint of the module: exam.py counts equal modules only once."""
import collections
import glob
import hashlib
import json
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import check  # noqa: E402
import public  # noqa: E402
import tree  # noqa: E402

LISTS = os.path.join(HERE, "..", "raccolte")
LARGEST = 200_000   # bytes of a file


def git(folder, *a, **k): return subprocess.run(["git", "-C", folder, *a], check=True, capture_output=True, **k).stdout


def fetch(name, work):
    """the commit of the collection, without the contents of its files: they are downloaded only when they are taken out"""
    with open(os.path.join(LISTS, "raccolte.tsv")) as h: url, commit = next(l.split()[1:] for l in h if l.split()[0] == name)
    folder = os.path.join(work, name)
    if not os.path.isdir(folder):
        os.makedirs(folder); git(folder, "init", "-q"); git(folder, "remote", "add", "origin", url)
        for k, v in (("promisor", "true"), ("partialclonefilter", "blob:none")): git(folder, "config", f"remote.origin.{k}", v)
        git(folder, "fetch", "-q", "--depth", "1", "--filter=blob:none", "origin", commit)
    return folder, commit


def seen():
    """files that have already been used: {name}"""
    out = set()
    for f in glob.glob(os.path.join(LISTS, "esiti", "*.tsv")):
        with open(f) as h: out |= {l.split("\t")[0] for l in h if not l.startswith("#")}
    return out


def order(places, seed, work):
    """[(name, collection, path)] of all the files that may be taken, in the order of the seed"""
    old, found, blobs = seen(), [], set()
    for place in places.split(","):
        name, _, prefix = place.partition("/"); folder, commit = fetch(name, work)
        for l in git(folder, "ls-tree", "-r", "-z", commit).decode("utf8", "surrogateescape").split("\0"):
            if not l: continue
            blob, path = l.split()[2], l.split("\t", 1)[1]; full = f"{name}/{path}"
            if full in old: blobs.add(blob)
            elif path.startswith(prefix) and path.endswith((".v", ".sv")) and not (name == "chimera" and "ivtest" in path): found.append((full, name, path, blob))   # chimera has copies of the ivtest of iverilog
    out = []
    for full, name, path, blob in sorted(found):
        if blob not in blobs: blobs.add(blob); out.append((full, name, path))
    random.Random(seed).shuffle(out); return out


def modules(path):
    """names of the modules of a file with an input and an output, for Verilator"""
    folder = tempfile.mkdtemp(prefix="modules_")
    try:
        cmd = ["prlimit", f"--as={check.MEMORY}", os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator"), "--json-only",   # it never ends, and takes all the memory, for two files of its own tests
               "--Mdir", folder, "-Wno-lint", "-Wno-style", "-Wno-fatal", "-Wno-MULTITOP", "--no-timing", f"-I{os.path.dirname(path)}", path]
        try: r = subprocess.run(cmd, capture_output=True, timeout=60)
        except subprocess.TimeoutExpired: return []
        found = glob.glob(os.path.join(folder, "*.tree.json"))
        if r.returncode or not found: return []
        with open(found[0]) as h: root = json.load(h)
        out = []
        for m in root["modulesp"]:
            ways = {v.get("direction") for v in m.get("stmtsp", []) if v.get("type") == "VAR"}
            if m.get("type") == "MODULE" and "INPUT" in ways and ways & {"OUTPUT", "INOUT"}: out.append(m["origName"])
        return sorted(set(out))
    finally: shutil.rmtree(folder, ignore_errors=True)


def fingerprint(text, top):
    """of the text of a module without comments, spaces and its name"""
    text = re.sub(r"//[^\n]*|/\*.*?\*/", " ", text, flags=re.S); m = re.search(r"\bmodule\s+(?:automatic\s+|static\s+)?" + re.escape(top) + r"(?!\w)(.*?)\bendmodule\b", text, re.S)
    return hashlib.sha1("".join((m.group(1) if m else text).split()).encode()).hexdigest()[:12]


def one(job):
    path, name, seed = job
    if not os.path.isfile(path) or os.path.islink(path): return "-", "-", "skipped", "not a file", 0
    with open(path, "rb") as h: data = h.read()
    if len(data) > LARGEST: return "-", "-", "skipped", "large file", 0
    if public.SYSTEM.search(data): return "-", "-", "skipped", "calls the system", 0
    found = modules(path)
    if not found: return "-", "-", "skipped", "no module with inputs and outputs for Verilator", 0
    top = random.Random(f"{seed} {name}").choice(found); return top, fingerprint(data.decode("utf8", "replace"), top), *check.apart(public.LIMIT, [path], top)


def main(a):
    (first, last), seed, work = map(int, a[1].split("-")), int(a[2]), os.path.abspath(a[3]); part, parts = map(int, (a[4] if len(a) > 4 else "0/1").split("/")); start = time.time()
    files = order(a[0], seed, work); mine = [f for k, f in enumerate(files[first:last]) if k % parts == part]
    for name in sorted({n for _, n, _ in mine}):
        folder, commit = fetch(name, work); paths = [p for _, n, p in mine if n == name]
        for k in range(0, len(paths), 400): git(folder, "--literal-pathspecs", "checkout", "-q", commit, "--", *paths[k:k + 400])
    print(f"LOT {a[0]} {a[1]} of {len(files)} files, seed {seed}, {len(mine)} here, ready in {time.time() - start:.0f} s", flush=True)
    count = collections.Counter()
    with ThreadPoolExecutor(int(a[5]) if len(a) > 5 else os.cpu_count()) as pool:
        for (full, _, _), (top, mark, outcome, text, seconds) in zip(mine, pool.map(one, [(os.path.join(work, n, p), full, seed) for full, n, p in mine])):
            count[outcome] += 1; print("CASE", json.dumps(full)[1:-1], top, "|", f"{outcome}: {text[:300]}", "|", mark, f"| {seconds}s", flush=True)
    print("COUNT", dict(count), f"| {len(mine)} circuits in {time.time() - start:.0f} s")
    return 1 if any(count[x] for x in check.FAILED) else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
