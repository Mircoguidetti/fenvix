"""Checks drivers.csv and discarded.csv against the clones and prints the totals.

usage: python check.py CLONES
  1. every file, class and proof line of drivers.csv is in the clone, at that line, and the commit is the one of repos.csv;
  2. every class that the four list programs find is in exactly one of the two files, and every row comes from a list;
  3. the votes follow the rules of docs/rtl-fpga/reactive-bench/PIANO.md.
"""
import ast
import collections
import concurrent.futures
import csv
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).parent
ANSWERS = ('sì', 'sì, con memoria', 'fermata', 'no')
unread, functions = [], collections.Counter()


def rows(name):
    with open(HERE / name, newline='') as f:
        return list(csv.DictReader(f, delimiter=';'))


def listed(job):
    kind, program, clones, repos = job
    out = subprocess.run([sys.executable, HERE / program, clones, *repos], capture_output=True, text=True, check=True)
    unread.extend(out.stderr.splitlines())      # a file that a list program could not read
    found = list(csv.DictReader(out.stdout.splitlines(), delimiter=';'))
    if program == 'list_cocotb.py':
        functions.update(r['repo'] for r in found if r['unit'].startswith('def ') and not (pathlib.Path(clones) / r['repo'] / r['file']).is_symlink())
    if program == 'list_cocotb.py':
        return {(kind, r['repo'], r['file'], r['unit'][6:]) for r in found if r['unit'].startswith('class ')}
    return {(kind, r['repo'], r['file'], r['class']) for r in found}


def main(clones):
    top = pathlib.Path(clones)
    drivers, discarded, repos = rows('drivers.csv'), rows('discarded.csv'), rows('repos.csv')
    errors, bodies = [], []
    for r in repos:
        name = r['repo'].replace('/', '__')
        head = subprocess.run(['git', '-C', top / name, 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip()
        if head != r['commit']:
            errors.append(f'{name}: commit {head}, expected {r["commit"]}')
    for r in drivers:
        who = f'{r["repo"]} {r["class"]}'
        text = (top / r['repo'] / r['file']).read_text(errors='replace')
        if not re.search(rf'\bclass\s+(automatic\s+)?{re.escape(r["class"])}\b', text):
            errors.append(f'{who}: no such class in {r["file"]}')
        if r['kind'] == 'cocotb':
            bodies += [(r['repo'], r['class'], ast.get_source_segment(text, n)) for n in ast.parse(text).body if getattr(n, 'name', '') == r['class']]
        lines = (top / r['repo'] / r['proof_file']).read_text(errors='replace').split('\n')
        line = re.sub(r'\s+', ' ', lines[int(r['proof_line']) - 1]).strip()
        if not line or line != r['proof_text']:
            errors.append(f'{who}: the proof is not at line {r["proof_line"]} of {r["proof_file"]}')
        if r['A'] == '0':
            ok = r['B'] == '-' and r['C'] in ('non serve', 'no')
        else:
            ok = r['A'] in ('1', '2') and r['B'] in ('stesso', 'dopo', 'lento') and r['C'] in ANSWERS
        if r['reads_back'] not in ('yes', '-') or (r['reads_back'] == 'yes' and r['C'] not in ('sì', 'non serve')):
            ok = False
        if not ok:
            errors.append(f'{who}: votes {r["A"]} {r["B"]} {r["C"]} are outside the rules')
    named = collections.defaultdict(list)
    for r in repos:
        for kind in r['kind'].split('+'):
            named[kind].append(r['repo'].replace('/', '__'))
    jobs = [('uvm', 'list_uvm.py', clones, named['uvm']), ('uvm', 'list_uvm_components.py', clones, named['uvm']),
            ('cocotb', 'list_cocotb.py', clones, named['cocotb']),
            ('cocotb', 'list_cocotb_through.py', clones, named['cocotb'])]
    with concurrent.futures.ThreadPoolExecutor() as pool:
        found = set().union(*pool.map(listed, jobs))
    keys = [(r['kind'], r['repo'], r['file'], r['class']) for r in drivers + discarded]
    errors += [f'twice: {k}' for k, n in collections.Counter(keys).items() if n > 1]
    errors += [f'listed, but in neither file: {k}' for k in sorted(found - set(keys))]
    errors += [f'in a file, but not listed: {k}' for k in sorted(set(keys) - found)]
    errors += unread
    errors += [f'same text twice: {k[0]} {k[1]}' for k, n in collections.Counter(bodies).items() if n > 1]
    errors += [f'no reason: {r["class"]}' for r in discarded if not r['reason']]
    for e in errors:
        print('ERROR', e)
    print(f'classes listed: {len(found)}, drivers: {len(drivers)}, discarded: {len(discarded)}, errors: {len(errors)}')
    for kind in ('uvm', 'cocotb'):
        mine = [r for r in drivers if r['kind'] == kind]
        dep = [r for r in mine if r['A'] != '0']
        c = collections.Counter(r['C'] for r in dep)
        b = collections.Counter(r['B'] for r in dep)
        print(f'{kind};drivers;{len(mine)};depend;{len(dep)};A1;{sum(r["A"] == "1" for r in dep)};A2;{sum(r["A"] == "2" for r in dep)}'
              f';stesso;{b["stesso"]};dopo;{b["dopo"]};lento;{b["lento"]}' + ''.join(f';{k};{c[k]}' for k in ANSWERS)
              + f';reads_back;{sum(r["reads_back"] == "yes" for r in dep)};reads_back with A=0;{sum(r["reads_back"] == "yes" for r in mine) - sum(r["reads_back"] == "yes" for r in dep)}')
    print(f'cocotb functions that write signals without a driver: {sum(functions.values())}, {functions["cocotb__cocotb"]} of them in cocotb itself')
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
