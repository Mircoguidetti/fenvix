"""Proof 6b, the whole of it: the tests that the project has in the folders touched by the changes and in the main ones that use them, without the changes and with all of them.

    python3 -I every_test.py BEFORE TREE SCRATCH [--part K/N] [--jobs 2] [--only TEXT]        BEFORE: build_tree.py --base

A test that passes without the changes has to pass with them. One that fails already is said. `stages.py` runs the quick ones after each change; here are also the long
ones: those that break one line at a time, and the fingerprints fixed by the owners. LEFT_OUT: the others of the same folders, with the reason;
a file of TREE
with the name of a test (FOLDERS, IS_TEST) that is in neither list is an error. ONLY_TODAY: those that only the common branch of today has.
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
TESTS += [('lane-compiler', 'tests.py')] + [('lane-compiler', f'proofs.py {p} --processes 2 --count {n}') for p, n in (('p1', 60), ('p2', 60), ('p3', 400), ('p5', 40), ('p6', 40), ('p9', 300))]
TESTS += [('fase3/banco', f'test_{x}.py') for x in ('dirette', 'caso', 'n1', 'cl')] + [('fase3a/pacchi', 'prova_pacchi.py'), ('fase3a/pacchi', 'mutanti_pacchi.py')]
TESTS += [('fase2/compilatore', 'test/piegature_raggiunte.py')]
TESTS += [('g1-g2', 'prova_largo_piu.sh NEW'), ('g1-g2', 'prova_semi.py chip/largo.v largo 6')]
ONLY_TODAY = [(V4, 'test_batches.py --processes 2'), (V4, 'prove.py room --processi 2'), ('g1-g2', 'prova_casi.sh NEW'), ('g1-g2', 'prova_comb_rotto.sh NEW')]
TESTS += [('runtime-host', 'tests/run_tests.py --processes 2')]
FOLDERS = ('fase1', 'fase2', 'fase3', V4, 'g1-g2', 'isa-v4', 'core-v4', 'corsia-v4', 'lane-compiler', 'lr10-program', 'runtime-host', 'o8-memorie', 'riporti-corsia', 'fase3a/pacchi')
IS_TEST = r'(test|prov[ae]|guast|mutant|mutation|fault|check|proofs|coverage|golden|fuzz|confront|compare|regress|raggiunt|verif|cambi_|uguali)[^/]*\.(py|sh)$'
LEFT_OUT = {r'fase1/test/test_(albero_c0|banco|divisore|errori|istanze|memorie|misura|operazioni)\.py': 'no file they read has changed: change 1 only adds split_memories.py, that nobody there uses',
            r'fase1/prova_\w+\.py|fase2/debug/test/.*|fase2/modello/prova_\w+\.py|fase2/modello/test/test_confronto_verilator\.py|fase3/programmi/prova_v2\.py|fase3a/pacchi/prova_c64\.py|g1-g2/prova_pico\.sh|o8-memorie/confronta\.sh':
                'they want PicoRV32, Rocket or lr10 translated and compiled',
            r'g1-g2/prova_vecchio\.sh': 'stopped after 68 minutes on the tree without the changes, not finished: hours for each tree. It looks at the ports of the wrapper that genera.py writes, that has not changed',
            r'fase2/prove_tutte\.sh': 'it runs the others',
            r'lr10-program/.*': 'they want LR10; run_model.cpp is in runner.py',
            r'fase3/aws/.*': 'scripts for the rented machines and tests that want the AWS kit; the trace of phase 3 that they use, made again on the common branch of today with these changes, is that of the repository',
            r'g1-g2/(fuzz_\w+|prova_(classi|cone|lettore))\.py': 'the wrapper made by genera.py and the reader of directives, with no memory bigger than a core: no line of theirs has changed; programma.py, nomi.cpp and motore.cpp are in the others',
            r'fase2/analisi/.*': 'prototypes and measures on circuits that are not in the repository',
            r'compilatore-v4/confronto_passi\.py|fase1/banco/confronto\.py|fase1/rocket/verifica_mai_stretti\.py|fase2/modello/confronto_verilator\.py|g1-g2/confronto_casuale\.py|lane-compiler/verify_program\.py':
                'not tests: parts of the programs, or readers of a report, that the tests above use',
            r'g1-g2/deposit_check\.py': 'not a test: the part of genera.py --backdoor that makes the table of the names; by_name.sh uses it on a memory in pieces',
            r'compilatore-v4/(check_batches|golden)\.py': 'not tests: check_batches.py is the check that test_batches.py runs, golden.py is what `prove.py golden` runs',
            r'fase3/banco/test_guasti_(rtl|cl)\.py|core-v4/guasti4\.py|corsia-v4/cambi_automatici\.py': 'they break lines of the core, of its shell, of fnx_host.c and of modello_v5.py, that have not changed',
            r'fase2/motore/test/confronta_lst_in_volo\.py': 'it compares two old commits',
            r'riporti-corsia/prova_(conto|esegui|k4)\.py': 'they want LR10, PicoRV32 or another translated chip; callers.py counts their calls',
            r'lane-compiler/mutations\.py|runtime-host/tests/faults\.py': 'owners_faults.py: every text is still there, and every new line is broken',
            r'compilatore-v4/(prove\.py guasti|coverage_check\.py mutants)': 'parts of their own in github/run.sh, and owners_faults.py'}


def forgotten(tree):
    """the tests of FOLDERS that are neither in TESTS nor in LEFT_OUT"""
    root, known = os.path.join(tree, 'lab', 'rtl-fpga'), {f'{folder}/{test.split()[0]}' for folder, test in TESTS + ONLY_TODAY}
    files = subprocess.run(['git', '-C', root, 'ls-files', *FOLDERS], capture_output=True, text=True, check=True).stdout.split()
    return [x for x in files if re.search(IS_TEST, x) and '/unfinished/' not in x and x not in known and not any(re.fullmatch(y, x) for y in LEFT_OUT)]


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
    lost = forgotten(a.tree)
    if lost:
        sys.exit(f'neither in TESTS nor in LEFT_OUT: {lost}')
    there = [t for t in ONLY_TODAY if os.path.isfile(os.path.join(a.tree, 'lab', 'rtl-fpga', t[0], t[1].split()[0]))]
    if not any('test_batches' in t[1] for t in there):
        there = []                                                           # the compiler of before has no batches, and no `room`
    tests = [t for t in TESTS + there if re.search(a.only, '/'.join(t))][k - 1::n]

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
    if not tests:
        sys.exit('no test has that name')
    print(f'part {a.part}: {len(tests)} tests, {bad} that have stopped passing')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
