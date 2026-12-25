"""How late the words from the other FPGAs may arrive, and what it gives: the deadlines of ISA-v4.md par. 5.4 (last XSEND + L + X <= period + deadline).
Uses compiler v4 from outside: same split, same nodes, same list scheduler (quota-scambio/lista.cpp through compilatore-v4/tempi.py).

  extract  WORK FPGA SEED NX NY N OUT L...     one FPGA (WORK/fpga<p>.pkl of compila4.py): nodes for each L, as arrays in OUT/fpga<p>-L<L>.pkl
  search   DIR L X                             all FPGAs together: prints the period with deadline 0 and the best one found with deadlines

In `search` a word may arrive D cycles after the start of the Vcycle: the instructions that read it do not start before D, and its XSEND may leave
D later. D comes from the slack of the readers at a target period, a few rounds, several targets; then from what each send needs. Each result is a real schedule, checked again here.
Not counted: registers (a word waits in the mailbox, not in a register), the slots of the XRCV instructions, at most 7 batches per pair of FPGAs (`batch` columns)."""
import collections
import ctypes
import os
import pickle
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.environ.get('V4DIR', os.path.join(HERE, '..', '..', 'compilatore-v4')))
import percorsi  # noqa: E402,F401
import tempi  # noqa: E402

p32 = lambda a: a.ctypes.data_as(ctypes.POINTER(ctypes.c_int32))
i32 = lambda v: np.ascontiguousarray(np.fromiter(v, dtype=np.int32))


def extract(work, p, seed, nx, ny, n, out, lats):
    import compila4
    import dividi4
    with open(os.path.join(work, f'fpga{p}.pkl'), 'rb') as h:
        q = pickle.load(h)
    W = compila4.senza_non_lette(q)
    div = dividi4.dividi(W, q.esporta, nx, ny, n, seed, 2)
    name = {x: (s['nome'], j) for s in W.stato.values() for j, x in enumerate(s['parole'])}
    for lat in lats:
        zs = tempi.nodi(W, div, lat, q.esporta).nodi
        start = np.zeros(len(zs) + 1, dtype=np.int32)
        start[1:] = np.cumsum(i32(len(z.succ) for z in zs))
        d = dict(p=p, seed=seed, nx=nx, ny=ny, L=lat, start=start, core=i32(z.core for z in zs), dest=i32(z.dest if z.tipo in tempi.RETE else -1 for z in zs),
                 succ=i32(s.n for z in zs for s, _c in z.succ), weight=i32(c for z in zs for _s, c in z.succ), dura=i32(tempi.durata(z, lat) for z in zs),
                 sends=[(z.n, name[z.x]) for z in zs if z.tipo == 'xinvio'],
                 reads=[(z.n, q.arrivi[x]) for z in zs for x in dict.fromkeys(z.legge) if x in q.arrivi])
        with open(os.path.join(out, f'fpga{p}-L{lat}.pkl'), 'wb') as h:
            pickle.dump(d, h, protocol=4)


def schedule(d, X, D):
    """-> cycles of the nodes, tails, VCPL. D: {word: deadline}"""
    n = len(d['core'])
    head, tail = np.zeros(n, dtype=np.int32), d['dura'].copy()
    for z, w in d['reads']:
        head[z] = max(head[z], D.get(w, 0) + d['L'])                # the XRCV that takes it out of the mailbox
    for z, w in d['sends']:
        tail[z] += X - D.get(w, 0)
    prio, t, so = np.zeros(n, dtype=np.int32), np.zeros(n, dtype=np.int32), tempi.libreria()
    a = [p32(d[k]) for k in ('start', 'succ', 'weight')]
    assert so.priorita(n, *a, p32(tail), p32(prio)) >= 0
    assert so.calendario(n, d['nx'], d['ny'], d['L'], p32(d['core']), p32(d['dest']), *a, p32(head), p32(prio), p32(t)) >= 0
    # checked again: dependencies, heads, one instruction per core and cycle
    src = np.repeat(np.arange(n), np.diff(d['start']))
    assert (t[d['succ']] >= t[src] + d['weight']).all() and (t >= head).all()
    assert len(np.unique(d['core'].astype(np.int64) << 32 | t)) == n
    return t, prio, int((t + d['dura']).max())


def everything(ds, X, D):
    """-> period, VCPL, last send, send minus deadline, tail of every read word, cycle of every send"""
    vcpl, last, late, tails, sent = 0, 0, -10 ** 9, collections.defaultdict(int), {}
    for d in ds:
        t, prio, v = schedule(d, X, D)
        vcpl = max(vcpl, v)
        for z, w in d['sends']:
            sent[w] = int(t[z])
            last, late = max(last, int(t[z])), max(late, int(t[z]) - D.get(w, 0))
        for z, w in d['reads']:
            tails[w] = max(tails[w], int(prio[z]) + d['L'])
    return max(vcpl, late + ds[0]['L'] + X), vcpl, last, late, tails, sent


def batches(ds, D, steps):
    """deadlines rounded down to `steps` levels, as with a batch for each level between two FPGAs"""
    top = max(D.values(), default=0)
    return {w: int(v * steps // (top + 1)) * top // steps for w, v in D.items()} if top else D


def search(where, lat, X):
    ds = []
    for p in range(8):
        name = os.path.join(where, f'fpga{p}-L{lat}.pkl')
        if os.path.exists(name):
            with open(name, 'rb') as h:
                ds.append(pickle.load(h))
    read = {w for d in ds for _z, w in d['reads']}
    assert read == {w for d in ds for _z, w in d['sends']}
    base = everything(ds, X, {})
    print(f'L {lat} X {X}: deadline 0: period {base[0]}, VCPL {base[1]}, last send {base[2]}; seeds {[d["seed"] for d in ds]}', flush=True)
    best = None
    for target in sorted({int(base[0] * f) for f in (.8, .85, .9, .95)} | {int(base[1] * f) for f in (1.0, 1.03)}):
        D, r = {}, base
        for _round in range(5):
            D = batches(ds, {w: min(max(0, target - v), target // 2) for w, v in r[4].items()}, 7)
            r = everything(ds, X, D)
            v = np.array(list(D.values()))
            print(f'  target {target}: period {r[0]}, VCPL {r[1]}, last send {r[2]}, send minus deadline {r[3]}; deadlines: median {int(np.median(v))}, '
                  f'0 for {100 * (v == 0).mean():.0f} %', flush=True)
            if best is None or r[0] < best[0]:
                best = r[:4]
    r = base                                          # the other way round: each word gets the delay that its own send needs, rounded up to 6 levels and 0
    for _round in range(6):
        D = {w: max(0, t + lat + X - base[1]) for w, t in r[5].items()}
        step = max(1, -(-max(D.values()) // 6))
        D = {w: -(-v // step) * step for w, v in D.items()}
        r = everything(ds, X, D)
        print(f'  from the sends: period {r[0]}, VCPL {r[1]}, last send {r[2]}, send minus deadline {r[3]}; levels {len(set(D.values()))}, longest deadline {max(D.values())}', flush=True)
        if r[0] < best[0]:
            best = r[:4]
    print(f'L {lat} X {X}: BEST with deadlines: period {best[0]}, VCPL {best[1]}, last send {best[2]}, send minus deadline {best[3]}', flush=True)


if __name__ == '__main__':
    a = sys.argv
    if a[1] == 'extract':
        extract(a[2], int(a[3]), int(a[4]), int(a[5]), int(a[6]), int(a[7]), a[8], [int(x) for x in a[9:]])
    else:
        search(a[2], int(a[3]), int(a[4]))
