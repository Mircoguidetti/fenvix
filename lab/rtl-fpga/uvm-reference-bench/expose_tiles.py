"""Adds one observation output per core, tileK_tl, to a copy of DigitalTop.sv. The logic does not change.

Usage: python3 -I expose_tiles.py IN.sv OUT.sv TILES_CONNECT.svh
Only two kinds of text are added, both marked: a port line and an assign line. The script removes them again and checks that
the result is the input, byte for byte. TILES_CONNECT.svh holds the port connections for the bench top.
"""
import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tile_port import FIELDS, WIDTH  # noqa: E402

MARK = '// fnx-expose'


def tiles(text):
    """[(instance number, {port: net})] of every TilePRCIDomain in DigitalTop."""
    found = []
    for m in re.finditer(r'^  TilePRCIDomain (tile_prci_domain(?:_(\d+))?) \((.*?)^  \);', text, re.S | re.M):
        nets = dict(re.findall(r'^\s*\.(\w+)\s*\(([^()]*)\)', m.group(3), re.M))
        found.append((int(m.group(2) or 0), nets))
    return sorted(found, key=lambda t: t[0])


def expose(text):
    found = tiles(text)
    if [k for k, _n in found] != list(range(len(found))) or not found:
        sys.exit(f'unexpected tile instances: {[k for k, _n in found]}')
    ports, assigns = [], []
    for k, nets in found:
        missing = [p for p, _f, _w in FIELDS if not re.fullmatch(r'\w+', nets.get(p, ''))]
        if missing:
            sys.exit(f'tile {k}: not a plain net on {missing}')
        ports.append(f'  output [{WIDTH - 1}:0] tile{k}_tl, {MARK}\n')
        assigns.append(f'  assign tile{k}_tl = {{{", ".join(nets[p] for p, _f, _w in FIELDS)}}}; {MARK}\n')
    head = re.search(r'^module DigitalTop\(\n', text, re.M)
    end = text.index('\nendmodule', head.end()) + 1
    return text[:head.end()] + ''.join(ports) + text[head.end():end] + ''.join(assigns) + text[end:], len(found)


def strip(text):
    return ''.join(r for r in text.splitlines(keepends=True) if not r.endswith(MARK + '\n'))


if __name__ == '__main__':
    source = open(sys.argv[1], newline='').read()
    out, n = expose(source)
    if strip(out) != source:
        sys.exit('the output without the added lines is not the input')
    open(sys.argv[2], 'w', newline='').write(out)
    open(sys.argv[3], 'w').write(''.join(f'.tile{k}_tl(tile_tl[{k}]),\n' for k in range(n)))
    print(f'tiles {n}, {WIDTH} bits each; output without the added lines = input: yes')
