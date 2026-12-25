"""U3, closing proof 2: for each access that cannot be done, the message (tb_errors.sv, chips/errs.v). Each row: case, text that
the output must have, what the call returns (None: the simulation stops), r at the two falling edges after the access. Two
builds: the second one without fnx_uvm.sv.
Usage: venv/bin/python -I prova_errors.py --errs DIR --early DIR --wide DIR
       --vector DIR --work DIR      the DIR of genera.py --backdoor
--accetta-rapporto for chips/errs.v, chips/rules/wide.v, vector.sv and, with --F 2, chips/early.v"""
import argparse
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G1 = os.path.join(HERE, '..', 'g1-g2')
UNTOUCHED = '7', '8'
NOT_THERE = 'not a register or a memory of the engine'
WARNINGS = {'index_note': 1, 'index_note_once': 1, 'index_note_other': 2, 'vector_note': 1, 'index_note_many': 1}
ROWS = [
    ('none', None, 1, ('29', '2a')),
    ('unknown', NOT_THERE, 0, UNTOUCHED), ('unknown_read', NOT_THERE, 0, UNTOUCHED), ('unknown_check', None, 0, UNTOUCHED),
    ('wire', NOT_THERE, 0, UNTOUCHED), ('port', NOT_THERE, 0, UNTOUCHED), ('removed', NOT_THERE, 0, UNTOUCHED),
    ('removed_read', NOT_THERE, 0, UNTOUCHED), ('empty', 'empty path', 0, UNTOUCHED),
    ('outside', 'not inside a chip that the engine runs', 0, UNTOUCHED), ('chip_only', 'not inside a chip', 0, UNTOUCHED),
    ('memory_write', 'a memory cannot be written from outside', 0, UNTOUCHED),
    ('memory_whole', 'a whole memory, give one word', 0, UNTOUCHED),
    ('memory_index', 'must be a number from 0 to 15', 0, UNTOUCHED), ('memory_negative', 'must be a number from 0 to 15', 0, UNTOUCHED),
    ('memory_name', 'must be a number from 0 to 15', 0, UNTOUCHED),
    ('bit_outside', 'bits outside the range [7:0]', 0, UNTOUCHED), ('slice_outside', 'bits outside the range [7:0]', 0, UNTOUCHED),
    ('slice_reversed', 'bits outside the range [7:0]', 0, UNTOUCHED), ('two_slices', 'more than one bit or slice', 0, UNTOUCHED),
    ('bit_empty', 'bits outside the range [7:0]', 0, UNTOUCHED), ('bracket', NOT_THERE, 0, UNTOUCHED),
    ('value_x', 'X or Z in the value', 0, UNTOUCHED), ('value_z', 'X or Z in the value', 0, UNTOUCHED),
    ('value_one_x', 'X or Z in the value', 0, UNTOUCHED), ('x_above', None, 1, ('29', '2a')),
    ('wide_1024', None, 1, UNTOUCHED), ('wide_1024_write', 'a5' * 128, 1, UNTOUCHED),
    ('wide_1025', '1025 bits, the bench gives room for 1024', 0, UNTOUCHED),
    ('wide_1025_write', '1025 bits, the bench gives room for 1024', 0, UNTOUCHED), ('wide_1025_slice', '3\n', 1, UNTOUCHED),
    ('wide_2048', '2048 bits, the bench gives room for 1024', 0, UNTOUCHED),
    ('early', 'a memory is read one cycle before', 0, UNTOUCHED), ('early_read', None, 1, UNTOUCHED), ('early_before', None, 1, UNTOUCHED),
    ('full_case', 'a `full_case` that the converter needs', 0, UNTOUCHED),
    ('full_case_before', 'a `full_case` that the converter needs', 0, UNTOUCHED),
    ('force', 'force and release are not possible', None, None), ('force_unknown', 'force and release are not possible', None, None),
    ('release', 'force and release are not possible', None, None),
    ('release_and_read', 'force and release are not possible', None, None),
    ('edge_before_always', 'written at an edge of the clock', 0, UNTOUCHED), ('edge_after_always', 'written at an edge of the clock', 0, UNTOUCHED),
    ('edge_read', '6\n', 1, UNTOUCHED), ('edge_read_after', '6\n', 1, UNTOUCHED), ('edge_same_instant', 'at the same instant as a rising edge of clk', None, None),
    ('edge_later', None, 1, ('28', '29')), ('edge_falling', None, 1, ('29', '2a')), ('at_update', None, 1, ('28', '29')),
    ('index_note', 'the index of the memory m depends on this register', 1, UNTOUCHED), ('index_note_once', 'the index of the memory m', 1, UNTOUCHED),
    ('index_note_other', 'the index of the memory n depends on this register', 1, UNTOUCHED), ('index_note_many', 'the index of the memory a9 depends on this register', 1, UNTOUCHED), ('vector_note', 'array di 3 elementi', 1, UNTOUCHED),
]


