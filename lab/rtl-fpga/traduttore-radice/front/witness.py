"""Where every model of Verilator has the same mistake (outcome "no witness" of check.py) our value is asked to Icarus: for a circuit of one module, with the variables in question brought out as outputs.

  ICARUS=FOLDER python3 -I witness.py FILE TOP CLOCKS|- NAME,NAME...        0: Icarus knows them, sees them change, and has the same values as ours, on them and on all the outputs"""
import os
import re
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import other_simulator  # noqa: E402
import tree  # noqa: E402


def shown(path, top, names, folder):
    """(a copy of the circuit where these are outputs too, their names there), or None if they are not plain variables of its only module"""
    with open(path) as h: text = h.read()
    os.mkdir(folder + "/v"); tree.verilator([path], top, folder + "/v"); t = tree.load(folder + "/v", ([path], top, ())); widths = {n: s.width for n, d in t.variables.values() if (s := t.shape(d["dtypep"]))}
    head = re.search(rf"\bmodule {top}\((.*?)\);", text, re.S); ports, wires, wanted = [], [], []
    if not head or len(re.findall(r"\bendmodule\b", text)) != 1: return None
    for k, n in enumerate(names):
        m = re.fullmatch(rf"(?:{top}\.)?(\w+)(\[\d+\])?", n); w = m and next((widths[x] for x in (f"{top}.{m[1]}", m[1]) if x in widths), None)
        if not w: return None
        ports.append(f", output [{w - 1}:0] fnx_w{k}"); wires.append(f"assign fnx_w{k} = {m[1]}{m[2] or ''};\n"); wanted.append(f"fnx_w{k}")
    text = text[:head.end(1)] + "".join(ports) + text[head.end(1):]; at = text.rindex("endmodule"); out = os.path.join(folder, "shown.sv")
    with open(out, "w") as h: h.write(text[:at] + "".join(wires) + text[at:])
    return out, wanted


def main(a):
    path, top, clocks, names = a; folder = tempfile.mkdtemp(prefix="witness_")
    try:
        found = shown(os.path.abspath(path), top, names.split(","), folder)
        if not found: print("not a circuit of one module with plain names"); return 1
        other_simulator.ready(); _, outcome, text = other_simulator.one((path, [found[0]], top, [], "" if clocks == "-" else clocks, []), found[1])
        print(outcome, "|", text); return int(outcome != "same")
    finally: shutil.rmtree(folder, ignore_errors=True)


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
