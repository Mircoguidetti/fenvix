"""Checks that the proofs are enough: every statement and every operation of this folder is changed by machine, one at a time, in the ways of `Mutant` of
`compilatore-v4/coverage_check.py`; either a proof notices, or the change is listed in `mutants.txt` with the reason why it is not an error.

    python coverage_check.py [--modules remedies ...] [--functions NAME ...] [--part I N] [--processes 4] [--include-listed]
    python coverage_check.py suite          the proofs, in this folder as it is: what is run in the copy with a change

A change neither seen nor listed, or a line of `mutants.txt` that is not in the code any more: fails. So do proofs that fail without any change.
Texts of messages are left out. Each change is put in a copy of this folder (`faults.tree`), and the proofs run there from the ones that usually notice at once.
"""
import argparse
import ast
import collections
import concurrent.futures as cf
import os
import random
import resource
import subprocess
import sys
import tempfile

import tests  # first: other folders have one too, and `lane` puts them in the path
import faults
import fingerprints
import lane
import modello_v5

HERE = os.path.dirname(os.path.abspath(__file__))
MODULES = ('remedies', 'compile_multi', 'placement', 'deadlines', 'multi_graph', 'emit_multi', 'verify_multi', 'work_folder', 'fast_multi', 'run_chip', 'lane', 'lane_choice')
FILES = ('work_folder', 'fast_multi', 'run_chip')           # what these do is seen first by the proof of the files
SECONDS, MEMORY = 1500, 6 << 30                             # for all the proofs with a change: four times what they take without; the biggest proof wants 2 GB


def suite(files_first=False):
    """-> the first thing that notices, or None. The fingerprints of `fingerprints.txt`, then the proofs of `tests.py`"""
    with open(fingerprints.FILE, encoding='utf-8') as f:
        known = {int(s.split(' ', 1)[0]): s for s in f.read().splitlines()}

    def same(seeds):
        for s in seeds:
            if fingerprints.fingerprint(s) != known[s]:
                return f'fingerprint {s}'

    def proof(name, seeds):
        for s in seeds:
            _s, _seen, wrong = tests._guarded((name, s))
            if wrong:
                return f'{name} {s}: {wrong[:150]}'
    refused = [s for s, x in known.items() if ' refused ' in x]
    down = [s for s, x in known.items() if ' levels ' in x or ' other seeds' in x]
    steps = ((same, range(12)), (proof, 'remedies', range(6, 27)), (proof, 'rules', range(20)), (same, down[:40]), (same, (527, 1927, *refused[:20])), (proof, 'spoiled', range(6)), (proof, 'files', range(1)), (proof, 'random', (65,)),
             (proof, 'random', range(12)), (proof, 'remedies', range(6)), (same, range(12, 200)), (proof, 'circuit', range(6)), (proof, 'same', range(6)), (same, down[40:]),
             (proof, 'rules', range(20, 100)), (proof, 'spoiled', range(6, 20)), (proof, 'random', range(12, 40)), (proof, 'files', range(1, 2)), (same, range(200, 300)))
    for f, *a in sorted(steps, key=lambda x: 'files' not in x) if files_first else steps:
        said = f(*a)
        if said:
            return said


def _parsed(module):
    with open(os.path.join(HERE, module + '.py'), encoding='utf-8') as f:
        return ast.parse(f.read())


def attempt(module=None, k=-1):
    """-> what notices change `k` of the module, or None"""
    with tempfile.TemporaryDirectory() as root:
        copy = faults.tree(root)
        if module:
            changed = ast.unparse(ast.fix_missing_locations(MUTANT(k).visit(_parsed(module))))
            with open(os.path.join(copy, module + '.py'), 'w', encoding='utf-8') as f:
                f.write(changed)
        try:
            run = subprocess.run([sys.executable, '-B', 'coverage_check.py', 'files-first' if module in FILES else 'suite'], cwd=copy, capture_output=True, text=True, timeout=SECONDS)
        except subprocess.TimeoutExpired:
            return 'never ends'
    if not run.returncode:
        return None
    if run.returncode < 0:                                  # stopped by the system, not by a proof
        raise RuntimeError(f'the proofs were stopped by signal {-run.returncode}: is the memory enough?')
    return next((x[8:] for x in run.stdout.splitlines() if x.startswith('NOTICED ')), None) or 'stops: ' + (run.stderr.strip().splitlines() or ['?'])[-1][:150]