def main():
    ap = argparse.ArgumentParser()
    for x in ('--errs', '--early', '--wide', '--vector', '--work'):
        ap.add_argument(x, required=True, type=os.path.abspath)
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)
    said = set(re.findall(r'what == "(\w+)"', open(os.path.join(HERE, 'tb_errors.sv')).read()))
    if said != {x[0] for x in ROWS}:
        sys.exit(f'cases without a row or rows without a case: {sorted(said ^ {x[0] for x in ROWS})}')
    make = ['verilator', '--binary', '--timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-j', '2', '--top-module', 'tb', '-CFLAGS', '-O1',
            '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17', os.path.join(HERE, 'mini_uvm.sv')]
    files = [f'{a.errs}/guscio_errs.sv', f'{a.early}/guscio_early.sv', f'{a.wide}/guscio_wide.sv', f'{a.vector}/guscio_vector.sv', os.path.join(HERE, 'tb_errors.sv'), f'{a.errs}/guscio_errs.cpp',
             f'{a.early}/guscio_early.cpp', f'{a.wide}/guscio_wide.cpp', f'{a.vector}/guscio_vector.cpp', os.path.join(HERE, 'xz.cpp'),
             *(os.path.join(G1, x) for x in ('guscio_comune.cpp', 'nomi.cpp', 'uvm_hdl_fnx.cpp')),
             os.path.join(G1, '..', 'fase2', 'modello', 'motore.cpp')]
    builds = {'full': [os.path.join(G1, 'fnx_uvm.sv')], 'no_width': []}
    going = {n: subprocess.Popen([*make, *x, *files, '-Mdir', os.path.join(a.work, n)], stdout=open(os.path.join(a.work, f'{n}.log'), 'w'),
                                 stderr=subprocess.STDOUT) for n, x in builds.items()}
    for n, p in going.items():
        if p.wait():
            sys.exit(f'{n} does not build, see {a.work}/{n}.log')
    wrong = 0
    rows = [('full', *x) for x in ROWS] + [('no_width', 'none', 'fnx_uvm.sv is not in the build', 0, UNTOUCHED)]
    for build, name, text, returns, r in rows:
        p = subprocess.run([os.path.join(a.work, build, 'Vtb'), f'+CASE={name}'], capture_output=True, text=True, timeout=60)
        out = p.stdout + p.stderr
        got = re.search(rf' {name} returns (-?\d+)', out)
        after = tuple(re.findall(r'^\d+ r (\w+)', out, re.M))
        # what the simulator prints is a message only if the call did not do its work
        reports = len(re.findall(r'^REPORT 2 FNX/HDL ', out, re.M))
        good = (not text or text in out) and (got is None and p.returncode != 0 if returns is None else
                                              p.returncode == 0 and got and int(got.group(1)) == returns and after == r and
                                              reports == int(returns == 0 and name != 'unknown_check') and
                                              len(re.findall(r'^REPORT 1 FNX/HDL ', out, re.M)) == WARNINGS.get(name, 0))
        wrong += not good
        line = next((x for x in out.split('\n') if text and text.strip() in x), '').strip()
        print(f'{build} {name}: {"ok" if good else "WRONG"}{": " + line[:230] if good and line else ""}')
        if not good:
            print('   ' + out.replace('\n', '\n   ')[:300])
    print(f'{len(rows) - wrong} of {len(rows)} as expected')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
