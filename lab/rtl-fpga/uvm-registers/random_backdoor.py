"""U3, closing proof 1: one bench with random inputs, names, bits, values and moments writes and reads the registers of a chip
by name (uvm_hdl_*), once with the chip in Verilator (UVM's own C code) and once with the wrapper of genera.py --backdoor.
After each edge and before the next one it reads every register, some words of each memory and the outputs; right after an edge,
before the update, one register. The chip runs twice, with the X of an expression at 0 and at 1: the bits where the two runs differ are not
compared, and the share of the compared ones is printed. Exits with 1 at the first difference.

Usage: venv/bin/python -I random_backdoor.py --top TOP --chip FILE --gen DIR --work DIR [--cycles N] [--seed N] [--every N]
       [--fix PORT=VALUE] [--chip-from DIR] [-D MACRO for the wrapper's C++]"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G1 = os.path.join(HERE, '..', 'g1-g2')
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
UVM = f'{TOOLS}/src-verilator/test_regress/t/uvm/v2020_3_2/dpi'
RESET = re.compile(r'(?i)(^|_)(a?rst|a?reset)(_?n|_|$)|^(rst|reset)')


def bench(top, clock, inputs, outputs, names, a):
    fixed = dict(x.split('=') for x in a.fix)
    text = json.dumps
    r = ['`timescale 1ns/1ns', 'module tb;', '  import uvm_pkg::*;', f'  reg p_{clock} = 0; integer seed = {a.seed};', '  integer cycle, k, n, w, lo, last_written = -1;']
    r += [f'  reg [{w - 1}:0] p_{n} = 0;' for n, w in inputs] + [f'  wire [{w - 1}:0] p_{n};' for n, w in outputs]
    r += [f'  {top} dut({", ".join(f".{n}(p_{n})" for n in [clock, *(n for n, _w in inputs + outputs)])});',
          '  uvm_hdl_data_t v; string s;',
          f'  string names [{len(names)}]; int width [{len(names)}], left [{len(names)}], right [{len(names)}], first [{len(names)}], last [{len(names)}];',
          f'  bit memory [{len(names)}], writable [{len(names)}];', '  initial begin']
    for k, x in enumerate(names):
        r.append(f'    names[{k}] = {text("tb.dut." + x["path"])}; width[{k}] = {x["width"]}; left[{k}] = {x["left"]}; right[{k}] = '
                 f'{x["right"]}; first[{k}] = {x["first"]}; last[{k}] = {x["last"]}; memory[{k}] = {x["memory"]}; '
                 f'writable[{k}] = {int(not x["memory"] and not x["no_write"])};')
    draw = []
    for n, w in inputs:
        if n in fixed:
            draw.append(f'p_{n} = {fixed[n]};')
        elif RESET.search(n):       # both values at the start, then mostly the one that is not a reset
            off = int(bool(re.search(r'(?i)n$', n)))
            draw.append(f"p_{n} = cycle < 4 ? {1 - off} : ($random(seed) & 255) == 0 ? {1 - off} : {off};")
        else:
            draw.append(f"p_{n} = {{{', '.join(['$random(seed)'] * ((w + 31) // 32))}}};")
    r += ['  end',
          '  // the bits above the width are not written by uvm_hdl_read, and they are not 0',
          '  function automatic uvm_hdl_data_t low_bits(uvm_hdl_data_t x, int bits);',
          "    return x & ((uvm_hdl_data_t'(1) << bits) - 1);", '  endfunction',
          '  // the words of a memory are read a few at a time, all of them every 64 cycles',
          '  task show(string what);',
          '    $write("%s %0d", what, cycle);',
          '    for (int i = 0; i < $size(names); i++)',
          '      if (!memory[i]) begin if (uvm_hdl_read(names[i], v) == 0) $write(" -"); else $write(" %0h", low_bits(v, width[i])); end',
          '      else begin',
          '        int low, high, step;',
          '        low = first[i] < last[i] ? first[i] : last[i]; high = first[i] < last[i] ? last[i] : first[i];',
          '        step = cycle % 64 == 63 ? 1 : (high - low) / 4 + 1;',
          '        for (int j = low + (step == 1 ? 0 : cycle % step); j <= high; j += step) begin',
          '          if (uvm_hdl_read($sformatf("%s[%0d]", names[i], j), v) == 0) $write(" -"); else $write(" %0h", low_bits(v, width[i]));',
          '        end',
          '        // one bit of a word, for the direction of its range',
          '        if (left[i] >= 0 && width[i] > 1) begin',
          '          int b; b = (left[i] < right[i] ? left[i] : right[i]) + (cycle * 5) % width[i];',
          '          if (uvm_hdl_read($sformatf("%s[%0d][%0d]", names[i], low + cycle % (high - low + 1), b), v) == 0) $write(" -"); else $write(" %0h", v[0]);',
          '        end',
          '      end',
          f'    $display("{" %0h" * len(outputs)}"{"".join(", p_" + n for n, _w in outputs)});',
          '  endtask',
          '  // a whole register, one bit or a slice; the value is random, all 0, all 1, small or one bit changed',
          '  task write_one();',
          '    k = $unsigned($random(seed)) % $size(names);',
          '    if (writable[k]) begin',
          '      s = names[k]; w = width[k]; last_written = k;',
          '      if (left[k] >= 0 && w > 1) case ($unsigned($random(seed)) % 4)',
          '        0: begin lo = $unsigned($random(seed)) % w; w = 1; s = $sformatf("%s[%0d]", s, left[k] >= right[k] ? right[k] + lo : right[k] - lo); end',
          '        1: begin',
          '          lo = $unsigned($random(seed)) % w; w = 1 + $unsigned($random(seed)) % (w - lo);',
          '          if (left[k] >= right[k]) s = $sformatf("%s[%0d:%0d]", s, right[k] + lo + w - 1, right[k] + lo);',
          '          else s = $sformatf("%s[%0d:%0d]", s, right[k] - lo - w + 1, right[k] - lo);',
          '        end',
          '        default: ;',
          '      endcase',
          '      for (int i = 0; i < $bits(v) / 32; i++) v[32 * i +: 32] = $random(seed);',
          '      case ($unsigned($random(seed)) % 6)',
          '        0: v = 0;',
          "        1: v = '1;",
          '        2: v = v & 7;',
          "        3: begin void'(uvm_hdl_read(s, v)); v[$unsigned($random(seed)) % w] ^= 1; end",
          '        default: ;',
          '      endcase',
          '      v = low_bits(v, w);',
          '      $display("write %0d %0t %s %0h %0d", cycle, $time, s, v, uvm_hdl_deposit(s, v));',
          '    end',
          '  endtask',
          '  // a process, as in UVM: in an `always` block Verilator can run this after the update of the chip, because it does not see',
          '  // that the C function reads the register (MISURATO); the wrapper gives the old value there too',
          '  initial forever begin : at_edge', '    int i; uvm_hdl_data_t x;', f'    @(posedge p_{clock});',
          '    if (cycle % 2) begin #0; #0; end               // before and after the `always` of the wrapper',
          '    i = last_written >= 0 && cycle % 4 < 2 ? last_written : (cycle * 7919) % $size(names);',
          '    if (!memory[i]) $display("edge %0d %0d %0h", cycle, uvm_hdl_read(names[i], x), low_bits(x, width[i]));',
          '  end',
          '  initial begin',
          f'    for (cycle = 0; cycle < {a.cycles}; cycle++) begin',
          '      #1 ' + ' '.join(draw),
          f'      n = cycle < 8 ? 0 : $unsigned($random(seed)) % {2 * a.every};',
          '      if (n == 0 && cycle >= 8) write_one();            // while the inputs change',
          '      #2 if (n == 1 || n == 2) write_one(); if (n == 2) write_one();',
          '      #1 show("low");',
          f'      #1 p_{clock} = 1;',
          '      #1 if (n == 3) begin write_one(); #1; end else #1;     // after the update, clock high',
          '      show("high");',
          f'      #1 p_{clock} = 0;',
          '      if (n == 4) write_one();                           // at the falling edge',
          '    end',
          '    $display("END %0d", errors); $finish;',
          '  end',
          'endmodule']
    return '\n'.join(r) + '\n'


def compare(work, outputs):
    logs = [open(os.path.join(work, f'{x}.txt')) for x in ('chip0', 'chip1', 'wrapper')]
    bits = same = writes = lines = values = equal = 0
    while True:
        a, b, c = (f.readline() for f in logs)
        if not c and not a:
            return f'cut before the end after {lines} lines', None
        x, y, z = a.split(), b.split(), c.split()
        if z[:1] == ['END'] or x[:1] == ['END']:
            if x != z or x[1] != '0':
                return f'the end differs: chip {a.strip()}, wrapper {c.strip()}', None
            return None, (lines, writes, bits, same, values, equal)
        lines += 1
        if x[0] == 'write':
            writes += 1
            # the value can come from a read of the register, so its unknown bits differ between the two chips
            if (x[:4], x[5]) != (z[:4], z[5]) or x[4] != z[4] and x[4] == y[4]:
                return f'chip {a.strip()} / wrapper {c.strip()}', None
            continue
        if len({len(x), len(y), len(z)}) != 1 or x[:2] != z[:2]:
            return f'chip {a.strip()[:300]} / wrapper {c.strip()[:300]}', None
        for k in range(2, len(x)):
            if '-' in (x[k], z[k]):
                return f'cycle {x[1]} {x[0]}, value {k - 2}: not read, chip {x[k]}, wrapper {z[k]}', None
            u, v, w = int(x[k], 16), int(y[k], 16), int(z[k], 16)
            n = max(u, v, w, 1).bit_length()
            bits += n
            values += 1
            equal += u == w
            same += n - bin(u ^ v).count('1')
            if (u ^ w) & ~(u ^ v):
                return f'cycle {x[1]} {x[0]}, value {k - 2}: chip {x[k]}, wrapper {z[k]}', None


def main():
    ap = argparse.ArgumentParser()
    for x in ('--top', '--chip', '--gen', '--work'):
        ap.add_argument(x, required=True)
    ap.add_argument('--cycles', type=int, default=2000)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--every', type=int, default=3, help='one or two writes about every N cycles')
    ap.add_argument('--fix', action='append', default=[])
    ap.add_argument('--chip-from', type=os.path.abspath, help='the --work of an earlier run: its runs of the chip are used again, if '
                    'the bench is the same')
    ap.add_argument('-D', dest='macros', action='append', default=[])
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)
    a.work, a.gen, a.chip = map(os.path.abspath, (a.work, a.gen, a.chip))
    names = json.load(open(os.path.join(a.gen, f'names_{a.top}.json')))
    head = open(os.path.join(a.gen, f'{a.top}.fnx')).read().split('\n')
    clock = next(x.split()[1] for x in head if x.startswith('clock '))
    inputs = [(x.split()[2], int(x.split()[3])) for x in head if x.startswith('in ')]
    module = open(os.path.join(a.gen, f'guscio_{a.top}.txt')).read()
    skipped = set(re.findall(r"'(\w+)'", re.search(r'a X \(--senza\): \[(.*?)\]', module).group(1)))
    values = {}
    for x in head:
        p = x.split()
        if p[:1] in (['in'], ['reg']):
            values[p[1]] = int(p[3])
        elif len(p) > 3 and p[1] == '=':
            values[p[0]] = int(p[3])
    outputs = [(x.split()[1], values[x.split()[2]]) for x in head if x.startswith('out ') and x.split()[1] not in skipped]
    tb = os.path.join(a.work, 'tb.sv')
    with open(tb, 'w') as fh:
        fh.write(bench(a.top, clock, inputs, outputs, names, a))
    common = ['verilator', '--binary', '--timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-j', '2', '--top-module', 'tb', '-O3',
              '-CFLAGS', '-O1', os.path.join(HERE, 'mini_uvm.sv')]
    engine = os.path.join(G1, '..', 'fase2', 'modello', 'motore.cpp')
    fault = [y for x in a.macros for y in ('-CFLAGS', f'-D{x}')]
    builds = {
        'chip0': [*common, '--vpi', '--public-flat-rw', '--x-assign', '0', '--x-initial', '0', '--no-assert', a.chip, tb, os.path.join(HERE, 'uvm_hdl_chip.cpp'),
                  '-CFLAGS', f'-I{UVM}'],
        'wrapper': [*common, '--x-assign', '0', '--x-initial', '0', os.path.join(G1, 'fnx_uvm.sv'), f'{a.gen}/guscio_{a.top}.sv', tb,
                    f'{a.gen}/guscio_{a.top}.cpp', *(os.path.join(G1, x) for x in ('guscio_comune.cpp', 'nomi.cpp', 'uvm_hdl_fnx.cpp')),
                    engine, '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17', *fault]}
    # a register without a first value starts from 0 in all three: the engine and Verilator with --x-initial 0
    builds['chip1'] = ['1' if y == '--x-assign' else x for y, x in zip([''] + builds['chip0'], builds['chip0'])]
    if a.chip_from:
        if open(os.path.join(a.chip_from, 'tb.sv')).read() != open(tb).read():
            sys.exit('--chip-from: another bench')
        for n in ('chip0', 'chip1'):
            shutil.copy(os.path.join(a.chip_from, f'{n}.txt'), a.work)
            del builds[n]
    going = {n: subprocess.Popen([*c, '-Mdir', os.path.join(a.work, n)], stdout=open(os.path.join(a.work, f'{n}.log'), 'w'),
                                 stderr=subprocess.STDOUT) for n, c in builds.items()}
    for n, p in going.items():
        if p.wait():
            log = open(os.path.join(a.work, f'{n}.log')).read()
            sys.exit(f'{n} does not build: ' + '\n'.join(re.findall(r'.*(?:%Error|error:).*', log)[:4]))
    going = {n: subprocess.Popen([os.path.join(a.work, n, 'Vtb')],
                                 stdout=open(os.path.join(a.work, f'{n}.txt'), 'w'),
                                 stderr=open(os.path.join(a.work, f'{n}.err'), 'w')) for n in builds}
    codes = {n: p.wait() for n, p in going.items()}
    # Verilator's own lines start with "- "
    for n in builds:
        p = os.path.join(a.work, f'{n}.txt')
        lines = [x for x in open(p) if not x.startswith('- ')]
        with open(p, 'w') as fh:
            fh.writelines(lines)
    why, got = compare(a.work, outputs)
    if why or any(codes.values()):
        last = [x for y in ('txt', 'err') for x in open(os.path.join(a.work, f'wrapper.{y}')).read().split('\n')[-3:]]
        sys.exit(f'{a.top}: DIFFERENT: {why}; exit {codes}; last lines of the wrapper: {" | ".join(last)[:600]}')
    _lines, writes, bits, same, values, equal = got
    print(f'{a.top}: same: {a.cycles} cycles, {writes} writes, {sum(not x["memory"] for x in names)} registers and '
          f'{sum(x["memory"] for x in names)} memories read twice a cycle, {bits} bits, {100 * same / bits:.2f}% do not depend on X and '
          f'are all the same; with X at 0, {equal} values of {values} are the same')


if __name__ == '__main__':
    main()
