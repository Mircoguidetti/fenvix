"""Check of a finished program for F FPGAs, written apart from the compiler: it reads only the document and the instruction words.

Inside each FPGA it is `lane-compiler/verify_program.py`, which follows the name of every value; this file adds what goes between the FPGAs:
- a cassette place holds, during Vcycle k, the word of the register that its batch says, with the value of the start of the Vcycle; before the first
  Vcycle, its first value;
- the slot of that word carries its NEXT value, computed in the FPGA that has the register;
- every word goes at most once to each FPGA, and every register has one owner.
So each FPGA sees, at the start of every Vcycle, the state that the whole chip has there. Deadlines against sends and first reads are looked at by the
contract (`modello_v4`, `modello_v5`), and here again, on the instructions.
"""
import collections

import lane
from compila_fpga import COPIA
from lane import verify_program


class OneFpga(verify_program.Check):
    """`doc`: the document of all of them; `part`: the `fronte.Fpga`, whose `W` nobody has changed since the front end"""

    def __init__(self, doc, words, data, part, every):
        self.whole, self.part, p = doc, part, part.p
        self.foreign = {d['nome'][len(COPIA):]: d for d in part.W.ingressi.values() if part.esterni and d['nome'].startswith(COPIA)}
        mine = lambda places: [q for q in places if q[0] == p]
        view = dict(doc, F=1, core=[c for c in doc['core'] if c['fpga'] == p], corsie=[c for c in doc.get('corsie', ()) if c['fpga'] == p],
                    registri={n: x for n, x in doc['registri'].items() if mine(x['padrone'])},
                    uscite={n: x for n, x in doc['uscite'].items() if mine(x['parole'])},
                    memorie={n: x for n, x in doc['memorie'].items() if x['fpga'] == p})
        names = {d['nome'] for d in part.W.ingressi.values()}
        view['ingressi'] = {**{n: x for n, x in doc['ingressi'].items() if n in names},
                            **{COPIA + n: dict(w=doc['registri'][n]['w']) for n in self.foreign if n in doc['registri']}}
        super().__init__(view, {k: w for k, w in words.items() if k[0] == p}, data, part.W, every)

    def places_at_start(self):
        for what in ('registri', 'uscite'):
            for n, x in self.doc[what].items():
                for places in (x['padrone'], *x['copie']) if what == 'registri' else (x['parole'],):
                    if any(q[0] != self.part.p for q in places):
                        self.wrong('one name with places in two FPGAs', n)
        super().places_at_start()

    def batches(self):
        p, mine = self.part.p, []
        self.carried, self.sent_to, self.batch_of = {}, set(), {}
        for i, b in enumerate(self.whole['lotti']):
            if b['tipo'] in ('ingresso', 'uscita') and p in (b['da'], b['a']):
                mine.append(b)
        self.doc = dict(self.doc, lotti=mine)
        super().batches()
        first = {c['core']: dict(c['cassetta']) for c in self.doc['core']}
        used = set()
        for i, b in enumerate(self.whole['lotti']):
            if b['tipo'] != 'stato':
                continue
            for v in b['voci']:
                n, j = v['stato']
                if b['a'] == p:
                    for c, q in v['posti']:
                        if (c, q) in self.cassette:
                            self.wrong('cassette place filled twice', c, q)
                        self.cassette[c, q], self.deadline[c, q] = self.names('input', COPIA + n, j), b['scadenza']
                        used.add((c, q))
                        if first.get(c, {}).get(q) != verify_program.word_of(self.whole['first'][n], j):
                            self.wrong('cassette place with a wrong first value', n, j, c, q)
                if b['da'] == p:
                    if self.carried.setdefault(v['casella'], (n, j)) != (n, j):
                        self.wrong('a slot for two words of state', v['casella'])
                    if (n, j, b['a']) in self.sent_to:
                        self.wrong('a word twice for the same FPGA', n, j, b['a'])
                    self.sent_to.add((n, j, b['a']))
                    self.batch_of.setdefault(v['casella'], []).append((i, b['scadenza']))
        for c, places in first.items():
            for q in places:
                if (c, q) not in used:
                    self.wrong('first value in a cassette place without state', c, q)

    def at_the_end(self):
        for t, _c, op, v in self.program:
            if op == 'XSEND':
                for i, deadline in self.batch_of.get(v['slot'], ()):
                    if t + self.L + self.whole['X'] > self.end + deadline:
                        self.wrong('a word that leaves too late for its deadline', t, v['slot'], i)
        for s, w in self.carried.items():
            if s in self.slot:
                self.wrong('a slot for the host and for an FPGA', s)
            elif s not in self.sent:
                self.wrong('a word of a batch that nobody sends', s, *w)
            elif self.sent.pop(s) != self.next.get(w):
                self.wrong('a slot without the next value of its register', s, *w)
        super().at_the_end()


def check(doc, words, data, parts, first, every):
    """`parts`: the `fronte.Fpga`, one at a time, None where an FPGA is empty; `first`: {register: first value}. -> (errors, counts)"""
    errors, counts = {}, collections.Counter()
    owners, outputs = collections.Counter(), collections.Counter()
    for q in parts:
        if q:
            owners.update(s['nome'] for s in q.W.stato.values())
            outputs.update(n for n, _w, _x in q.W.uscite)
    twice = [n for n, k in owners.items() if k > 1]
    if twice or set(owners) != set(doc['registri']):
        errors['registers without one owner'] = [*twice, *sorted(set(owners) ^ set(doc['registri']))][:verify_program.SHOWN]
    if any(k > 1 for k in outputs.values()) or set(outputs) != set(doc['uscite']):
        errors['outputs without one owner'] = sorted(set(outputs) ^ set(doc['uscite']))[:verify_program.SHOWN]
    whole = dict(doc, first=first)
    for q in filter(None, iter(parts)):
        e, n = OneFpga(whole, words, data, q, every).run()
        errors.update({(q.p, what): where for what, where in e.items()})
        counts.update(n)
    return errors, dict(counts)
