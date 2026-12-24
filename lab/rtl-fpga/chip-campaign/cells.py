"""Size of a design with Yosys 0.60: the rule is `synth -top TOP; stat`, cells of the whole hierarchy.

`synth` turns every bit of a writable memory into one flip-flop, so a chip with 1 MB of cache needs hours and tens of GB. So first the same steps are run
without that conversion: they give the logic cells and the bits of writable memory. When their sum is above twice the large threshold the chip is large in any
case and the full run is skipped; the number is then marked with ~ (logic cells plus memory bits).
"large by memory" is a chip above the large threshold whose logic alone is not: it is counted neither among the medium nor among the large ones."""
import os
import re
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
YOSYS = [os.environ["YOSYS"]] if "YOSYS" in os.environ else [os.environ.get("YOSYS_PYTHON", "/home/claude/yosys-env/bin/python"), os.path.join(HERE, "yosys.py")]      # native build, or the wasm one
SMALL, MEDIUM = 10000, 150000
LOGIC = "synth {top} -run begin:fine; opt -fast -full; memory_map -rom-only; opt -full; techmap; opt -fast; abc -fast; opt -fast; memory_unpack; tee -o {d}/logic.txt stat"


class Failed(Exception):
    pass


def group(cells, logic):
    return "small" if cells < SMALL else "medium" if cells <= MEDIUM else "large" if logic > MEDIUM else "large by memory"


def run(script, log, limit):
    with open(log + ".ys", "w") as f: f.write(script + "\n")
    with open(log, "w") as f:
        try: code = subprocess.run([*YOSYS, "-s", log + ".ys"], stdout=f, stderr=subprocess.STDOUT, timeout=limit).returncode
        except subprocess.TimeoutExpired: raise Failed(f"over {limit} s")
    if code:
        with open(log, errors="replace") as f: lines = [x for x in f.read().split("\n") if x]
        raise Failed((next((x for x in lines if "ERROR" in x or "trap:" in x), lines[-1] if lines else "") + f" (exit {code})")[:220])


def last(path, what):
    """the number of the whole hierarchy: the last block that stat prints"""
    with open(path) as f: found = re.findall(r"^\s+(\d+) " + what + r"\s*$", f.read(), re.M)
    return int(found[-1]) if found else 0


def measure(read, top, d, limit):
    """read: Yosys commands that read the sources; top: name, or None for -auto-top. Returns (cells as text, group, logic cells, memory bits)"""
    chosen = f"-top {top}" if top else "-auto-top"
    run(read + LOGIC.format(top=chosen, d=d), d + "/logic.log", limit)
    logic, bits = last(d + "/logic.txt", "cells"), last(d + "/logic.txt", "memory bits")
    if logic + bits > 2 * MEDIUM: return f"~{logic + bits}", group(logic + bits, logic), logic, bits
    run(read + f"synth {chosen}; tee -o {d}/stat.txt stat", d + "/full.log", limit)
    cells = last(d + "/stat.txt", "cells")
    return str(cells), group(cells, logic), logic, bits
