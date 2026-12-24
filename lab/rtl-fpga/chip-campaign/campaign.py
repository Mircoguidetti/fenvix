#!/usr/bin/env python3
"""Builds, runs and measures the chips of chips.py with the rules of RULES.md, in Verilator and Yosys only.

  python3 campaign.py run  [CHIP ...]     build and run: seeds 1, 2, 3 and seed 1 again; writes results/run.tsv (SEEDS=4 runs them together)
  python3 campaign.py trace CHIP SEED FILE [LAST]   one run of a built chip, with the value of every input, output, register and (at the end) memory word; LAST: stop at that tick
  python3 campaign.py compare FILE FILE   two traces of the same run, one of them from another simulator: the first tick where they differ, and which signals
  python3 campaign.py size [CHIP ...]     cells with Yosys 0.60; writes results/size.tsv
The tools come from lab/rtl-fpga/installa.sh (source /home/claude/strumenti/ambiente.sh first)."""
import concurrent.futures
import itertools
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cells  # noqa: E402
from registers import registers  # noqa: E402
from chips import CHIPS  # noqa: E402

SRC = os.environ.get("CHIPS", "/home/claude/chips")
WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work")
TICKS = 4000


class Failed(Exception):
    pass


class Cut(Exception):
    """a trace that cannot be used"""


def call(command, log, limit, **k):
    with open(log, "w") as f:
        try: code = subprocess.run(command, stdout=f, stderr=subprocess.STDOUT, timeout=limit, **k).returncode
        except subprocess.TimeoutExpired: raise Failed(f"over {limit} s: {os.path.basename(log)}")
    if code:
        with open(log, errors="replace") as f: lines = f.read().split("\n")
        raise Failed(next((x for x in lines if re.search("%Error|ERROR|error:", x)), lines[-2] if len(lines) > 1 else "")[:220])


def sources(chip):
    """files, folders and flags of a chip, with the content of its file list if it has one"""
    c = CHIPS[chip]; files, folders, flags = list(c["files"]), list(c["folders"]), list(c.get("flags", []))
    if "list" in c:
        path, base = c["list"]
        with open(os.path.join(SRC, path)) as f: lines = [x.split("//")[0].strip().replace("$BP_DIR", os.path.join(SRC, base)) for x in f]
        for x in lines:
            if not x or x[0] == "#": continue
            if x.startswith("+incdir+"): folders.append(os.path.join(SRC, base, x[8:]))
            elif x.startswith("+define+"): flags.append(x)
            elif os.path.basename(x) not in c.get("skip", []): files.append(os.path.join(SRC, base, x))
    return [os.path.join(SRC, f) for f in files], [os.path.join(SRC, f) for f in folders], flags


