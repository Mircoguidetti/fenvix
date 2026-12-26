"""Dal FNX-IR a un FNX-W per FPGA (PIANO §3.2 e §3.3): gli stessi passi, con le stesse funzioni e nello stesso ordine, di
`fase2/compilatore/compila_fpga.py` fino alle LUT; poi le parole che nessuno legge.

prepara(f, F, ...) -> Fronte. Per ogni FPGA: il programma `W` (dopo le LUT), `esporta` {parola di stato: casella},
`arrivi` {valore di W: (registro, numero della parola)} delle sole parole che hanno un posto. Il numero della parola è quello del registro del
chip e non cambia mai, anche se le altre parole dello stesso registro non viaggiano.
"""
import array
import collections
import hashlib
import json
import math
import os
import pickle

import percorsi  # noqa: F401
import anticipa as ANT
import derived
import bilancia
import catene_mux
import compila_fpga as CF
import dividi_fpga as DF
import legalizza
import lut as LUT
import processi as PR
import split_memories
from legalizza import CAMPI_REG


HIGHER = 1.1                                      # how much `spread_memories` raises the ceiling of the operations when nothing fits under it
SPLIT_STEPS = 1000                                # how many times `spread_memories` may take a group of memories back before it gives up
WIDE = 16384                                      # with N 1 a memory of more words gives twice the room to every core of its FPGA (`dividi4.parole_per_core`)


class ErroreFronte(Exception):
    pass


class Fpga:
    """una FPGA: `W` è quello delle LUT, mai cambiato (il controllo a parte parte da lui)."""

    def __init__(self, p, W, esterni):
        self.p, self.W, self.esterni = p, W, esterni
        self.esporta, self.arrivi, self.non_lette = {}, {}, []
        self.images = []                                                   # le memorie con un contenuto iniziale, che W non porta


class Fronte:
    def __init__(self):
        self.F, self.fpga, self.stati, self.divisione, self.pezzi, self.info = 1, [], {}, None, [], {}
        self.images, self.letture, self.derivati, self.di = {}, {}, [], None    # contenuto delle memorie, letture anticipate, come rifarle, il FNX-IR da cui sono prese
        self.chip = None                                                   # il FNX-IR che si divide: con i registri delle letture anticipate


def salva_divisione(d, nome):
    with open(nome, 'w', encoding='utf-8') as h:
        json.dump({'impronta': d.impronta, 'F': d.F, 'blocco_pozzo': [[t, i, b] for (t, i), b in d.blocco_pozzo.items()]}, h)


def divisione_da_file(nome, F):
    """-> funzione g -> DivisioneFpga. La divisione vale solo per il FNX-IR su cui è fatta (impronta)."""
    with open(nome, encoding='utf-8') as h:
        x = json.load(h)
    if x['F'] != F:
        raise ErroreFronte(f'{nome}: divisione per {x["F"]} FPGA, qui sono {F}')

    def divisione(g):
        if x['impronta'] != DF.impronta(g):
            raise ErroreFronte(f'{nome}: divisione fatta su un altro FNX-IR (impronta diversa)')
        return DF.dividi_fpga(g, F, fissa={(t, i): b for t, i, b in x['blocco_pozzo']})
    divisione.impronta = x['impronta']
    return divisione


def _parole_scritte(W, split):
    """un FNX-W per FPGA (o per tutto il chip, con F = 1) dopo il taglio delle memorie grandi (se split), legalizzazione, bilanciamento e LUT."""
    if split:
        W = split_memories.split(W)
    return LUT.fondi(bilancia.bilancia(legalizza.legalizza(W))[0])[0]


def _una(argomenti):
    p, h, nome, split = argomenti
    W = _parole_scritte(h, split)
    if nome is None:
        return W
    with open(nome, 'wb') as fh:
        pickle.dump(W, fh, protocol=4)
    return None


def valori_letti(W):
    """i valori che qualcuno usa: operandi, `next` delle parole di stato, uscite."""
    letti = {d[c] for d in W.istr if d['nome'] != 'SET' for c in CAMPI_REG if c in d}
    letti |= {n for s in W.stato.values() for n in s['next']}
    return letti | {x for _n, _w, xs in W.uscite for x in xs}


def words_of(x):
    """the words of a memory, one number for each piece when it is bigger than a core (whoever does not ask for the cut stops later, in `legalizza`)"""
    w, big = legalizza.parole(x['larghezza']), split_memories.BANK
    if x['profondita'] * w <= split_memories.WORDS:
        return [x['profondita'] * w]
    return [min(big, x['profondita'] - e) for e in range(0, x['profondita'], big) for _s in range(w)]


