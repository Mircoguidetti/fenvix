"""Clocks, resets and inputs that change in any order in the same instant, thousands of short runs: the ports are the ones of the chip in
Verilator at every instant, or the wrapper stops and they are the same up to there. For the errors of the reviews of rounds 1 and 3 (a reset
given and taken in one instant, time that stands still): the other tests give one form each, this one mixes them.

SystemVerilog: three processes wake up at the same instants and each does something or nothing, with `=`, `<=`, after `#0`, twice, or after an
edge. C++: each `eval` changes any set of ports, the time goes on or not. Usage: python3 -I prova_orders.py NEW_FOLDER [runs of each program] [CHIP,...]"""
import concurrent.futures as cf
import os
import random
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

HERE = os.path.join(K.HERE, 'chips')
DUE = os.path.join(K.N5, 'fnxir2', 'chip', 'due.v')
# top: (file, clocks, resets (name, active low), inputs, outputs)
CHIPS = {'mix': (os.path.join(HERE, 'mix.v'), ['clk=2'], [('rst', 0), ('rst_n', 1)], ['d'], ['q', 'p', 's']),
         'both': (os.path.join(HERE, 'both.v'), ['clk=2'], [('rst_n', 1)], ['d'], ['q', 's', 'n']),
         'sel': (os.path.join(HERE, 'sel.v'), ['clk=2'], [('rst_n', 1)], ['d', 'pick'], ['y']),
         'due': (DUE, ['clka=2', 'clkb=6@1'], [('rst', 0), ('rst_n', 1)], ['x'], ['ya', 'yb', 'yc'])}
SLOTS = 60


def clocks_of(top):
    return [(m[1], int(m[2]), int(m[3] or 0)) for m in (re.fullmatch(r'(\w+)=(\d+)(?:@(\d+))?', x) for x in CHIPS[top][1])]


def bench(top, k):
    """A bench whose processes stand in another order for each k; what they do comes from the seed"""
    r = random.Random(f'{top} {k}')
    _file, _c, resets, inputs, outputs = CHIPS[top]
    clocks = clocks_of(top)
    ports = [*((c, 1) for c, *_x in clocks), *((n, 1) for n, _l in resets), *((n, 8) for n in inputs), *((n, 8) for n in outputs)]
    parts = []
    # a base tick is 10: the edges are at its multiples, the other things there, at the half, or at the time 0
    for c, p, f in clocks:
        parts.append(f'  initial begin if ($test$plusargs("early")) begin #{f * 10 or 0}; end else #{(f + 1) * 10}; '
                     f'forever begin {c} = 1; #{p * 5}; {c} = 0; #{p * 5}; end end')
    lines = []
    for n, _low in resets:
        lines += [f'{n} = !{n};', f'{n} <= !{n};', f'begin #0; {n} = !{n}; end', f'begin {n} = !{n}; {n} = !{n}; end', f'begin {n} = !{n}; #0; {n} = !{n}; end',
                  f'begin {n} <= !{n}; #0; {n} = !{n}; end', f'begin {n} = !{n}; @({clocks[-1][0]}); {n} = !{n}; end', f'begin {n} = !{n}; #1; {n} = !{n}; end']
    for n in inputs:
        lines += [f'{n} = v[7:0];', f'{n} <= v[7:0];', f'begin #0; {n} = v[7:0]; end', f'begin {n} = v[7:0]; #0; {n} = v[15:8]; end']
    for j in range(3):
        parts.append('\n'.join([f'  integer r{j}; reg [31:0] v{j}, w{j}; initial begin : p{j}', f'    r{j} = seed * 100 + {j}; ' + (f'#{r.choice([0, 0, 5, 10])};' if j else ''),
                                '    forever begin', f'      w{j} = $random(r{j}); v{j} = $random(r{j});',
                                # one time in `rare`, and in most of the runs only some of the forms, so that many runs reach the end
                                f'      if (w{j}[7:0] % rare == 0) case (one >= 0 ? one : w{j}[15:8] % {len(lines)})',
                                *(f'        {i}: if (forms[{i}]) {x.replace("v[", f"v{j}[")}' for i, x in enumerate(lines)), '      endcase', '      #5;', '    end', '  end']))
    # blocks that answer an edge of a reset or a change of an output in the same instant, in one run of four
    for i, (n, _low) in enumerate(resets):
        for j, (edge, how) in enumerate([('posedge', '#0 '), ('negedge', '#0 '), ('posedge', ''), ('negedge', ''), ('posedge', '<='), ('negedge', '<=')]):
            does = f'{n} <= !{n}' if how == '<=' else f'{how}{n} = !{n}'
            parts.append(f'  always @({edge} {n}) if (echo == {8 * i + j}) {does};')
        for j, y in enumerate(outputs[:2]):
            parts.append(f'  always @({y}) if (echo == {8 * i + 6 + j}) {n} = !{n};')
    r.shuffle(parts)
    start = ' '.join(f'if (z[{i}]) {n} = 1;' for i, (n, _l) in enumerate(resets))
    return '\n'.join(['`timescale 1ns/1ns', 'module tb;', *(f'  reg [{w - 1}:0] {n} = 0;' for n, w in ports if n not in outputs), *(f'  wire [7:0] {n};' for n in outputs),
                      f'  {top} dut({", ".join(f".{n}({n})" for n, _w in ports)});', f'  watch w({", ".join(f".{n}({n})" for n, _w in ports)});',
                      '  integer seed, z, rare, one = -1, echo = -1; reg [63:0] forms;',
                      f'  initial begin if (!$value$plusargs("seed=%d", seed)) seed = 1; z = seed * 77; z = $random(z); rare = 4 + z[13:8]; if (z[7:6] == 0) echo = z[5:0] % {8 * len(resets)}; forms = {{$random(z), $random(z)}};',
                      f'    if (z[20]) forms = forms & {{$random(z), $random(z)}};',
                      # half of the runs do one thing only, again and again, and no other thing stops them before
                      f'    if (z[21]) begin forms = 64\'d1 << (z[30:22] % {len(lines)}); one = z[30:22] % {len(lines)}; rare = 2 + z[13:8] % 8; end {start} end',
                      *parts, f'  initial #{SLOTS * 5 + 3} $finish;', 'endmodule', K.watcher('watch', ports)])


