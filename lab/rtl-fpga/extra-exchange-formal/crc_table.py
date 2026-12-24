#!/usr/bin/env python3
"""The table of fnxs_crc.svh against the definition of CRC-32C, bit by bit, for every line and every register: an exact proof, not a trial.
The circuit is made by Yosys only of XOR (the CRC is linear), so every net is the XOR of a set of the input bits: this script works out that set for
every output (as a mask over the 576 input bits) and compares it with the set that the definition gives. Equal sets = equal for all 2^576 inputs.
The definition: register shifted right, polynomial 0x82F63B78, bytes in order, least significant bit first; "123456789" must give 0xE3069283."""
import json, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
RTL = HERE.parent / "scambio-pcim" / "rtl"
POLY = 0x82F63B78


def step(reg, bits):
    """The definition, one bit at a time; reg: 32 values, each a mask of input bits; works for numbers (0/1) and for sets."""
    for b in bits:
        low = reg[0] ^ b
        reg = [(reg[i + 1] if i < 31 else 0) ^ (low if POLY >> i & 1 else 0) for i in range(32)]
    return reg


def main():
    text = b"123456789"
    r = step([1] * 32, [c >> i & 1 for c in text for i in range(8)])
    assert sum((v ^ 1) << i for i, v in enumerate(r)) == 0xE3069283, "the definition is wrong"
    svh = Path(sys.argv[1]) if len(sys.argv) > 1 else RTL / "fnxs_crc.svh"
    with tempfile.TemporaryDirectory() as t:
        out = Path(t) / "net.json"
        subprocess.run(["yosys", "-q", "-p", f"read_verilog -sv -I{svh.parent} {HERE}/props/crc_top.sv; prep -flatten -top crc_top; opt -full; techmap; opt -full; abc -g XOR,XNOR,AND; opt_clean -purge; write_json {out}"], check=True)
        top = json.loads(out.read_text())["modules"]["crc_top"]
    net = {"0": 0, "1": 1 << 576}                # bit 576: the constant 1
    pos = 0
    where = {}
    for name in ("s", "c", "d"):
        where[name] = pos
        for b in top["ports"][name]["bits"]:
            net[b] = 1 << pos; pos += 1
    cells = [(c["type"], {k: v[0] for k, v in c["connections"].items()}) for c in top["cells"].values()]
    left = cells
    while left:
        rest = []
        for kind, k in left:
            ins = [k[x] for x in ("A", "B") if x in k]
            if any(i not in net for i in ins):
                rest.append((kind, k)); continue
            v = [net[i] for i in ins]
            if kind == "$_XOR_": net[k["Y"]] = v[0] ^ v[1]
            elif kind == "$_XNOR_": net[k["Y"]] = v[0] ^ v[1] ^ 1 << 576
            elif kind == "$_NOT_": net[k["Y"]] = v[0] ^ 1 << 576
            else: sys.exit(f"not linear: {kind}")
        assert len(rest) < len(left); left = rest
    s, c, d = ([1 << where[n] + i for i in range(w)] for n, w in (("s", 32), ("c", 32), ("d", 512)))
    want = {"next": step(s, d), "field": step([0] * 32, [0] * 160 + c + [0] * 320)}
    bad = [(o, i) for o in want for i in range(32) if net[top["ports"][o]["bits"][i]] != want[o][i]]
    print(f"{len(cells)} cells, 64 outputs over 576 inputs:", "all equal to the definition" if not bad else f"DIFFERENT {bad[:5]}")
    return bool(bad)


if __name__ == "__main__":
    sys.exit(main())
