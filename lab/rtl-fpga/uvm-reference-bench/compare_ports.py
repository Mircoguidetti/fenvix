"""Port by port: does the bench made for one chip of the family fit another one? Usage: compare_ports.py DIR_A DIR_B
Reads the folders written by prepare.sh: DigitalTop before our tileK_tl outputs, and the tile. Exit 1 if a port that the bench uses differs."""
import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from expose_tiles import tiles  # noqa: E402
from tile_port import FIELDS  # noqa: E402


def ports(path, module):
    head = re.search(rf'^module {module}\((.*?)^\);', open(path).read(), re.S | re.M).group(1)
    out, way, width = {}, None, 1
    for row in head.split('\n'):
        m = re.match(r'\s*(?:(input|output)\s*)?(?:\[(\d+):0\]\s*)?(\w+)\s*,?\s*$', row.split('//')[0])
        if m:
            if m.group(1):
                way, width = m.group(1), 1
            if m.group(2):
                width = int(m.group(2)) + 1
            out[m.group(3)] = (way, width)
    return out


a, b = sys.argv[1:3]
bad = 0
for title, file, used in (('external ports', 'DigitalTop.before', None),
                            ('port of one core', 'src/TilePRCIDomain', {p: w for p, _f, w in FIELDS})):
    module = re.search(r'\w+', file.split('/')[-1]).group(0)
    pa, pb = ports(f'{a}/{file}.sv', module), ports(f'{b}/{file}.sv', module)
    print(f'== {title} ({module}): {len(pa)} in {os.path.basename(a)}, {len(pb)} in {os.path.basename(b)}')
    for name in list(pa) + [n for n in pb if n not in pa]:
        x, y = pa.get(name), pb.get(name)
        need = used is None or name in used
        same = x == y and (used is None or name not in used or x[1] == used[name])
        if not same and need:
            bad += 1
        state = 'same' if same else ('DIFFERENT' if need else 'different, not used by the bench')
        print(f'{name} | {x and f"{x[0]} {x[1]}"} | {y and f"{y[0]} {y[1]}"} | {"bench" if need else "-"} | {state}')
for d in (a, b):
    print(f'cores in {os.path.basename(d)}: {len(tiles(open(f"{d}/DigitalTop.before.sv").read()))}')
print(f'ports used by the bench that differ: {bad}')
sys.exit(1 if bad else 0)
