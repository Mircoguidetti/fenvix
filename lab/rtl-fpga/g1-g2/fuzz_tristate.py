#!/usr/bin/env python3
"""Outputs that can be z: genera.py must stop on each one that a pull-up in the bench can show (G3, round 2).
The first instants do not count: a register without a first value is X there. An output that only a `pullup` of the chip
drives counts as seen (Verilator refuses it on a tri0 net; any driver of the bench shows it).
Random small modules mix z, constants, `?:`, `if`, `case`, functions, submodules, nets, registers, gates and pullup/pulldown.
Each module runs twice in Verilator, with its outputs on `tri1` and on `tri0` nets: a different value is a z that the bench
sees, and the wrapper, which always drives, would be wrong. Then genera.py's own check reads the same module.
  seen and stopped: right      seen and accepted: WRONG      not seen and stopped: a stop without need (counted)
Usage: python -I fuzz_tristate.py [--seeds 0:400] [--work DIR] [--no-z]      (--no-z: modules without z, no stop is allowed)
"""
import argparse
import concurrent.futures as cf
import os
import random
import re
import subprocess
import sys
import tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import genera  # noqa: E402

BATCH = 50


def module(seed, with_z):
    r = random.Random(seed)
    w = r.choice((1, 1, 1, 1, 2, 4))
    nets, lines, other, registers = [], [], [], 0
    z = [f"{w}'bz", "'z", f'{{{w}{{1\'bz}}}}'] if with_z else [f"{w}'b0"]

    def bit():
        return r.choice(('a', 'b', 'c', '!a', '!b', '(a & c)', '(b | c)', 'd[0]', '(d == 4\'d3)', "(d[1] === 1'b1)"))

    def value(depth):
        k = r.random()
        if depth <= 0 or k < 0.45:
            return r.choice([f"{w}'b{'0' * w}", f"{w}'b{'1' * w}", f'd[{w - 1}:0]', f'q[{w - 1}:0]', *z, *z, *nets[-2:]])
        if k < 0.85:
            return f'({bit()} ? {value(depth - 1)} : {value(depth - 1)})'
        if k < 0.92 and w > 1:
            return f'{{{r.choice(("a", "b", "1" + chr(39) + ("bz" if with_z else "b0")))}, {w - 1}\'b{"0" * (w - 1)}}}'
        plain = r.choice((f'd[{w - 1}:0]', f'q[{w - 1}:0]', f"{w}'d1"))     # not z with z: Verilator's tree has an x for them
        return f'({value(depth - 1)} {r.choice("&|^")} {plain})' if k < 0.96 else f'(~{value(0)})'
    for i in range(r.choice((0, 0, 1, 2))):
        kind = r.choice(('wire', 'comb', 'case', 'gate', 'function', 'sub', 'edge'))
        n, name = f'n{i}', f't{seed}'
        if kind == 'gate' and w == 1:
            gate = r.choice(('bufif1', 'bufif0', 'notif1', 'notif0')) if with_z else 'and'
            lines += [f'  wire {n}; {gate} g{i}({n}, {bit()}, {bit()});']
        elif kind == 'function':
            lines += [f'  function [{w - 1}:0] f{i}(input a, input b, input c, input [3:0] d, input [3:0] q); f{i} = {value(1)}; endfunction']
            lines += [f'  wire [{w - 1}:0] {n} = f{i}({bit()}, {bit()}, c, d, q);']
        elif kind == 'sub':
            keep, nets[:] = nets[:], []
            other += [f'module {name}_s{i}(input a, input b, input c, input [3:0] d, input [3:0] q, output [{w - 1}:0] o);',
                      f'  assign o = {value(2)};', 'endmodule']
            nets[:] = keep
            lines += [f'  wire [{w - 1}:0] {n}; {name}_s{i} s{i}(.a({bit()}), .b(b), .c(c), .d(d), .q(q), .o({n}));']
        elif kind == 'comb':
            lines += [f'  reg [{w - 1}:0] {n}; always @* if ({bit()}) {n} = {value(1)}; else if ({bit()}) {n} = {value(1)}; else {n} = {value(1)};']
        elif kind == 'case':
            lines += [f'  reg [{w - 1}:0] {n}; always @* casez (d) 4\'b1???: {n} = {value(1)}; 4\'b01zz: {n} = {value(1)}; default: {n} = {value(1)}; endcase']
        elif kind == 'edge':
            registers += 1
            lines += [f'  reg [{w - 1}:0] {n} = 0; always @(posedge clk) if ({bit()}) {n} <= {value(1)}; else {n} <= {value(1)};']
        else:
            lines += [f'  wire [{w - 1}:0] {n} = {value(2)};']
        nets.append(n)
    kind = r.choice(('assign', 'assign', 'assign', 'comb', 'edge', 'two', 'pull'))
    drive = f'assign y = {value(3)};'
    if kind in ('comb', 'edge'):
        drive = f'reg [{w - 1}:0] y0{" = 0" if kind == "edge" else ""}; assign y = y0; always @{"*" if kind == "comb" else "(posedge clk)"} ' + \
            (f'if ({bit()}) y0 = {value(1)}; else if ({bit()}) y0 = {value(1)}; else y0 = {value(1)};').replace(
                ' = ', ' = ' if kind == 'comb' else ' <= ')
        if r.random() < 0.6:        # the output itself is the variable
            drive = drive.replace(f'reg [{w - 1}:0] y0{" = 0" if kind == "edge" else ""}; assign y = y0; ', '').replace('y0', 'y')
    elif kind == 'two' and with_z:
        drive += f' assign y = {value(2)};'
    elif kind == 'pull' and with_z:
        drive = r.choice(('pullup p0(y[0]);', 'pulldown p0(y[0]);'))
    reg = 'reg ' if re.search(r'always @\S* if \S+.* y (=|<=) ', drive) and 'y0' not in drive else ''
    return '\n'.join([*other, f'module t{seed}(input clk, input a, input b, input c, input [3:0] d, output reg [3:0] q, output {reg}[{w - 1}:0] y);',
                      '  initial q = 0; always @(posedge clk) q <= q * 5 + {d[2:0], a} + 1;', *lines, f'  {drive}', 'endmodule', '']), w


