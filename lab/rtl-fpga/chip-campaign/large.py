#!/usr/bin/env python3
"""Measures the public designs that should be large, with the same rule as the 25 (cells.py). Usage: python3 large.py [NAME ...]; writes results/large.tsv
Each design: address, commit, top, then roots (folders whose .v and .sv are read), or list (a script that prints the files), first (files read before the
others), skip (names left out: other targets, test benches, second copies of memories), include, define, and prepare (commands run inside the repository)."""
import concurrent.futures
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cells  # noqa: E402

ROOT = os.environ.get("CHIPS", "/home/claude/chips"); BIG = ROOT + "/big"
WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work") + "/large"
SV2V = os.environ.get("SV2V", ROOT + "/tools/sv2v-Linux/sv2v")
BENDER = os.environ.get("BENDER", ROOT + "/tools/bender/bender")
VEER = "RV_ROOT=$PWD perl configs/{0}.config -target=default -snapshot=campaign"

LARGE = {
    "openc910": dict(url="https://github.com/XUANTIE-RV/openc910", folder="openc910", top="openC910", head=["C910_RTL_FACTORY/gen_rtl/cpu/rtl/cpu_cfig.h", "C910_RTL_FACTORY/gen_rtl/mmu/rtl/sysmap.h"], roots=["C910_RTL_FACTORY/gen_rtl"]),
    "openc906": dict(url="https://github.com/XUANTIE-RV/openc906", folder="openc906", top="openC906", head=["C906_RTL_FACTORY/gen_rtl/" + x for x in ("cpu/rtl/cpu_cfig.h", "dtu/rtl/aq_dtu_cfig.h", "idu/rtl/aq_idu_cfig.h", "lsu/rtl/aq_lsu_cfig.h", "mmu/rtl/sysmap.h", "tdt/rtl/top/tdt_define.h", "tdt/rtl/top/tdt_dmi_define.h")], roots=["C906_RTL_FACTORY/gen_rtl"]),
    "opene902": dict(url="https://github.com/XUANTIE-RV/opene902", folder="opene902", top="openE902", head=["E902_RTL_FACTORY/gen_rtl/cpu/rtl/cpu_cfig.h"], roots=["E902_RTL_FACTORY/gen_rtl"]),
    "nyuzi": dict(url="https://github.com/jbush001/NyuziProcessor", folder="NyuziProcessor", top="nyuzi_top", define=["TOP_NYUZI"], first=[HERE + "/large_tops.sv"], roots=["hardware/core"], include=["hardware/core"]),
    "veer-eh1": dict(url="https://github.com/chipsalliance/Cores-VeeR-EH1", folder="Cores-VeeR-EH1", top="veer_wrapper", roots=["design"], prepare=VEER.format("veer"),
                     include=["design/include", "design/lib", "design/dmi", "snapshots/campaign"], head=["snapshots/campaign/common_defines.vh"]),
    "veer-eh2": dict(url="https://github.com/chipsalliance/Cores-VeeR-EH2", folder="Cores-VeeR-EH2", top="eh2_veer_wrapper", roots=["design"], prepare=VEER.format("veer"),
                     include=["design/include", "design/lib", "design/dmi", "snapshots/campaign"], head=["snapshots/campaign/common_defines.vh"]),
    "ara": dict(url="https://github.com/pulp-platform/ara", folder="ara", top="ara_soc", patch=[("typedef logic [LOG2_MAX_SEW_BYTE:0] max_sew_byte_t;", ""), ("max_sew_byte_t'(", "4'(")], prepare="BENDER checkout", list="BENDER script flist-plus -t rtl -t cv64a6_imafdcv_sv39 "
                "-t tech_cells_generic_include_tc_sram -t tech_cells_generic_include_tc_clk -t exclude_first_pass_decoder -t synthesis -t verilator -t tech_cells_generic_exclude_deprecated "
                "--define NR_LANES=4 --define VLEN=4096 --define ARIANE_ACCELERATOR_PORT=1 --define COMMON_CELLS_ASSERTS_OFF"),
    "redmule": dict(url="https://github.com/pulp-platform/redmule", folder="redmule", top="redmule_mm_wrap", prepare="BENDER checkout", list="BENDER script flist-plus -t rtl -t synthesis --define COMMON_CELLS_ASSERTS_OFF"),
    "pulpissimo": dict(url="https://github.com/pulp-platform/pulpissimo", folder="pulpissimo", top="pulpissimo", prepare="BENDER checkout", list="BENDER script flist-plus -t rtl -t synthesis --define COMMON_CELLS_ASSERTS_OFF"),
    "cva6": dict(url="https://github.com/openhwgroup/cva6", folder="cva6", top="cva6", include=["core/cache_subsystem/hpdcache/rtl/include"], prepare="git submodule update -q --init --recursive --depth 1 core/cvfpu core/cache_subsystem/hpdcache",
                 list="sed 's/${TARGET_CFG}/cv64a6_openpiton/;s#${HPDCACHE_DIR}#${CVA6_REPO_DIR}/core/cache_subsystem/hpdcache#' core/cache_subsystem/hpdcache/rtl/hpdcache.Flist core/Flist.cva6"),
}


