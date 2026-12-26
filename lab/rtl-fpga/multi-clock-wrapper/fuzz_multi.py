"""Test 4: random chips with one, two or three clocks, asynchronous resets active high and low, outputs that are registers and outputs that
are logic, and random benches. The chip and the wrapper must show the same ports at every instant, or genera.py or the wrapper stops with
a message; the random comparison of genera.py is on. With --backdoor half of the benches also read and write registers by name.
Usage: python3 -I fuzz_multi.py NEW_FOLDER [FROM:TO] [cycles of the comparison] [names: every chip by name]"""
import concurrent.futures as cf
import os
import random
import re
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

T = 10      # time of a base tick
CALENDARS = [[(2, 0)], [(2, 0), (6, 1)], [(4, 1), (6, 0)], [(2, 0), (4, 0)], [(4, 0), (4, 1)], [(6, 2), (10, 0)],
             [(2, 0), (4, 1), (6, 2)], [(6, 0), (8, 3), (4, 1)], [(4, 0), (4, 0), (12, 5)]]


def chip(r):
    """-> (Verilog, [(clock, period, phase)], [(reset, active low)], [(input, width)], [(output, width)], [(register, width)])"""
    calendar = r.choice(CALENDARS[:1] * 4 + CALENDARS[1:])
    clocks = [(f'ck{k}', p, f) for k, (p, f) in enumerate(calendar)]
    resets = [(f'r{k}_n' if low else f'r{k}', low) for k, low in enumerate(r.random() < .5 for _ in range(r.randint(1, 3)))]
    inputs = [(f'i{k}', r.choice([1, 4, 8, 13])) for k in range(r.randint(1, 3))]
    regs = [(f'x{k}', r.choice([1, 4, 8, 8, 33])) for k in range(max(len(clocks), r.randint(3, 8)))]
    known = inputs + regs

    def value(w, depth=2):
        n, nw = r.choice(known)
        if not depth or r.random() < .2:
            return n if r.random() < .8 else f"{w}'d{r.getrandbits(min(w, 30))}"
        a, b = value(w, depth - 1), value(w, depth - 1)
        k = r.randrange(6)
        return [f'({a} + {b})', f'({a} ^ {b})', f'({a} & {b})', f'({a} | {b})', f'({r.choice(known)[0]} == {a} ? {a} : {b})',
                f'({{{n}[0], {a}}} >> 1)'][k]
    declared, body, memory = [], [], r.random() < .4
    for k, (n, w) in enumerate(regs):
        clock = clocks[k % len(clocks)][0]
        edge = 'negedge' if r.random() < .2 else 'posedge'
        init = f' = {r.getrandbits(w) if r.random() < .5 else 0}'
        declared.append(f'  reg [{w - 1}:0] {n}{init if w <= 32 else ""};')
        what = r.random()
        enable = f'if ({value(1, 1)}) ' if r.random() < .4 else ''
        if what < .65:
            reset, low = r.choice(resets)
            to = f"{w}'d{r.choice([0, 0, r.getrandbits(min(w, 31))])}"
            body.append(f'  always @({edge} {clock} or {"neg" if low else "pos"}edge {reset}) if ({"!" if low else ""}{reset}) {n} <= {to}; else {enable}{n} <= {value(w)};')
        else:
            body.append(f'  always @({edge} {clock}) {enable}{n} <= {value(w)};')
    if memory:
        clock = r.choice(clocks)[0]
        a, b = r.choice(regs)[0], r.choice(known)[0]
        body += ['  reg [7:0] m [0:3]; reg [7:0] mq = 0;', f'  always @(posedge {clock}) if ({value(1, 1)}) m[{a} & 3] <= {value(8, 1)};',
                 f'  always @(posedge {clock}) mq <= m[{b} & 3];']
        known.append(('mq', 8))
    outputs = []
    for k in range(r.randint(2, 5)):
        if r.random() < .5:
            n, w = r.choice(regs)
            outputs.append((f'o{k}', w, n))
        else:
            w = r.choice([1, 8, 13])
            outputs.append((f'o{k}', w, f'm[{r.choice(known)[0]} & 3]' if memory and w == 8 and r.random() < .3 else value(w)))
    text = [f'module fz({", ".join([*(f"input {c}" for c, *_x in clocks), *(f"input {n}" for n, _l in resets)]
                                    + [f"input [{w - 1}:0] {n}" for n, w in inputs] + [f"output [{w - 1}:0] {n}" for n, w, _v in outputs])});', *declared, *body,
            *(f'  assign {n} = {v};' for n, _w, v in outputs), 'endmodule', '']
    return '\n'.join(text), clocks, resets, inputs, [(n, w) for n, w, _v in outputs], regs


