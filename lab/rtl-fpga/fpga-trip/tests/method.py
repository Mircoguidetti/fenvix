#!/usr/bin/env python3
"""Does trip.c find the true trip? Simulated FPGAs (the generator of AWS in Verilator) around a fake memory whose times we choose, different for each FPGA.
  method.py <trip built by sim/build.sh> [--mutants]         about a minute on 4 CPUs
Each case: the mean of the two ways between two FPGAs must be the true one, over the same news, taken from the bus, within 25 ns (six cycles: the inside of the generator) with one
read in flight; with more, not under it and not over it by more than one read. Half of the cases answer the reads out of order.
Faults of the memory must end in an error, never in a number. --mutants, a run of its own: trip.c with one mistake at a time; every mistake must be seen."""
import collections
import concurrent.futures
import os
import random
import re
import subprocess
import sys
import tempfile
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
NEAR = 25


def run(trip, args, **env):
    truth = tempfile.mktemp()
    p = subprocess.run([trip, *args], env={**os.environ, 'SIM_TRUTH': truth, **env}, capture_output=True, text=True, timeout=600)
    rows = [line.split(' ') for line in open(truth).read().splitlines()] if os.path.exists(truth) else []
    if rows:
        os.unlink(truth)
    return p.returncode, p.stdout, rows


def fields(line):
    return dict(x.split('=') for x in line.split('|') if '=' in x)


def case(trip, seed):
    """One setting for all the FPGAs; returns the errors found and the distances from the truth."""
    rng = random.Random(seed)
    n = rng.choice((1, 2, 2, 2, 2, 3))
    env = {k: ','.join(str(rng.randint(*r)) for _ in range(n)) for k, r in (('SIM_W', (60, 300)), ('SIM_ACK', (20, 60)), ('SIM_U', (60, 250)), ('SIM_D', (60, 250)), ('SIM_C', (40, 400)))}
    env['SIM_JITTER'] = str(rng.choice((0, 20)))
    if seed % 2:                                                            # a later read may be answered before
        env['SIM_REORDER'], env['SIM_JITTER'] = '1', '20'
    flight, load = rng.choice(('1', '1', '16', '64', '256')), n > 1 and rng.random() < 0.5
    many = 150 if flight == '1' and env['SIM_JITTER'] != '0' else 60        # the noise of the mean must stay well under NEAR
    skip = many // 2 + 1                                                    # the first ones are for learn_limit()
    code, out, rows = run(trip, ['--boards', str(n), '--samples', str(many), '--inflight', flight] + ['--load'] * load, **env)
    if code or 'ERRORE' in out:
        return [f'seed {seed}: exit {code}\n{out}'], [], []
    order = collections.defaultdict(list)                                   # truth, in the order of the runs: without load first
    for a, b, t in rows:
        order[a, b].append(float(t))
    bad, exact, most, found, ones = [], [], [], {}, {}
    for line in out.splitlines():
        m = re.match(r'FNX\|TRIP\|tail\|board=(\d)', line)
        if m:
            ones[m[1], fields(line)['load']] = float(fields(line)['one_read'])
        m = re.match(r'FNX\|TRIP\|(same|pair)\|(\d)-(\d)\|', line)
        if m:
            f = fields(line)
            found[m[2], m[3], f['load']] = float(f['mean']), f
    if len(found) != (n + n * (n - 1)) + (n * (n - 1) if load else 0):
        bad.append(f'seed {seed}: {len(found)} rows')
    for (a, b, on), (_, f) in found.items():
        if a > b:
            continue
        def true(x, y):
            v = order[x, y][(skip + many) * int(on):(skip + many) * (int(on) + 1)][skip:]
            return sum(v) / many if len(v) == many else float('nan')
        mine = (found[a, b, on][0] + found[b, a, on][0]) / 2
        d = mine - (true(a, b) + true(b, a)) / 2
        (exact if flight == '1' else most).append(d)
        one = max(ones[b, on], ones[a, on])
        if not (abs(d) <= NEAR if flight == '1' else -NEAR <= d <= one + NEAR):
            bad.append(f'seed {seed}: {a}-{b} load={on} inflight={flight}: {mine:.0f} instead of {mine - d:.0f}')
    return bad, exact, most


FAULTS = (('lost', 'never saw the news'), ('torn', 'arrived in pieces'), ('slverr', 'answers with an error|wrong data|in pieces'))


def faults(trip):
    bad = []
    for name, words in FAULTS:
        code, out, _ = run(trip, ['--boards', '2', '--samples', '60', '--inflight', '64', '--pairs', '0-1'], SIM_FAULT=name)
        if code != 1 or not re.search(words, out) or '|pair|' in out:
            bad.append(f'fault {name}: exit {code}\n{out}')
    return bad


def nowait(trip):
    """One read in flight, less the mean wait: write + answer, whatever the time of the request."""
    bad = []
    for u in ('60', '250'):
        code, out, _ = run(trip, ['--boards', '1', '--samples', '400', '--inflight', '1'], SIM_W='140', SIM_D='170', SIM_U=u)
        f = fields(out.splitlines()[-2])
        if code or not abs(float(f['nowait']) - 4 * (140 + 170)) <= 60:
            bad.append(f'nowait with U={u}: {f["nowait"]} instead of {4 * (140 + 170)}')
    return bad


