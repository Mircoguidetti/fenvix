"""U4, closing proof 4: the binds of binds/tb.sv. The list of list_binds.py must be the one written here (every bind, with its
assertions); the bench without the removed ones must print the same lines with the chip and with the wrapper, and what the kept
assertions print must not change; the whole bench must not build with the wrapper. A bind in a macro that must go and a read inside the chip
that is not in a bind must be said.
Usage: venv/bin/python -I prova_binds.py --gen DIR (genera.py --top chip --verilog binds/chip.sv -o DIR) --work DIR"""
import argparse
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G1 = os.path.realpath(os.path.join(HERE, '..', 'g1-g2'))
B = os.path.join(HERE, 'binds')
sys.path.insert(0, G1)
import list_binds as LB  # noqa: E402

UVM = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'src-verilator/test_regress/t/uvm')

PORTS = ['passes', 'fails', 'seen', 'now', 'held', 'late']
WANT = [('KEPT', 'by_name', '', PORTS), ('KEPT', 'by_star', '', PORTS), ('KEPT', 'turned', '', PORTS), ('KEPT', 'logic_out', '', ['comb']),
        ('KEPT', 'no_ports', '', ['quiet']), ('REMOVED', 'no_ports_sub', 'it is on sub', ['quiet']), ('KEPT', 'from_package', '', ['below']),
        ('KEPT', 'pair_one', '', PORTS), ('KEPT', 'pair_two', '', PORTS),
        ('KEPT', 'many', '', ['only__ports']),
        ('KEPT', 'star_parameter', '', ['under']), ('KEPT', 'an.escaped', '', ['under']),
        ('REMOVED', 'only_caller', 'chip.a', ['parity']),
        ('REMOVED', 'a_register', 'chip.a', ['inner']),
        ('REMOVED', 'mixed', 'chip.a', ['inner']), ('REMOVED', 'sub_port', 'sub.r', ['inner']), ('REMOVED', 'by_path', 'chip.a', ['up']),
        ('REMOVED', 'deeper', 'chip.a', ['inner', 'up']), ('REMOVED', 'a_constant', 'chip.TOP', ['below']),
        ('REMOVED', 'after_colon', 'chip.TOP', ['below']),
        ('REMOVED', 'a_label', 'chip.RUN', ['by_macro', 'plain']), ('REMOVED', 'star_constant', 'chip.TOP', ['never']), ('REMOVED', 'first', 'names u, which is not a port', ['inner']),
        ('REMOVED', 'second', 'inside the chip', ['inner']), ('REMOVED', 'conditional', 'chip.a', ['inner'])]


