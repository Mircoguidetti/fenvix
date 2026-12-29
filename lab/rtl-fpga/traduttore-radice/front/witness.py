"""Where every model of Verilator has the same mistake (outcome "no witness" of check.py) our value is asked to someone else, for a circuit of one module, or with others in it (those of the file that are not in it are left out). The pieces of `{<<N{x}}`, that Icarus does not read and Verilator gets wrong when N
is wider than x, are written out one by one: Icarus runs that text, with the variables in question brought out as outputs; where it cannot, Verilator runs it, next to the translation of the text as it was, and then
the text as it was, in a program whose memory is all zeros. In these programs of Verilator the powers are cut at their width, and their base is brought to the width of the result.

  ICARUS=FOLDER python3 -I witness.py FILE TOP CLOCKS|- NAME,NAME...        0: it knows them, and has the same values as ours, on them; the others have a model of Verilator that agrees"""
import os
import re
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import check  # noqa: E402
import netlist  # noqa: E402
import other_simulator  # noqa: E402
import tree  # noqa: E402


# the powers of not more than 32 bits with an exponent of more than 32: the library of Verilator 5.054 gives back 64 bits (verilated_funcs.h), and those past the width go into what is made of them. With a sign it looks for a base of -1 with the bits of the result, but gets it with its own:
# it does not find it, and gives back 0 where the standard says 1 or -1 (table 11-4)
POWERS = """
#include "verilated.h"
#undef VL_POW_IIQ
#undef VL_POW_IIW
#undef VL_POWSS_IIQ
#undef VL_POWSS_IIW
#define VL_POW_IIQ(o, l, r, a, b) static_cast<IData>(VL_POW_QQQ(o, l, r, a, b) & VL_MASK_Q(o))
#define VL_POW_IIW(o, l, r, a, b) static_cast<IData>(VL_POW_QQW(o, l, r, a, b) & VL_MASK_Q(o))
#undef VL_POWSS_III
static inline QData fnx_base(int o, int l, QData a, bool x) { return (x ? VL_EXTENDS_QQ(64, l, a) : a) & VL_MASK_Q(o); }
#define VL_POWSS_III(o, l, r, a, b, x, y) (VL_POWSS_III)(o, l, r, static_cast<IData>(fnx_base(o, l, a, x)), b, x, y)
#define VL_POWSS_IIQ(o, l, r, a, b, x, y) static_cast<IData>(VL_POWSS_QQQ(o, l, r, fnx_base(o, l, a, x), b, x, y) & VL_MASK_Q(o))
#define VL_POWSS_IIW(o, l, r, a, b, x, y) static_cast<IData>(VL_POWSS_QQW(o, l, r, fnx_base(o, l, a, x), b, x, y) & VL_MASK_Q(o))
"""


def pieces(text, top, widths):
    """the text with the pieces of every `{<<N{name, ...}}` in the order that they take, the lowest first"""
    def written(m):
        names, n = re.split(r"\s*,\s*", m[2].strip()), int(m[1] or 1); sizes = [widths.get(x, widths.get(f"{top}.{x}")) for x in names]
        if None in sizes: return m[0]
        whole, at = [], sum(sizes)   # (name, first bit in all that is there, its bits), from the highest
        for x, w in zip(names, sizes): at -= w; whole.append((x, at, w))
        cut = lambda low, high: [x if w == 1 else f"{x}[{min(high, k + w - 1) - k}:{max(low, k) - k}]" for x, k, w in whole if k <= high and low < k + w]   # noqa: E731
        return "{" + ", ".join(x for k in range(0, sum(sizes), n) for x in cut(k, min(k + n, sum(sizes)) - 1)) + "}"
    return re.sub(r"\{<<\s*(\d*)\s*\{(\s*\w+\s*(?:,\s*\w+\s*)*)\}\}", written, text)


def beside(path, top, clocks, other=None):
    """the differences between the translation of this circuit and the model that Verilator makes of the other text; without one, of the same text, in a program whose memory is all zeros: there nothing is left past the
    width of a variable that the C++ never clears, and a model that then has our values had only that against us. In both the powers are cut at their width (POWERS)"""
    if POWERS not in bench.LIBRARY: bench.LIBRARY = bench.LIBRARY.replace('#include "Vt__pch.h"\n', f'#include "Vt__pch.h"{POWERS}')
    if not other: bench.FLAGS[-1] = "-ftrivial-auto-var-init=zero"; bench.LIBRARY = bench.LIBRARY.replace("0xaa", "0")
    folder = tempfile.mkdtemp(prefix="witness_")
    try:
        os.mkdir(folder + "/a"); tree.verilator([path], top, folder + "/a"); t = tree.load(folder + "/a", ([path], top, ())); given = check.clocks(clocks) if clocks != "-" else check.periods(netlist.clocks_of(t)[0])[0]
        fnx, net = netlist.translate(t, given, lambda: tree.divisions([path], top)); os.mkdir(folder + "/b"); tree.verilator([other or path], top, folder + "/b")
        ref = bench.Reference(folder + "/b", net, fnx, {net.port(n): x for n, x in given.items()}, check.CACHE); return [x for seed, scatter in ((3, False), (9, False), (3, True)) for x in bench.compare(ref, net, fnx, seed, check.TICKS, set(), scatter and not ref.hidden)]
    finally: shutil.rmtree(folder, ignore_errors=True)