def sources(c, repo):
    """files, folders of includes and macros"""
    include = [os.path.join(repo, x) for x in c.get("include", [])]; define = list(c.get("define", []))
    first = [os.path.join(repo, x) for x in c.get("head", []) + c.get("first", [])]; skip = re.compile(c.get("skip", r"(?!)")); found, seen, folders = [], set(), set()
    if "list" in c:
        text = subprocess.run(c["list"].replace("BENDER", BENDER), shell=True, cwd=repo, capture_output=True, text=True, check=True).stdout
        for x in text.split("\n"):
            x = x.split("//")[0].strip().replace("${CVA6_REPO_DIR}", repo)
            if x.startswith("+incdir+"): include.append(x[8:])
            elif x.startswith("+define+"): define.append(x[8:])
            elif x.endswith((".v", ".sv", ".svh")) and not skip.search(x): found.append(os.path.join(repo, x))
        files = list(dict.fromkeys([*first, *found]))
    else:
        for r in c["roots"]:
            for place, _, names in sorted(os.walk(os.path.join(repo, r))):
                if any(n.endswith((".vh", ".svh", ".h", ".v", ".sv")) for n in names): folders.add(place)
                found += [os.path.join(place, n) for n in sorted(names) if n.endswith((".v", ".sv")) and not skip.search(os.path.join(place, n))]
        rows = []
        for p in found:
            if p in first: continue
            with open(p, errors="replace") as f: text = f.read()
            here = set(re.findall(r"^\s*(?:module|package|interface)\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M))
            if not here or here & seen: continue
            seen |= here; rows.append((0 if re.search(r"^\s*package\s", text, re.M) else 1, p))
        files = [*first, *(p for _, p in sorted(rows, key=lambda x: x[0]))] if not first or not first[0].startswith(HERE) else [*(p for _, p in sorted(rows, key=lambda x: x[0])), *first]
    return files, list(dict.fromkeys([*include, *sorted(folders)])), define


def reached(files, top):
    """the files that the top needs, in their order: a repository carries many blocks that this chip does not use"""
    words, owner = {}, {}
    for p in files:
        with open(p, errors="replace") as f: text = re.sub(r"//[^\n]*|/\*.*?\*/", "", f.read(), flags=re.S)
        words[p] = set(re.findall(r"[A-Za-z_]\w*", text))
        for m in re.findall(r"^\s*(?:module|package|interface)\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M): owner.setdefault(m, p)
    if top not in owner: raise cells.Failed(f"no module {top}")
    keep, todo = set(), [owner[top]]
    while todo:
        p = todo.pop()
        if p in keep: continue
        keep.add(p); todo += [owner[w] for w in words[p] if w in owner and owner[w] not in keep]
    return [p for p in files if p in keep]


def measure(name):
    c = LARGE[name]; repo = os.path.join(BIG, c["folder"]); d = f"{WORK}/{name}"; os.makedirs(d, exist_ok=True); limit = c.get("limit", 3000)
    commit = subprocess.run(["git", "-C", repo, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip(); files = []
    try:
        if "prepare" in c:
            r = subprocess.run(c["prepare"].replace("BENDER", BENDER), shell=True, cwd=repo, capture_output=True, text=True)
            if r.returncode: raise cells.Failed("prepare: " + (r.stderr or r.stdout)[-200:])
        files, folders, define = sources(c, repo)
        if "head" not in c: files = reached(files, c["top"])
        names = ["-DSYNTHESIS", *("-D" + x for x in define)]; include = ["-I" + x for x in folders]; how = "yosys"
        if any(x.endswith(".sv") for x in files):
            how = "sv2v, then yosys"; plain = []
            for n, p in enumerate(files):      # what the authors put between translate_off and translate_on is not for synthesis
                with open(p, errors="replace") as f: text = f.read()
                patch = [x for x in c.get("patch", []) if x[0] in text]
                if patch or "translate_off" in text or "static logic" in text:
                    for a, b in patch: text = text.replace(a, b)
                    text = text.replace("static logic", "automatic logic")      # inside an always_comb it is written before it is read
                    p = f"{d}/{n}_{os.path.basename(p)}"; cut = re.sub(r"//[ \t]*(\w+[ \t]+)?translate_off\b.*?//[ \t]*(\w+[ \t]+)?translate_on\b[^\n]*", "", text, flags=re.S)
                    with open(p, "w") as f: f.write(cut)
                plain.append(p)
            r = subprocess.run([SV2V, *names, *include, *plain], capture_output=True, text=True, timeout=limit)
            if r.returncode: raise cells.Failed("sv2v: " + " ".join(x for x in r.stderr.split("\n") if "Warning" not in x)[:250])
            text = re.sub(r"^\s*export \"DPI-C\".*|\$finish(\(\d\))?;", ";", r.stdout, flags=re.M)      # simulation only
            text = re.sub(r"\$(test|value)\$plusargs\([^()]*\)", "1'b0", text); text = re.sub(r"\$u?random\b(\([^()]*\))?", "32'd0", text)
            # a function of a package that sv2v writes as if it were inside another block; the block that calls it has the same one
            text = re.sub(r"\b\w+(?:\[[^\]\s]*\])?(?:\.\w+(?:\[[^\]\s]*\])?)*\.(\w*(?:idx_width|MinBitWidth))\(", r"\1(", text)
            # a bit reversal of a constant, the only {<<} left by sv2v that Yosys does not read, as a function
            text = re.sub(r"localparam \[(.+?):0\] (\w+) = \{<< 1\{(.+?)\}\};", r"function automatic [\1:0] reversed_\2; input [\1:0] x; integer i; for (i = 0; i <= \1; i = i + 1) reversed_\2[i] = x[(\1) - i]; endfunction\n\tlocalparam [\1:0] \2 = reversed_\2(\3);", text)
            with open(d + "/all.v", "w") as f: f.write(c["after_sv2v"](text) if "after_sv2v" in c else text)
            read = f"read_verilog -sv -defer {d}/all.v; "
        elif "head" in c:      # Yosys forgets the macros at the end of each file: one file, with the headers first
            with open(d + "/all.v", "w") as f:
                for p in files:
                    with open(p, errors="replace") as g: f.write(g.read() + "\n")
            read = f"read_verilog -sv -defer {' '.join([*names, *include])} {d}/all.v; "
        else: read = f"read_verilog -sv -defer {' '.join([*names, *include, *files])}; "
        row = cells.measure(read, c["top"], d, limit)
        return [name, c["url"], commit, c["top"], row[1], row[0], row[2], row[3], f"{len(files)} files, {how}", ""]
    except (cells.Failed, OSError, subprocess.SubprocessError) as e:
        return [name, c["url"], commit, c["top"], "not measured", "", "", "", f"{len(files)} files", str(e)[:260].replace("\t", " ").replace("\n", " ").replace(BIG, "").replace(WORK, "")]


def main():
    names = sys.argv[1:] or list(LARGE); path = HERE + "/results/large.tsv"; os.makedirs(HERE + "/results", exist_ok=True); rows = {}
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "1"))) as pool:
        for row in pool.map(measure, names): rows[row[0]] = list(map(str, row)); print("\t".join(rows[row[0]]), flush=True)
    if os.path.exists(path):
        with open(path) as f:
            for l in f.read().split("\n")[1:]:
                if l: rows.setdefault(l.split("\t")[0], l.split("\t"))
    with open(path, "w") as f: f.write("name\tproject\tcommit\ttop\tgroup\tcells\tlogic_cells\tmemory_bits\tfiles\terror\n" + "".join("\t".join(rows[n]) + "\n" for n in LARGE if n in rows))


if __name__ == "__main__": main()