def ports(header, chip):
    """ports.inc: how every input is driven at each tick, and the digest of the outputs"""
    c = CHIPS[chip]; clocks, drive, watch, show, used, listed = [], [], [], [], set(), []
    with open(header) as f: text = f.read()
    for way, wide, name, msb, lsb, dims in re.findall(r"VL_(IN|OUT|INOUT)(\d*|W)\(\(?&(\w+)\)?((?:,|\[).*?)(),?\s*(\d*)\);", text):
        array = [int(x) for x in re.findall(r"\[(\d+)\]", msb)]
        numbers = [int(x) for x in re.findall(r"-?\d+", re.sub(r"\[\d+\]", "", msb) + "," + dims)]
        width = numbers[0] - numbers[1] + 1; words = (width + 31) // 32
        listed.append((way, name, width))
        places = [name] if not array else [f"{name}[{i}]" for i in range(array[0])]
        for q in places:
            show.append(f'put("{"out" if way == "OUT" else "in"}", "{q}", {width}, {{' + (", ".join(f"t->{q}[{i}]" for i in range(words)) if wide == "W" else f"uint32_t(t->{q}), uint32_t(uint64_t(t->{q}) >> 32)") + "});")
            if way == "OUT":
                watch += [f"mix(t->{q}[{i}]);" for i in range(words)] if wide == "W" else [f"mix(uint32_t(t->{q}));"] + ([f"mix(uint32_t(t->{q} >> 32));"] if width > 32 else [])
                continue
            used.add(name)
            if name in c["clocks"]:
                period, phase = c["clocks"][name]
                p = f"(seed == 2 ? 0 : {phase})" if phase else "0"
                clocks.append(f"t->{q} = (tick + {p}) % {period} >= {period // 2};")
            elif name in c["resets"]: drive.append(f"t->{q} = reset ? {c['resets'][name]} : {1 - c['resets'][name]};")
            elif name in c.get("fixed", {}):
                v = c["fixed"][name]
                drive += [f"t->{q}[{i}] = {v >> 32 * i & 0xffffffff}u;" for i in range(words)] if wide == "W" else [f"t->{q} = {v}ull;"]
            elif name in c.get("instr", []):
                one = "rv32()"
                drive += [f"t->{q}[{i}] = {one};" for i in range(words)] if wide == "W" else [f"t->{q} = {one}" + (f" | uint64_t({one}) << 32;" if width > 32 else ";")]
            else:
                mask = (1 << min(width, 64)) - 1; chance = c.get("bias", {}).get(name)
                if wide == "W": drive += [f"t->{q}[{i}] = rnd()" + (f" & {(1 << width % 32) - 1}u" if i == words - 1 and width % 32 else "") + ";" for i in range(words)]
                elif chance is not None: drive.append(f"t->{q} = rnd() % 100000 < {round(chance * 100000)} ? rng() & {mask}ull : 0;" if width > 1 else f"t->{q} = rnd() % 100000 < {round(chance * 100000)};")
                else: drive.append(f"t->{q} = rng() & {mask}ull;")
    for kind in ("clocks", "resets", "fixed", "bias"):
        for n in c.get(kind, {}):
            if n not in used: raise Failed(f"{kind}: no input {n}")
    for n in c.get("instr", []):
        if n not in used: raise Failed(f"instr: no input {n}")
    return c.get("before", "") + "\nstatic void drive(Vt* t, int tick, int seed, bool reset) {\n  " + "\n  ".join([*clocks, "if (tick % 2) return;  // the main clock rises on odd ticks: the inputs change only while it is low", *drive]) + "\n" + c.get("code", "") + "\n}\nstatic void watch(Vt* t, int tick) {\n  " + "\n  ".join(watch) + "\n" + ("  if (tick % 2) return;\n" + c["after"] if "after" in c else "") + "\n}\nstatic void show(Vt* t) {\n  " + "\n  ".join(show) + "\n}\n", listed


def build(chip):
    c = CHIPS[chip]; d = os.path.join(WORK, chip); subprocess.run(["rm", "-rf", d]); os.makedirs(d)
    files, folders, flags = sources(chip)
    common = ["verilator", "--top-module", c["top"], "--prefix", "Vt", "-Wno-fatal", "-Wno-lint", "-Wno-style", "--x-initial", "0", "--x-assign", "0", "--timing" if c.get("timing") else "--no-timing", "--no-assert",
              *(x for f in folders for x in ("-y", f, "-I" + f)), "+libext+.v+.sv+.vh+.svh", *flags, *files]
    limit = c.get("limit", 900)
    call([*common, "--public-flat-rw", "--json-only", "--Mdir", d + "/tree"], d + "/tree.log", limit)
    n = registers(d + "/tree/Vt.tree.json", d + "/registers.txt")
    if not n: raise Failed("no register found in the tree")
    # the large chips expose only their registers: the digests are the same as with everything public and the build is several times lighter
    shown = ["--public-flat-rw"]
    if c.get("only_registers"):
        shown = [d + "/registers.vlt"]
        with open(d + "/registers.txt") as f, open(shown[0], "w") as g: g.write("`verilator_config\n" + "".join(sorted({'public_flat_rd -module "{}" -var "{}"\n'.format(*l.split()[:2]) for l in f})))
    call([*common, *shown, "--cc", "--vpi", "--Mdir", d + "/obj", "--output-split", "20000"], d + "/verilate.log", limit)
    inc, listed = ports(d + "/obj/Vt.h", chip)
    with open(d + "/obj/ports.inc", "w") as f: f.write(inc)
    root = subprocess.run(["verilator", "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip()
    call(["make", "-j2", "-C", d + "/obj", "-f", "Vt.mk", "libVt.a", "libverilated.a", "OPT_FAST=-O1", "OPT_SLOW=-O0"], d + "/make.log", limit)
    call(["g++", "-std=c++20", "-O1", "-Iobj", "-I" + WORK, "-I" + HERE, f"-I{root}/include", f"-I{root}/include/vltstd", HERE + "/harness.cpp", "obj/libVt.a", "obj/libverilated.a", "-pthread", "-latomic", "-o", "chip"], d + "/link.log", limit, cwd=d)


def run(chip):
    try:
        build(chip); c = CHIPS[chip]; d = os.path.join(WORK, chip)

        def one(turn):
            seed = (1, 2, 3, 1)[turn]
            r = subprocess.run([os.path.join(d, "chip"), str(seed), str(c.get("ticks", TICKS)), "registers.txt", str(c.get("sample", 1)), str(c.get("reset_every", 400))], cwd=d, capture_output=True, text=True, timeout=c.get("limit", 900))
            if r.returncode or not r.stdout.strip(): raise Failed(f"seed {seed}: exit {r.returncode} {r.stderr[-150:]!r}")
            if turn < 3:
                with open(os.path.join(d, f"still{seed}.txt"), "w") as f: f.write(r.stderr)
            return json.loads(r.stdout.strip().split("\n")[-1])
        with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("SEEDS", "1"))) as pool: out = list(pool.map(one, range(4)))
        share = [f"{100 * x['moved'] / x['bits']:.1f}" for x in out[:3]]
        stable = out[0]["digest"] == out[3]["digest"]
        state = "unstable" if not stable else "registers not found" if any(x["lost"] for x in out) else "ready" if all(2 * x["moved"] >= x["bits"] for x in out[:3]) else "moves too little"
        used = "/".join(f"{100 * x['memory_words_used_bits'] / x['memory_bits']:.0f}" for x in out[:3]) if out[0]["memory_bits"] else ""
        return [chip, state, out[0]["bits"], "/".join(share), out[0]["memory_bits"], used, out[0]["ticks"], " ".join(x["digest"] for x in out[:3])]
    except Failed as e: return [chip, "does not build", "", "", "", "", "", str(e).replace("\t", " ").replace(SRC, "")]
    except subprocess.TimeoutExpired: return [chip, "too slow", "", "", "", "", "", ""]


