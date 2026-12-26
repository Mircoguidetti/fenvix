"""Many partitions of one chip between 8 FPGAs, and an estimate of the work of every FPGA, to choose which ones are worth a compilation.

    python pool.py prepare WEIGHT CHIP.fnx HYPERGRAPH.pkl                          once for each weight: minutes, and gigabytes for a big chip
    python pool.py split HYPERGRAPH.pkl FOLDER SEED:EPSILON ... [--processes 4]    -> FOLDER/WEIGHT-SEED-EPSILON.json (the partition) and .loads.json

WEIGHT is what KaHyPar keeps even between the FPGAs: `ops` (operations, as in the compiler), `words` (16-bit words, `../speed-ideas/weighted_split.py`) or
`cost` (the instructions that the legalization of the compiler makes for each operation, `../fase2/compilatore/costo.py`).
The hypergraph of `dividi_fpga.py` does not depend on the seed or on epsilon: `prepare` runs that function until it asks KaHyPar for a hypergraph and keeps
what it had made; `split` asks KaHyPar with the same options. For `ops` and `words` the file is the one of `../multi-fpga/github/split.py` with the same seed
and SPLIT_EPSILON (compared in the results). The loads count the copies: an operation counts in every FPGA that needs it.
"""
import argparse
import collections
import concurrent.futures as cf
import json
import os
import pickle
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
F, KINDS = 8, ('ops', 'words', 'cost')


class Ready(Exception):
    """not an error: `dividi_fpga` has made everything that comes before KaHyPar"""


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
    os.environ['SPLIT_WEIGHT'] = 'words' if weight == 'cost' else weight
    sys.argv = ['weighted_split.py', LAB, '-']
    import weighted_split
    weighted_split.install()
    with open(chip, encoding='utf-8') as h:
        f = morti.togli(fnx.leggi_testo(h.read()))[0]
    g, _reads = anticipa.anticipa(catene_mux.catene_mux(f)[0])          # the steps of `fronte.prepara` before the partition
    order = list(g.nodi)
    made = costo.costi(g)['op']
    each = {'ops': [1.0] * len(order), 'words': weighted_split.words(g, order), 'cost': [float(made.get(i, 0)) for i in order]}
    if weight == 'cost':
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
        keep = dict(weight=weight, arguments=arguments, print=x['d'].impronta, sinks=[(*dividi_fpga.chiave(g, t, i), x['vert'][k]) for k, (t, i, _r) in enumerate(x['pozzi'])],
                    alone=alone, shared=list(shared.items()), nets=x['liste'], ini=dividi_fpga.INI)
        with open(out, 'wb') as h:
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
    with open(name, 'rb') as h:
        x = pickle.load(h)
    h, c = kahypar.Hypergraph(*x['arguments']), kahypar.Context()       # from here to `partition`: the lines of dividi_fpga.py
    c.loadINIconfiguration(x['ini'])
    c.setK(F)
    c.setEpsilon(epsilon)
    c.setSeed(seed)
    c.suppressOutput(True)
    kahypar.partition(h, c)
    blocks = [h.blockID(v) for v in range(x['arguments'][0])]
    loads = [[0.0] * F for _ in KINDS]
    for v, sums in enumerate(x['alone']):
        for k in range(3):
            loads[k][blocks[v]] += sums[k]
    for pins, sums in x['shared']:
        for b in {blocks[v] for v in pins}:
            for k in range(3):
                loads[k][b] += sums[k]
    out = os.path.join(folder, f'{x["weight"]}-{seed}-{epsilon:g}')
    with open(out + '.json', 'w', encoding='utf-8') as w:               # as fronte.salva_divisione
        json.dump({'impronta': x['print'], 'F': F, 'blocco_pozzo': [[t, i, blocks[v]] for t, i, v in x['sinks']]}, w)
    facts = dict(weight=x['weight'], seed=seed, epsilon=epsilon, km1=sum((len({blocks[v] for v in p}) - 1) * w for p, w in x['nets']), **dict(zip(KINDS, loads)))
    with open(out + '.loads.json', 'w', encoding='utf-8') as w:
        json.dump(facts, w)
    return facts


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = a.add_subparsers(dest='what', required=True)
    p = s.add_parser('prepare')
    p.add_argument('weight', choices=KINDS)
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
