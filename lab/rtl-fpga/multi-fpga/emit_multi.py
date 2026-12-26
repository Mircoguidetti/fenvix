"""One document for F FPGAs, `isa` = 4 or, with a lane in at least one of them, 5. Each FPGA is written by the lane compiler (`emit_v5.emit`) as if it
were alone; here its places get the number of the FPGA, and the batches are made again: those of the host and those between the FPGAs.
"""
import collections

import lane
from compila_fpga import COPIA
from lane import emit_v5, modello_v5


class Part:
    """what one FPGA puts in the program. `sent`: {slot: (cycle, core)}. `received`: {(register, word): [first XRCV, places]}"""

    def __init__(self, graph, result, lane_values, memory_words, first_values):
        part = graph.part
        self.p, self.X, self.L = part.p, graph.X, graph.L
        self.doc, self.words, data = emit_v5.emit(graph, result, lane_values, memory_words)
        p, place = self.p, lambda x: [self.p, *x[1:]]
        self.doc['registri'] = {n: dict(w=x['w'], padrone=[place(q) for q in x['padrone']], copie=[[place(q) for q in c] for c in x['copie']])
                                for n, x in self.doc['registri'].items()}
        self.doc['uscite'] = {n: dict(x, parole=[place(q) for q in x['parole']]) for n, x in self.doc['uscite'].items()}
        self.doc['memorie'] = {n: dict(x, fpga=p) for n, x in self.doc['memorie'].items()}
        inputs = host_inputs(part)
        self.doc['ingressi'] = {n: x for n, x in self.doc['ingressi'].items() if n in inputs}
        host_word = {x: (n, j) for n, d in inputs.items() for j, x in enumerate(d['parole'])}
        self.received, self.host = {}, {}
        first = {(z.core, z.scrive): z.t for z in graph.nodes if graph.is_xrcv(z)}
        cassette = collections.defaultdict(list)
        for c, words in graph.cassette.items():
            for q, x in enumerate(words):
                w = part.arrivi.get(x)
                at = (self.host if w is None else self.received).setdefault(host_word[x] if w is None else w, [first[c, x], []])
                at[0] = min(at[0], first[c, x])
                at[1].append([c, q])
                if w is not None:
                    cassette[c].append([q, first_values(*w)])
        for core in self.doc['core']:
            core.update(fpga=p, cassetta=sorted(cassette[core['core']]))
        self.sent = {z.dest: (z.t, z.core) for z in graph.nodes if z.tipo == 'xinvio'}
        self.state_slots = dict(graph.state_slots)
        self.output_slots = {s: x for s, x in graph.slots.items() if s not in self.state_slots}
        self.lane = None
        if 'corsie' in self.doc:
            voice, = self.doc.pop('corsie')
            ints = [int.from_bytes(data[i:i + 16], 'little') for i in range(0, len(data), 16)]
            self.lane = dict(voice, fpga=p, posti=[ints[a:a + n] for a, n in voice['posti']])


def host_inputs(part):
    """{name: input} of the chip itself, without the copies of the registers of other FPGAs"""
    return {d['nome']: d for d in part.W.ingressi.values() if not (part.esterni and d['nome'].startswith(COPIA))}


def join(parts, F, deadline, cycles, Q, X):
    """-> (document, {(FPGA, core): words}, bytes of the lane file). A batch of state for each (sender, receiver, deadline), its words in the order in
    which they leave. The deadline written is the latest that the first reader allows: it costs nothing, and forgives a slower exchange"""
    doc = dict(parts[0].doc, F=F, vcpl=cycles, X=X, Q=Q, isa=4)
    for k in ('registri', 'uscite', 'memorie', 'ingressi'):
        doc[k] = {n: x for q in parts for n, x in q.doc[k].items()}
    doc['core'] = [c for q in parts for c in q.doc['core']]
    doc['W'] = max(q.doc['W'] for q in parts)
    for k in ('Lf', 'Sc', 'Pc', 'corsia_sha256'):
        doc.pop(k, None)
    lots = []
    for q in parts:
        if q.host:
            lots.append(dict(tipo='ingresso', da='host', a=q.p, scadenza=min(t for t, _at in q.host.values()),
                             voci=[dict(ingresso=list(w), posti=sorted(at)) for w, (_t, at) in sorted(q.host.items())]))
    for q in parts:
        slots = sorted((t, c, s) for s, (t, c) in q.sent.items())
        for to in parts:
            groups = collections.defaultdict(list)
            for _t, _c, s in slots:
                w = q.state_slots.get(s)
                if w in to.received and to is not q:
                    groups[deadline.get(w, 0)].append((s, w))
            for d in sorted(groups):
                lots.append(dict(tipo='stato', da=q.p, a=to.p, scadenza=min(to.received[w][0] for _s, w in groups[d]),
                                 voci=[dict(casella=s, stato=list(w), posti=sorted(to.received[w][1])) for s, w in groups[d]]))
        out = [dict(casella=s, uscita=list(q.output_slots[s])) for _t, _c, s in slots if s in q.output_slots]
        if out:
            lots.append(dict(tipo='uscita', da=q.p, a='host', voci=out))
    doc['lotti'] = lots
    data, lanes = b'', [q.lane for q in parts if q.lane]
    if lanes:
        voices, data, digest = modello_v5.K.scrivi_corsie(lanes)
        one = next(q for q in parts if q.lane)
        doc.update(isa=5, Lf=one.doc['Lf'], Sc=one.doc['Sc'], Pc=one.doc['Pc'], corsie=voices, corsia_sha256=digest)
    return doc, {(q.p, c): w for q in parts for (_f, c), w in q.words.items()}, data
