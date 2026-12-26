"""Test 1: public chips and chips of N5, the chip in Verilator against the wrapper: every port at every instant where something changes,
with resets given between the edges at random moments and inputs that change at the edges and between them (the benches of fuzz_multi.py).
Usage: python3 -I prova_outputs.py NEW_FOLDER CHIP[,CHIP...] [benches]     (adder, due, tre, fifo, pico, rocket=CHIP.sv:GEN: the small
Rocket of g4/prova_g4.sh with its original asynchronous resets, and its wrapper made from rocket_v2.py: from the Verilog alone the converter
needs more than 14 GB)"""
import concurrent.futures as cf
import os
import random
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402
import fuzz_multi as F  # noqa: E402

CHIPS = os.path.join(K.N5, 'fnxir2', 'chip')
PICO = os.path.join(K.TOOLS, 'src-picorv32', 'picorv32.v')
PUBLIC = {'adder': ('https://github.com/cheajguevara/Verilator_UVM', '41aed9ff3f99de03dba6046ad0d961e4303bcb1c', ['rtl/adder.sv']),
          'fifo': ('https://github.com/dpretet/async_fifo', '606b27e', [f'rtl/{x}.v' for x in (
              'async_fifo', 'fifomem', 'rptr_empty', 'sync_r2w', 'sync_w2r', 'wptr_full')])}
# chip: (top, files, clocks, asynchronous or main resets [(port, active low)], ticks of the benches)
CASES = {'adder': ('adder', None, ['clk=2'], [('rst_n', True)], (2000, 6000)),
         'due': ('due', [os.path.join(CHIPS, 'due.v')], ['clka=2', 'clkb=6@1'], [('rst', False), ('rst_n', True)], (2000, 6000)),
         'tre': ('tre', [os.path.join(CHIPS, 'tre.v')], ['clka=2', 'clkb=6@1', 'clkc=10@2'], [('rst', False), ('rst_n', True)], (2000, 6000)),
         'fifo': ('async_fifo', None, ['wclk=2', 'rclk=6@1'], [('wrst_n', True), ('rrst_n', True)], (2000, 6000)),
         'pico': ('due_pico', [os.path.join(CHIPS, 'due_pico.v'), PICO], ['clka=2', 'clkb=6@1'], [('a_resetn', True), ('b_resetn', True)], (2000, 6000))}


# Without a reset at the start the picorv32 has a cpu_state that is none of its `full_case` branches: Verilator keeps the registers, the
# converter may take any branch (genera.py too does not compare the cycles before the reset). Here these chips get their reset first
RESET_FIRST = ('pico', 'rocket')
MADE = {}       # wrappers that are there already


def public(folder, name):
    url, commit, files = PUBLIC[name]
    d = os.path.join(folder, 'src-' + name)
    subprocess.run(['git', 'clone', '-q', url, d], check=True)
    subprocess.run(['git', '-C', d, 'checkout', '-q', commit], check=True)
    return [os.path.join(d, x) for x in files]


def ports(folder, top):
    """[(input or output, port, width)] of the wrapper"""
    text = open(os.path.join(folder, f'guscio_{top}.sv')).read()
    head = text[re.search(rf'^module {top}\b', text, re.M).start():]
    return [(m[1], m[3], int(m[2] or 0) + 1) for m in re.finditer(r'^  (input|output)\b[^\[\n]*?(?:\[(\d+):0\] )?(\w+)(?: = [^,\n]+)?,?$', head[:head.index(');')], re.M)]


def one(folder, name, benches):
    top, files, clocks, resets, ticks = CASES[name]
    files = files or public(folder, name)
    d = os.path.join(folder, name)
    if name in MADE:
        os.symlink(MADE[name], d)
    rc, out = (0, '') if name in MADE else K.generate(d, top, files, clocks, ['--cicli-confronto', '2000', '--accetta-rapporto'])
    if rc:
        return f'WRONG {name}: {out[-900:]}'
    got = ports(d, top)
    parts = [(c, int(p), int(f or 0)) for c, p, f in (re.fullmatch(r'(\w+)=(\d+)(?:@(\d+))?', x).groups() for x in clocks)]
    special = {c for c, *_x in parts} | {n for n, _l in resets}
    inputs = [(n, w) for way, n, w in got if way == 'input' and n not in special]
    outputs = [(n, w) for way, n, w in got if way == 'output']
    instants = good = stops = 0
    for j in range(benches):
        r = random.Random(f'{name} {j}')
        b = os.path.join(folder, f'{name}-{j}.sv')
        with open(b, 'w') as fh:
            fh.write(F.bench(r, parts, resets, inputs, outputs, (), top, ticks, hold=20 * F.T if name in RESET_FIRST else 0))
        options = ('-Wno-fatal', '-Wno-lint', '-Wno-style', '--timescale', '1ns/1ps',
                   # random inputs are not the protocol that the assertions of the Rocket want; the wrapper has none
                   *(['--no-assert'] if name == 'rocket' else []))
        level = '-O1' if name in ('pico', 'rocket') else '-O0'
        a = K.build(os.path.join(folder, f'{name}-c{j}'), [b], chip=files, options=options, level=level)
        w = K.build(os.path.join(folder, f'{name}-w{j}'), [b], wrapper=d, top=top, common=os.path.join(folder, 'common'), options=options, level=level)
        for s in (1, 2, 3, 4):
            ra, rb = (os.path.join(folder, f'{name}-{x}{j}-{s}') for x in ('rc', 'rw'))
            K.run(a, ra, f'+seed={s}')
            _rc, out = K.run(w, rb, f'+seed={s}')
            message, when = K.stopped(out)
            chip, wrap = K.seen(ra), K.seen(rb)
            diff = K.difference(chip, wrap, when)
            if diff or (message is None and '$finish' not in out):
                return f'WRONG {name} bench {j} seed {s}: {diff}; stop {message} at {when}; {out[-200:]}'
            good, stops, instants = good + (message is None), stops + (message is not None), instants + len(wrap)
    if good < benches:
        return f'WRONG {name}: only {good} runs up to the end'
    return f'ok {name}: {good} runs the same at every instant, {stops} stopped with a message, {instants} instants, {len(got)} ports; {" ".join(clocks)}'


def main(folder, chips, benches='4'):
    K.objects(os.path.join(folder, 'common'))
    names = chips.split(',')
    for k, x in enumerate(names):
        if x.startswith('rocket='):
            chip, MADE['rocket'] = map(os.path.abspath, x.split('=', 1)[1].split(':'))
            CASES['rocket'] = ('FnxRocketPorte', [chip], ['clock=2'], [('reset', False)], (300, 2000))
            names[k] = 'rocket'

    def job(n):
        try:
            return one(folder, n, int(benches))
        except Exception as e:
            return f'WRONG {n}: {type(e).__name__}: {e}'
    with cf.ThreadPoolExecutor(3) as pool:
        rows = []
        for x in pool.map(job, names):
            print(x, flush=True)
            rows.append(x)
    return int(any(x.startswith('WRONG') for x in rows))


if __name__ == '__main__':
    K.main(main)