def main_cpp(top):
    """seed, 1: the time goes on. The clocks keep their calendar, in evals where anything else can change too, or not"""
    _file, _c, resets, inputs, outputs = CHIPS[top]
    clocks = clocks_of(top)
    other = [f'if (rnd() % rare == 0) t.{n} = !t.{n};' for n, _l in resets] + [f'if (rnd() % rare == 0) t.{n} = rnd();' for n in inputs]
    edges = [f'if (k >= {f} && (k - {f}) % {p // 2} == 0) t.{c} = !t.{c};' for c, p, f in clocks]
    show = [*(c for c, *_x in clocks), *(n for n, _l in resets), *inputs, *outputs]
    return '\n'.join([f'#include "V{top}.h"', '#include "verilated.h"', '#include <cstdio>', '#include <cstdlib>', '#include <random>',
                      f'static void show(V{top} &t) {{ printf("{"%d " * len(show)}\\n", {", ".join("t." + n for n in show)}); fflush(stdout); }}',
                      'int main(int argc, char **argv) {', f'    VerilatedContext c; c.commandArgs(argc, argv); V{top} t(&c);',
                      '    std::mt19937 rnd(atoi(argv[1])); int time = atoi(argv[2]), rare = 2 + rnd() % 20, with_edge = rnd() % 3 == 0;',
                      *(f'    t.{c} = 0;' for c, *_x in clocks), *(f'    t.{n} = rnd() % 4 == 0;' for n, _l in resets), *(f'    t.{n} = rnd();' for n in inputs), '    t.eval(); show(t);',
                      f'    for (int k = 0; k < {SLOTS}; k++) {{', '        for (int n = rnd() % 4; n > 0; n--) {', '            if (time) c.timeInc(1);',
                      *(f'            {x}' for x in other), '            t.eval(); show(t);', '        }', '        if (time) c.timeInc(3);', *(f'        {x}' for x in edges),
                      '        if (with_edge) {', *(f'            {x}' for x in other), '        }', '        t.eval(); show(t);', '    }', '    t.final();', '}', ''])