def memory_groups(g, d):
    """what moves between FPGAs together with a memory: -> ([(words of each memory, sinks, operations, FPGA)], operations of nobody in each FPGA). Two
    sinks are together when both read the same memory in their cone, as in `dividi_fpga`. First the group with the biggest memory: with N 1 it decides how
    much room the FPGA has."""
    father = {}

    def find(a):
        while father.setdefault(a, a) != a:
            father[a] = father[father[a]]
            a = father[a]
        return a
    sinks = [(DF.chiave(g, 'r', i), [x['next']]) for i, x in g.regs.items()]
    sinks += [(DF.chiave(g, 'm', i), [v for w in x['scritture'] for v in w]) for i, x in g.mems.items()]
    sinks += [(('o', j), [v]) for j, (_n, v) in enumerate(g.uscite)]

    def cone(stack, seen):
        """the operations before these values that are not in `seen` yet."""
        while stack:
            x = stack.pop()
            if x in g.nodi and x not in seen:
                seen.add(x)
                yield x
                stack.extend(g.nodi[x][2])
    for key, values in sinks:
        for x in cone(list(values), set()):
            if g.nodi[x][0] == 'memr':
                father[find(key)] = find(DF.chiave(g, 'm', g.nodi[x][2][0]))
    words, together = collections.defaultdict(list), collections.defaultdict(list)
    for x in g.mems.values():
        words[find(('m', x['nome']))] += words_of(x)
    for key, values in sinks:
        together[find(key)].append((key, values))
    groups, free = [], [set(x) for x in d.ops]
    for a, w in words.items():
        mine = set(cone([v for _key, values in together[a] for v in values], set()))
        free[d.blocco_pozzo[a]] -= mine
        groups.append((sorted(w, reverse=True), [key for key, _v in together[a]], len(mine), d.blocco_pozzo[a]))
    return groups, [len(x) for x in free]


def separate_reads(f):
    """the reads to anticipate so that no memory is tied to one that the chip does not read with it. An anticipated read has the operations of the cycle before
    in its cone: when a read that cannot be anticipated is among them, its memory would stay with that of the other read. The same for a read that nobody uses."""
    used, stack = set(), [x['next'] for x in f.regs.values()] + [v for x in f.mems.values() for w in x['scritture'] for v in w] + [v for _n, v in f.uscite]
    while stack:
        x = stack.pop()
        if x in f.nodi and x not in used:
            used.add(x)
            stack += f.nodi[x][2]
    good, users = used & set(ANT.anticipabili(f)), collections.defaultdict(set)       # read -> those that have it in their cone, now or in the cycle before
    for i in good:
        seen, stack = set(), [(f.nodi[i][2][1], False)]
        while stack:
            x, before = stack.pop()
            if (x, before) not in seen:
                seen.add((x, before))
                if x in f.regs:
                    stack += [] if before else [(f.regs[x]['next'], True)]
                elif x in f.nodi and f.nodi[x][0] == 'memr':
                    users[x].add(i)
                elif x in f.nodi:
                    stack += [(y, before) for y in f.nodi[x][2]]
    stack = [x for x in users if x not in good]
    while stack:
        for i in users[stack.pop()]:
            if i in good:
                good.remove(i)
                stack.append(i)
    return good


def spread_memories(g, d, fits):
    """another partition where the memories of each FPGA have room, or None if no search finds one. First the groups with a WIDE memory,
    which can make room for others, then those with most words; then the same searches with no memory counted as WIDE. At most so many operations in an FPGA:
    first HIGHER times the average, or what is needed anyway; then a ceiling higher and higher. fits(words, limit) -> do they have room in one FPGA?"""
    found, free = memory_groups(g, d)
    top, known = sum(free) + sum(n for _w, _k, n, _h in found), {}

    def room(words, limit):                                   # the same words are asked again and again
        key = hashlib.sha256(array.array('q', sorted(words))).digest()
        if key not in known:
            known[key] = fits(words, limit)
        return known[key]
    for wide, stay in ((WIDE, True), (WIDE, False), (math.inf, True), (math.inf, False)):      # each order misses what the other finds
        groups = sorted(found, key=lambda x: (max(x[0]) <= wide, -sum(x[0])))
        where = _spread(groups, free, d.F, room, top, stay, wide)       # is there any at all?
        if where:
            break
    else:
        return None
    ceiling = max(HIGHER * top / d.F, *free, min(free) + max(n for _w, _k, n, _h in groups))
    while ceiling < top:
        level = _spread(groups, free, d.F, room, ceiling, stay, wide)
        if level:
            where = level
            break
        ceiling *= HIGHER
    return {**d.blocco_pozzo, **{key: p for (_w, keys, _n, _h), p in zip(groups, where) for key in keys}}


