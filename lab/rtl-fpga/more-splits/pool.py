"""Many partitions of one chip between 8 FPGAs, and an estimate of the work of every FPGA, to choose which ones are worth a compilation.

    python pool.py prepare WEIGHT CHIP.fnx HYPERGRAPH.pkl                          once for each weight: minutes, and gigabytes for a big chip
    python pool.py split HYPERGRAPH.pkl FOLDER SEED:EPSILON ... [--processes 4]    -> FOLDER/WEIGHT-SEED-EPSILON.json (the partition) and .loads.json

WEIGHT is what KaHyPar keeps even between the FPGAs:
  ops    operations, as in the compiler
  words  16-bit words, as in `../speed-ideas/weighted_split.py`
  cost   the instructions that the legalization of the compiler makes for each operation (`../fase2/compilatore/costo.py`)
  time   the same, but an instruction of a processor of the chip (TILE in the name of its registers) counts 8 and every other one 5: with the lane that is
         how much longer the FPGA takes (`choose.py`, on the partitions measured before). It is a number of lr10, not of every chip
  time2  the same made again on 48 FPGAs and with the memories of the processors where they belong: 3 and 2
  even   the instructions of `cost`, but the processors and the rest of the chip are even each on its own: KaHyPar first divides the processors (within
         PROCESSORS), then, with those fixed, the rest (within EPSILON)
The hypergraph of `dividi_fpga.py` does not depend on the seed or on epsilon: `prepare` runs that function until it asks KaHyPar for a hypergraph and keeps
what it had made; `split` asks KaHyPar with the same options. For `ops` and `words` the file is the one of `../multi-fpga/github/split.py` with the same seed
and SPLIT_EPSILON (compared in the results). The loads count the copies: an operation counts in every FPGA that needs it.
"""
import argparse
import array
import collections
import concurrent.futures as cf
import json
import os
import pickle
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
F, KINDS = 8, ('ops', 'words', 'cost')
TILE = '/tile_reset_domain_tile/'
TIME = {'time': (8, 5, -1), 'time2': (3, 2, 0)}                          # weight inside and outside the processors, and what an early read counts in `in_tile`
PROCESSORS = 0.03                                                       # a processor of lr10 is 8% of an FPGA: with less than that they stay whole


class Ready(Exception):
    """not an error: `dividi_fpga` has made everything that comes before KaHyPar"""


def in_tile(sinks, vertices, early=0):
    """for every vertex: are most of its registers and memories inside a processor? A register of an early read has no place in its name: it is with its
    memory, and does not count. With `early` -1 it counts as outside, which puts the memories of the processors outside: a mistake of the weight `time`,
    kept because its partitions are made with it"""
    count = [0] * vertices
    for t, name, v in sinks:
        count[v] += early if t != 'o' and name.startswith('anticipa/') else 1 if t != 'o' and TILE in name else -1
    return [n > 0 for n in count]


def prepare(weight, chip, out):
    sys.path.insert(0, os.path.join(LAB, 'multi-fpga'))
    import lane  # noqa: F401  (the folders of the compiler in the path)
    import anticipa
    import catene_mux
    import costo
    import dividi_fpga
    import fnx
    import kahypar
    import morti
    sys.path.append(os.path.join(LAB, 'speed-ideas'))
    os.environ['SPLIT_WEIGHT'] = weight if weight == 'ops' else 'words'
    sys.argv = ['weighted_split.py', LAB, '-']
    import weighted_split
    weighted_split.install()
    with open(chip, encoding='utf-8') as h:
        f = morti.togli(fnx.leggi_testo(h.read()))[0]
    g, _reads = anticipa.anticipa(catene_mux.catene_mux(f)[0])          # the steps of `fronte.prepara` before the partition
    order = list(g.nodi)
    made = costo.costi(g)['op']
    each = {'ops': [1.0] * len(order), 'words': weighted_split.words(g, order), 'cost': [float(made.get(i, 0)) for i in order]}
    if weight not in ('ops', 'words'):
        dividi_fpga.WEIGHT = lambda _g, _order: each['cost']

    def ready(*arguments):
        x = sys._getframe(1).f_locals
        assert x['lista'] == order
        groups, alone = [[0.0] * 3 for _ in x['pin']], [[0.0] * 3 for _ in range(x['nv'])]
        for j, (q, v) in enumerate(zip(x['gid'], x['solo'])):
            to = groups[q] if q >= 0 else alone[v] if v >= 0 else None
            if to:
                for k, kind in enumerate(KINDS):
                    to[k] += each[kind][j]
        shared = collections.defaultdict(lambda: [0.0] * 3)
        for pins, sums in zip(x['pin'], groups):
            to = shared[tuple(pins)]
            for k in range(3):
                to[k] += sums[k]
        nv, n, starts, pins, blocks, nets, vertices = arguments
        sinks = [(*dividi_fpga.chiave(g, t, i), x['vert'][k]) for k, (t, i, _r) in enumerate(x['pozzi'])]
        if weight in TIME:
            processors, rest, early = TIME[weight]
            vertices = [w * (processors if inside else rest) for w, inside in zip(vertices, in_tile(sinks, nv, early))]
        small = nv, n, array.array('l', starts), array.array('l', pins), blocks, array.array('l', nets), array.array('l', vertices)
        keep = dict(vertices=nv, print=x['d'].impronta, sinks=sinks,
                    alone=alone, shared=list(shared.items()), nets=x['liste'])
        with open(out, 'wb') as h:                                      # two pieces: the second one is not in memory while KaHyPar works
            pickle.dump((weight, dividi_fpga.INI, small), h, protocol=5)
            pickle.dump(keep, h, protocol=5)
        raise Ready
    kahypar.Hypergraph = ready
    try:
        dividi_fpga.dividi_fpga(g, F)
    except Ready:
        return print(f'{out}: {len(order)} operations', flush=True)
    sys.exit('KaHyPar was never asked')