def bench(r, clocks, resets, inputs, outputs, names, top='fz', ticks=(40, 400, 1200), hold=0):
    """names: the registers to read and write by name, or (). hold: the resets are active from the start to this time"""
    start = {}
    for n, low in resets:
        # mostly the way that the model accepts: inactive or 0 at the start; sometimes the ones that stop
        start[n] = r.choice([0, 0, 0, 0, 1 if low else 0, 1 if r.random() < .2 else 0])
        if hold:
            start[n] = int(not low)
    ports = [*((c, 1) for c, *_x in clocks), *((n, 1) for n, _l in resets), *inputs, *outputs]
    t = ['`timescale 1ns/1ns', 'module tb;', '  import "DPI-C" function int fz_hdl(input int what, input string path, inout logic [63:0] x);' if names else '']
    t += [f'  reg [{w - 1}:0] {n} = {start.get(n, 0)};' for n, w in ports if (n, w) not in outputs]
    t += [f'  wire [{w - 1}:0] {n};' for n, w in outputs]
    t += [f'  {top} dut({", ".join(f".{n}({n})" for n, _w in ports)});', f'  watch w({", ".join(f".{n}({n})" for n, _w in ports)});',
          '  integer seed;', '']
    start_seeds = len(t) - 1
    for c, p, f in clocks:      # base tick k at (k + 1) * T
        t.append(f'  initial begin #({(f + 1) * T}); forever begin {c} = 1; #({p // 2 * T}); {c} = 0; #({p // 2 * T}); end end')
    c = r.choice(clocks)[0]
    for n, w in inputs:
        t.append(r.choice([f'  always @(posedge {c}) {n} <= {{$urandom, $urandom}};', f'  always @(posedge {c} or negedge {c}) {n} <= {{$urandom, $urandom}};',
                           f'  always @(negedge {c}) {n} = {{$urandom, $urandom}};',
                           f'  initial begin #3; forever begin #({T}) {n} = {{$urandom, $urandom}}; end end',
                           f'  initial begin #6; forever begin #(1) {n} = {{$urandom, $urandom}}; #({T - 1}); end end']))
    for n, low in resets:
        # active 1 time in 8, changed at most once between two base ticks
        active = "$urandom % 8 == 0" if low else "$urandom % 8 != 0"
        new = f'!({active})' if low else f'!({active})'
        when = f'if ($time > {hold} && $urandom % 4 == 0)' if hold else 'if ($urandom % 4 == 0)'
        t.append(r.choice([f'  always @(posedge {c}) {when} {n} <= {new};',
                           f'  initial begin #{r.choice([2, 7, 12])}; forever begin {when} {n} = {new}; #({c_period(clocks) * T}); end end']))
    if names:
        t += ['  int k; logic [63:0] v; integer fd; initial fd = $fopen("names.log", "w");',
              f'  initial begin #{r.choice([4, 9, 14])}; forever begin', '    k = $urandom;', '    case (k[15:0] % ' + str(len(names)) + ')']
        for k, (n, w) in enumerate(names):
            t += [f'      {k}: begin', '`ifdef CHIP', f'        v = 64\'(tb.dut.{n});', '`else', f'        void\'(fz_hdl(0, "tb.dut.{n}", v));', '`endif',
                  f'        $fdisplay(fd, "%0t {n} %h", $time, v);',
                  f'        if (k[20:18] == 0) begin v = {{$urandom, $urandom}} & 64\'h{(1 << w) - 1:x}; if (fz_hdl(1, "tb.dut.{n}", v) == 0) $fdisplay(fd, "%0t REFUSED {n}", $time);',
                  '`ifdef CHIP', f'          else tb.dut.{n} = v[{w - 1}:0];', '`endif', '        end', '      end']
        t += ['    endcase', f'    #({r.choice([T, 2 * T, 3 * T])});', '  end end']
    t += [f'  initial #({r.choice(ticks) * T + 5}) $finish;', 'endmodule', K.watcher('watch', ports)]
    # each process has its own random numbers: with one generator for all, chip and wrapper would use it in another order
    k = 0
    for j, x in enumerate(t):
        if '$urandom' in x and 'watch' not in x:
            t[j], k = x.replace('$urandom', f'$random(rnd{k})'), k + 1
        elif names and x.startswith('  int k;'):
            first = j
    if names:       # the lines of the access by name are one process
        for j in range(first, len(t)):
            t[j] = re.sub(r'rnd\d+', f'rnd{k}', t[j])
    t[start_seeds] = f'  integer {", ".join(f"rnd{j}" for j in range(k + 1))}; initial begin if (!$value$plusargs("seed=%d", seed)) seed = 1; ' + \
        ' '.join(f'rnd{j} = seed * 1000 + {j};' for j in range(k + 1)) + ' end'
    return '\n'.join(t)