def run(program, folder, *args):
    os.makedirs(folder)
    r = subprocess.run([program, *args], cwd=folder, capture_output=True, text=True, timeout=60)
    return r.returncode, r.stdout + r.stderr


def one(folder, top, k, runs):
    """k: the number of the bench, or 'cpp'"""
    d = os.path.join(folder, f'{top}-{k}')
    os.makedirs(d)
    file, g = CHIPS[top][0], os.path.join(folder, top)
    wrapper = [os.path.join(g, f'guscio_{top}.sv'), os.path.join(g, f'guscio_{top}.cpp'), *K.objects(os.path.join(folder, 'common'))]
    if k == 'cpp':
        with open(os.path.join(d, 'main.cpp'), 'w') as fh:
            fh.write(main_cpp(top))
        for x, files in ('c', [file]), ('w', wrapper):
            r = subprocess.run([K.VERILATOR, '--cc', '--exe', '--build', '-Wno-fatal', '--x-initial', '0', '--top-module', top, '-CFLAGS', f'-I{K.G12} -std=c++17 -O0',
                                '-Mdir', os.path.join(d, x), *files, os.path.join(d, 'main.cpp')], capture_output=True, text=True)
            if r.returncode:
                return f'WRONG {top} {k}: does not build: {(r.stdout + r.stderr)[-500:]}'
        a, b = (os.path.join(d, x, f'V{top}') for x in 'cw')
    else:
        with open(os.path.join(d, 'tb.sv'), 'w') as fh:
            fh.write(bench(top, k))
        a = K.build(os.path.join(d, 'c'), [os.path.join(d, 'tb.sv')], chip=[file])
        b = K.build(os.path.join(d, 'w'), [os.path.join(d, 'tb.sv')], wrapper=g, top=top, common=os.path.join(folder, 'common'))
    whole, stops, wrong = 0, {}, []
    for s in range(1, runs + 1):
        args = [str(s), str(s % 2)] if k == 'cpp' else [f'+seed={s}', *(['+early'] if s % 4 == 0 else [])]
        ra, rb = (os.path.join(d, f'{x}{s}') for x in ('rc', 'rw'))
        rc, out_a = run(a, ra, *args)
        rcb, out = run(b, rb, *args)
        message, when = K.stopped(out)
        if k == 'cpp':
            rows, got = ([x for x in y.split('\n') if re.fullmatch(r'(\d+ )+', x)] for y in (out_a, out))
            bad = got != rows[:len(got)] or (message is None and len(got) != len(rows))
            why = next((f'line {i}: chip {x}, wrapper {y}' for i, (x, y) in enumerate(zip(rows, got)) if x != y), 'lines missing')
        else:
            why = K.difference(K.seen(ra), K.seen(rb), when)
            bad = why is not None or (message is None and '$finish' not in out)
        if rc or bad or (message is None and rcb):
            wrong.append(f'{s} ({why}; stop {message} at {when})')
        elif message:
            word = re.sub(r'\b(the (?:input|asynchronous reset)) \w+', r'\1', message.split(': ', 1)[1])[:60]
            stops[word] = stops.get(word, 0) + 1
        else:
            whole += 1
    text = f'{top} {k}: {whole} runs the same up to the end, {sum(stops.values())} up to a stop, {len(wrong)} different'
    if wrong or whole < runs // 20:
        return f'WRONG {text}; {wrong[:3]}; {stops}'
    return f'ok {text}; stops: {stops}'


def main(folder, runs='300', only=','.join(CHIPS)):
    chips = only.split(',')
    K.objects(os.path.join(folder, 'common'))
    with cf.ThreadPoolExecutor(4) as pool:
        for top, (rc, out) in zip(chips, pool.map(lambda t: K.generate(os.path.join(folder, t), t, [CHIPS[t][0]], CHIPS[t][1], ['--senza-confronto']), chips)):
            if rc:
                print(f'WRONG {top}: {out[-500:]}')
                return 1
        bad = 0
        for x in pool.map(lambda j: one(folder, *j, int(runs)), [(t, k) for t in chips for k in (0, 1, 2, 'cpp')]):
            print(x, flush=True)
            bad += x.startswith('WRONG')
    print(f'total: {4 * len(chips)} programs, {bad} wrong')
    return int(bad > 0)


if __name__ == '__main__':
    K.main(main)
