#!/usr/bin/env python3
"""Does the replay pass an FPGA that is wrong? Every fault of the lists of the core (core-v4/guasti4.py: steps, collection, delivery) and of the exchange
(scambio-pcim/faults.py: the three modules) is put in the real circuit, one at a time. For each one and for each program:
  seen      replay_many stops it, with at least one FPGA in the place of the real one;
  MISSED    it does not, and yet the same program goes wrong when all the FPGAs are simulated with that fault;
  harmless  it does not, and the program goes right with all the FPGAs too: this program cannot show it.
A fault is seen if one of the programs shows it: whoever tries a real FPGA replays all of them, with the FPGA in every place. If no program shows it and one
goes wrong with it, it is a HOLE. The referee of the simulated bus says nothing here: on a real machine there is none.
Usage: circuit_faults.py [--part 0/1] [--processes 2] [words of a name ...]      not 0 if there is a hole. About 5 minutes for each fault: it runs on GitHub"""
import argparse
import concurrent.futures
import importlib.util
import os
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import record_replay as rr  # noqa: E402

PROGRAMS = [('early', 0, 2), ('dense', 32, 3), ('dense', 22, 2), ('dense', 2, 3), ('dense', 4, 8), ('long', 0, 2)]              # all of the same shape: one circuit to build
VCYCLES, TRIALS, BUSES = 30, 18, 6
CORE, EXCHANGE = os.path.join(rr.real_cores.CORE, 'rtl'), rr.real_cores.RTL


