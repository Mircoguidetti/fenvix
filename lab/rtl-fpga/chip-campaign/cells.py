"""Size of a design with Yosys 0.60: the rule is `synth -top TOP; stat`, cells of the whole hierarchy.

`synth` turns every bit of a writable memory into one flip-flop, so a chip with 1 MB of cache needs hours and tens of GB. So first the same steps are run
without that conversion: they give the logic cells and the bits of writable memory. When their sum is above twice the large threshold the chip is large in any
case and the full run is skipped; the number is then marked with ~ (logic cells plus memory bits).
"large by memory" is a chip above the large threshold whose logic alone is not: it is counted neither among the medium nor among the large ones."""
import os
import re
import resource
import shutil
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
YOSYS = [os.environ["YOSYS"]] if "YOSYS" in os.environ else [os.environ.get("YOSYS_PYTHON", "/home/claude/yosys-env/bin/python"), os.path.join(HERE, "yosys.py")]      # native build, or the wasm one
SV2V = os.environ.get("SV2V", "/home/claude/chips/tools/sv2v-Linux/sv2v")
MEMORY = int(float(os.environ.get("YOSYS_GB", "10")) * 2 ** 30)      # a design that needs more fails alone, without taking the machine down
SMALL, MEDIUM = 10000, 150000
LOGIC = "synth {top} -run begin:fine; opt -fast -full; memory_map -rom-only; opt -full; techmap; opt -fast; abc -fast; opt -fast; memory_unpack; tee -o {d}/logic.txt stat"


class Failed(Exception):
    pass


def group(cells, logic):
    return "small" if cells < SMALL else "medium" if cells <= MEDIUM else "large" if logic > MEDIUM else "large by memory"


def run(script, log, limit):
    with open(log + ".ys", "w") as f: f.write(script + "\n")
    with open(log, "w") as f:
        try: code = subprocess.run([*YOSYS, "-s", log + ".ys"], stdout=f, stderr=subprocess.STDOUT, timeout=limit, preexec_fn=lambda: resource.setrlimit(resource.RLIMIT_AS, (MEMORY, MEMORY))).returncode
        except subprocess.TimeoutExpired: raise Failed(f"over {limit} s")
    if code:
        with open(log, errors="replace") as f: lines = [x for x in f.read().split("\n") if x]
        raise Failed((next((x for x in lines if "ERROR" in x or "trap:" in x), lines[-1] if lines else "") + f" (exit {code})")[:220])


def reason(log):
    """first error of slang in a log of Yosys, which itself only says that the compilation failed"""
    try:
        with open(log, errors="replace") as f: return next((re.sub(r"^.*/", "", l.strip()) for l in f if re.search(r"\berror: ", l)), "")[:150]
    except OSError: return ""


def last(path, what):
    """the number of the whole hierarchy: the last block that stat prints, where a dash is zero. From ten million on stat prints 1.19E+07, three digits only"""
    with open(path) as f: found = re.findall(r"^\s+(\d+(?:\.\d+)?(?:E\+\d+)?|-) " + what + r"\s*$", f.read(), re.M)
    return int(float(found[-1])) if found and found[-1] != "-" else 0


