#!/usr/bin/env python3
"""G4: which inputs of the chip does the bench look at? The same bench and chip as prova_g4.sh, but one bit of one input at
a time is cut and held at 0, then at 1: the outputs must change in some cycle, otherwise a wrapper with that bit not connected
would pass. Prints the bits that can be cut without a difference; for the results, not a pass or a fail.
Usage: python -I prova_ingressi.py CHIP.sv FOLDER small|big"""
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

chip, folder, size = sys.argv[1:]
os.makedirs(folder, exist_ok=True)
text = open(chip).read()
head = re.search(r'^module FnxRocketPorte\s*\((.*?)\);', text, re.S | re.M)
ports, width, way = [], '', ''
for line in head[1].splitlines():
    m = re.match(r'\s*(?:(input|output)\b)?\s*(\[\d+:0\])?\s*(\w+)', line.split('//')[0])
    if m:
        if m[1] or m[2]:
            way, width = m[1] or way, m[2] or ''
        ports.append((way, width, m[3]))
cut, first = [], {}                      # [(input, bit)]: the run 2k + 1 holds the bit k at 0, the run 2k + 2 at 1
for d, w, n in ports:
    if d == 'input' and n != 'clock':
        first[n] = len(cut)
        cut += [(n, b) for b in range(int(w[1:-3]) + 1 if w else 1)]
top = ['module FnxRocketPorte (' + ', '.join(f'{d} {w} {n}' for d, w, n in ports) + ');', '  int cut = 0, bit_ = -1;',
       '  initial if ($value$plusargs("CUT=%d", cut)) if (cut != 0) bit_ = (cut - 1) / 2;']
for d, w, n in ports:
    if n in first:
        size_ = sum(x == n for x, _b in cut)
        top += [f"  wire {w} mask_{n} = bit_ >= {first[n]} && bit_ < {first[n] + size_} ? {size_}'(1) << (bit_ - {first[n]}) : '0;",
                f"  wire {w} cut_{n} = cut[0] ? {n} & ~mask_{n} : {n} | mask_{n};"]
top += ['  FnxRocketPorte_chip chip (' + ', '.join(f'.{n}({"cut_" + n if n in first else n})' for d, w, n in ports) + ');', 'endmodule']
with open(os.path.join(folder, 'chip.sv'), 'w') as f:
    f.write(text.replace('module FnxRocketPorte(', 'module FnxRocketPorte_chip(', 1) + '\n'.join(top) + '\n')
here = os.path.dirname(os.path.abspath(__file__))
build = subprocess.run(['verilator', '--binary', '-j', '2', '--no-assert', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', 'tb',
                        *(['-DGRANDE'] if size == 'big' else []), '-Mdir', os.path.join(folder, 'obj'),
                        os.path.join(folder, 'chip.sv'), os.path.join(here, 'tb_rocket.sv')], capture_output=True, text=True)
if build.returncode:
    sys.exit(build.stderr[-2000:])


def lines(k):
    name = os.path.join(folder, f'{k}.cycles')
    subprocess.run([os.path.join(folder, 'obj', 'Vtb'), f'+CUT={k}', f'+CYCLES={name}'], stdout=subprocess.DEVNULL, check=False)
    got = open(name).read().splitlines()
    os.remove(name)
    return got


def ranges(bits):
    out = []
    for b in bits:
        if out and out[-1][1] == b - 1:
            out[-1][1] = b
        else:
            out.append([b, b])
    return ' '.join(f'{x}' if x == y else f'{y}:{x}' for x, y in out)


good = lines(0)
assert len(good) > 20000
with ThreadPoolExecutor(4) as pool:
    seen = list(pool.map(lambda k: lines(k) != good, range(1, 2 * len(cut) + 1)))
blind = [[cut[k] for k in range(len(cut)) if not seen[2 * k + v]] for v in (0, 1)]
both = [x for x in cut if x not in blind[0] and x not in blind[1]]
print(f'{len(first)} inputs without the clock, {len(cut)} bits: {len(both)} seen both when cut at 0 and when cut at 1; the others:')
for n in first:
    at = [[b for x, b in blind[v] if x == n] for v in (0, 1)]
    if at[0] or at[1]:
        print(f'  {n}: ' + ', '.join(f'not seen at {v}: bits {ranges(at[v])}' for v in (0, 1) if at[v]))