def c_period(clocks):
    return max(p for _c, p, _f in clocks)


# read and write by name: hierarchical names with the chip (a write by VPI in the middle of a step does not reach the logic after the register
# in Verilator 5.054), guscio_comune.h with the wrapper. A refused write is made on neither side: the bench of the chip gets the list of the
# refused ones, so the two go on together
HDL = {'chip': '''#include "svdpi.h"
#include <fstream>
#include <set>
extern "C" int fz_hdl(int, const char *, svLogicVecVal *) {
    static std::set<long> refused; static bool first = true; static long writes = 0;
    if (first) { std::ifstream f("refused.txt"); for (long k; f >> k;) refused.insert(k); first = false; }
    return !refused.count(writes++);
}
''', 'wrapper': '''#include "guscio_comune.h"
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <string>
extern "C" int fz_hdl(int what, const char *path, svLogicVecVal *x) {
    static bool first = true; static long writes = 0;
    static std::ofstream refused("refused.txt"), why("why.txt");
    if (first) { fnxg_hdl_linked(); first = false; }
    const char *text;
    if (!what) x[0] = x[1] = {0, 0};
    int done = fnxg_hdl(what ? FNXG_DEPOSIT : FNXG_READ, path, x, 64, &text);
    if (!done && !what) { fprintf(stderr, "read: %s\\n", text); exit(3); }
    if (what) { if (!done) { refused << writes << std::endl; why << text << std::endl; } writes++; }
    return done;
}
'''}