def reached(files, top):
    """the files that the top needs, in their order: a repository carries many blocks that this chip does not use"""
    words, owner = {}, {}
    for p in files:
        with open(p, errors="replace") as f: text = re.sub(r"//[^\n]*|/\*.*?\*/", "", f.read(), flags=re.S)
        words[p] = set(re.findall(r"[A-Za-z_]\w*", text))
        for m in re.findall(r"^\s*(?:module|package|interface|(?:virtual\s+)?class)\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M): owner.setdefault(m, p)
    if top not in owner: raise Failed(f"no module {top}")
    keep, todo = set(), [owner[top]]
    while todo:
        p = todo.pop()
        if p in keep: continue
        keep.add(p); todo += [owner[w] for w in words[p] if w in owner and owner[w] not in keep]
    return [p for p in files if p in keep]


def convert(files, names, include, d, limit, c):
    """SystemVerilog to d/all.v with sv2v, without what is only for simulation. c: patch (texts to replace in the sources), patch_include and after_sv2v of a design"""
    plain = []
    for name, a, b in c.get("patch_include", []):      # a copy of the whole folder, because a header first looks for the others beside itself
        folder = next(x[2:] for x in include if os.path.exists(os.path.join(x[2:], name))); copy = os.path.join(d, "include"); shutil.copytree(folder, copy, dirs_exist_ok=True)
        with open(os.path.join(copy, name), errors="replace") as f: text = f.read()
        with open(os.path.join(copy, name), "w") as f: f.write(text.replace(a, b))
        include = ["-I" + copy, *include]; files = [os.path.join(copy, os.path.basename(p)) if os.path.dirname(p) == os.path.normpath(folder) else p for p in files]
    for n, p in enumerate(files):
        with open(p, errors="replace") as f: text = f.read()
        patch = [x for x in c.get("patch", []) if x[0] in text]
        if patch or "translate_off" in text or "static logic" in text or "endproperty" in text:
            for a, b in patch: text = text.replace(a, b)
            text = text.replace("static logic", "automatic logic")      # inside an always_comb it is written before it is read
            text = re.sub(r"//[ \t]*(\w+[ \t]+)?translate_off\b.*?//[ \t]*(\w+[ \t]+)?translate_on\b[^\n]*", "", text, flags=re.S)      # for the authors it is not hardware
            text = re.sub(r"^[ \t]*property\s.*?endproperty\b[^\n]*", "", text, flags=re.S | re.M)
            text = re.sub(r"^[ \t]*(\w+[ \t]*:[ \t]*)?(assert|assume|cover)[ \t]+property[ \t]*\(\w+\)\s*(else\s+begin\b.*?\bend\b|[^;]*;)", "", text, flags=re.S | re.M)
            p = f"{d}/{n}_{os.path.basename(p)}"
            with open(p, "w") as f: f.write(text)
        plain.append(p)
    try: r = subprocess.run([SV2V, *names, *include, *plain], capture_output=True, text=True, timeout=limit)
    except subprocess.TimeoutExpired: raise Failed(f"sv2v: over {limit} s")
    if r.returncode: raise Failed("sv2v: " + " ".join(x for x in r.stderr.split("\n") if "Warning" not in x)[:250])
    text = re.sub(r"^\s*export \"DPI-C\".*|\$finish(\(\d\))?;", ";", r.stdout, flags=re.M)
    text = re.sub(r"\$(test|value)\$plusargs\([^()]*\)", "1'b0", text); text = re.sub(r"\$u?random\b(\([^()]*\))?", "32'd0", text)
    # a function of a package that sv2v writes as if it were inside another block; the block that calls it has the same one
    text = re.sub(r"\b\w+(?:\[[^\[\]\s]*\])?(?:\.\w+(?:\[[^\[\]\s]*\])?)*\.(\w*_pkg_\w+)\(", r"\1(", text)
    # a bit reversal of a constant, the only {<<} left by sv2v that Yosys does not read, as a function
    text = re.sub(r"localparam \[(.+?):0\] (\w+) = \{<< 1\{(.+?)\}\};", r"function automatic [\1:0] reversed_\2; input [\1:0] x; integer i; for (i = 0; i <= \1; i = i + 1) reversed_\2[i] = x[(\1) - i]; endfunction\n\tlocalparam [\1:0] \2 = reversed_\2(\3);", text)
    with open(d + "/all.v", "w") as f: f.write(c["after_sv2v"](text) if "after_sv2v" in c else text)


def slang(files, names, include, top, d, c):
    """commands of the third reader, the slang plugin of OSS CAD Suite: it reads SystemVerilog that sv2v and Yosys do not. The memories stay memories, as with the
    others, and a missing module is an error, never an empty box. c: patch (texts to replace in the sources) and slang (more options) of a design"""
    ready = []
    for n, p in enumerate(files):
        with open(p, errors="replace") as f: text = f.read()
        patch = [x for x in c.get("patch", []) if x[0] in text]
        if patch:
            for a, b in patch: text = text.replace(a, b)
            p = f"{d}/{n}_{os.path.basename(p)}"
            with open(p, "w") as f: f.write(text)
        ready.append(p)
    flags = "--ignore-assertions --ignore-initial --ignore-timing --best-effort-hierarchy --compat-mode --compat vcs --unroll-limit 100000 --single-unit"
    return f"plugin -i slang; read_slang {flags} {c.get('slang', '')} --top {top} {' '.join([*names, *include, *ready])}; "


def measure(read, top, d, limit):
    """read: Yosys commands that read the sources; top: name, or None for -auto-top. Returns (cells as text, group, logic cells, memory bits)"""
    chosen = f"-top {top}" if top else "-auto-top"
    run(read + LOGIC.format(top=chosen, d=d), d + "/logic.log", limit)
    if not last(d + "/logic.txt", "cells"): raise Failed("the top has no cells: nothing of the design reaches its outputs")
    logic, bits = last(d + "/logic.txt", "cells"), last(d + "/logic.txt", "memory bits")
    if logic + bits > 2 * MEDIUM: return f"~{logic + bits}", group(logic + bits, logic), logic, bits
    run(read + f"synth {chosen}; tee -o {d}/stat.txt stat", d + "/full.log", limit)
    cells = last(d + "/stat.txt", "cells")
    return str(cells), group(cells, logic), logic, bits