def shown(path, top, names, folder):
    """(a copy of the circuit where these are outputs too, their names there, the circuit with the pieces written out or None), or None if they are not plain variables of the module itself"""
    with open(path) as h: first = h.read()
    each = {m[1]: m[0] for m in re.finditer(r"\bmodule\s+(\w+).*?\bendmodule\b", first, re.S)}
    if len(each) > 1 and top in each:   # with the modules that are in it; the others of the file are other circuits
        need, todo = [top], [top]
        while todo: todo = [x for x in each if x not in need and any(re.search(rf"\b{x}\b", each[y]) for y in todo)]; need += todo
        first = first[:first.index("module")] + "\n".join(each[x] for x in need[::-1]) + "\n"
    os.mkdir(folder + "/v"); tree.verilator([path], top, folder + "/v"); t = tree.load(folder + "/v", ([path], top, ())); widths = {n: s.width for n, d in t.variables.values() if (s := t.shape(d["dtypep"]))}
    text = pieces(first, top, widths); plain = os.path.join(folder, "plain.sv") if text != first else None
    if plain:
        with open(plain, "w") as h: h.write(text)
    head = re.search(rf"\bmodule\s+{top}\s*\((.*?)\);", text, re.S); ports, wires, wanted = [], [], []
    if not head or not each: return None
    for k, n in enumerate(names):
        m = re.fullmatch(rf"(?:{top}\.)?(\w+)(\[\d+\])?", n); w = m and next((widths[x] for x in (f"{top}.{m[1]}", m[1]) if x in widths), None)
        if not w: return None
        ports.append(f", output [{w - 1}:0] fnx_w{k}"); wires.append(f"assign fnx_w{k} = {m[1]}{m[2] or ''};\n"); wanted.append(f"fnx_w{k}")
    text = text[:head.end(1)] + "".join(ports) + text[head.end(1):]; at = text.index("endmodule", head.end(1)); out = os.path.join(folder, "shown.sv")
    with open(out, "w") as h: h.write(text[:at] + "".join(wires) + text[at:])
    return out, wanted, plain


def zeroed(path, top, clocks, names, said):
    """("same", why) if Verilator has our values for these names when its memory is all zeros, otherwise what has been said until now"""
    try: bad = {x[2] for x in beside(os.path.abspath(path), top, clocks)} & set(names.split(","))
    except (tree.Stop, tree.NoReference): return said
    return ("same", f"Verilator, in a program whose memory is all zeros ({said[1][:100]})") if not bad else (said[0], f"{said[1]}; Verilator with a memory of zeros is still different: {', '.join(sorted(bad))[:200]}")


def main(a):
    path, top, clocks, names = a; folder = tempfile.mkdtemp(prefix="witness_")
    try:
        found = shown(os.path.abspath(path), top, names.split(","), folder)
        if not found: outcome, text = zeroed(path, top, clocks, names, ("norun", "not a circuit of one module with plain names")); print(outcome, "|", text); return int(outcome != "same")
        other_simulator.ready()
        for turn in range(5):   # with other inputs where these leave one of the variables still
            _, outcome, text = other_simulator.one((f"{path} {turn}", [found[0]], top, [], "" if clocks == "-" else clocks, []), found[1], turn > 0)
            if outcome != "unknown": break
        else:
            if "too little" in text: outcome, text = "same", f"{text}, with other inputs too: it never moves, and neither does ours"
        if outcome in ("norun", "unknown", "noted") and found[2]: bad = beside(os.path.abspath(path), top, clocks, found[2]); outcome, text = ("same", "Verilator, with the pieces of the streams written out") if not bad else ("different", f"with the pieces of the streams written out: {bad[:3]}")
        if outcome in ("norun", "unknown", "noted"): outcome, text = zeroed(path, top, clocks, names, (outcome, text))
        print(outcome, "|", text); return int(outcome != "same")
    finally: shutil.rmtree(folder, ignore_errors=True)


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
