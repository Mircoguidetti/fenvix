"""The measure of the batches (PIANO-lotti-invii.md §5): the period of the 64-core Rocket and of lr10, with the program of today and with the XSENDs that
leave early. It starts from the partitions already made (NOME.lavoro of a run of `compila4.py`), which it only reads: only the schedules are done again.

Usage: python measure_exchange.py ROCKET.lavoro LR10.lavoro --out FOLDER [--processes 2]
Writes FOLDER/measure.txt and FOLDER/measure.json. Cycles and counts only: they do not depend on the machine.
"""
import argparse
import collections
import json
import math
import os
import pickle
import re
import sys
import time
import types
from fractions import Fraction

import batches as B
import check_batches as CB
import compila4 as C
import documento
import isa as ISA
import processi as PR
import tempi

sys.path.insert(0, os.path.join(C.percorsi.LAB, 'core-v4', 'modello'))
import carica4  # noqa: E402  (used from outside: the delivery of the v4 core)

MOST = (1, 2, 3, 6)
# X with the data inside; X without the rows that the busiest FPGA of the Rocket writes in 157 or 235 cycles (§5)
ROCKET = ((1700, 157), (2666, 235))
LR10 = ((1378, 157), (2288, 235))
BEFORE = {1700: (4677, 4114), 2666: (5643, 5080)}             # quota-scambio/RISULTATI.md §4, a0: all together, each at its own pace


def load(path):
    with open(path, 'rb') as h:
        return pickle.load(h)


def light(work, p):
    """what `batches.receivers` needs of an FPGA."""
    q = load(os.path.join(work, f'fpga{p}.pkl'))
    return types.SimpleNamespace(p=q.p, esporta=q.esporta, arrivi=q.arrivi, W=types.SimpleNamespace(stato=q.W.stato))


def schedule(a):
    """one partition, with the schedule of each X (0: that of today), saved in `out`. -> [numbers and sends]."""
    work, out, name, receivers, L, N, exchanges = a
    r = load(os.path.join(work, name))
    q = load(os.path.join(work, f'fpga{r["p"]}.pkl'))
    q.receivers = receivers
    o, W, table, rows = types.SimpleNamespace(L=L, R=2048, Rn=256, N=N, batches_per_pair=1, row_cost=Fraction(0), exchange=0), C.senza_non_lette(q), ISA.leggi_tabella(), []
    for X in (0, *exchanges):
        t0 = time.time()
        part, _div, info = C.candidato(q, W, r['div'], o, table, exchange=X)
        if X == 0 and (part != r['parte'] or info['giri']):
            raise SystemExit(f'{name}: with X = 0 it is not the saved program')
        x = dict(p=r['p'], seme=r['seme'], passi=r['passi'], exchange=X, file=os.path.join(out, name.replace('.pkl', f'-{X}.pkl')),
                 **{k: info[k] for k in ('vcpl', 'ultimo_xsend', 'sends', 'giri', 'massimi', 'programma')}, seconds=time.time() - t0)
        with open(x['file'], 'wb') as h:
            pickle.dump(part, h, protocol=4)
        rows.append(x)
    return rows


def choose(found, X, most, cost, L, early=True):
    """the candidate of each FPGA for that exchange, as `compila4.py` does; early=False: the program of today."""
    out = {}
    for p in sorted({x['p'] for x in found}):
        some = [x for x in found if x['p'] == p and x['exchange'] in ((0, X) if early else (0,))]
        for x in some:
            x['period'] = B.period(x['vcpl'], B.ends(x['sends'], B.cut(x['sends'], most, cost), cost), L, X)
        out[p] = min(some, key=C.order_by_period if early else C.ordine)
    return out


def periods(chosen, X, most, cost, L):
    ends = {p: B.ends(x['sends'], B.cut(x['sends'], most, cost), cost) for p, x in chosen.items()}
    vcpls = {p: x['vcpl'] for p, x in chosen.items()}
    return max(B.period(vcpls[p], e, L, X) for p, e in ends.items()), B.own_pace(vcpls, ends, L, X)


def finished(chosen, states, X, most, cost):
    """the whole program, its batches and their check. -> (facts, steps of delivery of each FPGA)."""
    parts = [load(chosen[p]['file']) if p in chosen else None for p in range(max(chosen) + 1)]
    doc, prog = documento.unisci(parts, len(parts), states)
    words = {k: v for x in parts if x for k, v in C.words_of(x).items()}
    x = B.content(doc, {p: q['vcpl'] for p, q in chosen.items()}, {p: q['sends'] for p, q in chosen.items()}, words, X, most, cost)
    errors, _warnings, facts = CB.check(doc, prog, x, X, most, cost)
    if errors:
        raise SystemExit(f'the check of the batches: {errors}')
    v = carica4.Caricatore.__new__(carica4.Caricatore)
    v.p, v.lim, v.consegna = types.SimpleNamespace(lotti=x['lotti']), dict(carica4.LIMITI), {}
    v.arrivi = {f: [carica4.Lotto(i, 'stato', len(b['voci'])) for i, b in enumerate(x['lotti']) if b['a'] == f] for f in range(len(parts))}
    for f in v.arrivi:
        v._consegna(f)
    return facts, {f: len(v.consegna[f]) for f in v.arrivi}, len(x['lotti'])


def road_b(chosen, delivery, X, L):
    """`conti_d4.b`, one FPGA at a time: the delivery is done with the engine stopped."""
    return max((4 + max(x['vcpl'] + delivery[p] + 28, x['ultimo_xsend'] + L + X), p) for p, x in chosen.items())


def last(chosen):
    return max(x['ultimo_xsend'] for x in chosen.values())