def trace(chip, seed, path, last=None):
    c = CHIPS[chip]; d = os.path.join(WORK, chip)
    subprocess.run([d + "/chip", seed, last or str(c.get("ticks", TICKS)), "registers.txt", str(c.get("sample", 1)), str(c.get("reset_every", 400))], cwd=d, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env={**os.environ, "TRACE": os.path.abspath(path)})


def samples(path):
    """a trace: first its signals, then for each tick only the values that changed. Yields (signals, what the trace says it does not hold), then (tick, {signal: value})"""
    with open(path) as f:
        names, holes, tick, new, ended = {}, [], None, {}, False; told = False
        for l in f:
            p = l.split()
            if ended: raise Cut(f"NOT COMPARABLE: {path} goes on after its end")
            if p[0] == "=": names[p[1]] = (p[2], p[4], int(p[3])); continue      # = number kind width name
            if p[0] == "!": holes.append(l[2:].strip()); continue
            if p[0] == "end": ended = True; continue
            if p[0] == "@":
                if not told:
                    if len(set(names.values())) != len(names): raise Cut(f"NOT COMPARABLE: {path} has the same signal twice")
                    yield set(names.values()), holes; told = True
                if tick is not None: yield tick, new
                tick, new = int(p[1]), {}
            else:
                value = int(p[1], 16)
                if value >> names[p[0]][2]: raise Cut(f"NOT COMPARABLE: {path}, tick {tick}: {p[1]} does not fit in {names[p[0]][1]}")
                new[names[p[0]]] = value
        if tick is None or not ended: raise Cut(f"NOT COMPARABLE: {path} is cut, it has no end")
        yield tick, new


