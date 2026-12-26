"""Rewrites the faulty chip of uvm-reference-bench/faults.py so that the converter of the engine can take it. The faults stay the same.

Usage: python3 -I faults_convertible.py CHIP_DIR [hits]        (CHIP_DIR made by uvm-reference-bench/prepare.sh CONFIG CHIP_DIR faulty; edited in place)
1. the choice of the fault is an input, fnx_fault_sel, from FnxTop down to the modules with a fault, instead of a package variable written from outside;
2. the fault that acts on the nth ReleaseAck always takes number 20, the default of faults.py;
3. fnx_mmio_data is declared before it is used;
4. the counter of the times a fault acts is there only with the macro FNX_HITS, which "hits" defines in the package; the converter never sees the package.
Today's benches do not change: fnx_fault_sel is connected to the package variable in tiles_connect.svh, which they include inside FnxTop.
Every edit must match the expected number of times.
"""
import glob
import os
import re
import sys

chip = sys.argv[1]
src = os.path.join(chip, 'src')
SEL, HIT = 'fnx_fault_sel', 'fnx_fault_pkg::hits <= fnx_fault_pkg::hits + 1;'
MACRO = f'''`ifndef FNX_HIT
`ifdef FNX_HITS
`define FNX_HIT {HIT}
`else
`define FNX_HIT ;
`endif
`endif
'''
files = [f for f in sorted(glob.glob(src + '/*.sv') + glob.glob(src + '/*.v')) if os.path.basename(f) != 'fnx_fault_pkg.sv']
text = {f: open(f, newline='').read() for f in files}


def edit(path, pattern, new, want=1):
    text[path], n = re.subn(pattern, new, text[path], flags=re.M)
    if n != want:
        sys.exit(f'{os.path.basename(path)}: {n} matches instead of {want} for {pattern[:60]}')


count = {k: sum(t.count(k) for t in text.values()) for k in ('fnx_fault_pkg::sel', 'fnx_fault_pkg::nth', HIT)}
if count != {'fnx_fault_pkg::sel': 11, 'fnx_fault_pkg::nth': 2, HIT: 5}:
    sys.exit(f'not the chip of faults.py: {count}')
top = os.path.join(src, 'DigitalTop.sv')
edit(top, r'^  initial #1 if \(fnx_fault_pkg::sel == 5\) fnx_fault_pkg::hits = 1;\n',
     f'`ifdef FNX_HITS\n  initial #1 if ({SEL} == 3\'d5) fnx_fault_pkg::hits = 1;\n`endif\n')
edit(top, r'^  wire \[63:0\] fnx_mmio_data;\n', '')
edit(top, r'^\);$', ');\n  wire [63:0] fnx_mmio_data;')
edit(top, r'^  int fnx_acks = 0;$', '  reg [31:0] fnx_acks = 0;')
for f in files:
    if 'fnx_fault_pkg::' in text[f]:
        t = text[f].replace(HIT, '`FNX_HIT').replace('fnx_fault_pkg::nth', "32'd20")
        t = re.sub(r"fnx_fault_pkg::sel == (\d)", rf"{SEL} == 3'd\1", t)
        text[f] = MACRO + t if '`FNX_HIT' in t else t
left = {f: re.findall(r'fnx_fault_pkg::\w+', text[f].replace(MACRO, '')) for f in files}
if {x for v in left.values() for x in v} - {'fnx_fault_pkg::hits'}:
    sys.exit('the package is still used')

# the input goes down from FnxTop: every module that has a fault, and every module above one
MODULE = re.compile(r'^module (\w+)\(.*?^endmodule', re.S | re.M)
body = {m.group(1): m.group(0) for f in files for m in MODULE.finditer(text[f])}
need = {n for n, b in body.items() if SEL in b}
if len(need) != 3:
    sys.exit(f'modules with a fault: {sorted(need)}')
inst = {n: set(re.findall(r'^ +(\w+) +\w+ +\(', b, re.M)) & body.keys() for n, b in body.items()}
while True:
    more = {n for n, used in inst.items() if used & need} - need
    if not more:
        break
    need |= more
if 'FnxTop' not in need:
    sys.exit('FnxTop does not reach the faults')
wired = 0


def thread(m):
    global wired
    name, b = m.group(1), m.group(0)
    if name not in need:
        return b
    for used in inst[name] & need:
        b, n = re.subn(rf'^( +{used} +\w+ +\()', rf'\1.{SEL}({SEL}), ', b, flags=re.M)
        wired += n
    b, n = re.subn(rf'\Amodule {name}\(([ \t]*(?://[^\n]*)?)\n', rf'module {name}(\1\n  input [2:0] {SEL},\n', b)
    if n != 1:
        sys.exit(f'{name}: header not found')
    return b


for f in files:
    new = MODULE.sub(thread, text[f])
    if new != open(f, newline='').read():
        open(f, 'w', newline='').write(new)
if 'hits' in sys.argv[2:]:
    p = os.path.join(src, 'fnx_fault_pkg.sv')
    t = open(p).read()
    open(p, 'w').write('`define FNX_HITS\n' + t)
with open(os.path.join(chip, 'tiles_connect.svh'), 'a') as h:
    h.write(f".{SEL}(3'(fnx_fault_pkg::sel)),\n")
print(f'fault input through {len(need)} modules and {wired} instances')
