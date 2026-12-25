#!/usr/bin/env python3
"""Does regola.py still say the same about the synthesis of 24/12?   same_rule.py OLD NEW      two checkouts; rc 1 if a run of that format is read in another way
The file of that run is not in the repository. So the two versions read: every run that the old one makes for its own tests, and runs written here with the
clocks of 24/12 (lavori-lanciabili/synthesis_numbers.csv), in the format of that day: no size, no form, one clock."""
import csv
import importlib.util
import os
import re
import sys

sys.dont_write_bytecode = True
START = 'FNX|INIZIO|2026-12-24T18:00:00Z|m7i|commit=0123456789ab|16 cpu\n'
ENDS = ('post_route: collegato tutto', 'post_route.VIOLATED: collegato tutto', 'post_route: NON COLLEGATO TUTTO, numeri solo indicativi', 'post_place: collegato tutto')


def load(root, name):
    folder = os.path.join(root, 'lab', 'rtl-fpga', 'core-v4-shell')
    sys.path.insert(0, folder)
    spec = importlib.util.spec_from_file_location(name, os.path.join(folder, 'regola.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    sys.path.pop(0)
    return m


def said(read, x):
    try:
        return read(*x[0], **x[1])
    except (Exception, SystemExit) as e:
        return f'{type(e).__name__}: {e}'


def main():
    old, new = load(sys.argv[1], 'old_rule'), load(sys.argv[2], 'new_rule')
    read, runs = old.from_run, []

    def write_down(*a, **k):
        runs.append((a, k))
        return read(*a, **k)
    old.from_run = write_down
    old.check_runs()
    with open(os.path.join(sys.argv[1], 'lab', 'rtl-fpga', 'lavori-lanciabili', 'synthesis_numbers.csv'), encoding='utf-8') as f:
        v = {r['name']: r['value'] for r in csv.DictReader(f)}
    real = []
    for end in ENDS:
        text = (f'FNX|regola|finale|S={v["clock_S"]}|oggi={v["clock_today"]}|scambio={v["clock_exchange"]}|host={v["clock_host"]}|conto_pezzi=65.00%|conto_severo=65.00%|errori=0|{end}')
        text = f'{START}{text}\nFNX|FINE|61min|build=codice_0|righe={len(re.findall(r"^ *FNX[|]", text, re.M)) + 2}|errori=0|impronta={old.fingerprint(START + text)}'
        real += [((text, again), {}) for again in ('0', '1', '2')]
    today = [x for x in runs if 'FNX|taglia' not in x[0][0] and '|clock=' not in x[0][0]]
    wrong = [x for x in real + today if said(read, x) != said(new.from_run, x)]
    other = [x for x in runs if x not in today and said(read, x) != said(new.from_run, x)]
    print(f'{len(real)} runs with the clocks of 24/12 and {len(today)} of the tests in the format of that day: {len(wrong)} read in another way')
    print(f'{len(runs) - len(today)} runs in the format of today: {len(other)} read in another way')
    for x in (wrong + other)[:3]:
        print(f'  before: {said(read, x)[-330:]}\n  now:    {said(new.from_run, x)[-330:]}')
    print(f'\nthe answer for the clocks of 24/12:\n{said(new.from_run, real[3])}')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