def compare(one, two):
    """0: equal, 1: different, 2: not the same test, 3: equal, but some signals are only on one side: they are all named, and somebody has to look at them"""
    a, b = samples(one), samples(two); (left, holes), (right, more) = next(a), next(b); both = left & right; ticks = 0; now = [{}, {}]; partial = False
    for side, only, hole in ((one, left - right, holes), (two, right - left, more)):
        for x in sorted(only): print(f"only in {side}: {x[0]} {x[1]} [{x[2]}]"); partial = True
        for x in hole: print(f"not in {side}, by its own word: {x}"); partial = True
    if {x for x in left | right if x[0] == "in"} - both: print("NOT COMPARABLE: the inputs are not the same signals"); return 2
    if not any(x[0] != "in" for x in both): print("NOT COMPARABLE: no output and no register in common"); return 2
    count = {k: (sum(x[0] == k for x in both), sum(x[0] == k for x in left | right)) for k in ("in", "out", "reg", "mem")}
    for x, y in itertools.zip_longest(a, b):
        if x is None or y is None or x[0] != y[0]: print(f"NOT COMPARABLE: after {ticks} equal samples one trace is at tick {x and x[0]}, the other at {y and y[0]}"); return 2
        now[0].update(x[1]); now[1].update(y[1])
        bad = sorted(s for s in both & (x[1].keys() | y[1].keys()) if now[0].get(s) != now[1].get(s))
        if bad:
            what = "NOT COMPARABLE: different inputs" if bad[0][0] == "in" else "DIFFERENT"
            print(f"{what} at tick {x[0]}, after {ticks} equal samples: {len(bad)} signals"); shown = lambda v: "no value" if v is None else f"{v:x}"
            for s in bad: print(f"  {s[0]} {s[1]} [{s[2]}]: {shown(now[0].get(s))} / {shown(now[1].get(s))}")
            return 2 if bad[0][0] == "in" else 1
        ticks += 1
    print(f"{'EQUAL ONLY IN PART' if partial else 'EQUAL'}: {ticks} samples, up to tick {x[0]}; " + ", ".join(f"{count[k][0]} of {count[k][1]} {n}" for k, n in (("out", "outputs"), ("reg", "registers"), ("mem", "memory words at the end"), ("in", "inputs"))))
    return 3 if partial else 0


def size(chip):
    c = CHIPS[chip]; d = os.path.join(WORK, chip + "-size"); subprocess.run(["rm", "-rf", d]); os.makedirs(d)
    files, folders, flags = sources(chip); limit = c.get("size_limit", 1500)
    try:
        # the files that Verilator really read, in its order
        with open(os.path.join(WORK, chip, "obj", "Vt__ver.d")) as f: deps = f.read().split(":", 1)[1].split()
        used = list(dict.fromkeys([*files, *(x for x in deps if x.startswith(SRC) and x.endswith((".v", ".sv")))]))
        names = sorted({"-DSYNTHESIS", *(x.replace("+define+", "-D") for x in flags if x.startswith(("+define+", "-D")))}); include = ["-I" + f for f in folders]
        # two generated chips run their own program and have no outputs that show it: without this mark Yosys would remove all their logic
        keep = f"hierarchy -top {c['top']}; select {c['top']}/t:*; setattr -set keep 1; select -clear; " if c.get("no_outputs") else ""
        how = "yosys"
        try: row = cells.measure(f"read_verilog -sv {' '.join([*names, *include, *used])}; " + keep, c["top"], d, limit)
        except cells.Failed as first:
            if "over " in str(first): raise
            how = "sv2v, then yosys"
            cells.convert(cells.reached(used, c["top"]), names, include, d, limit, c)
            row = cells.measure(f"read_verilog -sv {d}/all.v; " + keep, c["top"], d, limit)
        return [chip, *row, how, ""]
    except (Failed, cells.Failed) as e: return [chip, "", "", "", "", "", str(e).replace("\t", " ").replace(SRC, "")]
    except (OSError, IndexError, subprocess.TimeoutExpired) as e: return [chip, "", "", "", "", "", repr(e)[:200].replace(SRC, "")]


def main():
    if sys.argv[1] == "trace": return trace(*sys.argv[2:])
    if sys.argv[1] == "compare":
        try: sys.exit(compare(*sys.argv[2:]))
        except Cut as e: print(e); sys.exit(2)
    what, names = sys.argv[1], sys.argv[2:] or list(CHIPS)
    head = {"run": ["chip", "state", "register_bits", "moved_percent_seeds_1_2_3", "memory_bits", "memory_words_not_zero_percent", "ticks", "digests_or_error"], "size": ["chip", "cells", "group", "logic_cells", "memory_bits", "reader", "error"]}[what]
    os.makedirs(HERE + "/results", exist_ok=True); path = f"{HERE}/results/{what}.tsv"; old = {}
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "2"))) as pool:
        for row in pool.map({"run": run, "size": size}[what], names):
            print("\t".join(map(str, row)), flush=True); old[row[0]] = list(map(str, row))
    if os.path.exists(path):
        with open(path) as f:
            for l in f.read().split("\n")[1:]:
                if l: old.setdefault(l.split("\t")[0], l.split("\t"))
    with open(path, "w") as f: f.write("\t".join(head) + "\n" + "".join("\t".join(old[c]) + "\n" for c in CHIPS if c in old))


main()