def listed():
    """mutants.txt: `# reason`, then the changes with that reason, one per line -> {change: reason}"""
    out, why = {}, None
    with open(os.path.join(HERE, 'mutants.txt'), encoding='utf-8') as f:
        for line in f.read().splitlines():
            if line.startswith('# '):
                why = line[2:]
            elif line.strip():
                out[line] = why
    return out


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('what', nargs='?', choices=['suite', 'files-first'])
    a.add_argument('--modules', nargs='+', default=MODULES, choices=MODULES)
    a.add_argument('--functions', nargs='+', default=[], help='only the changes in these; - is outside every function')
    a.add_argument('--part', nargs=2, type=int, default=(0, 1), metavar=('I', 'N'), help='only the I-th of N parts, from 0')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--include-listed', action='store_true', help='also try the changes of mutants.txt')
    x = a.parse_args()
    if x.what:
        resource.setrlimit(resource.RLIMIT_AS, (MEMORY, MEMORY))
        said = suite(x.what == 'files-first')
        print(f'NOTICED {said}' if said else 'nothing')
        return bool(said)
    if not 0 <= x.part[0] < x.part[1]:
        a.error('--part I N: I from 0 to N - 1')
    known, every = listed(), {}
    for module in x.modules:
        m = MUTANT()
        m.visit(_parsed(module))
        every.update({f'{module} | {n}': (module, k) for k, n in enumerate(m.names)})
    wrong = [f'listed but not in the code: {n}' for n in known if n.split(' | ')[0] in x.modules and n not in every] + [f'without a reason: {n}' for n, why in known.items() if not why]
    todo = [n for n in every if (x.include_listed or n not in known) and (not x.functions or n.split(' | ')[1] in x.functions)]
    strange = set(x.functions) - {n.split(' | ')[1] for n in every}
    if strange or not todo[x.part[0]::x.part[1]]:
        a.error(f'not in these modules: {sorted(strange)}' if strange else 'nothing to try')
    said = attempt()
    if said:
        sys.exit(f'the proofs fail without any change: {said}')
    print(f'{len(every)} changes, {sum(n in known for n in every)} listed, {len(todo)} to try, part {x.part[0]} of {x.part[1]}', flush=True)
    random.Random(0).shuffle(todo)
    todo, who = todo[x.part[0]::x.part[1]], collections.Counter()
    with cf.ThreadPoolExecutor(x.processes) as pool:
        for n, said in zip(todo, pool.map(lambda n: attempt(*every[n]), todo)):
            who[said.split()[0].rstrip(':') if said else 'nobody'] += 1
            if said is None and n not in known:
                wrong.append(f'NOT SEEN: {n}')
                print(wrong[-1], flush=True)
            elif said and n in known:
                print(f'listed, but a proof notices ({said}): {n}', flush=True)
            if not sum(who.values()) % 50:
                print(f'tried {sum(who.values())}', flush=True)
    print(f'seen by: {dict(who)}')
    print('\n'.join(wrong + ['FAILED' if wrong else 'ALL GOOD']))
    return bool(wrong)


if __name__ == '__main__':
    MUTANT = None if sys.argv[1:] in (['suite'], ['files-first']) else modello_v5.copia_privata(os.path.join(lane.LAB, 'compilatore-v4', 'coverage_check.py'), 'coverage_v4').Mutant
    sys.exit(main())
