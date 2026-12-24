"""After the same number of cycles, is the whole state of the model equal to Verilator, register by register and word by word?

Usage: python3 -I compare_state.py V4 CHIP_DIR PROGRAM STATE WORDS.hex CYCLES [--removed FILE]
V4: lab/rtl-fpga of the commit of the compiler. CHIP_DIR: src/ and chip.fnx (convert.sh). PROGRAM: name given to compila4.py.
STATE: written by run_model --state after CYCLES cycles. --removed: names removed by the compiler (NAME.tolti.txt), only counted.
Verilator is built with all names visible (fase1/banco/verilator.py, used as it is) and starts from 0. The names, and the direction
of the memory indexes (circt-verilog reverses them), come from fase1/banco/confronto.py.
"""
import argparse
import glob
import json
import os
import sys
import time

p = argparse.ArgumentParser()
for n in ('v4', 'chip', 'program', 'state', 'words'):
    p.add_argument(n)
p.add_argument('cycles', type=int)
p.add_argument('--removed')
a = p.parse_args()
sys.path[:0] = [os.path.join(a.v4, 'fase1', x) for x in ('fnxir', 'banco')]
import fnx  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Mappa  # noqa: E402

t = time.time()
with open(os.path.join(a.chip, 'chip.fnx'), encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
inputs = [(n, w) for _i, n, w in f.ingressi]
outputs = [(n, f.larghezza(v)) for n, v in f.uscite]
folder = os.path.join(a.chip, 'vl-names')
library = os.path.join(folder, 'libvl.so')
if not os.path.exists(library):
    sources = sorted(glob.glob(os.path.join(a.chip, 'src', '*.sv'))) + sorted(glob.glob(os.path.join(a.chip, 'src', '*.top.mems.v')))
    V.compila(sources, 'FnxTop', folder, inputs, outputs, f.clock, definizioni=('PRINTF_COND=0', 'STOP_COND=0', 'ASSERT_VERBOSE_COND=0'))
vl = V.ModelloVerilator(library, 'FnxTop', inputs, outputs, f.clock)
with open(a.words, encoding='ascii') as h:
    words = [(i, int(x, 16)) for i, x in enumerate(h.read().split()) if int(x, 16)]
for k in range(a.cycles):                                              # as stimulus.h
    address, data = words[k] if k < len(words) else (0, 0)
    vl.imposta({'reset': int(k < max(5, len(words))), 'load_en': int(k < len(words)), 'load_addr': address, 'load_data': data})
    if k + 1 == a.cycles:
        final_outputs = vl.valuta()
    vl.fronte()
raw = vl.stato_grezzo()
names = Mappa(f, 'FnxTop', *raw, 'verilog', None, vl.cifre)
if names.mancanti:
    sys.exit(f'names missing in Verilator: {len(names.mancanti)}, for example {names.mancanti[:3]}')
truth = names.da_verilator(*raw, {d['nome']: d['profondita'] for d in f.mems.values()})

with open(a.program + '.fnxp.json', encoding='utf-8') as h:
    doc = json.load(h)
with open(a.state, 'rb') as h:
    data = h.read()
position = 0


def take(n):
    global position
    if position + 2 * n > len(data):
        sys.exit('the state file is short')
    v = int.from_bytes(data[position:position + 2 * n], 'little')
    position += 2 * n
    return v


model = {n: take((d['w'] + 15) // 16) for n, d in doc['registri'].items()}
model_outputs = {n: take((d['w'] + 15) // 16) for n, d in doc['uscite'].items()}
model.update({n: [take((d['w'] + 15) // 16) for _ in range(d['profondita'])] for n, d in doc['memorie'].items()})
if position != len(data):
    sys.exit('the state file is long')
removed = set(open(a.removed, encoding='utf-8').read().split('\n')) - {''} if a.removed else set()
missing = [n for n in truth if n not in model and n not in removed]
if missing:
    sys.exit(f'in the chip but not in the program: {len(missing)}, for example {missing[:3]}')
different = [n for n, v in truth.items() if n in model and model[n] != v] + [n for n, v in final_outputs.items() if model_outputs[n] != v]
if different:
    sys.exit(f'DIFFERENT after {a.cycles} cycles: {len(different)}, for example {different[:5]}')
compared = [n for n in truth if n in model]
memories = {d['nome'] for d in f.mems.values()}
print(f'EQUAL after {a.cycles} cycles: {sum(n not in memories for n in compared)} registers and {sum(n in memories for n in compared)} memories '
      f'({sum(any(truth[n]) if n in memories else truth[n] != 0 for n in compared)} not all zero), {len(final_outputs)} outputs; removed by the compiler '
      f'{len(removed & truth.keys())}; only in the program (reads done one cycle early) {len(model.keys() - truth.keys())}; '
      f'only in Verilator {len(names.solo_verilator)}; {time.time() - t:.0f} s')
