#!/usr/bin/env python3
"""T0 of docs/rtl-fpga/lane-circuit/PIANO.md §5: without the lane (LANE = 0) the circuit is the one of before.

    same_net.py [--before COMMIT]                    rc 1 if a network is another one

The files of the commit and those of today go through Yosys up to its own cells (no mapping: that one depends on the order of the names), and the two networks are
compared cell by cell, whatever the names of the wires inside: each cell gets a fingerprint of its type, its parameters and the fingerprints of what drives its
inputs and reads its outputs, eight times over, starting from the ports. The one line of `fnx4_raccolta.sv` that corrects a
defect of before is a change of the circuit on purpose: with the file of before only the collection may be different."""
import argparse
import collections
import hashlib
import json
import multiprocessing
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, '..', 'core-v4-shell'), os.path.join(HERE, '..', 'core-v4-shell', 'aws')]
import stima_yosys as S  # noqa: E402

BEFORE = '270f477c3'
NEW = ('fnx5_lane.sv', 'fnx5_crossing.sv')
CL = [f for f in S.V4 if os.path.basename(f) not in NEW]            # as before: the two files of the lane are not even given to Yosys
CORE = [f for f in CL if '/core-v4/rtl/' in f or 'rf_diviso' in f or 'fnx_nodo' in f]
FIXED = 'lab/rtl-fpga/core-v4/rtl/fnx4_raccolta.sv'
P = {                                                             # not the core alone: it has two outputs more, which the machine without a lane does not read
    'machine 2 x 2, 5 stages': (CORE, 'fnx4_macchina', '-GL=5 -GNX=2 -GNY=2 -GHR=1 -GDP=3 -GDT=2'),
    'machine 3 x 2, 14 stages, no register on the host port': (CORE, 'fnx4_macchina', '-GL=14 -GNX=3 -GNY=2 -GHR=0 -GDP=2 -GDT=1'),
    'bridge and machine 2 x 2': (CL, 'fnx_cl', '-GL=14 -GNX=2 -GNY=2'),
}


def network(files, module, par, commit, today=()):
    """the fingerprints of the cells, how many times each, and the names of their outputs"""
    d = tempfile.mkdtemp(prefix='same-net-')
    try:
        for f in files:
            if commit and f not in today:
                text = subprocess.run(['git', '-C', ROOT, 'show', f'{commit}:{f}'], capture_output=True, check=True).stdout
                with open(os.path.join(d, os.path.basename(f)), 'wb') as o:
                    o.write(text)
            else:
                shutil.copy(os.path.join(ROOT, f), d)
        names = ' '.join(os.path.basename(f) for f in files if not f.endswith('.svh'))
        S.yosys(d, f'read_slang --threads 1 --top {module} {par} {names}; proc; flatten; opt -full; opt_dff; opt -full; opt_clean -purge; write_json n.json')
        with open(os.path.join(d, 'n.json'), encoding='utf-8') as f:
            m = json.load(f)['modules'][module]
    finally:
        shutil.rmtree(d, ignore_errors=True)
    h = lambda *x: hashlib.sha256(repr(x).encode()).hexdigest()[:16]
    cells = list(m['cells'].values())
    named = {}                                                  # bit -> a name, only for the messages
    for n, x in sorted(m['netnames'].items()):
        if not x.get('hide_name'):
            for i, b in enumerate(x['bits']):
                named.setdefault(b, (n, i))
    # inputs whose order means nothing: the bits of an OR, the choices of a $pmux (Yosys: at most one is on)
    ors = ('$reduce_or', '$reduce_bool', '$reduce_and', '$logic_not')

    def place(c, port, i):
        if port == 'A' and c['type'] in ors or port == 'S' and c['type'] == '$pmux':
            return 0
        return i % len(c['connections']['A']) if port == 'B' and c['type'] == '$pmux' else i

    def shape(c, port, x):
        if port == 'A' and c['type'] in ors:
            return sorted(x, key=repr)
        return None if c['type'] == '$pmux' and port in 'BS' else x
    source, readers = {}, collections.defaultdict(list)
    for n, p in m['ports'].items():
        for i, b in enumerate(p['bits']):
            if p['direction'] == 'input':
                source[b] = ('port', n, i)
            else:
                readers[b].append(('port', n, i))
    for k, c in enumerate(cells):
        for port, bits in c['connections'].items():
            for i, b in enumerate(bits):
                if not isinstance(b, int):
                    continue
                if c['port_directions'][port] == 'output':
                    source[b] = (k, port, i)
                else:
                    readers[b].append((k, port, place(c, port, i)))
    label = [h(c['type'], sorted((a, b) for a, b in c['parameters'].items() if a != 'MEMID')) for c in cells]
    for r in range(8):
        seen = lambda x: x if x[0] == 'port' else (label[x[0]], *x[1:])
        comes = lambda b: b if not isinstance(b, int) else seen(source.get(b, ('port', 'nobody', 0)))
        new = []
        for k, c in enumerate(cells):
            of = {port: [sorted(seen(x) for x in readers[b]) if c['port_directions'][port] == 'output' else comes(b) for b in bits] for port, bits in sorted(c['connections'].items())}
            pairs = sorted(((q, of['B'][i * len(of['A']):(i + 1) * len(of['A'])]) for i, q in enumerate(of['S'])), key=repr) if c['type'] == '$pmux' else None
            new.append(h(label[k], [(port, shape(c, port, x)) for port, x in of.items()], pairs))
        label = new
    where = collections.defaultdict(set)
    for k, c in enumerate(cells):
        for port, bits in c['connections'].items():
            if c['port_directions'][port] == 'output':
                where[label[k]] |= {named[b][0] for b in bits[:1] if b in named} or {c['attributes'].get('src', '?').split('|')[0].split(':')[0]}
    return collections.Counter(label), where, len(cells)


def _one(a):
    name, commit, today = a
    return network(*P[name], commit, today)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--before', default=BEFORE)
    a.add_argument('--processes', type=int, default=3)
    a = a.parse_args()
    jobs = [(n, *x) for n in P for x in ((None, ()), (a.before, (FIXED,)), (a.before, ()))]
    with multiprocessing.get_context('fork').Pool(a.processes) as pool:
        got = dict(zip(jobs, pool.map(_one, jobs, chunksize=1)))
    bad = 0
    for n in P:
        now, same, old = (got[n, *x] for x in ((None, ()), (a.before, (FIXED,)), (a.before, ())))
        away = sorted(set().union(*(now[1][k] for k in now[0] - same[0]), *(same[1][k] for k in same[0] - now[0]), set()))
        bad += now[0] != same[0]
        print(f'{n}: {now[2]} cells, before {same[2]}: ' + ('the same network' if now[0] == same[0] else f'DIFFERENT, {sum((now[0] - same[0]).values())} cells: {away[:12]}') +
              f'; with the collection of before {old[2]} cells, {sum((now[0] - old[0]).values())} different')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