def _spread(groups, free, F, fits, ceiling, stay, wide):
    """-> the FPGA of each group, or None. Each one stays where it is if it can, if not it goes where there are fewer words. Without `stay` it does not matter
    where they are: those with a memory of more than `wide` words go where there are fewer words, the others where there are more.
    When one does not fit anywhere, the last choice changes, up to SPLIT_STEPS times."""
    there, load = [[] for _ in range(F)], list(free)

    def choices(i):                                           # the best at the end
        words, _keys, _size, home = groups[i]
        sign = 1 if stay or max(words) > wide else -1
        return sorted(range(F), key=lambda p: (stay and p != home, sign * sum(there[p]), p), reverse=True)
    where, open_, steps = [], [choices(0)], 0
    while len(where) < len(groups):
        words, _keys, size, _home = groups[len(where)]
        if open_[-1]:
            p = open_[-1].pop()
            if load[p] + size <= ceiling and fits(there[p] + words, SPLIT_STEPS):
                where.append(p)
                there[p] += words
                load[p] += size
                if len(where) < len(groups):
                    open_.append(choices(len(where)))
        else:
            open_.pop()
            steps += 1
            if not where or steps > SPLIT_STEPS:
                return None
            p, (words, _keys, size, _home) = where.pop(), groups[len(where)]
            del there[p][len(there[p]) - len(words):]
            load[p] -= size
    return where


def con_contenuto(r):
    """il contenuto delle memorie nei circuiti che escono di qui (chip e pezzi), sempre `fixed`: hanno già registri calcolati dal contenuto."""
    fisse = {n: x.fixed() for n, x in r.images.items()}

    def metti(h):
        return h and h.with_images({d['nome']: fisse[d['nome']] for d in h.mems.values() if d['nome'] in fisse})
    r.chip, r.pezzi = metti(r.chip), [metti(h) for h in r.pezzi]
    for q in r.fpga:
        if q is not None:                                                  # i nomi del pezzo: in W una memoria grande è già tagliata, con altri nomi
            q.images = [d['nome'] for d in r.pezzi[q.p].take_images()[0].mems.values() if d['nome'] in fisse]