def module(path):
    spec = importlib.util.spec_from_file_location('list_of_' + os.path.basename(path)[:-3], path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def all_faults():
    """{name: (file, old, new, old, new ...)}"""
    core, exchange = module(os.path.join(rr.real_cores.CORE, 'guasti4.py')), module(os.path.join(rr.real_cores.ROOT, 'faults.py'))
    out = {'core, ' + k: (os.path.join(CORE, f), a, b) for k, (f, a, b) in core.GUASTI.items() if f in (core.S, core.R, core.K)}
    out.update({'exchange, ' + g[3]: (os.path.join(EXCHANGE, os.path.basename(g[0])), g[1], g[2], *g[4:]) for g in exchange.G if g[0] in (exchange.M, exchange.R, exchange.S)})
    return out


def replayed(name, i):
    """for program i: how many times it is stopped, and the first reason"""
    rr.BROKEN[name] = all_faults()[name]
    for kind, seed, n in PROGRAMS[i:i + 1]:
        with tempfile.TemporaryDirectory() as d:
            rec, seen, why = rr.Recorded(d, kind, seed, n, VCYCLES), 0, ''
            if (rec.lines >= 9) != (kind == 'long'):
                raise SystemExit(f'{kind} {seed} {n}: the longest lot has {rec.lines} lines')
            for real in range(n):
                for every in (1, 200):
                    p = rr.Replay(rec, real, 100 * seed + 2 * real + (every > 1), every=every, broken=name, turn_on=False)
                    p.how('no referee', 0, 0, 1)
                    try:
                        p.start()
                        rounds, e = p.many(TRIALS, 1)
                    except rr.Difference as x:
                        rounds, e = 0, str(x)
                    seen += rounds < TRIALS
                    why = why or e
            print(f'R|{seen}|{2 * n}|{" ".join(why.split())[:160]}', flush=True)


def whole(i):
    """for program i, all the FPGAs simulated (FNX4_RTL and FNXS_RTL say with which circuit): how many times it goes wrong"""
    for kind, seed, n in PROGRAMS[i:i + 1]:
        bad, why = 0, ''
        for bus in range(BUSES):
            with tempfile.TemporaryDirectory() as d:
                try:
                    rr.Recorded(d, kind, seed, n, VCYCLES, bus=bus)
                except Exception as x:         # a difference from the model, a run that does not end, a rule of the bus broken
                    bad, why = bad + 1, why or f'{type(x).__name__}: {x}'
        print(f'R|{bad}|{BUSES}|{" ".join(why.split())[:160]}', flush=True)


def child(what, name, env, build):
    """one process for each program: a circuit that breaks the rules of the bus can end the simulation itself, and that is not an answer of the replay"""
    out = []
    for i, program in enumerate(PROGRAMS):
        r = subprocess.run([sys.executable, os.path.abspath(__file__), '--' + what, name, str(i)], capture_output=True, text=True, timeout=3000,
                           env=dict(os.environ, **env, F2X_SILENT='1', F2X_BUILD=os.path.join(build, 'f2x'), FNXS_BUILD=os.path.join(build, 'fnxs')))
        line = next((x.split('|', 3) for x in r.stdout.splitlines() if x.startswith('R|')), None)
        if line:
            out.append((int(line[1]), int(line[2]), line[3]))
        elif r.returncode < 0:
            out.append((0, 1, 'the simulation ends') if what == 'replayed' else (1, 1, 'the simulation ends'))
        else:
            raise SystemExit(f'{name}, {what} {program}: exit code {r.returncode} {r.stdout[-500:]} {r.stderr[-3000:]}')
    return out


def one(name):
    t0, out, missed = time.time(), [], False
    with tempfile.TemporaryDirectory(prefix='circuit-') as d:
        replay, full = child('replayed', name, {}, os.path.join(d, 'replay')), None
        if any(not seen for seen, _of, _why in replay):
            path, *change = all_faults()[name]
            for folder in (CORE, EXCHANGE):
                shutil.copytree(folder, os.path.join(d, os.path.basename(os.path.dirname(folder))))
            copies = [os.path.join(d, os.path.basename(os.path.dirname(folder))) for folder in (CORE, EXCHANGE)]
            to = os.path.join(copies[os.path.dirname(path) == EXCHANGE], os.path.basename(path))
            open(to, 'w').write(rr.patches.patched(path, list(zip(change[::2], change[1::2]))))
            full = child('whole', name, {'FNX4_RTL': copies[0], 'FNXS_RTL': copies[1]}, os.path.join(d, 'whole'))
        for i, (kind, seed, n) in enumerate(PROGRAMS):
            seen, of, why = replay[i]
            if seen:
                out.append(f'{kind} {seed} {n}: seen {seen}/{of}')
            elif full[i][0]:
                missed = True
                out.append(f'{kind} {seed} {n}: MISSED, wrong {full[i][0]}/{full[i][1]} with all the FPGAs ({full[i][2]})')
            else:
                out.append(f'{kind} {seed} {n}: harmless')
        why = next((w for seen, _of, w in replay if seen), '')
    word = 'seen    ' if any(r[0] for r in replay) else 'HOLE    ' if missed else 'harmless'
    return word, f'{word} {name} | {"; ".join(out)} | {why[:120]} | {time.time() - t0:.0f} s'


def main():
    if sys.argv[1:2] == ['--replayed']:
        return replayed(sys.argv[2], int(sys.argv[3]))
    if sys.argv[1:2] == ['--whole']:
        return whole(int(sys.argv[3]))
    p = argparse.ArgumentParser()
    p.add_argument('--part', default='0/1')
    p.add_argument('--processes', type=int, default=2)
    p.add_argument('words', nargs='*')
    a = p.parse_args()
    i, n = map(int, a.part.split('/'))
    names = [x for x in all_faults() if not a.words or any(w in x for w in a.words)][i::n]
    count, missed = {}, 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for word, line in pool.map(one, names):
            count[word.strip()] = count.get(word.strip(), 0) + 1
            missed += 'MISSED' in line
            print(line, flush=True)
    print(f'{len(names)} faults, part {a.part}: ' + ', '.join(f'{v} {k}' for k, v in sorted(count.items())) + f'; missed by some program: {missed}')
    return 'HOLE' in count


if __name__ == '__main__':
    raise SystemExit(main())
