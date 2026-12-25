#!/usr/bin/env python3
"""G4: which inputs of the chip does the bench look at? The same bench and chip as prova_g4.sh, but one input at a time is cut
and held at 0, then at all ones: the outputs must change in some cycle, otherwise a wrapper with that input not connected
would pass. Prints the inputs that can be cut without a difference; for the results, not a pass or a fail.
Usage: python -I prova_ingressi.py CHIP.sv FOLDER small|big"""
import os
import re
import subprocess
import sys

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
cut = [(n, w) for d, w, n in ports if d == 'input' and n != 'clock']
top = ['module FnxRocketPorte (' + ', '.join(f'{d} {w} {n}' for d, w, n in ports) + ');', '  int cut = 0;',
       '  initial if (!$value$plusargs("CUT=%d", cut)) cut = 0;']
top += [f"  wire {w} cut_{n} = cut == {2 * i + 1} ? '0 : cut == {2 * i + 2} ? '1 : {n};" for i, (n, w) in enumerate(cut)]
top += ['  FnxRocketPorte_chip chip (' + ', '.join(f'.{n}({"cut_" + n if (n, w) in cut else n})' for d, w, n in ports) + ');', 'endmodule']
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


good, seen, blind = lines(0), 0, []
assert len(good) > 20000
for i, (n, _w) in enumerate(cut):
    different = [sum(a != b for a, b in zip(good, lines(2 * i + k))) for k in (1, 2)]
    seen += all(different)
    if not all(different):
        blind.append(f'{n} (at 0: {different[0]} cycles differ, at ones: {different[1]})')
print(f'{len(cut)} inputs without the clock: {seen} seen both at 0 and at ones; the others:')
print('\n'.join('  ' + b for b in blind))
