"""The partition of the chip with the packet logic made from the one of the chip alone, that is already chosen and measured (words-1): what the two chips have in common goes where it
was, the logic that watches a core goes with that core, the logic of the two buses and the rest of the packet logic with the bus.

    python split_like.py CHIP_ALONE.json CHIP.fnx OUT.json

CHIP.fnx: trim.fnx of near.py. KaHyPar counts words, not loops: with the logic inside it puts the logic of the mmio bus and the port of that bus in two FPGAs, or cuts through the
routers next to the watched cores, and a loop of registers that crosses two FPGAs cannot be shorter than the exchange. What reads the same memory has to stay together: there the FPGA with most of the weight wins. What has no place follows the words it is tied to.
"""
import collections
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
alone, chip, out = sys.argv[1:]
os.environ.update(SPLIT_WEIGHT='words', SPLIT_SEED='1')
sys.path.insert(0, os.path.join(LAB, 'multi-fpga'))
import lane  # noqa: E402, F401  (the folders of the compiler in the path)
import anticipa  # noqa: E402
import catene_mux  # noqa: E402
import dividi_fpga  # noqa: E402
import fnx  # noqa: E402
import fronte  # noqa: E402

sys.path.append(os.path.join(LAB, 'speed-ideas'))
sys.argv = ['weighted_split.py', LAB, '-']
import weighted_split  # noqa: E402

ALONE, INSIDE = 'harness/chiptop0/system/', 'dut/dut/'          # the same part of the chip in the two
FIXED = "            b = fissa[chiave(g, t, i)]\n"                    # dividi_fpga.py: the FPGA of a sink, when the partition is given
START = "    if fissa is not None:\n"


def common(name):
    return name[len(ALONE):] if name.startswith(ALONE) else name[len(INSIDE):] if name.startswith(INSIDE) else name


with open(alone, encoding='utf-8') as h:
    place = {(t, common(str(n))): b for t, n, b in json.load(h)['blocco_pozzo'] if t != 'o' and not str(n).startswith(anticipa.PREFISSO)}
core = {}
for (_t, n), b in place.items():
    m = re.match(r'tile_prci_domain(?:_(\d+))?/', n)
    if m:
        core.setdefault(int(m[1] or 0), collections.Counter())[b] += 1
core = {k: c.most_common(1)[0][0] for k, c in core.items()}
bus = collections.Counter(b for (_t, n), b in place.items() if n.startswith('subsystem_l2_wrapper/')).most_common(1)[0][0]


def hint(key):
    t, n = key
    if t == 'o':
        m = re.match(r'(?:stop|busy)_next_(\d+)$', outputs[n])                    # near.py; agents: mem, mmio, then core 0, 1...
        return core[int(m[1]) - 2] if m and int(m[1]) > 1 else bus
    n = common(str(n))
    m = re.match(r'u_logic/(?:copy/)?t(\d+)/', n)
    return core[int(m[1])] if m else bus if n.startswith('u_logic/') else place.get((t, n))


def vote(g, sinks, vert, nv, weights, nets, F):
    """-> {sink: FPGA}, the same for all those of a vertex"""
    votes = [collections.Counter() for _ in range(nv)]
    for k, (t, i, _r) in enumerate(sinks):
        b = hint(dividi_fpga.chiave(g, t, i))
        if b is not None:
            votes[vert[k]][b] += g.larghezze.get(i, 1) if t == 'r' else 1
    where = [min(c, key=lambda b: (-c[b], b)) if c else None for c in votes]
    mixed = [v for v, c in enumerate(votes) if len(c) > 1]
    print(f'{nv} vertices, {len(mixed)} asked for by more than one FPGA (weight {sum(weights[v] for v in mixed)} of {sum(weights)}), {where.count(None)} by none', flush=True)
    near = collections.defaultdict(list)
    for p, w in nets:
        for v in p:
            if where[v] is None:
                near[v].append((p, w))
    while None in where:
        before = where.count(None)
        for v in sorted(near):
            if where[v] is None:
                c = collections.Counter()
                for p, w in near[v]:
                    for b in {where[u] for u in p} - {None}:
                        c[b] += w
                if c:
                    where[v] = min(c, key=lambda b: (-c[b], b))
        if where.count(None) == before:
            load = collections.Counter()
            for v, b in enumerate(where):
                load[b] += weights[v] if b is not None else 0
            v = where.index(None)
            where[v] = min(range(F), key=lambda b: (load[b], b))
    return {dividi_fpga.chiave(g, t, i): where[vert[k]] for k, (t, i, _r) in enumerate(sinks)}


weighted_split.install()
with open(dividi_fpga.__file__, encoding='utf-8') as h:
    text = h.read()
for old, new in ((weighted_split.ONE, '            peso[v] += OP_WEIGHT[j] / conta[j]\n'), (weighted_split.LIST, weighted_split.LIST + '    OP_WEIGHT = WEIGHT(g, lista)\n'),
                 (START, START + '        fissa = VOTE(g, pozzi, vert, nv, pesi, liste, F)\n')):
    if text.count(old) != 1:
        sys.exit('dividi_fpga.py is not the one this script knows')
    text = text.replace(old, new)
weight = dividi_fpga.WEIGHT
exec(compile(text, dividi_fpga.__file__, 'exec'), dividi_fpga.__dict__)
dividi_fpga.WEIGHT, dividi_fpga.VOTE = weight, vote
with open(chip, encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
g, _reads = anticipa.anticipa(catene_mux.catene_mux(f)[0])                      # the steps of `fronte.prepara` before the partition, as in split_all.py
outputs = [n for n, _v in g.uscite]
d = dividi_fpga.dividi_fpga(g, 8, fissa={})
fronte.salva_divisione(d, out)
print(f'split like the chip alone: words {d.km1}, operations {[len(x) for x in d.ops]}; cores {[core[k] for k in sorted(core)][:20]}, bus {bus}')
