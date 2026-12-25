"""Two reports of the compiler side by side (in the pairs of make_results.sh the first is today's split or the first seed of the split): the differences and percentages the sheet quotes.
Usage: python3 compare.py FIRST.rapporto.json SECOND.rapporto.json"""
import json
import sys


def read(name):
    d = json.load(open(name))
    plain = [c for c in d['candidati'] if 'vcpl' in c and not c.get('exchange')]
    early = [c for c in d['candidati'] if 'vcpl' in c and c.get('exchange')]
    return d, plain, early


def pct(a, b):
    return f'{100 * (b - a) / a:+.1f} %'


(da, pa, ea), (db, pb, eb) = read(sys.argv[1]), read(sys.argv[2])
fpgas = sorted({c['p'] for c in pa})
seeds = sorted({c['seme'] for c in pa} & {c['seme'] for c in pb})   # only the seeds both runs have
ia, ib = [max(c['istruzioni'] for c in d['scelti']) for d in (da, db)]
ma, mb = [sum(c['istruzioni'] for c in d['scelti']) / len(d['scelti']) for d in (da, db)]
print(f'fullest FPGA: {ia} -> {ib} ({pct(ia, ib)}); above the mean: {100 * (ia / ma - 1):.1f} % -> {100 * (ib / mb - 1):.1f} %')
ba, bb = [max(min(c['vcpl'] for c in p if c['p'] == f) for f in fpgas) for p in (pa, pb)]
print(f'calculation, best seed of each FPGA: {ba} -> {bb} ({pct(ba, bb)}, {bb - ba:+d} cycles)')
for k in seeds:
    a, b = [max(c['vcpl'] for c in p if c['seme'] == k) for p in (pa, pb)]
    print(f'calculation, seed {k} alone: {a} -> {b} ({pct(a, b)})')
for name, p in (('first', pa), ('second', pb)):
    w = max(max(c['vcpl'] for c in p if c['p'] == f) - min(c['vcpl'] for c in p if c['p'] == f) for f in fpgas)
    print(f'calculation, widest distance between the seeds of one FPGA, {name}: {w}')
for name, d in (('first', da), ('second', db)):
    over = [100 * (c['programma'] / (c['istruzioni'] / 324) - 1) for c in d['scelti']]
    print(f'longest program of a core above the mean of its FPGA (324 cores), {name}: {min(over):.1f}-{max(over):.1f} %')
if ea and eb:
    a, b = da['batches']['period'], db['batches']['period']
    print(f'period with the exchange: {a} -> {b} ({pct(a, b)}, {b - a:+d} cycles)')
    for k in seeds:
        a, b = [max(c['period'] for c in e if c['seme'] == k) for e in (ea, eb)]
        print(f'period, seed {k} alone: {a} -> {b} ({pct(a, b)})')
    for name, d in (('first', da), ('second', db)):
        x, lat = d['batches']['exchange'], d['opzioni']['L']
        road = {c['p']: c['ultimo_xsend'] + lat + x for c in d['scelti']}
        own = sorted(c['p'] for c in d['scelti'] if c['vcpl'] > road[c['p']])
        print(f'{name}: longest exchange road {max(road.values())}, period {d["batches"]["period"]}; FPGAs held by their own calculation: {" ".join(map(str, own)) or "none"}')
    for name, e in (('first', ea), ('second', eb)):
        rows = {f: [c['ultimo_xsend'] for c in sorted(e, key=lambda c: c['seme']) if c['p'] == f] for f in fpgas}
        for f in fpgas:
            print(f'last sends, {name}, FPGA {f}: {" ".join(map(str, rows[f]))}')
        late = sorted(fpgas, key=lambda f: -min(rows[f]))[:2]
        rest = [s for f in fpgas if f not in late for s in rows[f]]
        top = [s for f in late for s in rows[f]]
        print(f'last sends, {name}: all {min(min(r) for r in rows.values())}-{max(max(r) for r in rows.values())}; the two latest FPGAs {late[0]} and {late[1]}: {min(top)}-{max(top)}; '
              f'the other six: {min(rest)}-{max(rest)}; from the latest to the other six: {max(min(rows[f]) for f in late) - max(rest)} with the best seed, {max(top) - max(rest)} with the worst')