def split(job):
    name, folder, seed, epsilon = job
    import kahypar
    with open(name, 'rb') as f:
        weight, ini, small = pickle.load(f)
        second = f.tell()
    nv, n, starts, pins, _F, nets, vertices = (a.tolist() if isinstance(a, array.array) else a for a in small)
    del small

    def ask(vertices, epsilon, fixed=()):                               # the lines of dividi_fpga.py; `fixed`: [(vertex, FPGA)]
        h, c = kahypar.Hypergraph(nv, n, starts, pins, F, nets, vertices), kahypar.Context()
        for v, b in fixed:
            h.fixNodeToBlock(v, b)
        c.loadINIconfiguration(ini)
        c.setK(F)
        c.setEpsilon(epsilon)
        c.setSeed(seed)
        c.suppressOutput(True)
        kahypar.partition(h, c)
        return [h.blockID(v) for v in range(nv)]
    if weight == 'even':
        with open(name, 'rb') as f:
            f.seek(second)
            inside = in_tile(pickle.load(f)['sinks'], nv)
        blocks = ask([w if i else 1 for w, i in zip(vertices, inside)], PROCESSORS)
        blocks = ask([1 if i else w for w, i in zip(vertices, inside)], epsilon, [(v, b) for v, (b, i) in enumerate(zip(blocks, inside)) if i])
    else:
        blocks = ask(vertices, epsilon)
    with open(name, 'rb') as f:
        f.seek(second)
        x = pickle.load(f)
    loads = [[0.0] * F for _ in KINDS]
    for v, sums in enumerate(x['alone']):
        for k in range(3):
            loads[k][blocks[v]] += sums[k]
    for pins, sums in x['shared']:
        for b in {blocks[v] for v in pins}:
            for k in range(3):
                loads[k][b] += sums[k]
    out = os.path.join(folder, f'{weight}-{seed}-{epsilon:g}')
    with open(out + '.json', 'w', encoding='utf-8') as w:               # as fronte.salva_divisione
        json.dump({'impronta': x['print'], 'F': F, 'blocco_pozzo': [[t, i, blocks[v]] for t, i, v in x['sinks']]}, w)
    facts = dict(weight=weight, seed=seed, epsilon=epsilon, km1=sum((len({blocks[v] for v in p}) - 1) * w for p, w in x['nets']), **dict(zip(KINDS, loads)))
    with open(out + '.loads.json', 'w', encoding='utf-8') as w:
        json.dump(facts, w)
    return facts


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = a.add_subparsers(dest='what', required=True)
    p = s.add_parser('prepare')
    p.add_argument('weight', choices=(*KINDS, *TIME, 'even'))
    p.add_argument('chip')
    p.add_argument('out')
    p = s.add_parser('split')
    p.add_argument('hypergraph')
    p.add_argument('folder')
    p.add_argument('pairs', nargs='+')
    p.add_argument('--processes', type=int, default=4)
    x = a.parse_args()
    if x.what == 'prepare':
        return prepare(x.weight, x.chip, x.out)
    os.makedirs(x.folder, exist_ok=True)
    jobs = [(x.hypergraph, x.folder, int(n), float(e)) for n, e in (p.split(':') for p in x.pairs)]
    with cf.ProcessPoolExecutor(x.processes, max_tasks_per_child=1) as pool:
        for facts in pool.map(split, jobs):
            print(json.dumps(facts), flush=True)


if __name__ == '__main__':
    main()
