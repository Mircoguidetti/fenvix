#!/usr/bin/env python3
"""The names that the registers and the memories of a chip from FIRRTL have in its Verilog, for genera.py --fnx --backdoor.
firtool gives another name to what is called as a keyword (`small` -> `small_0`), and then to what had already that name
(`small_0` -> `small_0_0`); the FNX-IR has the names of before. firtool itself writes the last ones (`hw.verilogName`, read by
fase1/banco/nomi_firtool.py), so nothing is guessed. A register without one name only is not in the file. The registers with an
asynchronous reset are left out too, if CHIP.fnx is version 0: that engine reads the reset at the edge, and between the reset and the
edge a bench would read the old value. Version 2 (n5-clock/fnxir2/converti2.py firrtl) has these resets, and genera.py gives the names.
Usage: venv/bin/python -I firtool_names.py --top TOP --fir FILE.fir [--anno FILE.anno.json] --fnx CHIP.fnx -o NAMES.json
CHIP.fnx: the chip.fnx of g4/fnx_da_firrtl.py, from the same FILE.fir. The Verilog is made here again: a copy with other resets
would hide the asynchronous ones."""
import argparse
import hashlib
import json
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'fase1', 'banco'), os.path.join(QUI, '..', 'fase1', 'fnxir'), QUI]
import converti  # noqa: E402
import deposit_check as DC  # noqa: E402
import fnx as FX  # noqa: E402
import multi_clock as MC  # noqa: E402
import nomi_firtool as NF  # noqa: E402


def asynchronous(tree, paths):
    """the paths of what is written in a block with more than one edge"""
    got = set()
    for block in DC._inside(tree):
        if block.get('type') == 'ALWAYS' and sum(x.get('type') == 'SENITEM' and x.get('edgeType') in ('POS', 'NEG', 'BOTH') for x in DC._inside(block)) > 1:
            got |= {p for x in DC._inside(block) if x.get('access') in ('WR', 'RW') for p in paths.get(x.get('varp'), ())}
    return got


def main():
    ap = argparse.ArgumentParser()
    for x in ('--top', '--fir', '--fnx', '-o'):
        ap.add_argument(x, required=True)
    ap.add_argument('--anno')
    a = ap.parse_args()
    text = open(a.fnx).read()
    multi = MC.read_text(text)
    f, firtool = multi.g if multi else FX.leggi_testo(text), NF.leggi(a.fir, a.anno, ignora_sconosciute=True)
    with tempfile.TemporaryDirectory(prefix='fnx_names_') as d:
        sv = os.path.join(d, 'chip.sv')
        converti._esegui(converti.comando_firtool(a.fir, a.anno, True, '-o', sv))
        verilog = open(sv).read()
        with open(sv, 'w') as fh:       # as in g4/fnx_da_firrtl.py
            fh.write('`define SYNTHESIS\n' + verilog)
        tree, paths, _names = DC._tree(sv, a.top)
    there, late, pre = {p for x in paths.values() for p in x}, asynchronous(tree, paths), f'TOP.{a.top}.'
    known = {f.regs[q]['nome'] for x in multi.resets for q, _v in x.registers} if multi else set()
    got, out = {}, []
    for e, n in [(r['nome'], firtool.registro(a.top, r['nome'])) for r in f.regs.values()] + \
                [(m['nome'], firtool.memoria(a.top, m['nome'])) for m in f.mems.values()]:
        p = n[len(pre):] if n else None
        if p is None or p in late and e not in known:
            out.append(e)
        elif p not in there:
            sys.exit(f'firtool_names.py: {e} is {p} for firtool, and its Verilog has not it')
        else:
            got[e] = p
    with open(a.o, 'w') as fh:
        json.dump({'top': a.top, 'fnx': hashlib.sha256(text.encode()).hexdigest(), 'names': got, 'without': out}, fh, indent=0)
    print(f'{len(got)} names, {sum(p != e.replace("/", ".") for e, p in got.items())} of them changed by firtool; without: {", ".join(out) or "none"}')


if __name__ == '__main__':
    main()