def measure(name, work, out, L, N, cases, cost_of, processes, say):
    """cases: (X, cycles that the busiest FPGA of the Rocket writes). cost_of: {those cycles: cost of a row}, filled by the Rocket."""
    os.makedirs(out, exist_ok=True)
    names = sorted(n for n in os.listdir(work) if re.fullmatch(r'cand-\d+-\d-\d+\.pkl', n))
    who = B.receivers([x for _p, x in sorted(PR.in_processi(lambda p: light(work, p), sorted({int(n.split('-')[1]) for n in names}), 1))])
    rows = {p: sum(B.rows(n) for n in collections.Counter(g for to in d.values() for g in to).values()) for p, d in who.items()}
    busiest = max(rows.values())
    for _X, writes in cases:
        cost_of.setdefault(writes, Fraction(writes, busiest))
    without = {X: X - math.ceil(cost_of[w] * busiest) for X, w in cases}
    say(f'\n## {name}: {len(names)} partitions, rows of 64 bytes sent by each FPGA with one batch per pair {rows}')
    found, t0 = [], time.time()
    for _a, some in PR.in_processi(schedule, [(work, out, n, who[int(n.split('-')[1])], L, N, sorted({*without, *without.values()})) for n in names], processes,
                                   lambda a: a[2]):
        found += some
    found.sort(key=lambda x: (x['p'], x['passi'], x['seme'], x['exchange']))
    say(f'{len(found)} schedules in {time.time() - t0:.0f} s, {max(x["seconds"] for x in found):.1f} s the slowest; fixes of the registers: '
        f'{sum(x["giri"] > 0 for x in found)}; at most {max(x["massimi"][1] for x in found)} registers of the network')
    with open(os.path.join(work, 'stati.json'), encoding='utf-8') as h:
        states = json.load(h)
    numbers = []
    for X, w in cases:
        for exchange, cost in ((X, Fraction(0)), (without[X], cost_of[w])):
            for most in MOST if cost else (1,):
                line = {'chip': name, 'X': X, 'exchange': exchange, 'row_cost': str(cost), 'batches': most}
                for which, early in (('today', False), ('early', True)):
                    chosen = choose(found, exchange, most, cost, L, early)
                    a, b = periods(chosen, exchange, most, cost, L)
                    facts, delivery, n = finished(chosen, states, exchange, most, cost)
                    line[which] = {'period': float(a), 'own_pace': float(b), 'vcpl': max(x['vcpl'] for x in chosen.values()), 'last_xsend': last(chosen), 'batches': n,
                                   'steps_of_collection': max(facts['steps'].values()), 'queue': max(facts['queue'].values()), 'steps_of_delivery': max(delivery.values()),
                                   'per_fpga': {p: [x['vcpl'], x['ultimo_xsend'], x['seme'], x['passi'], x['exchange'], float(x['period'])] for p, x in chosen.items()}}
                    if not cost:
                        line[which]['road_b'], line[which]['road_b_fpga'] = road_b(chosen, delivery, exchange, L)
                numbers.append(line)
                t, e = line['today'], line['early']
                say(f'X {exchange}, row cost {float(cost):.4f}, K {most}: period {t["period"]:.1f} -> {e["period"]:.1f} ({100 * (e["period"] / t["period"] - 1):+.1f} %), own pace '
                    f'{t["own_pace"]:.1f} -> {e["own_pace"]:.1f}, VCPL {t["vcpl"]} -> {e["vcpl"]}, last XSEND {t["last_xsend"]} -> {e["last_xsend"]}, batches {e["batches"]}, '
                    f'collection {e["steps_of_collection"]} steps, queue {e["queue"]}'
                    + (f', road B {t["road_b"]} -> {e["road_b"]} (FPGA {e["road_b_fpga"]}, delivery {e["steps_of_delivery"]} steps)' if not cost else ''))
                if name == 'Rocket' and not cost:
                    for what, now, before in zip(('all together', 'own pace'), (e['period'], e['own_pace']), BEFORE[X]):
                        say(f'   {what}: {now:.1f} against {before} of quota-scambio: {100 * (now / before - 1):+.2f} % -> {"PASSES" if now <= 1.01 * before else "TOO LONG"}')
    return numbers


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('rocket')
    a.add_argument('lr10')
    a.add_argument('--out', required=True)
    a.add_argument('--processes', type=int, default=2)
    x = a.parse_args()
    os.makedirs(x.out, exist_ok=True)
    tempi.libreria()
    lines, cost_of, numbers = [], {}, []

    def say(text):
        print(text, flush=True)
        lines.append(text)
    for name, work, cases in (('Rocket', x.rocket, ROCKET), ('lr10', x.lr10, LR10)):
        numbers += measure(name, work, os.path.join(x.out, name), 14, 4, cases, cost_of, x.processes, say)
    for name in ('Rocket', 'lr10'):                           # the smallest K within 1 % of the best period, with every X that has a cost per row
        enough = [min(most for most in MOST if x[most] <= 1.01 * min(x.values())) for x in
                  ({n['batches']: n['early']['period'] for n in numbers if n['chip'] == name and n['X'] == X and n['row_cost'] != '0'} for X in {n['X'] for n in numbers if n['chip'] == name})]
        say(f'\nsmallest K within 1 % of the best, {name}: {max(enough)}')
    with open(os.path.join(x.out, 'measure.txt'), 'w', encoding='utf-8') as h:
        h.write('\n'.join(lines) + '\n')
    with open(os.path.join(x.out, 'measure.json'), 'w', encoding='utf-8') as h:
        json.dump(numbers, h, indent=1)


if __name__ == '__main__':
    main()