def one(folder, seed, cycles, names_too):
    r = random.Random(seed)
    d = os.path.join(folder, str(seed))
    os.makedirs(d)
    text, clocks, resets, inputs, outputs, regs = chip(r)
    v = os.path.join(d, 'fz.v')
    open(v, 'w').write(text)
    named = r.random() < .5 or names_too
    rc, out = K.generate(os.path.join(d, 'g'), 'fz', [v], [f'{c}={p}@{f}' for c, p, f in clocks],
                         ['--cicli-confronto', str(cycles), '--accetta-rapporto', *(['--backdoor'] if named else [])])
    if rc:
        line = out.strip().split('\n')[-1]
        if 'Traceback' in out or not line.startswith('genera.py: '):
            return seed, 'WRONG', out[-700:]
        # a difference found by genera.py's comparison is a message: it is counted apart, each one is to be explained
        return seed, 'different' if 'valori diversi' in line else 'refused', line[:400]
    names = []
    if named:
        import json
        names = [(x['path'], x['width']) for x in json.load(open(os.path.join(d, 'g', 'names_fz.json'))) if not x['memory'] and not x['no_write']]
    good = stops = instants = refused = 0
    whys = set()
    builds = 2 if len(clocks) == 1 else 3
    for j in range(builds):
        b = os.path.join(d, f'tb{j}.sv')
        open(b, 'w').write(bench(r, clocks, resets, inputs, outputs, names))
        cpp = {}
        for x in HDL:
            cpp[x] = os.path.join(d, f'hdl_{x}.cpp')
            open(cpp[x], 'w').write(HDL[x])
        a = K.build(os.path.join(d, f'c{j}'), [b, *([cpp['chip']] if names else [])], chip=[v],
                    options=('-Wno-fatal', '-Wno-lint', '-Wno-style', *(('-DCHIP', '-Wno-BLKANDNBLK') if names else ())))
        w = K.build(os.path.join(d, f'w{j}'), [b, *([cpp['wrapper']] if names else [])], wrapper=os.path.join(d, 'g'), top='fz', common=os.path.join(folder, 'common'))
        for s in (1, 2, 3):
            ra, rb = (os.path.join(d, f'{x}{j}_{s}') for x in ('rc', 'rw'))
            _rc, out = K.run(w, rb, f'+seed={s}')
            os.makedirs(ra)
            if names:
                for x in ('refused.txt', 'why.txt', 'names.log'):       # the wrapper can stop before the first access
                    open(os.path.join(rb, x), 'a').close()
                shutil.copy(os.path.join(rb, 'refused.txt'), ra)
                refused += len(open(os.path.join(rb, 'refused.txt')).read().split())
                whys |= {x.split(': ', 1)[1][:60] for x in open(os.path.join(rb, 'why.txt')).read().split('\n') if x}
            rc, err = K.run(a, ra, f'+seed={s}')
            message, when = K.stopped(out)
            chip_, wrap = K.seen(ra), K.seen(rb)
            diff = K.difference(chip_, wrap, when)
            if not diff and names:
                x, y = (open(os.path.join(p, 'names.log')).read().split('\n')[:-1] for p in (ra, rb))
                x, y = ([z for z in q if when is None or int(z.split()[0]) < when] for q in (x, y))
                diff = next((f'by name: chip {p} wrapper {q}' for p, q in zip(x, y) if p != q), None) or (None if len(x) == len(y) else 'by name: other lines')
            if diff or rc or (message is None and '$finish' not in out):
                return seed, 'WRONG', f'bench {j} seed {s}: {diff}; exit {rc} {err[-200:] if rc else ""} stop {message} at {when} {out[-200:]}'
            instants += len(wrap)
            good, stops = good + (message is None), stops + (message is not None)
            whys |= {message.split(': ', 1)[1][:60]} if message else set()
    if not good:
        return seed, 'stopped', 'no run came to the end: ' + '; '.join(sorted(whys))
    shutil.rmtree(d)
    return seed, 'ok', (f'{len(clocks)} clocks, {"names, " if names else ""}{good} runs the same, {stops} stopped, {instants} instants, {refused} writes refused', sorted(whys))


def main(folder, seeds='1:12', cycles='300', names=''):
    a, b = map(int, seeds.split(':'))
    K.objects(os.path.join(folder, 'common'))
    count, whys = {}, {}

    def job(s):
        try:
            return one(folder, s, int(cycles), bool(names))
        except Exception as e:
            return s, 'WRONG', f'{type(e).__name__}: {e}'
    with cf.ThreadPoolExecutor(4) as pool:
        for s, kind, text in pool.map(job, range(a, b + 1)):
            count[kind] = count.get(kind, 0) + 1
            if kind == 'ok':
                text, w = text
                for x in w:
                    whys[x] = whys.get(x, 0) + 1
            print(f'{kind} {s}: {text}', flush=True)
    print('messages: ' + '; '.join(f'{x} ({n} chips)' for x, n in sorted(whys.items())))
    print('total: ' + ', '.join(f'{k} {n}' for k, n in sorted(count.items())))
    # `different` too: genera.py stops there, but each one is an error of the converter or of the comparison to be explained; and a run in
    # which most chips were refused says nothing
    return int('WRONG' in count or 'different' in count or 2 * count.get('ok', 0) < b - a + 1)


if __name__ == '__main__':
    K.main(main)
