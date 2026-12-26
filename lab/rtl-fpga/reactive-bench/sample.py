"""Draws the drivers that another reader votes again without seeing the votes, and compares the two readings.

usage: python sample.py draw                 -> sample.csv on stdout: kind;repo;file;class, no votes
       python sample.py compare REREAD.csv   -> differences; REREAD has kind;repo;file;class;A;B;C;...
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


def draw():
    rng = random.Random(20261226)
    drivers = sorted(rows(HERE / 'drivers.csv'), key=lambda r: [r[k] for k in KEY])
    print(';'.join(KEY))
    for kind in ('uvm', 'cocotb'):
        for r in rng.sample([r for r in drivers if r['kind'] == kind], 12):
            print(';'.join(r[k] for k in KEY))


def compare(path):
    mine = {tuple(r[k] for k in KEY): r for r in rows(HERE / 'drivers.csv')}
    again = rows(path)
    different = dict.fromkeys('ABC', 0)
    for r in again:
        m = mine[tuple(r[k] for k in KEY)]
        for v in 'ABC':
            if r[v] != m[v]:
                different[v] += 1
                print(f'{r["repo"]} {r["class"]} {v}: here {m[v]}, reread {r[v]}')
    print(f'reread: {len(again)}; different: ' + ', '.join(f'{v} {n} ({100 * n / len(again):.0f}%)' for v, n in different.items()))


if __name__ == '__main__':
    draw() if sys.argv[1] == 'draw' else compare(sys.argv[2])