def paused(trip):
    """The host stops for 1.5 us just before 1 start in 100: those samples are taken again, and the longest trip stays the true one."""
    code, out, rows = run(trip, ['--boards', '1', '--samples', '1000', '--inflight', '1'], SIM_PAUSE='375')
    f, end = fields(out.splitlines()[-2]), fields(out.splitlines()[-1])
    slow, text, _ = run(trip, ['--boards', '2', '--samples', '60', '--inflight', '1', '--pairs', '0-1', '--load'], SIM_SLOW='20')
    if slow or text.count('|pair|') != 4:                                  # starts slower after a wait: normal on a real CPU, the run must not be lost
        return [f'slow starts: {text}']
    if 'mean_exact' not in out or text.count('mean_approx') != 2:            # the two rows with the load
        return [f'labels: {out} {text}']
    for one_in, flight, label in (('5', '1', 'mean_approx'), ('2', '1', 'mean_approx'), ('5', '16', 'at_most_approx')):
        noisy, text, _ = run(trip, ['--boards', '2', '--samples', '100', '--inflight', flight, '--pairs', '0-0,0-1'], SIM_PAUSE='375', SIM_PAUSE_ONE_IN=one_in)
        if noisy or text.count(f'|{label}') != 3:
            return [f'a host that is not quiet: {text}']
    if code or int(end['taken_again']) < 5 or abs(float(f['max']) - max(float(t) for _, _, t in rows)) > 100:
        return [f'pauses of the host: {out}']
    return []


MUTANTS = (('the tail is not taken away', 'v[k] = x - tail;', 'v[k] = x - 0 * tail;'),
           ('the starts are not taken away', 'return timer - (tw - tr);', 'return timer - 4000;'),
           ('one read counted as tail', 'body(v, ok)) - *one;', 'body(v, ok));'),
           ('pieces are not looked at', 'if (torn(b, fresh))', 'if (torn(b, fresh) && 0)'),
           ('a missing news is not an error', 'FAIL("board %d never saw the news", b);', ''),
           ('answers with an error are not looked at', 'if (e) FAIL', 'if (0) FAIL'),
           ('the second way is the first again', 'one_way(b, a, inflight, tail[a], ba)', 'one_way(a, b, inflight, tail[b], ba)'),
           ('pauses of the host are not looked at', '<= limit_ns ? t', '<= 1e9 ? t'),
           ('a host that is not quiet is not said', 'loose = p95 >', 'loose = 0 * p95 >'),
           ('nowait takes away a whole read', 'skew - one / 2', 'skew - one'),
           ('the tail of the other board', 'one_way(a, b, inflight, tail[b], ab)', 'one_way(a, b, inflight, 0, ab)'))

BUILD = threading.Lock()


def mutant(i, built):
    name, old, new = MUTANTS[i]
    text = open(os.path.join(HERE, '..', 'trip.c')).read()
    assert text.count(old) == 1, name
    out = tempfile.mkdtemp(prefix='trip-mutant-')
    for f in ('obj', 'v.o', 'vt.o'):
        os.symlink(os.path.join(built, f), os.path.join(out, f))
    c = os.path.join(HERE, '..', f'.mutant{i}.c')
    open(c, 'w').write(text.replace(old, new).replace('#include "boards.h"', '#include "boards.h"\n#pragma GCC diagnostic ignored "-Wunused"\n'))
    try:
        with BUILD:                                                         # git, inside, takes one at a time
            subprocess.run(['bash', os.path.join(HERE, '..', 'sim', 'build.sh'), out], env={**os.environ, 'TRIP_C': os.path.basename(c)}, check=True, capture_output=True, text=True)
    finally:
        os.unlink(c)
    trip = os.path.join(out, 'trip')
    return name, bool(faults(trip) or nowait(trip) or paused(trip) or any(case(trip, s)[0] for s in range(8)))


def mutants(trip, pool):
    seen = list(pool.map(lambda i: mutant(i, os.path.dirname(trip)), range(len(MUTANTS))))
    print(f'mistakes in trip.c: {len(seen)}, seen: {sum(s for _, s in seen)}', *(f'not seen: {n}' for n, s in seen if not s), sep='\n')
    sys.exit(not all(s for _, s in seen))


def main():
    trip = os.path.abspath(sys.argv[1])
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        if '--mutants' in sys.argv:
            return mutants(trip, pool)
        done = list(pool.map(lambda s: case(trip, s), range(40)))
        bad = [b for d in done for b in d[0]] + faults(trip) + nowait(trip) + paused(trip)
        exact, most = ([x for d in done for x in d[k]] for k in (1, 2))
        print(f'cases: {len(done)}, wrong: {len([1 for d in done if d[0]])}, distance from the true trip, one read in flight: {len(exact)} pairs, {min(exact):.0f} to {max(exact):.0f} ns; more, where it is AT MOST: {len(most)} pairs, {min(most):.0f} to {max(most):.0f} ns; out of order with several reads in flight: {sum(bool(d[2]) for d in done[1::2])} cases; faults of the memory: {len(FAULTS)}')
    print('\n'.join(bad) or 'all right')
    sys.exit(bool(bad))


main()
