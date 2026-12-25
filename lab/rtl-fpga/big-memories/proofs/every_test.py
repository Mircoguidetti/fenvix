"""Proof 6b, the whole of it: the tests that the project has in the folders touched by the changes and in the main ones that use them, without the changes and with all of them.

    python3 -I every_test.py BEFORE TREE SCRATCH [--part K/N] [--jobs 2] [--only TEXT]        BEFORE: build_tree.py --base

A test that passes without the changes has to pass with them. One that fails already is said. `stages.py` runs the quick ones after each change; here are also the long
ones: those that break one line at a time, and the fingerprints fixed by the owners. LEFT_OUT: the others of the same folders, with the reason.
Exits with 1 if a test has stopped passing."""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys
import time

F2, F3, V4 = 'fase2/compilatore/test', 'fase3/modello/test', 'compilatore-v4'
TESTS = [('fase1/test', 'test_lettore.py')]
TESTS += [(F2, f'test_{x}.py') for x in ('anticipa', 'casi_fase1', 'catene_mux', 'compila', 'compila_fase1', 'compila_fpga', 'costo', 'legalizza', 'registri', 'sposta', 'guasti_compila',
                                         'guasti_fpga', 'guasti_legalizza', 'guasti_registri', 'guasti_sposta')]
TESTS += [('fase2/motore/test', f'test_{x}.py') for x in ('isa', 'modello', 'guasti')]
TESTS += [('fase2/modello/test', f'test_{x}.py') for x in ('doppio', 'corri', 'compilati', 'fuzz', 'guasti_cpp')]
TESTS += [(F3, f'test_{x}.py') for x in ('isa', 'modello', 'doppio', 'v2', 'corri', 'fuzz', 'guasti', 'guasti_cpp')]
TESTS += [(V4, f'prove.py {x} --processi 2') for x in ('mano', 'morti', 'comando', 'disco', 'golden', 'divisione', 'riparto', 'uguale', 'caso')]
TESTS += [(V4, 'coverage_check.py rules'), (V4, 'coverage_check.py errors --processes 2')]
TESTS += [('o8-memorie', 'prove.py'), ('isa-v4', 'prove_v4.py --programmi 40'), ('isa-v4', 'guasti_v4.py --processi 2')]
TESTS += [('corsia-v4', 'prove_v5.py --veloce --processi 2'), ('corsia-v4', 'guasti_v5.py --processi 2')]
TESTS += [('core-v4', 'prove_modello.py'), ('core-v4', 'prove4.py --veloce --processi 2'), ('g1-g2', 'prova_nomi.py NEW'), ('g1-g2', 'prova_largo.sh NEW'), ('g1-g2', 'prova_x.sh NEW'),
          ('g1-g2', 'prova_segno.sh NEW')]
TESTS += [('lane-compiler', 'tests.py')] + [('lane-compiler', f'proofs.py {p} --processes 2 --count {n}') for p, n in (('p1', 60), ('p2', 60), ('p3', 40), ('p5', 40), ('p6', 40), ('p9', 8))]
TESTS += [('fase3/banco', f'test_{x}.py') for x in ('dirette', 'caso', 'n1', 'cl')] + [('fase3a/pacchi', 'prova_pacchi.py'), ('riporti-corsia', 'prova_esegui.py')]
TESTS += [('g1-g2', 'prova_largo_piu.sh NEW'), ('g1-g2', 'prova_semi.py chip/largo.v largo 6')]
TESTS += [('runtime-host', 'tests/run_tests.py --processes 2')]
LEFT_OUT = {'fase1/test, the others': 'no file they read has changed: change 1 only adds split_memories.py, that nobody there uses',
            'fase1/prova_*, fase2/modello/prova_*, fase3/programmi/prova_v2.py, test_confronto_verilator.py, g1-g2/prova_pico.sh and prova_vecchio.sh': 'they want PicoRV32 or Rocket translated and compiled',
            'lr10-program/*.sh and faults.py': 'they want LR10; run_model.cpp is in runner.py',
            'fase3/banco/test_guasti_rtl.py and test_guasti_cl.py, core-v4/guasti4.py': 'they break lines of the core, of its shell and of fnx_host.c, that have not changed',
            'fase2/motore/test/confronta_lst_in_volo.py': 'it compares two old commits',
            'riporti-corsia/prova_conto.py and prova_k4.py': 'they want LR10 or PicoRV32',
            'compilatore-v4/prove.py guasti, coverage_check.py mutants, lane-compiler/mutations.py, runtime-host/tests/faults.py': 'owners_faults.py: every text is still there, and every new line is broken'}


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for x in 'before', 'tree', 'scratch':
        p.add_argument(x, type=os.path.abspath)
    p.add_argument('--part', default='1/1')
    p.add_argument('--jobs', type=int, default=2)
    p.add_argument('--only', default='', help='a regular expression')
    p.add_argument('--hours', type=float, default=1.5, help='for one test')
    a = p.parse_args()
    os.makedirs(a.scratch, exist_ok=True)
    k, n = map(int, a.part.split('/'))
    tests = [t for t in TESTS if re.search(a.only, '/'.join(t))][k - 1::n]

    def one(job):
        i, (folder, test), side = job
        out = os.path.join(a.scratch, f'{side}-{k}-{i}')
        where = os.path.join(a.before if side == 'before' else a.tree, 'lab', 'rtl-fpga', folder)
        command = (['bash'] if '.sh' in test else [sys.executable]) + test.replace('NEW', out + '.new').split()
        began = time.time()
        with open(out + '.log', 'w', encoding='utf-8') as h:
            try:
                code = subprocess.run(command, cwd=where, stdout=h, stderr=subprocess.STDOUT, timeout=3600 * a.hours).returncode
            except subprocess.TimeoutExpired:
                code = 'too long'
        with open(out + '.log', encoding='utf-8', errors='replace') as h:
            last = (h.read().strip().split('\n') or [''])[-1]
        return code, last[:170], round(time.time() - began)
    both = lambda x: [one((*x, side)) for side in ('before', 'after')]                      # one after the other: many write in the same place of /tmp
    bad = 0
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        for t, (x, y) in zip(tests, pool.map(both, enumerate(tests))):
            wrong = y[0] != 0 and x[0] == 0
            bad += wrong
            print('BAD' if wrong else 'OK ' if y[0] == 0 else 'fails in both', '/'.join(t), f'{x[2]} s, {y[2]} s:', y[1], *([f'(before: {x[0]}, {x[1]}; now {y[0]})'] if y[0] else []), flush=True)
    print(f'part {a.part}: {len(tests)} tests, {bad} that have stopped passing')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