def seen(work, seeds, texts):
    """The seeds whose output shows a z in Verilator, and those that Verilator refuses."""
    refused = []
    weak = {s for s in seeds if re.search(r' pull\w+ p0', texts[s][0])}
    seeds = [s for s in seeds if s not in weak]
    while True:
        use = [s for s in seeds if s not in refused]
        tb = ['module tb; reg clk = 0; reg a = 0, b = 0, c = 0; reg [3:0] d = 0; integer n, seed = 11;', f'  reg [{len(seeds) - 1}:0] z = 0;']
        for i, s in enumerate(use):
            w = texts[s][1]
            tb += [f'  tri1 [{w - 1}:0] u{s}; tri0 [{w - 1}:0] v{s}; t{s} x{s}(.y(u{s}), .q(), .*); t{s} y{s}(.y(v{s}), .q(), .*);']
        tb += ['  always #5 clk = ~clk;', '  initial begin for (n = 0; n < 400; n = n + 1) begin #2 {a, b, c, d} = $random(seed); #1',
               *(f'    if (n > 9 && u{s} !== v{s}) z[{i}] = 1;' for i, s in enumerate(use)), '    #1; end',
               *(f'    $display("Z {s} %b", z[{i}]);' for i, s in enumerate(use)), '    $finish; end', 'endmodule']
        base = os.path.join(work, f'b{seeds[0]}')
        os.makedirs(base, exist_ok=True)
        open(f'{base}/chips.v', 'w').write(''.join(texts[s][0] for s in use))
        open(f'{base}/tb.sv', 'w').write('\n'.join(tb) + '\n')
        p = subprocess.run(['verilator', '--binary', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-j', '1', '-CFLAGS', '-O0', '--x-assign', '0', '--x-initial', '0', '--top-module', 'tb',
                            '-Mdir', f'{base}/obj', f'{base}/chips.v', f'{base}/tb.sv'], capture_output=True, text=True)
        if p.returncode == 0:
            break
        bad = set()
        text = open(f'{base}/chips.v').read().split('\n')
        for line in re.findall(r'%Error[^\n]*chips\.v:(\d+):', p.stderr):
            for k in range(int(line) - 1, -1, -1):
                m = re.match(r'module t(\d+)', text[k])
                if m:
                    bad.add(int(m.group(1)))
                    break
        if not bad:
            sys.exit(f'batch {seeds[0]}: {p.stderr[-800:]}')
        refused += sorted(bad)
    out = subprocess.run([f'{base}/obj/Vtb'], capture_output=True, text=True).stdout
    got = dict(re.findall(r'^Z (\d+) (\d)$', out, re.M))
    if len(got) != len(use):
        sys.exit(f'batch {seeds[0]}: the bench stopped: {out[-300:]}')
    return {s for s in use if got[str(s)] == '1'} | weak, refused


def stopped(work, s, text):
    path = os.path.join(work, f't{s}.v')
    open(path, 'w').write(text)
    try:
        genera.porte_da_verilog([path], f't{s}')
    except genera.ErroreGuscio as e:
        return 'z' if 'can be z' in str(e) else str(e).split('\n')[0][:150]
    return ''


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--seeds', default='0:400')
    a.add_argument('--work')
    a.add_argument('--no-z', action='store_true')
    a.add_argument('-j', type=int, default=4)
    a = a.parse_args()
    first, last = map(int, a.seeds.split(':'))
    work = a.work or tempfile.mkdtemp(prefix='fuzz_tristate_')
    os.makedirs(work, exist_ok=True)
    seeds = list(range(first, last + 1))
    texts = {s: module(s, not a.no_z) for s in seeds}
    with cf.ThreadPoolExecutor(a.j) as pool:
        batches = list(pool.map(lambda x: seen(work, x, texts), [seeds[i:i + BATCH] for i in range(0, len(seeds), BATCH)]))
        said = dict(zip(seeds, pool.map(lambda s: stopped(work, s, texts[s][0]), seeds)))
    visible, refused = set().union(*(x for x, _y in batches)), {s for _x, y in batches for s in y}
    count = dict.fromkeys(('seen_stopped', 'seen_other_stop', 'WRONG', 'not_seen_accepted', 'stop_without_need', 'other_stop', 'refused'), 0)
    for s in seeds:
        k = 'refused' if s in refused else ('seen_stopped' if said[s] == 'z' else 'seen_other_stop' if said[s] else 'WRONG') if s in visible \
            else 'stop_without_need' if said[s] == 'z' else 'other_stop' if said[s] else 'not_seen_accepted'
        count[k] += 1
        if k in ('WRONG', 'stop_without_need', 'other_stop'):
            print(f'{k} t{s} {said[s] if k == "other_stop" else ""}')
    print(' '.join(f'{k} {v}' for k, v in count.items()), f'({work})')
    sys.exit(bool(count['WRONG'] or a.no_z and count['stop_without_need'] or not a.no_z and not count['seen_stopped']))


if __name__ == '__main__':
    main()
