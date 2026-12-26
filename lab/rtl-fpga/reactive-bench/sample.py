"""Draws the drivers that another reader votes again without seeing the votes, and compares the two readings.

usage: python sample.py draw SEED [EARLIER.csv...]  -> 24 drivers on stdout: kind;repo;file;class, no votes,
                                                 none of those in the EARLIER files
       python sample.py compare REREAD.csv [VOTES.csv]
                                              -> differences; REREAD has kind;repo;file;class;A;B;C;...
                                                 VOTES.csv: drivers.csv (default) or an older copy of it
`lento` counts as `dopo`: see PIANO.md, section 4.
"""
import csv
import pathlib
import random
import sys

HERE = pathlib.Path(__file__).parent
KEY = ('kind', 'repo', 'file', 'class')


def rows(path):
    with open(path, newline='') as f:
        return list(csv.DictReader(f, delimiter=';'))


def draw(seed, *earlier):
    rng = random.Random(int(seed))
    drivers = sorted(rows(HERE / 'drivers.csv'), key=lambda r: [r[k] for k in KEY])
    seen = {tuple(r[k] for k in KEY) for path in earlier for r in rows(path)}
    drivers = [r for r in drivers if tuple(r[k] for k in KEY) not in seen]
    print(';'.join(KEY))
    for kind in ('uvm', 'cocotb'):
        for r in rng.sample([r for r in drivers if r['kind'] == kind], 12):
            print(';'.join(r[k] for k in KEY))


def compare(path, votes=HERE / 'drivers.csv'):
    mine = {tuple(r[k] for k in KEY): r for r in rows(votes)}
    again = rows(path)
    different = dict.fromkeys('ABC', 0)
    depends = {'yes here, no there': 0, 'no here, yes there': 0}
    enough = back = 0
    for r in again:
        m = mine[tuple(r[k] for k in KEY)]
        if (r['A'] == '0') != (m['A'] == '0'):
            depends['no here, yes there' if m['A'] == '0' else 'yes here, no there'] += 1
        elif m['A'] != '0':
            enough += r['C'].startswith('sì') != m['C'].startswith('sì')
        back += r.get('reads_back', '-') != m.get('reads_back', '-')
        for v in 'ABC':
            if r[v].replace('lento', 'dopo') != m[v].replace('lento', 'dopo'):
                different[v] += 1
                print(f'{r["repo"]} {r["class"]} {v}: here {m[v]}, reread {r[v]}')
    print(f'reread: {len(again)}; different: ' + ', '.join(f'{v} {n} ({100 * n / len(again):.0f}%)' for v, n in different.items()))
    print(f'depends or not: {depends}; both depend, packets enough or not: {enough}; reads_back: {back if "reads_back" in again[0] else "not asked"}')


if __name__ == '__main__':
    {'draw': draw, 'compare': compare}[sys.argv[1]](*sys.argv[2:])
