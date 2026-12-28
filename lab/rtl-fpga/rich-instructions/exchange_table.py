#!/usr/bin/env python3
"""The table of docs/rtl-fpga/clock-250/RISULTATI-3.md §5 from results/lr10-exchange-2600.txt: cycles of lr10 with the search as it was (the first six tries) and with --more-aims."""
import json
import os
import re
import statistics

text = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'results', 'lr10-exchange-2600.txt'), encoding='utf-8').read()
tried, new = {}, {}
for what, kind, seed, x in re.findall(r'^(TRIED|RESULT) (rich|today) (\d) (\{.*)$', text, re.M):
    k, x = (kind, int(seed)), json.loads(x)
    if what == 'RESULT':
        new[k] = x['cycles']
        assert x['longer_for_the_batches'] == 0
    else:
        tried.setdefault(k, []).append((x['part'], x['cycles']))
FIRST = [None, .25, .15, .35, .5, .75]                      # compile_multi.py: the search as it was tries these and stops
assert all([p for p, _c in t[:6]] == FIRST for t in tried.values())
old = {k: min(c for _p, c in t[:6]) for k, t in tried.items()}
assert all(new[k] == min(c for _p, c in t) for k, t in tried.items())
gain = {'everything': [], 'the step alone, old search': [], 'the step alone, new search': [], 'the search alone, instructions of today': []}
print('seed  today: old, new search   with the step: old, new search   the step alone: old, new search   all, against the search as it was')
for s in (1, 2, 3):
    a, b, c, d = old['today', s], new['today', s], old['rich', s], new['rich', s]
    for g, x, y in zip(gain.values(), (d, c, d, b), (a, a, b, a)):
        g.append(100 * (x / y - 1))
    print(f'{s}     {a} {b}                    {c} {d}                       {100 * (c / a - 1):+.1f} % {100 * (d / b - 1):+.1f} %                        {100 * (d / a - 1):+.1f} %')
for n, g in gain.items():
    print(f'median, {n}: {statistics.median(g):+.1f} %')
