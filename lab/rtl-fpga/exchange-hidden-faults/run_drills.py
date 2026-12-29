"""Runs drills. Usage: run_drills.py [names] [--right] [--faults] [--cut] [--seeds 1] [--processes 3] [--out results.jsonl] [--cross results.jsonl]
--right: on the right circuit, with every FPGA in the place of the real one and from both starts; --faults: each drill on the circuits it must see broken; --cut: the same without the ingredient;
--cross: the faults that in those results never give a wrong value in silence, or are not there, each on every drill that is not its own (without the long ones and `clocks_`): one of them
may do worse than what its own drill shows. Whether it does is for check.py to say;
--measured: with the memory of the host as fast as it was measured on the board, whatever the drill asks for, and its slow registers"""
import argparse
import concurrent.futures
import json
import time

import drills

STARTS = (65527, 32759)


def one(job):
    kind, name, fault, real, seed, run, *measured = job
    begin = time.time()
    seen, t = drills.run(name, fault=fault, real=real, seed=seed, run=run, cut=kind == 'cut', measured=bool(measured))
    referee = t.b.referee() if t.b else (0, '')
    row = dict(kind=kind, drill=name, fault=fault, real=real, seed=seed, run=run, measured=bool(measured), seen=seen and seen.kind, text=seen and seen.text, referee=referee[1] if referee[0] else None,
               cycles=t.b.cycle if t.b else 0, seconds=round(time.time() - begin, 1), programs=t.programs, version=drills.version())
    return row


def good(x):
    """a broken circuit must be seen; the right one, and every one without the ingredient, must pass, and nobody must break the rules of the bus with the right one"""
    if x['kind'] == 'faults':
        return x['seen'] not in (None, 'missed')
    if x['kind'] == 'cross':
        return True
    return x['seen'] is None and bool(x['fault'] or not x['referee'] or drills.DRILLS[x['drill']].nowhere and 'out of place at 0x4' in x['referee'])


def crossed(name):
    return not drills.DRILLS[name].long and not name.startswith('clocks_')


def cross(names, a):
    with open(a.cross, encoding='utf-8') as f:
        bad = {x['fault'] for x in map(json.loads, f) if x['kind'] == 'faults' and x['seen'] == 'silent'}
    for n in filter(crossed, names):
        d = drills.DRILLS[n]
        for s in range(1, a.seeds + 1):
            for f in drills.B.HIDDEN:
                if f not in bad and f not in d.sees:
                    yield 'cross', n, f, s % d.F, s, STARTS[s % 2]


def jobs(names, a):
    m = (True,) if a.measured else ()
    for n in names:
        d = drills.DRILLS[n]
        for s in range(1, a.seeds + 1):
            for real in range(d.F) if a.places else (s % d.F,):
                for run in STARTS if a.places else (STARTS[s % 2],):
                    if a.right:
                        yield 'right', n, None, real, s, run, *m
                    if a.right and a.cut:
                        yield 'cut', n, None, real, s, run, *m
                    for f in d.sees if not a.right else ():
                        if a.faults and real not in d.blind:
                            yield 'faults', n, f, real, s, run, *m
                        if a.cut:
                            yield 'cut', n, f, real, s, run, *m


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('names', nargs='*')
    for x in ('right', 'faults', 'cut', 'places'):
        p.add_argument('--' + x, action='store_true')
    p.add_argument('--measured', action='store_true')
    p.add_argument('--cross')
    p.add_argument('--seeds', type=int, default=1)
    p.add_argument('--processes', type=int, default=3)
    p.add_argument('--out', help='the results are added here, one line each')
    a = p.parse_args()
    names = [n for n in drills.DRILLS if not a.names or any(x in n for x in a.names)]
    out = open(a.out, 'a', encoding='utf-8') if a.out else None
    with concurrent.futures.ProcessPoolExecutor(a.processes) as e:
        for x in e.map(one, cross(names, a) if a.cross else jobs(names, a)):
            if out:
                out.write(json.dumps(x, ensure_ascii=False) + '\n')
            print('ok ' if good(x) else 'BAD', x['kind'], x['drill'], f'[{x["fault"]}]' if x['fault'] else '', f'real {x["real"]} seed {x["seed"]} run {x["run"]}:',
                  f'{x["seen"]}: {x["text"][:170]}' if x['seen'] else 'nothing seen', f'| referee: {x["referee"][:100]}' if x['referee'] else '', f'({x["cycles"]} cycles, {x["seconds"]} s)', flush=True)
