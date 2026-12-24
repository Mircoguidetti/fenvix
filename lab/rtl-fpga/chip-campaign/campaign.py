#!/usr/bin/env python3
"""Builds, runs and measures the chips of chips.py with the rules of RULES.md, in Verilator and Yosys only.

  python3 campaign.py run  [CHIP ...]     build and run: seeds 1, 2, 3 and seed 1 again; writes results/run.tsv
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
from chips import CHIPS  # noqa: E402

SRC = os.environ.get("CHIPS", "/home/claude/chips")
WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work")
YOSYS = [os.environ.get("YOSYS_PYTHON", "/home/claude/yosys-env/bin/python"), os.path.join(HERE, "yosys.py")]
SV2V = os.environ.get("SV2V", SRC + "/tools/sv2v-Linux/sv2v")
TICKS = 4000


class Failed(Exception):
    pass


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


def registers(tree, out):
    """module and name of every variable written on a clock edge, from the tree of Verilator"""
    with open(tree) as f: data = json.load(f)
    found, var = set(), {}

    def targets(n):
        """variables written by the left side of an assignment; an index only reads"""
        if isinstance(n, list):
            for x in n: yield from targets(x)
            return
        if n.get("type") == "VARREF": yield n
        for k, v in n.items():
            if k in ("bitp", "lsbp") or not isinstance(v, list): continue
            yield from targets(v)

    def variables(n):
        if isinstance(n, list):
            for x in n: variables(x)
            return
        if n.get("type") == "VAR": var[n["addr"]] = n["name"]
        for v in n.values():
            if isinstance(v, list): variables(v)

    def walk(n, module, edge):
        if isinstance(n, list):
            for x in n: walk(x, module, edge)
            return
        kind = n.get("type")
        if kind in ("MODULE", "IFACE", "PACKAGE"): module = n.get("origName", n["name"])
        if kind == "ALWAYS": edge = any(s.get("edgeType") in ("POS", "NEG", "BOTH") for s in senses(n.get("sentreep", n.get("sensesp", []))))
        if kind == "ASSIGNDLY" or kind == "ASSIGN" and edge:
            for r in targets(n["lhsp"]): 
                name = var.get(r.get("varp"), r["name"]).split("__DOT__")[-1]
                # firtool names _GEN the automatic variables inside its clocked blocks: they hold nothing from one cycle to the next
                if kind == "ASSIGNDLY" or not re.fullmatch(r"_GEN(_\d+)?", name): found.add((module, name))
        for v in n.values():
            if isinstance(v, list): walk(v, module, edge)

    def senses(n):
        if isinstance(n, list):
            for x in n: yield from senses(x)
            return
        if n.get("type") == "SENITEM": yield n
        for v in n.values():
            if isinstance(v, list): yield from senses(v)
    variables(data["modulesp"]); walk(data["modulesp"], "", False)
    with open(out, "w") as f: f.write("".join(f"{m} {v}\n" for m, v in sorted(found)))
    return len(found)


def ports(header, chip):
    """ports.inc: how every input is driven at each tick, and the digest of the outputs"""
    c = CHIPS[chip]; clocks, drive, watch, used, listed = [], [], [], set(), []
    with open(header) as f: text = f.read()
    for way, wide, name, msb, lsb, dims in re.findall(r"VL_(IN|OUT|INOUT)(\d*|W)\(\(?&(\w+)\)?((?:,|\[).*?)(),?\s*(\d*)\);", text):
        array = [int(x) for x in re.findall(r"\[(\d+)\]", msb)]
        numbers = [int(x) for x in re.findall(r"-?\d+", re.sub(r"\[\d+\]", "", msb) + "," + dims)]
        width = numbers[0] - numbers[1] + 1; words = (width + 31) // 32
        listed.append((way, name, width))
        places = [name] if not array else [f"{name}[{i}]" for i in range(array[0])]
        for q in places:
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
    return c.get("before", "") + "\nstatic void drive(Vt* t, int tick, int seed, bool reset) {\n  " + "\n  ".join([*clocks, "if (tick % 2) return;  // the main clock rises on odd ticks: the inputs change only while it is low", *drive]) + "\n" + c.get("code", "") + "\n}\nstatic void watch(Vt* t, int tick) {\n  " + "\n  ".join(watch) + "\n" + ("  if (tick % 2) return;\n" + c["after"] if "after" in c else "") + "\n}\n", listed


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
        with open(d + "/registers.txt") as f, open(shown[0], "w") as g: g.write("`verilator_config\n" + "".join('public_flat_rd -module "{}" -var "{}"\n'.format(*l.split()) for l in f))
    call([*common, *shown, "--cc", "--vpi", "--Mdir", d + "/obj", "--output-split", "20000"], d + "/verilate.log", limit)
    inc, listed = ports(d + "/obj/Vt.h", chip)
    with open(d + "/obj/ports.inc", "w") as f: f.write(inc)
    root = subprocess.run(["verilator", "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip()
    call(["make", "-j2", "-C", d + "/obj", "-f", "Vt.mk", "libVt.a", "libverilated.a", "OPT_FAST=-O1", "OPT_SLOW=-O0"], d + "/make.log", limit)
    call(["g++", "-std=c++20", "-O1", "-Iobj", "-I" + WORK, "-I" + HERE, f"-I{root}/include", f"-I{root}/include/vltstd", HERE + "/harness.cpp", "obj/libVt.a", "obj/libverilated.a", "-pthread", "-latomic", "-o", "chip"], d + "/link.log", limit, cwd=d)


def run(chip):
    try:
        build(chip); c = CHIPS[chip]; out = []
        for seed in (1, 2, 3, 1):
            r = subprocess.run([os.path.join(WORK, chip, "chip"), str(seed), str(c.get("ticks", TICKS)), "registers.txt", str(c.get("sample", 1)), str(c.get("reset_every", 400))], cwd=os.path.join(WORK, chip), capture_output=True, text=True, timeout=c.get("limit", 900))
            if r.returncode or not r.stdout.strip(): raise Failed(f"seed {seed}: exit {r.returncode} {r.stderr[-150:]!r}")
            out.append(json.loads(r.stdout.strip().split("\n")[-1]))
            with open(os.path.join(WORK, chip, f"still{seed}.txt"), "w") as f: f.write(r.stderr)
        dead = sum(c.get("constant", {}).values())
        share = [round(100 * x["moved"] / (x["bits"] - dead)) if x["bits"] > dead else 0 for x in out[:3]]
        stable = out[0]["digest"] == out[3]["digest"]
        state = "unstable" if not stable else "ready" if min(share) >= 50 else "moves too little"
        return [chip, state, out[0]["bits"] - dead, "/".join(map(str, share)), out[0]["memory_bits"], out[0]["ticks"], " ".join(x["digest"] for x in out[:3])]
    except Failed as e: return [chip, "does not build", "", "", "", "", str(e).replace("\t", " ").replace(SRC, "")]
    except subprocess.TimeoutExpired: return [chip, "too slow", "", "", "", "", ""]


def size(chip):
    c = CHIPS[chip]; d = os.path.join(WORK, chip + "-size"); subprocess.run(["rm", "-rf", d]); os.makedirs(d)
    files, folders, flags = sources(chip); limit = c.get("size_limit", 1500)
    defines = [x for x in flags if x.startswith(("+define+", "-D"))]
    try:
        # the files that Verilator really read, in its order
        deps = open(os.path.join(WORK, chip, "obj", "Vt__ver.d")).read().split(":", 1)[1].split()
        used = list(dict.fromkeys([*files, *(x for x in deps if x.startswith(SRC) and x.endswith((".v", ".sv")))]))
        include = [x for f in folders for x in ("-I" + f,)]; names = sorted({"-DSYNTHESIS", *(x.replace("+define+", "-D") for x in defines)})
        how = "yosys"
        plain = f"read_verilog -sv {' '.join(names)} {' '.join(include)} {' '.join(used)}; "
        rest = f"synth -top {c['top']}; tee -o {d}/stat.txt stat"
        try: call([*YOSYS, "-p", plain + rest], d + "/yosys.log", limit)
        except Failed as first:
            if "over " in str(first): raise
            how = "sv2v"
            r = subprocess.run([SV2V, *names, *include, *used], capture_output=True, text=True, timeout=limit)
            if r.returncode: raise Failed(f"yosys: {first} | sv2v: {r.stderr[:200]}")
            with open(d + "/all.v", "w") as f: f.write(re.sub(r"^\s*export \"DPI-C\".*|\$finish;", ";", r.stdout, flags=re.M))      # simulation only
            call([*YOSYS, "-p", f"read_verilog -sv {d}/all.v; " + rest], d + "/yosys2.log", limit)
        text = open(d + "/stat.txt").read(); cells = int(re.findall(r"^\s+(\d+) cells\s*$|Number of cells:\s+(\d+)", text, re.M)[-1][0] or re.findall(r"Number of cells:\s+(\d+)", text)[-1])
        return [chip, cells, "small" if cells < 10000 else "medium" if cells <= 150000 else "large", how, ""]
    except Failed as e: return [chip, "", "", "", str(e).replace("\t", " ").replace(SRC, "")]
    except (OSError, IndexError, subprocess.TimeoutExpired) as e: return [chip, "", "", "", repr(e)[:200].replace(SRC, "")]


def main():
    what, names = sys.argv[1], sys.argv[2:] or list(CHIPS)
    head = {"run": ["chip", "state", "register_bits", "moved_percent_seeds_1_2_3", "memory_bits", "ticks", "digests_or_error"], "size": ["chip", "cells", "group", "reader", "error"]}[what]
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