def lines(exe):
    r = subprocess.run([exe], capture_output=True, text=True, timeout=60, cwd=os.path.dirname(exe))
    return r.returncode, [x for x in r.stdout.split('\n') if x and not x.startswith('- ')]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--gen', required=True, type=os.path.abspath)
    ap.add_argument('--work', required=True, type=os.path.abspath)
    ap.add_argument('--quick', action='store_true', help='only the lists, without the simulations (prova_faults.py)')
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)
    for x in 'copy', 'macro', 'still', 'added', 'uses', 'uvm', 'parts', 'both', 'both_macro':      # list_binds.py wants a new folder
        shutil.rmtree(os.path.join(a.work, x), ignore_errors=True)
    wrong, sv = [], [f'{a.gen}/guscio_chip.sv']

    def check(ok, text):
        print(('ok: ' if ok else 'WRONG: ') + text)
        if not ok:
            wrong.append(text)
    chip, tb, new = os.path.join(B, 'chip.sv'), os.path.join(B, 'tb.sv'), os.path.join(a.work, 'copy')
    got, rest = [], []
    for x in LB.run('chip', [chip], [tb], 'tb', [], new, sv):
        m = re.fullmatch(r'(KEPT|REMOVED) \S+ bind \w+ \w+ ([\w.]+)(?:: (.*))?', x)
        if m:
            got.append((m.group(1), m.group(2), m.group(3) or '', []))
        elif x.startswith('    '):
            got[-1][3].append(x.split()[-2])
        else:
            rest.append(x)
    check([x[:2] for x in got] == [x[:2] for x in WANT], f'{len(WANT)} binds in the list, {sum(x[0] == "KEPT" for x in WANT)} kept')
    check(all(y[2] in x[2] and (x[2] == '') == (y[2] == '') for x, y in zip(got, WANT)), 'the reason of each removed one')
    check(all(sorted(x[3]) == sorted(y[3]) for x, y in zip(got, WANT)), f'their {sum(len(x[3]) for x in WANT)} assertions')
    check(len(rest) == 1 and rest[0].startswith('USE '), 'nothing else in the list')
    macro = [x.split()[5] for x in LB.run('chip', [chip], [tb], 'tb', ['-DWITH_MACRO'], os.path.join(a.work, 'macro'), sv) if x.startswith('KEPT')]
    check(sorted(macro) == sorted(['from_macro'] + [x[1] for x in WANT if x[0] == 'KEPT']), f'a bind in a macro that reads only ports is kept: {len(macro)}')
    # a macro in a bind: kept if its text after the macros reads only ports; one to take away, or one that is not clear, stops
    small = ('`define W 8\n`define L TOP\n`define P .clk(clk), .x(q)\n'
             'module few #(parameter W = 1) (input clk, input [7:0] x); in_few: assert property (@(posedge clk) x != W); endmodule\n%s\n'
             'module tb; reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q, y; wire even; chip dut(clk, rst, d, q, y, even); endmodule\n')
    with open(os.path.join(a.work, 'again.svh'), 'w') as fh:
        fh.write('bind chip few #(.W(`W)) `N(.clk(clk), .x(q));\n')
    few = 'bind chip few #(.W(`W)) '
    for name, bind, want in (('width', few + 'm(.clk(clk), .x(q));', 'm'), ('ports', 'bind chip few m(`P);', 'm'), ('array', few + 'm[-1:1][1:0] (.clk(clk), .x(q));', 'm'),
                             ('constant', 'bind chip few #(.W(`L)) m(.clk(clk), .x(q));', ''), ('register', few + 'm(.clk(clk), .x(a));', ''),
                             # their names are also words of the bench out of the modules: only the count of the instances sees them
                             ('two', few + 'P(.clk(clk), .x(q)), W(.clk(clk), .x(y));', ''),
                             ('lines', '`define ALL(N) \\\n  bind chip few N``_c(`P); \\\n  bind chip few N``_d(`P);\n`ALL(one)\n`ALL(two) `ALL(six)', 'one_c one_d six_c six_d two_c two_d'),
                             ('lines_constant', '`define ALL(N) \\\n  bind chip few N``_c(`P); \\\n  bind chip few #(`L) N``_d(`P);\n`ALL(one)', ''),
                             ('twice', '`define N m\n`include "again.svh"\n`undef N\n`define N n\n`include "again.svh"', 'm n')):
        shutil.rmtree(os.path.join(a.work, f'in_{name}'), ignore_errors=True)
        with open(os.path.join(a.work, f'{name}.sv'), 'w') as fh:
            fh.write(small % bind)
        try:
            got = [x.split() for x in LB.run('chip', [chip], [fh.name], 'tb', [f'-I{a.work}'], os.path.join(a.work, f'in_{name}'), sv)]
            kept = ' '.join(sorted(x[5] for x in got if x[0] == 'KEPT'))
            check(kept == want and all(x[0] in ('KEPT', 'assert') for x in got), f'a macro in a bind, {name}: kept: {kept}')
        except LB.BindError as e:
            check(not want and 'comes from a macro' in str(e), f'a macro in a bind, {name}: stops: {str(e)[:60]}')
    try:
        LB.run('chip', [chip], [tb], 'tb', [], new, sv)
        check(False, 'a folder with files of another run stops')
    except LB.BindError as e:
        check('give a new folder' in str(e), f'a folder with files of another run stops: {str(e)[-45:]}')
    still = [x for x in LB.run('chip', [chip], [tb], 'tb', ['-DSTILL'], os.path.join(a.work, 'still'), sv) if x.startswith(('STILL THERE', 'DOES NOT'))]
    check([x.split()[0] for x in still] == ['STILL', 'DOES', 'DOES'] and 'dut.a' in still[0] and any('dut.st' in x for x in still[1:]),
          'a read inside the chip out of the binds, and $bits() of a register')
    added = [x.strip() for x in LB.run('chip', [chip], [os.path.join(B, 'tb_added.sv')], 'tb', ['-y', os.path.join(B, 'lib')], os.path.join(a.work, 'added'))]
    labels = [x.split()[-2] for x in added if x.startswith(('assert', 'cover', 'NOT FOUND'))]
    check(labels == ['in_library', 'seen', 'in_macromodule', 'in_escaped', 'in_timing', 'on_counter', 'on_watch', 'on_limit',
                     'in_all', 'only_wide', 'on_port', 'on_inner', 'in_sub', 'on_star'], f'the assertions of rare modules: {labels}')
    odd = open(os.path.join(B, 'tb_added.sv')).read().split('\n')
    place = 1 + next(n for n, x in enumerate(odd) if 'in_function' in x)
    more = [x for x in added if x.startswith(('GONE', 'STILL', 'USE'))]
    check(len(more) == 2 and more[1].startswith('GONE TOO') and more[1].endswith(f'tb_added.sv:{place}'), 'an assertion of a function that only a removed one calls')
    check(any('bind sub alone s: it is on sub, inside the chip' in x for x in added), 'a bind on an inner module goes, also when it is connected to nothing')
    check([x.split()[5] for x in added if x.startswith('KEPT')] == ['z', 'i', 'star'], 'a bind for each size of the chip, and an interface, are kept')
    gone = [x.split(': ')[1] for x in added if x.startswith('REMOVED') and 'may have added' in x]
    check(gone == ['watch reads k.n, which a bind taken away may have added', 'again reads w.clk, which a bind taken away may have added',
                   'limit reads k.LIMIT, which a bind taken away may have added'],
          f'a bind that reads what a bind taken away has added goes away too: {gone}')
    lib = os.path.join(a.work, 'lib')       # the chip in two files, and Verilator finds the second one
    os.makedirs(lib, exist_ok=True)
    text = open(chip).read().split('\n')
    inner = ['`define LEAF(NAME) leaf NAME(clk);'] + [y.replace('; always', ';\n`include "piece.svh"\n always', 1) + ' module leaf(input clk); endmodule' for y in text if y.startswith('module sub')]
    for f, x in (('sub.sv', inner), ('piece.svh', ['`LEAF(l)']), ('top.sv', [y for y in text if not y.startswith('module sub')])):
        with open(os.path.join(lib, f), 'w') as fh:
            fh.write('\n'.join(x) + '\n')
    parts = LB.run('chip', [os.path.join(lib, 'top.sv')], [tb], 'tb', ['-y', lib, f'-I{lib}'], os.path.join(a.work, 'parts'), sv)
    whole = open(os.path.join(new, 'binds.txt')).read().split('\n')
    check([x for x in parts if not x.startswith('USE')] == [x for x in whole if x and not x.startswith('USE')], 'the same list for a chip with a file that Verilator finds')
    # binds in a file that the chip includes too, and in one that only the options name; a chip with `__` in its name
    for f, x in (('both.svh', '`ifdef BENCH\nmodule probe(input clk, input [7:0] x); in_both: assert property (@(posedge clk) x != 8\'h12); endmodule\n'
                              'bind sub probe b(.clk(clk), .x(r));\n`endif\n'),
                 ('my.sv', '`include "both.svh"\n' + open(chip).read().replace('module chip', 'module my__chip')),
                 ('more.sv', 'bind my__chip far m(.clk(clk), .x(q));\n'),
                 ('far.sv', 'module far(input clk, input [7:0] x); in_far: assert property (@(posedge clk) x != 8\'h12); endmodule\n'
                            '`define IN(NAME) bind my__chip far NAME(.clk(clk), .x(y));\n`ifdef IN_MACRO\n`include "a_macro.svh"\n`else\n'
                            '`define ON\n`include "a_guarded.svh"\n`endif\n'),
                 # it comes before far.sv in the order of the names, without ON and IN: the text after the macros has not its bind
                 ('a_macro.svh', '`ifndef ONCE\n`define ONCE\n`IN(\n two)\n`endif\n'),
                 ('a_guarded.svh', '`ifndef GUARD\n`define GUARD\n`ifdef ON\nbind my__chip far two(.clk(clk), .x(y));\n`endif\n`endif\n'), ('more.f', os.path.join(lib, 'more.sv') + '\n'),
                 ('tb.sv', '`define BENCH\n`include "both.svh"\nmodule tb; reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q, y; wire even;\n'
                           '  my__chip dut(clk, rst, d, q, y, even);\nendmodule\n')):
        with open(os.path.join(lib, f), 'w') as fh:
            fh.write(x)
    args = 'my__chip', [os.path.join(lib, 'my.sv')], [os.path.join(lib, 'tb.sv')], 'tb'
    both = LB.run(*args, ['-y', lib, f'-I{lib}', '-f', os.path.join(lib, 'more.f')], os.path.join(a.work, 'both'))
    check([x.split()[0] for x in both] == ['KEPT', 'assert', 'REMOVED', 'assert', 'KEPT', 'assert', 'USE', 'NOT'], f'binds in files that are not only of the bench: {len(both)} lines')
    try:
        LB.run(*args, ['-DIN_MACRO', '-y', lib, f'-I{lib}', '-f', os.path.join(lib, 'more.f')], os.path.join(a.work, 'both_macro'))
        check(False, 'a bind in a macro of a library stops')
    except LB.BindError as e:
        check('comes from a macro' in str(e), f'a bind in a macro of a library stops: {e}')
    uses = LB.run('chip', [chip], [os.path.join(B, 'tb_added.sv')], 'tb', ['-DUSES', '-y', os.path.join(B, 'lib')], os.path.join(a.work, 'uses'), sv)
    check(sum(x.startswith('DOES NOT BUILD without the removed') for x in uses) == 1 and uses[0].startswith('REMOVED'), 'a bench that uses an interface that goes')
    # a real UVM bench, its files with a path from here: `uvm_info has the name of the file, the types and random variables of the bind go
    uvm = LB.run('chip', [chip], [f'{UVM}/uvm_pkg_all_v2017_1_0_nodpi.svh', os.path.relpath(os.path.join(B, 'tb_uvm.sv'))], 'tb', [], os.path.join(a.work, 'uvm'), sv)
    check([x.split()[0] for x in uvm] == ['KEPT', 'assert', 'REMOVED', 'assert', 'USE'], f'a UVM bench with its binds in the same file: {len(uvm)} lines')
    if a.quick:
        print(f'{len(wrong)} wrong')
        sys.exit(bool(wrong))
    wrapper = [f'{a.gen}/guscio_chip.sv', f'{a.gen}/guscio_chip.cpp', f'{G1}/guscio_comune.cpp', f'{G1}/nomi.cpp',
               os.path.realpath(f'{G1}/../fase2/modello/motore.cpp'), '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17']
    builds = {'chip_all': [chip, tb], 'chip': [chip, f'{new}/tb.sv'], 'wrapper': [*wrapper, f'{new}/tb.sv'], 'wrapper_all': [*wrapper, tb]}
    going = {n: subprocess.Popen(['verilator', '--binary', '--timing', '--coverage-user', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-j', '1', '--x-assign', '0', '--x-initial',
                                  '0', '--top-module', 'tb', '-CFLAGS', '-O0', '-Mdir', os.path.join(a.work, n), *x],
                                 stdout=open(os.path.join(a.work, f'{n}.log'), 'w'), stderr=subprocess.STDOUT) for n, x in builds.items()}
    codes = {n: p.wait() for n, p in going.items()}
    check(codes['wrapper_all'] != 0, 'the whole bench does not build with the wrapper')
    if codes['chip'] or codes['wrapper'] or codes['chip_all']:
        check(False, f'the builds: {codes}')
    else:
        out = {n: lines(os.path.join(a.work, n, 'Vtb')) for n in ('chip_all', 'chip', 'wrapper')}
        check(out['chip'] == out['wrapper'], f'same {len(out["chip"][1])} lines with the chip and with the wrapper')
        kept = {x[1] for x in WANT if x[0] == 'KEPT'}
        mine = [[x for x in out[n][1] if any(f'.{k}' in x for k in kept) or x.startswith('end')] for n in ('chip_all', 'wrapper')]
        check(sorted(mine[0]) == sorted(mine[1]), f'the kept assertions print the same {len(mine[0])} lines with all the binds and without the others')
        after = [[x for x in out[n][1] if 'after_it' in x] for n in ('chip_all', 'wrapper')]
        check(after[0] == after[1] and len(after[0]) > 1, f'the statement after a bind taken away from an `if` is still there: {len(after[0])} lines')
        said = '\n'.join(out['wrapper'][1])
        for x in ('q is 12', 'q is 23', 'q is 34', 'late fails', 'W 8', 'even'):
            check(x in said, f'"{x}" is printed: the assertion does look')
        check('by_name held fails' not in said and 'by_name passes fails' not in said, 'the assertions that must pass do')
    print(f'{len(wrong)} wrong')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
