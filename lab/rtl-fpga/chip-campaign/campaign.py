#!/usr/bin/env python3
"""Builds, runs and measures the chips of chips.py with the rules of RULES.md, in Verilator and Yosys only.

  python3 campaign.py run  [CHIP ...]     build and run: seeds 1, 2, 3 and seed 1 again; writes results/run.tsv (SEEDS=4 runs them together)
  python3 campaign.py trace CHIP SEED FILE [LAST]   one run of a built chip, with the value of every input, output, register and (at the end) memory word; LAST: stop at that tick
  python3 campaign.py compare FILE FILE   two traces of the same run, one of them from another simulator: the first tick where they differ, and which signals
  python3 campaign.py size [CHIP ...]     cells with Yosys 0.60; writes results/size.tsv
The tools come from lab/rtl-fpga/installa.sh (source /home/claude/strumenti/ambiente.sh first)."""
import concurrent.futures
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
    subprocess.run([d + "/chip", seed, str(int(last) + 1) if last else str(c.get("ticks", TICKS)), "registers.txt", str(c.get("sample", 1)), str(c.get("reset_every", 400))], cwd=d, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env={**os.environ, "TRACE": os.path.abspath(path)})


def samples(path):
    """reads a trace (format in harness.cpp). Yields its head, then (tick, {signal: value}). Anything that is not exactly the format is refused"""
    head = {"signals": {}, "holes": [], "sample": None}; names, tick, new, ended = {}, None, {}, False; line = 0
    try:
        with open(path) as f:
            for line, l in enumerate(f, 1):
                p = l.split()
                if ended: raise Cut("it goes on after its end")
                if not l.endswith("\n"): raise Cut("it is cut")
                if p[0] in ("=", "!", "sample") and tick is not None: raise Cut("a line of the head after the first tick")
                if p[0] == "sample":
                    _, every, last = p
                    if head["sample"]: raise Cut("two lines `sample`")
                    head["sample"] = (int(every), int(last))
                elif p[0] == "!": head["holes"].append(l[2:].strip())
                elif p[0] == "=":
                    _, number, kind, width, name, mask = p; signal = (kind, name, int(width)); mask = int(mask, 16)
                    if number in names or signal in head["signals"] or kind not in ("in", "out", "reg", "mem") or mask >> int(width): raise Cut("a signal that is there twice or is not well written")
                    names[number] = signal; head["signals"][signal] = mask
                elif p[0] == "@":
                    if not head["sample"]: raise Cut("no line `sample`")
                    if len(p) != 2 or int(p[1]) > head["sample"][1]: raise Cut("a tick after the last one, or not well written")
                    if int(p[1]) != (0 if tick is None else tick + 1): raise Cut("a tick is missing")
                    yield head if tick is None else (tick, new)
                    tick, new = int(p[1]), {}
                elif l == "end\n": ended = True
                else:
                    number, value = p; signal = names[number]; value = int(value, 16)
                    if tick is None or value < 0 or value >> signal[2] or signal in new: raise Cut("a value too wide, twice, or before the first tick")
                    new[signal] = value
            if not ended or tick != head["sample"][1]: raise Cut("it is cut: it does not come to its last tick and to its end")
            yield tick, new
    except (ValueError, IndexError, KeyError, OSError, TypeError) as e: raise Cut(f"NOT COMPARABLE: {path}, line {line}: not a trace ({e!r})")
    except Cut as e: raise Cut(f"NOT COMPARABLE: {path}, line {line}: {e}")


def compare(one, two):
    """0: equal, 1: different, 2: not the same test, 3: equal, but some signals are only on one side: they are all named, and somebody has to look at them"""
    a, b = samples(one), samples(two); left, right = next(a), next(b); both = set(left["signals"]) & set(right["signals"]); every = set(left["signals"]) | set(right["signals"]); partial = False
    for side, mine, other in ((one, left, right), (two, right, left)):
        for x in sorted(set(mine["signals"]) - both): print(f"only in {side}: {x[0]} {x[1]} [{x[2]}]"); partial = True
        for x in mine["holes"]: print(f"not in {side}, by its own word: {x}"); partial = True
    if left["sample"] != right["sample"]: print(f"NOT COMPARABLE: samples and last tick {left['sample']} / {right['sample']}"); return 2
    if any(x[0] == "in" for x in every - both): print("NOT COMPARABLE: the inputs are not the same signals"); return 2
    if not any(x[0] != "in" for x in both): print("NOT COMPARABLE: no output and no register in common"); return 2
    # bits that are registers for one side only: compared are the ones of both, and it is said
    mask = {x: left["signals"][x] & right["signals"][x] for x in both}
    for x in sorted(both):
        if left["signals"][x] != right["signals"][x]: print(f"bits not compared, only one side has them: {x[0]} {x[1]} [{x[2]}] {left['signals'][x] ^ right['signals'][x]:x}"); partial = True
    step, last = left["sample"]; now = [{}, {}]; waiting = set(); looked = 0
    for x, y in zip(a, b, strict=True):      # both start at 0, miss no tick and end at the same one, or samples() refuses them
        tick = x[0]; now[0].update(x[1]); now[1].update(y[1]); waiting |= both & (x[1].keys() | y[1].keys())
        kinds = {"in", "out"} | ({"reg"} if tick % step == 0 or tick == last else set()) | ({"mem"} if tick == last else set())
        if tick == 0 or tick == last: due = {s for s in both if s[0] in kinds}      # also the signals that never had a value
        else: due = {s for s in waiting if s[0] in kinds}
        waiting -= due; looked += "reg" in kinds
        value = [{s: v[s] & mask[s] if s in v else None for s in due} for v in now]
        bad = sorted(s for s in due if value[0][s] is None or value[0][s] != value[1][s])
        if bad:
            what = "NOT COMPARABLE: different inputs" if bad[0][0] == "in" else "DIFFERENT"
            print(f"{what} at tick {tick}: {len(bad)} signals"); shown = lambda v: "no value" if v is None else f"{v:x}"
            for s in bad: print(f"  {s[0]} {s[1]} [{s[2]}]: {shown(value[0][s])} / {shown(value[1][s])}")
            return 2 if bad[0][0] == "in" else 1
    count = ", ".join(f"{sum(x[0] == k for x in both)} of {sum(x[0] == k for x in every)} {n}" for k, n in (("in", "inputs"), ("out", "outputs"), ("reg", "registers"), ("mem", "memory words at the end")))
    print(f"{'EQUAL ONLY IN PART' if partial else 'EQUAL'}: inputs and outputs at each of the {last + 1} ticks, registers at {looked} of them; {count}")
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