def prepara(f, F, divisione=None, alfa=1.0, tieni_parole=False, cartella=None, processi=1, detto=lambda *_: None, fits=lambda *_: True, images=False,
            split=False):
    """images=True: chi chiama sa che f può avere il contenuto iniziale delle memorie, e lo rimette nel programma (`r.images`, `r.derivati`).
    split=True: le memorie più grandi di un core si tagliano in pezzi; chi chiama li riunisce nel documento con `r.big`. Se no `legalizza` si ferma.
    divisione: funzione g -> DivisioneFpga (come `compila_fpga(divisione=...)`), o None: la fa `dividi_fpga`.
    cartella: con F > 1 e processi > 1 i pezzi si legalizzano in processi separati, passando di lì.
    fits: function (words of each memory) -> have they room in one FPGA? If in some FPGA they do not, `dividi_fpga` is followed by `spread_memories`."""
    r = Fronte()
    r.F = F
    if images:
        f, r.images = f.take_images()                                          # i passi lavorano sul circuito senza contenuto; `con_contenuto` lo rimette
    f, r.info['catene'] = catene_mux.catene_mux(f)
    r.big = split_memories.big(f)
    if F == 1:
        r.pezzi, r.chip = [f], f
        r.stati = {x['nome']: (x['larghezza'], x['init'], 0) for x in f.regs.values()}
        r.fpga = [Fpga(0, _parole_scritte(f, split), [])]
        r.info.update(lette=0, non_lette=0, caselle=[0])
        con_contenuto(r)
        return r
    nomi_x = [n for _i, n, _w in f.ingressi if n.startswith(CF.COPIA)]
    if nomi_x:
        raise ErroreFronte(f'ingressi del chip con il prefisso {CF.COPIA!r}, riservato alle copie fra FPGA: {nomi_x[:3]}')
    g, letture = ANT.anticipa(f)
    if getattr(divisione, 'impronta', None) not in (None, DF.impronta(g)):                    # saved from the second partition below
        g, letture = ANT.anticipa(f, solo=separate_reads(f))
    d = divisione(g) if divisione else DF.dividi_fpga(g, F, alfa=alfa)
    if not divisione:
        there = [[w for i, x in g.mems.items() if d.fpga_mem[i] == p for w in words_of(x)] for p in range(F)]
        if not all(map(fits, there)) and all(fits([w]) for some in there for w in some):       # no room for one alone: nothing to look for
            detto(f'the memories do not fit in an FPGA (words {[sum(x) for x in there]}): looking for another partition')
            other, tried = spread_memories(g, d, fits), [(g, d)]
            few = letture if other else separate_reads(f)
            if len(few) < len(letture):
                h, some = ANT.anticipa(f, solo=few)
                tried.append((h, DF.dividi_fpga(h, F, alfa=alfa)))
                other = spread_memories(*tried[1], fits)
                if other:
                    g, letture = h, some
            if other:
                d = DF.dividi_fpga(g, F, fissa=other)
            detto('memories moved to FPGAs with more room' if other else f'no partition found, and at most {SPLIT_STEPS} choices were changed in each search: more cores with '
                  f'memory, or --divisione if the biggest group fits in an FPGA; the biggest group of memories kept together has {min(max(sum(x[0]) for x in memory_groups(*y)[0]) for y in tried)} words')
    if d.F != F or d.impronta != DF.impronta(g):
        raise ErroreFronte('la divisione data non è di questo FNX-IR o ha un altro numero di FPGA')
    r.divisione = d                                                        # the one to save: on the FNX-IR with the anticipated reads of `letture`
    nome_d = {n: i for i, n in letture.items()}
    id_d = {x['nome']: i for i, x in g.regs.items()}
    tagliate = [nome_d[n] for n in nome_d if any(id_d[n] in d.letti[p] for p in range(F) if p != d.fpga_reg[id_d[n]])]
    g, letture = ANT.anticipa(f, solo=tagliate, images=r.images)
    r.di, r.letture, r.derivati = f, letture, derived.cones(f, letture) if r.images else []       # a big chip has thousands of cones
    d = DF.dividi_fpga(g, F, alfa=alfa, fissa=d.blocco_pozzo)
    pezzi, r.chip = [CF.pezzo(g, d, p) for p in range(F)], g
    r.stati = {x['nome']: (x['larghezza'], x['init'], d.fpga_reg[i]) for i, x in g.regs.items()}
    r.pezzi = [h if (h.nodi or h.regs or h.mems or h.uscite or h.ingressi) else None for h, _e in pezzi]
    r.info.update(km1_fpga=d.km1, metodo=d.metodo, letture_anticipate=len(letture), operazioni_fpga=[len(x) for x in d.ops])
    detto(f'divise le FPGA: km1 {d.km1}, operazioni {r.info["operazioni_fpga"]}')
    vive = [p for p in range(F) if r.pezzi[p] is not None]
    if cartella and processi > 1:
        nomi = {p: os.path.join(cartella, f'w{p}.pkl') for p in vive}
        for _x, _r in PR.in_processi(_una, [(p, r.pezzi[p], nomi[p], split) for p in vive], processi, lambda x: f'legalizzazione della FPGA {x[0]}'):
            pass
        Ws = {}
        for p in vive:
            with open(nomi[p], 'rb') as fh:
                Ws[p] = pickle.load(fh)
            os.remove(nomi[p])
    else:
        Ws = {p: _parole_scritte(r.pezzi[p], split) for p in vive}
    r.fpga = [Fpga(p, Ws[p], pezzi[p][1]) if p in Ws else None for p in range(F)]
    _caselle(r, g, tieni_parole)
    con_contenuto(r)
    return r


def _caselle(r, g, tieni_parole):
    """chi legge che cosa, dopo le LUT di TUTTE le FPGA; poi una casella per ogni parola che serve ad almeno una FPGA."""
    chieste, lette, non_lette = collections.defaultdict(set), 0, 0
    for q in r.fpga:
        if q is None:
            continue
        usati = valori_letti(q.W)
        for i in q.W.ingressi.values():
            if not i['nome'].startswith(CF.COPIA):
                continue
            rn = i['nome'][len(CF.COPIA):]
            for j, y in enumerate(i['parole']):
                if y in usati:
                    lette += 1
                else:
                    non_lette += 1
                    q.non_lette.append((rn, j))
                if y in usati or tieni_parole:
                    q.arrivi[y] = (rn, j)
                    chieste[rn].add(j)
    casella = [dict() for _ in range(r.F)]
    for x in g.regs.values():                                               # stesso ordine di compila_fpga
        rn = x['nome']
        o = r.stati[rn][2]
        for j in sorted(chieste.get(rn, ())):
            casella[o][(rn, j)] = len(casella[o])
    if max(len(c) for c in casella) > 0x10000:
        raise ErroreFronte('più di 65.536 caselle in una FPGA')
    for q in r.fpga:
        if q is not None:
            q.esporta = {x: casella[q.p][(s['nome'], j)] for s in q.W.stato.values() for j, x in enumerate(s['parole'])
                         if (s['nome'], j) in casella[q.p]}
            if len(q.esporta) != len(casella[q.p]):
                raise ErroreFronte(f'FPGA {q.p}: parole da mandare senza un padrone')
    r.info.update(lette=lette, non_lette=non_lette, caselle=[len(c) for c in casella])
