"""Prove automatiche P1, P2, P4 e P6 del piano (circuiti piccoli). P3, P7 e P8 usano compila4.py ed esegui.py.

Uso: python prove.py [caso | uguale | mano | morti | divisione | riparto | room | disco | comando | golden | guasti | tutte] [--quanti N] [--da SEME] [--processi 4] [--chip FILE.fnx ...]
Esce con 1 se una prova non passa.
"""
import argparse
import ast
import collections
import contextlib
import inspect
import io
import itertools
import json
import math
import multiprocessing
import os
import pickle
import random
import signal
import subprocess
import sys
import tempfile
import time
import types

import percorsi
sys.path.insert(1, os.path.join(percorsi.LAB, 'fase2', 'compilatore', 'test'))
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402
import veloce  # noqa: E402
import interprete  # noqa: E402
import fnx  # noqa: E402
import anticipa as ANT  # noqa: E402
import catene_mux  # noqa: E402
import compila_fpga as CF  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import dividi as D  # noqa: E402
import o8  # noqa: E402
import ridividi as RD  # noqa: E402
import calendario as CAL  # noqa: E402
from test_anticipa import circuito  # noqa: E402
import compila4 as C  # noqa: E402
import controlla4  # noqa: E402
from legalizza import CAMPI_REG  # noqa: E402
import dividi4  # noqa: E402
import documento  # noqa: E402
import fronte  # noqa: E402
import images as IMAGES  # noqa: E402
import morti  # noqa: E402
import processi as PR  # noqa: E402
import program_images  # noqa: E402
import registri as RG  # noqa: E402
import registri4  # noqa: E402
import split_memories as SM  # noqa: E402
import tempi  # noqa: E402

TAB = ISA.leggi_tabella()
QUI = os.path.dirname(os.path.abspath(__file__))


def esegui(f, doc, prog, cicli, seme, python=False, tolti=()):
    """il programma contro l'interprete: None, o dove sono diversi. python: anche il modello Python, che ferma ogni regola dell'ISA. f è il
    chip di partenza: dello stato tolto (`tolti`) non si guarda il valore, tutto il resto sì."""
    try:
        return esegui_programma(f, modello_rif.Programma(doc, prog, TAB), cicli, seme, python, tolti)
    except modello_rif.ErroreModello as e:                    # il modello rifiuta il programma, o si ferma mentre lo esegue
        return f'modello: {e}'


def esegui_programma(f, p, cicli, seme, python=False, tolti=()):
    macchine, rif, r = [veloce.Macchina(p)] + ([modello_rif.Macchina(p)] if python else []), interprete.Interprete(f), random.Random(seme)
    for c in range(cicli):
        val = {n: r.getrandbits(w) for _i, n, w in f.ingressi}
        rif.imposta(val)
        att = rif.valuta()
        rif.fronte()
        st = {n: v for n, v in rif.stato().items() if n not in tolti}
        for m in macchine:
            m.scrivi_ingressi({n: v for n, v in val.items() if n in p.ingressi or not n.startswith(CF.COPIA)})      # una copia che nessuno legge non c'è
            s = m.vcycle()
            if s['uscite'] != att:
                return f'ciclo {c}: uscite'
            for n, v in st.items():
                if s['registri'].get(n, s['memorie'].get(n)) != v:
                    return f'ciclo {c}: {n}'
    return None


def circuito_largo(r):
    """registri larghi 16-60 bit con somme (catene di riporto) lette spesso in una parola sola, e tante letture incrociate: qui i registri
    finiscono presto e i rimedi partono."""
    f = fnx.Fnx()
    f.nome, f.clock = 'largo', 'clk'
    ing = [f.ingresso(f'i{j}', r.choice([16, 40])) for j in range(r.randint(1, 3))]
    reg = [f.registro(f'r{j}', r.choice([16, 33, 48, 60]), r.getrandbits(16)) for j in range(r.randint(4, 10))]
    mem = [f.memoria(f'm{j}', r.choice([16, 40]), r.choice([4, 16]), f'm{j}') for j in range(r.randint(0, 2))]
    val = ing + reg

    def largo(w):
        x = r.choice(val)
        wx = f.larghezze[x]
        if wx == w:
            return x
        if wx > w:
            return f.op('extract', w, [x], [r.randint(0, wx - w)])
        return f.op('concat', w, [f.op('const', w - wx, [], [r.getrandbits(w - wx)]), x])
    for m in mem:
        val.append(f.op('memr', f.mems[m]['larghezza'], [m, largo(r.choice([2, 4]))]))
    for _ in range(r.randint(5, 20)):
        w = r.choice([16, 17, 40, 60])
        val.append(f.op(r.choice(['add', 'sub', 'add', 'xor', 'and']), w, [largo(w), largo(w)]) if r.random() < .8
                   else f.op('mux', w, [largo(1), largo(w), largo(w)]))
    for x in reg:
        f.prossimo(x, largo(f.larghezze[x]))
    for m in mem:
        f.scrivi(m, largo(1), largo(r.choice([2, 4])), largo(f.mems[m]['larghezza']))
    for j in range(r.randint(1, 3)):
        f.uscita(f'o{j}', largo(r.choice([1, 16, 33])))
    return fnx.leggi_testo(f.testo())


def caso(s):
    """un circuito e le opzioni, dal seme. I semi dispari hanno il circuito largo; uno su due di questi ha pochi registri."""
    r = random.Random(s)
    f = circuito_largo(r) if s % 2 else circuito(r)
    F = r.choice([1, 2, 3, 4])
    NX, NY = r.choice([(1, 1), (2, 1), (2, 2), (3, 2), (4, 3), (4, 4), (2, 5)])
    N = r.choice([n for n in (1, 2, 4) if n <= NX * NY])
    Rn = r.choice([4, 8, 16, 32])
    R = max(2 * Rn, r.choice([24, 32, 48, 64, 128, 2048]))
    if s % 4 == 3:                                             # stretto: pochi registri e core vicini, così i rimedi partono spesso
        NX, NY = r.choice([(2, 2), (3, 2), (4, 3)])
        N, Rn = r.choice([1, 2, 4]), r.choice([4, 8])
        R = r.choice([16, 20, 24, 28, 32])
    o = C.Opzioni(NX, NY, N, r.sample(range(1, 9), r.choice([1, 2])), r.choice([(1,), (2,), (2, 1)]), r.choice([3, 14]), R, Rn,
                  r.random() < .3, r.random() < .3)
    div = (lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(s))) if r.random() < .6 else None
    osserva = [d['nome'] for d in list(f.regs.values()) + list(f.mems.values()) if r.random() < .2] if r.random() < .3 else []
    return f, F, o, dict(tieni_stato=not osserva and r.random() < .5, osserva=osserva, divisione=div)


RIFIUTI = ('nessun rimedio', 'dopo 8 giri', 'nessun core con memoria', 'non stanno in')      # quelli di un compilatore senza guasti


def motivo(e):
    """il motivo del rifiuto, o None se non è uno di quelli giusti."""
    return next((f'rifiutato: {t}' for t in RIFIUTI if t in str(e)), None)


def guarda_registri(P, info, R, Rn):
    """§3.6, su un calendario che sta: i registri usati davvero contro i conti scritti; ingressi, arrivi da altre FPGA e padroni nella
    pipeline, copie nella rete; costanti prima nella pipeline, poi nella rete. -> che cosa non va."""
    Rp, usati, male = R - Rn, collections.defaultdict(set), set()
    for (c, _x), r in P.reg.items():
        usati[c].add(r)
    for c, (up, un, k) in P.parti.items():
        sotto = sum(r < Rp for r in usati[c])
        qui = min(k, Rp - up)
        if sum(P.reg[(c, x)] < Rp for x in P.cost.get(c, ())) != qui:
            male.add('costanti nella rete con posto nella pipeline')
        if (sotto, len(usati[c]) - sotto) != (up + qui, un + k - qui) or up > Rp or un > Rn or up + un + k > R:
            male.add('conti dei registri diversi da quelli usati, o oltre i limiti')
    if any(P.reg[(c, x)] >= Rp for c, xs in P.ingr.items() for x in xs) or any(P.reg[(c, x)] >= Rp for x, c in P.padrone.items()):
        male.add('ingressi o padroni nella rete')
    if any(P.reg[(c, x)] < Rp for x, cs in P.copie.items() for c in cs):
        male.add('copie nella pipeline')
    if info['massimi'] != tuple(max((v[i] for v in P.parti.values()), default=0) for i in range(3)):
        male.add('massimi sbagliati')
    return sorted(male)


def caso_uno(s, sposta=None):
    """P2: -> contatori. sposta: se non è None, al posto dell'opzione che esce dal seme."""
    f, F, o, kw = caso(s)
    o.sposta = o.sposta if sposta is None else sposta
    conta, sistema, scegli, tempi_ = collections.Counter(), registri4.sistema, registri4.scegli, tempi.tempi
    non_stavano = set()                                       # i core che in questa FPGA e in questo candidato non stavano
    moved, rebalance = [0], registri4._riparti                # instructions moved by the rebalances of this candidate
    choices = [0]                                             # how many times registers were assigned: once, plus once per round of fixes

    def guarda(*a, **q):
        non_stavano.clear()
        choices[0] = moved[0] = 0
        reason = ''
        try:
            r = sistema(*a, **q)
        except registri4.ErroreParti as e:
            reason = str(e)
            raise
        finally:                                              # §3.6: at most 8 rounds, and giving up because of rounds only after all of them
            conta['schedules with 8 rounds'] += choices[0] == 9
            if choices[0] > 9 or ('giri' in reason and choices[0] != 9):
                conta['SBAGLIATO'] += 1
                conta[f'seed {s}: {choices[0] - 1} rounds of fixes'] += 1
        if r[2]['spostate'] != moved[0]:
            conta['SBAGLIATO'] += 1
            conta[f'seed {s}: {r[2]["spostate"]} moved instructions reported, {moved[0]} moved'] += 1
        if r[2]['giri'] != choices[0] - 1 or (choices[0] == 1 and (r[2]['ritardi'] or r[2]['spostate'])):
            conta['SBAGLIATO'] += 1
            conta[f'seed {s}: {r[2]["giri"]} rounds of fixes reported, {choices[0] - 1} done'] += 1
        conta['core con costanti anche nella rete'] += sum(v[0] + v[2] > o.R - o.Rn for v in r[0].parti.values())
        for male in guarda_registri(r[0], r[2], o.R, o.Rn):
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: registri, {male}'] += 1
        return r

    def fuori(P, W, R, Rn):                                   # un core sta se e solo se sta nei tre limiti, anche pieno fino all'ultimo
        choices[0] += 1
        r = scegli(P, W, R, Rn)
        non_stavano.update(r)
        conta['core pieni fino all\'ultimo registro'] += sum(sum(v) == R or v[1] == Rn for c, v in P.parti.items() if c not in r)
        if sorted(r) != sorted(c for c, (a, b, k) in P.parti.items() if a > R - Rn or b > Rn or a + b + k > R):
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: core che stanno e che non stanno'] += 1
        return r

    def ritardi(P, NX, NY, L, testa=None):                    # §3.6: si ritardano solo i SEND, e solo quelli verso un core che non stava
        for i, ciclo in (testa or {}).items():
            z = P.nodi[i]
            conta['SEND ritardati, controllati'] += ciclo > 0
            if ciclo > 0 and (z.tipo != 'invio' or z.dest not in non_stavano):
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: ritardato un nodo che non è un SEND verso un core che non sta'] += 1
        return tempi_(P, NX, NY, L, testa)
    def counted(*a):
        r = rebalance(*a)
        moved[0] += r[1]
        return r
    registri4._riparti = counted
    registri4.sistema, registri4.scegli, tempi.tempi = guarda, fuori, ritardi
    try:
        doc, prog, info = C.compila(f, F, o, **kw)
    except morti.ErroreMorti:
        return collections.Counter({'rifiutato: nessuno stato arriva a un\'uscita': 1})
    except C.ErroreCompila4 as e:
        if not motivo(e):
            return collections.Counter({'SBAGLIATO': 1, f'seme {s}: {str(e)[:200]}': 1})
        return collections.Counter({motivo(e): 1}) + conta
    finally:
        registri4._riparti = rebalance
        registri4.sistema, registri4.scegli, tempi.tempi = sistema, scegli, tempi_
    e = esegui(f, doc, prog, 20, s, python=s % 4 == 0, tolti=info['tolti'])
    if not e and F > 1 and s % 4 == 1:                        # come P8: ogni FPGA da sola contro il suo pezzo, con le parole che arrivano a caso
        for x in filter(None, info['parti']):
            alone, program = documento.da_sola(x, info['fronte'].stati)
            e = e or esegui(info['fronte'].pezzi[x['p']], alone, program, 10, s)
            if {n: len(v['copie']) for n, v in alone['registri'].items()} != {n: len(v['copie']) for n, v in x['registri'].items()}:
                e = e or 'an FPGA alone: some copies of a register are missing'
        conta['FPGA eseguite anche da sole'] += len([x for x in info['parti'] if x])
    if e:
        return collections.Counter({'SBAGLIATO': 1, f'seme {s}: {e}': 1})
    scelti = [x for x in info['scelti'] if x]
    for x in info['candidati']:                               # l'ultimo XSEND, riletto dal programma
        if 'errore' not in x:
            ultimo = max((t for v in sequenza(x['parte']['prog']).values() for t, nome, _c in v if nome == 'XSEND'), default=-1)
            if ultimo != x['ultimo_xsend']:
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: ultimo XSEND {x["ultimo_xsend"]}, nel programma {ultimo}'] += 1
            if doc['P'] != 4096:                              # the limit of the ISA, written in the document too
                conta['SBAGLIATO'] += 1
                conta[f'seed {s}: P {doc["P"]} in the document'] += 1
            if x['programma'] != max(map(len, x['parte']['prog'].values()), default=0) or doc['W'] != max(q['parte']['W'] for q in scelti):
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: programma più lungo o W diversi da quelli scritti'] += 1
    if F > 1:                                                 # §3.3: parole lette e non lette, contate dai pezzi
        x = info['fronte'].info
        arrivi = sum(len(q.arrivi) for q in info['fronte'].fpga if q)
        tutte = sum(-(-w // 16) for h in info['fronte'].pezzi if h for _i, n, w in h.ingressi if n.startswith(CF.COPIA))
        if x['lette'] + x['non_lette'] != tutte or arrivi != (tutte if o.tieni_parole else x['lette']):
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: parole lette {x["lette"]}, non lette {x["non_lette"]}, arrivi {arrivi}, in tutto {tutte}'] += 1
    tutti, ci_sono = {d['nome'] for d in [*f.regs.values(), *f.mems.values()]}, set(doc['registri']) | set(doc['memorie'])
    if tutti - ci_sono != set(info['tolti']) or set(kw['osserva']) - ci_sono or (kw['tieni_stato'] and info['tolti']):
        conta['SBAGLIATO'] += 1                               # §3.1: quello che si dice tolto non c'è, tutto il resto sì
        conta[f'seme {s}: stato tolto o tenuto diverso da quello detto'] += 1
    fr = info['fronte']                                       # §3.2: restano solo le letture anticipate che servono a un'altra FPGA
    anticipate = {d['nome'] for d in fr.chip.regs.values()} - tutti           # o a calcolare l'indirizzo di una di quelle
    servono = set()
    if anticipate:
        g, tutte = ANT.anticipa(catene_mux.catene_mux(info['f'])[0])
        di = {d['nome']: i for i, d in g.regs.items()}
        servono = {i for i, n in tutte.items() if any(di[n] in x and p != fr.divisione.fpga_reg[di[n]] for p, x in enumerate(fr.divisione.letti))}
        servono = {tutte[i] for i in ANT.catena(catene_mux.catene_mux(info['f'])[0], servono)}
    if not anticipate <= servono:
        conta['SBAGLIATO'] += 1
        conta[f'seme {s}: una lettura anticipata che non serve a nessuna altra FPGA'] += 1
    conta['letture anticipate'] += bool(anticipate)
    for x in scelti:                                          # §3.8: la divisione che resta scritta è quella del programma
        if 'spostati' in x:
            q = info['fronte'].fpga[x['p']]
            try:
                rifatta, div, _i = C.candidato(q, C.senza_non_lette(q), x['div'], o, TAB, riparti=False)
            except C.NON_STA:
                rifatta, div = None, x['div']
            if rifatta != x['parte'] or div.core != x['div'].core:
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: dopo lo spostamento la divisione non è quella del programma'] += 1
    for x in [x for x in info['prima_di_spostare'] if x]:     # §3.7: il VCPL più corto; a parità l'ultimo XSEND più presto
        qui = [(q['vcpl'], q['ultimo_xsend']) for q in info['candidati'] if q['p'] == x['p'] and 'errore' not in q]
        if (x['vcpl'], x['ultimo_xsend']) != min(qui):
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: non è scelto il candidato migliore'] += 1
        pari = {b for a, b in qui if a == x['vcpl']}
        conta['scelta decisa dall\'ultimo XSEND'] += len(pari) > 1
    if o.sposta:                                              # §3.8: si prova sempre la FPGA più lenta, e si tiene solo se scende
        ora = {x['p']: x['vcpl'] for x in info['prima_di_spostare'] if x}
        for p in info['provate_a_spostare']:
            if ora[p] != max(ora.values()) or info['scelti'][p]['vcpl'] > ora[p] - ('spostati' in info['scelti'][p]):
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: spostati gli alberi della FPGA sbagliata, o tenuti se peggiora'] += 1
            scesa = info['scelti'][p]['vcpl'] < ora[p]
            ora[p] = info['scelti'][p]['vcpl']
        if scesa and max(ora, key=lambda p: (ora[p], -p)) not in info['provate_a_spostare']:
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: spostamento fermato quando poteva ancora provare'] += 1
    for x in scelti:
        a, b, k = x['massimi']
        if a > o.R - o.Rn or b > o.Rn or x['programma'] > documento.P_MAX:
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: fuori dai limiti'] += 1
    conta['eseguiti'] += 1
    conta['F > 1'] += F > 1
    conta['N > 1 con memorie'] += o.N > 1 and bool(info['f'].mems)
    if any(x['ritardi'] for x in scelti):
        conta['rimedio a, SEND ritardati'] += 1
        rimetti = _senza_ritardi()
        try:
            C.compila(f, F, o, **kw)
        except C.ErroreCompila4:
            conta['rimedio a, senza non sta'] += 1
        finally:
            rimetti()
    conta['rimedio b, istruzioni spostate'] += any(x['spostate'] for x in scelti)
    conta['alberi spostati'] += any('spostati' in x for x in scelti)
    conta['parole non lette tolte'] += bool(not o.tieni_parole and F > 1 and info['fronte'].info['non_lette'])
    conta['stato morto tolto'] += bool(info['tolti'])
    conta['due passi con lavoro urgente'] += any(x['passi'] == 2 and x['urgenti'] for x in scelti)
    return conta


def sequenza(prog):
    """per core: (ciclo, istruzione, campi che non sono registri)."""
    out = {}
    for fc, parole in prog.items():
        t, s = 0, []
        for w in parole:
            nome, v = ISA.decodifica(TAB, w)
            if nome != 'NOP':
                s.append((t, nome, tuple(sorted((c, x) for c, x in v.items() if c not in ISA.REGISTRI))))
            t += v['n'] if nome == 'NOP' else 1
        out[fc] = s
    return out


def uguale_uno(s):
    """P1: con le opzioni spente le stesse istruzioni agli stessi cicli del compilatore della fase 2. With F > 1, every other seed
    partitions the FPGAs with the default (KaHyPar), the rest at random. One seed in three also moves the trees (§3.8). With F = 1 the partition in two
    steps must give the same program as the one in one step (§3.4)."""
    r = random.Random(s)
    f = circuito(r)
    F, L = r.choice([1, 1, 2, 3, 4, 8]), r.choice([3, 14])
    k, NX, NY = r.choice([(1, 1, 1), (2, 2, 1), (4, 2, 2), (6, 3, 2), (9, 3, 3), (12, 4, 3)])
    div = (lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(s))) if F > 1 and s % 2 else None
    move = s % 3 == 0
    o = C.Opzioni(NX, NY, 1, (1,), (1,), L, tieni_parole=True, sposta=move)
    d1, p1, _i = CF.compila_fpga(f, F, k=k, L=L, divisione=div, sposta=move, tab=TAB)
    d2, p2, info = C.compila(f, F, o, True, divisione=div)
    if F == 1:
        o.passi = (2,)
        if C.compila(f, F, o, True)[:2] != (d2, p2):
            return collections.Counter({'SBAGLIATO': 1, f'seed {s}: F 1, two steps differ from one (k {k}, L {L})': 1})
    if any(x and x['giri'] for x in info['scelti']):
        return collections.Counter({'con un rimedio, non confrontati': 1})
    if d1['vcpl'] != d2['vcpl'] or sequenza(p1) != sequenza(p2):
        return collections.Counter({'SBAGLIATO': 1, f'seme {s}: diverso dalla fase 2 (F {F}, k {k}, L {L})': 1})
    return collections.Counter({'uguali': 1, 'uguali con F = 1' if F == 1 else 'uguali con F > 1, ' + ('random partition' if div else 'default partition'): 1,
                                'same, with trees moved': any(x and 'spostati' in x for x in info['scelti'])})


def a_mano():
    """P2, caso a mano: registro di 3 parole, ognuna con un valore iniziale diverso, letto dall'altra FPGA in una parola sola."""
    conta = collections.Counter()
    for j in range(3):
        f = fnx.Fnx()
        f.nome, f.clock = 'mano', 'clk'
        a = f.ingresso('a', 48)
        lungo = f.registro('lungo', 48, 0x3333_2222_1111)
        corto = f.registro('corto', 16, 7)
        f.prossimo(lungo, f.op('add', 48, [lungo, a]))
        f.prossimo(corto, f.op('add', 16, [corto, f.op('extract', 16, [lungo], [16 * j])]))
        f.uscita('o', corto)
        f = fnx.leggi_testo(f.testo())
        dove = {('r', 'lungo'): 0, ('r', 'corto'): 1, ('o', 0): 1}
        for tieni in (False, True):
            o = C.Opzioni(2, 2, 1, (1,), tieni_parole=tieni)
            doc, prog, info = C.compila(f, 2, o, divisione=lambda g: DF.dividi_fpga(g, 2, fissa=dove))
            arrivi = sorted(set(info['fronte'].fpga[1].arrivi.values()))
            giusti = [('lungo', q) for q in range(3)] if tieni else [('lungo', j)]
            e = esegui(f, doc, prog, 50, j, python=True)
            ok = e is None and arrivi == giusti and len(doc['scambi']) == len(giusti)
            conta['uguali' if ok else 'SBAGLIATO'] += 1
            if not ok:
                conta[f'parola {j}, tieni {tieni}: {e}, arrivi {arrivi}'] += 1
    return conta


def chip_with_images():
    """two memories with a first content, the second read at an address that the first gives; one without; one with a content that no output needs"""
    f = fnx.Fnx()
    f.nome, f.clock = 'images', 'clk'
    write = f.ingresso('write', 1)
    at = f.registro('at', 2, 1)
    f.prossimo(at, f.op('add', 2, [at, f.op('const', 2, [], [1])]))
    rom, plain, unused, book = (f.memoria(n, w, 4, n) for n, w in (('rom', 40), ('plain', 40), ('unused', 8), ('book', 16)))
    word = f.op('memr', 40, [rom, at])
    page = f.op('memr', 16, [book, f.op('extract', 2, [word], [32])])
    f.scrivi(rom, write, at, f.op('memr', 40, [plain, at]))
    f.scrivi(plain, write, at, word)
    f.scrivi(book, write, at, f.op('extract', 16, [word], [0]))
    f.scrivi(unused, write, at, f.op('const', 8, [], [7]))
    total = f.registro('total', 40, 5)
    f.prossimo(total, f.op('add', 40, [total, word]))
    last = f.registro('last', 16, 9)
    f.prossimo(last, f.op('xor', 16, [last, page]))
    f.uscita('total', total)
    f.uscita('last', last)
    f = fnx.leggi_testo(f.testo())
    return f.with_images({'rom': IMAGES.Image({0: 68, 1: 3 << 32 | 51, 3: 1 << 32 | 17}, True), 'unused': IMAGES.Image({1: 1}, False),
                          'book': IMAGES.Image({1: 0x1111, 3: 0x3333}, False)})


def first_contents(_s=0):
    """P2, memories that start from a content: in the program, in the circuits that are written, in memory and on disk; and who cannot carry it stops."""
    conta, f = collections.Counter(), chip_with_images()

    def want(ok, what):
        conta['uguali' if ok else 'SBAGLIATO'] += 1
        if not ok:
            conta[what] += 1

    def refused(fun, what, error, text):
        try:
            fun()
        except error as e:
            return want(text in str(e), f'{what}: {e}')
        want(False, f'{what}: accepted')
    early = alone = empty = 0
    for s in range(12):
        F = (1, 2, 2, 4)[s % 4]
        watch, alive = (('unused',), ['rom', 'unused', 'book']) if s % 3 == 0 else ((), ['rom', 'book'])
        kw = dict(osserva=watch, divisione=(lambda g, F=F, s=s: DF.dividi_fpga(g, F, a_caso=random.Random(s))) if F > 1 else None)
        o = C.Opzioni(2, 2, 1, (1,), exchange=(0, 1, 100)[s // 4])                # with batches (batches.py) the contents go by the same road
        doc, prog, info = C.compila(f, F, o, **kw)
        r = info['fronte']
        want(doc['isa'] == 102 and sorted(doc['immagini']) == sorted(alive) and doc['loadable'] == ['rom'], f'{s}: contents in the program')
        want([d['registro'] for d in doc['derivati']] == list(r.letture.values()), f'{s}: early reads in the program')
        early += len(r.letture)
        want(esegui_programma(f, modello_rif.Programma(doc, prog, TAB, images=True), 12, s, python=True, tolti=info['tolti']) is None, f'{s}: not the interpreter')
        want(info['tolti'] == ([] if watch else ['unused']), f'{s}: removed {info["tolti"]}')
        written = {n for g in [r.chip] for n, x in g.take_images()[1].items() if not x.loadable}
        want(written == set(alive), f'{s}: contents in the divided chip')
        for q, g, x in zip(r.fpga, r.pezzi, info['parti']):
            if q is None:
                empty += 1
                continue
            g, images = g.take_images()
            here = [d['nome'] for d in g.mems.values() if d['nome'] in alive]
            want(list(images) == here and not any(i.loadable for i in images.values()) and sorted(q.images) == sorted(here), f'{s}: contents in piece {q.p}')
            if here:
                alone += 1
                refused(lambda x=x: documento.da_sola(x, r.stati), f'{s}: an FPGA alone', CF.ErroreCompilaFpga, 'non porta il contenuto')
            elif F > 1:
                documento.da_sola(x, r.stati)
        with tempfile.TemporaryDirectory() as d:
            u = os.path.join(d, 'x')

            def say(x, u=u):                                      # some lines come from another process
                with open(u + '.said', 'a', encoding='utf-8') as h:
                    h.write(x + '\n')
            with open(u + '.fnx', 'w', encoding='utf-8') as h:
                h.write(f.testo())
            on_disk = C.compila_su_disco(u + '.fnx', u, F, o, processi=1 + s % 2, detto=say, **kw)
            want(on_disk[:2] == (doc, prog), f'{s}: on disk another program')
            with open(u + '.said', encoding='utf-8') as h:
                want(f'memorie 4 -> {len(alive) + 1}\n' in h.read(), f'{s}: memories removed, on the screen')
            p = modello_rif.Programma.da_file(u, images=True)
            want(esegui_programma(f, p, 12, s, tolti=info['tolti']) is None, f'{s}: the file is not the interpreter')
            with open(u + '.lavoro/chip.fnx', encoding='utf-8') as h:
                want(h.read() == r.chip.testo(), f'{s}: chip.fnx')
            real = program_images.attach
            program_images.attach = lambda doc, _images, _derived: doc
            try:
                for name, route in (('in memory', lambda: C.compila(f, F, o, **kw)), ('on disk', lambda: C.compila_su_disco(u + '.fnx', u, F, o, detto=say, **kw))):
                    refused(route, f'{s}: contents lost {name}', program_images.ImagesError, 'images lost')
            finally:
                program_images.attach = real
            want(not os.path.exists(u + '.fnxp.json'), f'{s}: a program without its contents is left on disk')
    refused(lambda: fronte.prepara(f, 1), 'front without `images`', fnx.ErroreFnx, 'immagin')
    want(early and alone and empty, f'nothing to look at: {early} early reads, {alone} FPGAs with contents, {empty} empty')
    return conta


def big_memories(_s=0):
    """memories bigger than a core (ISA §6, `pezzi`), here with banks of 2 entries: one memory in the program, in pieces in the cores, in memory and on disk; and who does not ask
    for the cut stops."""
    count, f, real = collections.Counter(), chip_with_images(), (SM.BANK, SM.WORDS)

    def want(ok, what):
        count['good' if ok else 'SBAGLIATO'] += 1
        if not ok:
            count[what] += 1
    SM.BANK, SM.WORDS = 2, 4
    try:
        for s in range(8):
            F, g, watch = 1 + s % 2, f if s < 6 else f.take_images()[0], ('unused',) if s % 3 == 0 else ()
            kw = dict(osserva=watch, divisione=(lambda g, s=s: DF.dividi_fpga(g, 2, a_caso=random.Random(s))) if F > 1 else None)
            o = C.Opzioni(2, 2, 1, (1,))
            doc, prog, info = C.compila(g, F, o, **kw)
            want(sorted(n for n, x in doc['memorie'].items() if 'pezzi' in x) == ['plain', 'rom'] and all(len(doc['memorie'][n]['pezzi']) == 6 for n in ('rom', 'plain')), f'{s}: pieces')
            want(sorted(doc.get('immagini', ())) == (['book', 'rom', *watch] if s < 6 else []), f'{s}: contents {sorted(doc.get("immagini", ()))}')
            want(esegui_programma(g, modello_rif.Programma(doc, prog, TAB, images=True), 12, s, python=True, tolti=info['tolti']) is None, f'{s}: not the interpreter')
            r = info['fronte']
            for q, h in zip(r.fpga, r.pezzi):
                want(q is None or sorted(q.images) == sorted(h.take_images()[1]), f'{s}: contents in a piece')
            with tempfile.TemporaryDirectory() as d:
                on_disk = C.compila_su_disco(None, os.path.join(d, 'x'), F, o, processi=1 + s // 2 % 2, detto=lambda *_: None, f=g, **kw)
                want(on_disk[:2] == (doc, prog), f'{s}: on disk another program')
    finally:
        SM.BANK, SM.WORDS = real
    try:
        fronte.prepara(chip_memorie(1, 40000), 1)
        want(False, 'front without `split`')
    except fronte.legalizza.ErroreLegalizza as e:
        want('40000' in str(e), f'front without `split`: {e}')
    for w, depth in (16, 32768), (16, 32769), (17, 16384), (17, 16385), (33, 100000), (1, 65536):         # as many words as the pieces that `split` makes, and as big
        g = fnx.Fnx()
        g.nome, g.clock = 'one', 'clk'
        g.memoria('m', w, depth, 'm')
        x = {'larghezza': w, 'profondita': depth}
        want(sorted(fronte.words_of(x)) == sorted(y['profondita'] * fronte.legalizza.parole(y['larghezza']) for y in SM.split(g).mems.values()), f'words of {depth} x {w}')
    f = chip_memorie(1, 4)                                    # on disk the front is in a process of its own, and the error says which: a memory that is too big does not stop it any more
    x = f.registro('divided', 16, 7)
    f.prossimo(x, f.op('divu', 16, [x, x]))
    try:
        with tempfile.TemporaryDirectory() as d:
            C.compila_su_disco(None, os.path.join(d, 'x'), 1, C.Opzioni(2, 1, 1, (1,)), tieni_stato=True, processi=1, detto=lambda *_: None, f=f)
        want(False, 'a division')
    except PR.ErroreProcesso as e:
        want('errore nel processo di divisione fra le FPGA:' in str(e) and 'non supportati' in str(e), f'the process of the front: {str(e)[:200]}')
    f = many_memories([40000, 40000], [])                     # one for each FPGA, in two cores: counted whole they would fit nowhere
    doc, prog, _i = C.compila(f, 2, C.Opzioni(2, 1, 1, (1,)), tieni_stato=True, divisione=None)
    want(esegui(f, doc, prog, 20, 1) is None and all('pezzi' in x for x in doc['memorie'].values()), 'two big memories')
    return count


def circuito_grande(r, memorie=0):
    """150-300 operazioni in catene lunghe e diverse: una parte serve all'altra FPGA, una parte no. Di serie senza memorie."""
    f = fnx.Fnx()
    f.nome, f.clock = 'grande', 'clk'
    reg = [f.registro(f'r{j}', 16, j) for j in range(24)]
    for x in reg:
        v = x
        for _ in range(r.randint(3, 14)):
            v = f.op(r.choice(['add', 'sub', 'mul']), 16, [v, r.choice(reg)])
        f.prossimo(x, v)
    for j in range(memorie):
        m, y = f.memoria(f'm{j}', 16, 16, f'm{j}'), f.registro(f'y{j}', 16, 0)
        i = f.op('extract', 4, [reg[j]], [0])
        f.prossimo(y, f.op('add', 16, [f.op('memr', 16, [m, i]), reg[j + 1]]))
        f.scrivi(m, f.op('extract', 1, [reg[j + 2]], [0]), i, y)
    f.uscita('o', reg[0])
    return fnx.leggi_testo(f.testo())


def divisione_uno(s):
    """§3.4: le istruzioni urgenti (contate qui in un altro modo, in avanti) sono divise in parti uguali fra i core con i due passi, e con un
    passo solo no; semi diversi danno divisioni diverse."""
    r = random.Random(s)
    f, conta = circuito_grande(r), collections.Counter()
    q = fronte.prepara(f, 2, lambda g: DF.dividi_fpga(g, 2, fissa={**{('r', f'r{j}'): j % 2 for j in range(24)}, ('o', 0): 0})).fpga[0]
    W, NX, NY = C.senza_non_lette(q), 3, 2
    capo = {n for v in W.stato.values() for x, n in zip(v['parole'], v['next']) if x in q.esporta}
    chi_usa = collections.defaultdict(list)                   # istruzione -> istruzioni che leggono il suo risultato
    di = {d['rd']: k for k, d in enumerate(W.istr)}
    for k, d in enumerate(W.istr):
        for c in ('a', 'b', 'c', 'd'):
            if c in d and d[c] in di:
                chi_usa[di[d[c]]].append(k)
    urgente = {}
    for k in range(len(W.istr) - 1, -1, -1):
        urgente[k] = W.istr[k]['rd'] in capo or any(urgente[u] for u in chi_usa[k])
    g, received, real_partition = D.Grafo(W), [], RD._parti
    RD._parti = lambda weights, nets, k, *a: received.append((sorted(weights), collections.Counter(len(set(x)) for x in nets), k)) or real_partition(weights, nets, k, *a)
    try:
        div = {(p, seme): dividi4.dividi(W, q.esporta, NX, NY, 1, seme, p) for p in (1, 2) for seme in (1, 2)}
        calls = len(received)
        few = len({g.vertice[k] for k, u in urgente.items() if u and k in g.vertice})
        dividi4.dividi(W, q.esporta, few, 1, 1, 1, 2)
    finally:
        RD._parti = real_partition
    tot = sum(1 for k, u in urgente.items() if u and W.istr[k]['nome'] != 'SET')
    # what KaHyPar receives: first only the urgent work with all its nets, then everything
    weight = collections.Counter(g.vertice[k] for k, u in urgente.items() if u and k in g.vertice)
    nets = collections.Counter(len({x for x in pin if x in weight}) for _v, pin, _s in g.archi)
    del nets[0], nets[1]                                      # a single vertex is not a net
    first = sorted(weight.values()), nets, NX * NY
    second = sorted(g.pesi), collections.Counter(len(set(pin)) for _v, pin, _s in g.archi), NX * NY
    if [(a, collections.Counter({n: v for n, v in b.items() if n > 1}), k) if i % 2 == 0 else (a, b, k) for i, (a, b, k) in enumerate(received[:calls])] != [first, second] * 2:
        conta['SBAGLIATO'] += 1
        conta[f'seed {s}: KaHyPar does not receive the urgent work and then everything'] += 1
    # §3.4, small cases: with as many cores as urgent vertices the first step is done by hand and KaHyPar only runs the second one
    ok = 1 < few < len(g.pesi) and received[calls:] == [(*second[:2], few)]
    conta['urgent work placed by hand' if ok else 'SBAGLIATO'] += 1
    conta[f'seed {s}: {few} urgent vertices on {few} cores, KaHyPar runs {len(received) - calls} times'] += not ok
    tetto = 1.03 * -(-tot // (NX * NY))                       # il limite di KaHyPar con epsilon 3 %
    for (p, seme), d in div.items():
        carico = collections.Counter(d.core[k] for k, u in urgente.items() if u and k in d.core)
        if p == 2 and (max(carico.values()) > tetto or d.urgenti != tot):
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: urgenti per core {sorted(carico.values())}, al più {tetto:.0f}'] += 1
        if set(d.core.values()) != set(range(NX * NY)):       # §3.4: i core del toro sono tutti
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: core usati {sorted(set(d.core.values()))}'] += 1
        conta['un passo solo: urgenti non in parti uguali'] += p == 1 and max(carico.values()) > tetto
    for NX, NY in ((4, 2), (3, 3)):                           # §3.4, N 1: `dividi._posti` up to 8 cores included, then the local search (with 8
        used, real = [], (D._posti, o8.posti)                 # cores phase 2 builds a 3 x 3 torus with an empty slot, so P1 cannot check this)
        D._posti, o8.posti = lambda *a: used.append('exhaustive') or real[0](*a), lambda *a: used.append('search') or real[1](*a)
        try:
            dividi4.dividi(W, q.esporta, NX, NY, 1, 1, 2)
        finally:
            D._posti, o8.posti = real
        ok = used == ['exhaustive' if NX * NY <= 8 else 'search']
        conta['placement with 8 and 9 cores' if ok else 'SBAGLIATO'] += 1
        conta[f'seed {s}: placement on the {NX} x {NY} torus with {used}'] += not ok
    conta['due passi: urgenti in parti uguali'] += 1
    if div[2, 1].core == div[2, 2].core:
        conta['semi uguali'] += 1
    else:
        conta['semi diversi, divisioni diverse'] += 1
    return conta


def chip_memorie(quante, profondita, lette=None, written=None):
    """`quante` memorie da 16 bit; solo le prime `lette` (di serie tutte) hanno istruzioni, le altre non le legge e non le scrive nessuno.
    written: only the first ones are written, the others are only read. `profondita` may be a list, one for each memory."""
    depths = profondita if isinstance(profondita, list) else [profondita] * quante
    f = fnx.Fnx()
    f.nome, f.clock = 'memorie', 'clk'
    i = f.registro('i', 15, 0)
    mem = [f.memoria(f'm{j}', 16, depth, f'm{j}') for j, depth in enumerate(depths)][:lette]
    v = f.op('const', 16, [], [1])
    for m in mem:
        v = f.op('add', 16, [v, f.op('memr', 16, [m, i])])
    f.prossimo(i, f.op('extract', 15, [f.op('add', 16, [v, f.op('concat', 16, [f.op('const', 1, [], [0]), i])])], [0]))
    for m in mem[:written]:
        f.scrivi(m, f.op('extract', 1, [i], [0]), i, v)
    f.uscita('o', i)
    return fnx.leggi_testo(f.testo())


def idle_memories(depths):
    """a counter and 16-bit memories without instructions, one for each depth."""
    f = fnx.Fnx()
    f.nome, f.clock = 'idle_memories', 'clk'
    a = f.registro('a', 16, 1)
    f.prossimo(a, f.op('add', 16, [a, a]))
    f.uscita('a', a)
    for j, depth in enumerate(depths):
        f.memoria(f'm{j}', 16, depth, f'm{j}')
    return fnx.leggi_testo(f.testo())


def unlinked(n, linked=0):
    """`n` registers of host inputs only: urgent work without connections between two FPGAs.
    `linked` more registers have connections, but nothing urgent."""
    f = fnx.Fnx()
    f.nome, f.clock = 'unlinked', 'clk'
    i = [f.ingresso(f'i{j}', 16) for j in range(2 * n)]
    regs = [f.registro(f'r{j}', 16, j) for j in range(n)]
    for j, x in enumerate(regs):
        f.prossimo(x, f.op('add', 16, [i[2 * j], i[2 * j + 1]]))
    v = regs[0]
    for x in regs[1:]:
        v = f.op('xor', 16, [v, x])
    y = f.registro('y', 16, 0)
    f.prossimo(y, v)
    f.uscita('o', y)
    for j in range(linked):
        z = f.registro(f'z{j}', 16, j + 1)
        f.prossimo(z, f.op('xor', 16, [f.op('add', 16, [z, i[j]]), z]))
        f.uscita(f'z{j}', z)
    return fnx.leggi_testo(f.testo())


def no_empty_partition(run):
    """runs `run` with a KaHyPar that refuses a graph without connections: the real one may crash on it."""
    real = dividi4.RD._parti

    def refuses(weights, edges, *a, **k):
        if not edges:
            raise dividi4.ErroreDividi('a graph without connections given to KaHyPar')
        return real(weights, edges, *a, **k)
    dividi4.RD._parti = refuses
    try:
        return run()
    finally:
        dividi4.RD._parti = real


def wide_memories(live, idle, depth, w=48):
    """`live` memories with instructions and `idle` without, each of `depth` entries of `w` bits."""
    f = fnx.Fnx()
    f.nome, f.clock = 'wide_memories', 'clk'
    i = f.registro('i', 16, 1)
    v = i
    for j in range(live + idle):
        m = f.memoria(f'm{j}', w, depth, f'm{j}')
        if j < live:
            a = f.op('extract', 13, [i], [0])
            v = f.op('add', 16, [v, f.op('extract', 16, [f.op('memr', w, [m, a])], [w - 16])])
            f.scrivi(m, f.op('extract', 1, [i], [0]), a, f.op('concat', w, [f.op('const', w - 32, [], [3]), i, i]))
    f.prossimo(i, v)
    f.uscita('o', i)
    return fnx.leggi_testo(f.testo())


def many_memories(used, idle, queues=0, own=False):
    """16-bit memories with these depths, read and written or without instructions, each used one with its own register, tied to the next in a ring;
    `queues`: how many more small ones, 2 words of 64 bits, about ten instructions each; `own`: each with its register, not 32 for all."""
    f = fnx.Fnx()
    f.nome, f.clock = 'many_memories', 'clk'
    i = f.registro('i', 15, 3)
    f.prossimo(i, f.op('add', 15, [i, f.op('const', 15, [], [5])]))
    regs = [f.registro(f'r{j}', 16, j + 1) for j in range(max(1, len(used)))]
    new = [f.op('add', 16, [x, regs[(j + 1) % len(regs)]]) for j, x in enumerate(regs)]
    for j, depth in enumerate(used):
        m, bits = f.memoria(f'm{j}', 16, depth, f'm{j}'), max(1, min(15, depth.bit_length() - 1))
        at = f.op('extract', bits, [i], [0])
        f.scrivi(m, f.op('extract', 1, [regs[j]], [0]), at, regs[j])
        new[j] = f.op('xor', 16, [new[j], f.op('memr', 16, [m, at])])
    for j, x in enumerate(regs):
        f.prossimo(x, new[j])
        f.uscita(f'o{j}', x)
    many = queues if own else 32 if queues else 0
    wide = [f.registro(f'w{j}', 64, 7 * j + 1) for j in range(many)]
    new = list(wide)
    for q in range(queues):
        m, at = f.memoria(f'q{q}', 64, 2, f'q{q}'), f.op('extract', 1, [i], [q % 15])
        f.scrivi(m, f.op('extract', 1, [i], [(q + 3) % 15]), f.op('extract', 1, [i], [(q + 5) % 15]), wide[q % many])
        new[q % many] = f.op('xor', 64, [new[q % many], f.op('memr', 64, [m, at])])
    for j, x in enumerate(wide):
        f.prossimo(x, f.op('add', 64, [new[j], wide[(j + 1) % many]]))
        f.uscita(f'v{j}', x)
    for j, depth in enumerate(idle):
        f.memoria(f'idle{j}', 16, depth, f'idle{j}')
    return fnx.leggi_testo(f.testo())


def tied_memories(groups, idle=(), ops=0):
    """groups of 16-bit memories that must stay in the same FPGA: they are read together at an address that comes from an input, and each is written with
    what is read from the one before. `ops`: more operations after the reads of each group."""
    f = fnx.Fnx()
    f.nome, f.clock = 'tied_memories', 'clk'
    i = f.registro('i', 15, 3)
    f.prossimo(i, f.op('add', 15, [i, f.op('const', 15, [], [5])]))
    at = f.op('xor', 15, [i, f.ingresso('a', 15)])
    for g, depths in enumerate(groups):
        lanes = [f.registro(f'r{g}_{j}', 16, g + j + 1) for j in range(8)]
        data, reads = lanes[0], []
        for j, depth in enumerate(depths):
            m, bits = f.memoria(f'm{g}_{j}', 16, depth, f'm{g}_{j}'), max(1, min(15, depth.bit_length() - 1))
            f.scrivi(m, f.op('extract', 1, [lanes[1]], [0]), f.op('extract', bits, [i], [0]), data)
            data = f.op('memr', 16, [m, f.op('extract', bits, [at], [0])])
            reads.append(data)
        new = [f.op('add', 16, [x, reads[j % len(reads)]]) for j, x in enumerate(lanes)]
        for n in range(ops // 8):
            new = [f.op('add' if n % 2 else 'xor', 16, [x, lanes[(j + 1 + n) % 8]]) for j, x in enumerate(new)]
        for x, y in zip(lanes, new):
            f.prossimo(x, y)
        f.uscita(f'o{g}', lanes[0])
        f.uscita(f'read{g}', data)
    for j, depth in enumerate(idle):
        f.memoria(f'idle{j}', 16, depth, f'idle{j}')
    return fnx.leggi_testo(f.testo())


def read_and_written(r):
    """memories of many widths, read straight at an input or a register and written with operations of their own: the operations of a group are also before what is written."""
    f = fnx.Fnx()
    f.nome, f.clock = 'read_and_written', 'clk'
    i = f.registro('i', 8, 1)
    f.prossimo(i, f.op('add', 8, [i, i]))
    a = f.ingresso('a', 8)
    for j in range(r.randint(2, 5)):
        w = r.randint(1, 70)
        m, x = f.memoria(f'm{j}', w, r.randint(2, 200), f'm{j}'), f.registro(f'r{j}', w, j)
        f.prossimo(x, f.op('memr', w, [m, r.choice([a, i])]))
        for _ in range(r.randint(1, 3)):
            f.scrivi(m, f.op('extract', 1, [i], [r.randrange(8)]), i, f.op('add', w, [f.op('xor', w, [x, x]), x]))
        f.uscita(f'o{j}', x)
    return fnx.leggi_testo(f.testo())


def room_case(s):
    """a chip whose memories are cut from the memory cores of the machine: an arrangement exists because the chip is made from it. -> (chip, F, options)"""
    r = random.Random(s)
    F, N, M, heavy = r.choice([1, 1, 2, 3, 4]), r.choice([1, 2, 3, 4]), r.randint(1, 4), s % 5 == 0
    if heavy:
        F, M = r.choice([1, 1, 2]), r.choice([3, 4])
    own = heavy and s % 2 == 1                                # each queue with its register: the registers of the core are the limit, not its program
    room, queues = 32768 if N > 1 else 16384, (r.randint(30, 45) if own else r.randint(90, 130)) * F * M if heavy else 0
    used, idle, never = [], [], r.choice([0, 0, .3, 1])
    for _place in range(F * M):
        left = int((room - (8 * queues // (F * M))) * r.uniform(.4, .93))
        cuts = sorted(r.sample(range(1, left), r.randint(0, 3)))
        sizes = [b - a for a, b in zip([0, *cuts], [*cuts, left])]
        if s % 5 == 1:                                        # tied, with many operations: the average FPGA is half full of instructions
            used.append(sizes)
            continue
        for x in sizes:
            (idle if r.random() < never else used).append(x)
    r.shuffle(used)
    o = C.Opzioni(N * M, 1, N, (1,), L=r.choice([3, 14]))
    return tied_memories(used, idle, 700 * N if F > 1 else 0) if s % 5 == 1 else many_memories(used, idle, queues, own), F, o


def room_uno(s):
    """§3.4: a chip whose memories have room is not refused, neither for the words nor because the instructions of the memories pile up in a core."""
    count = collections.Counter()
    f, F, o = room_case(s)
    for o.semi in ((1,), (1, 2, 3)):                          # what is refused with one seed must compile with the default ones
        try:
            doc, prog, _info = C.compila(f, F, o, tieni_stato=True)
            break
        except C.ErroreCompila4 as e:
            why = str(e)[:250]
    else:
        return collections.Counter({'SBAGLIATO': 1, f'seme {s}: refused, {why}': 1})
    e = esegui(f, doc, prog, 12, s)
    count['compiled and equal' if e is None else 'SBAGLIATO'] += 1
    count[f'seme {s}: {e}'] += e is not None
    return +count


def one_instruction():
    """no state: one operation between two inputs."""
    f = fnx.Fnx()
    f.nome, f.clock = 'one_instruction', 'clk'
    f.uscita('o', f.op('and', 16, [f.ingresso('a', 16), f.ingresso('b', 16)]))
    return fnx.leggi_testo(f.testo())


def constant_only():
    """a chip whose only output is a constant, like our Rocket chips: without --osserva nothing is alive."""
    f = fnx.Fnx()
    f.nome, f.clock = 'constant_only', 'clk'
    a = f.registro('a', 16, 1)
    f.prossimo(a, f.op('add', 16, [a, a]))
    f.uscita('o', f.op('const', 16, [], [0]))
    return fnx.leggi_testo(f.testo())


def catena_di_mux(quanti, spia=False):
    """una catena di mux, come i case dei chip veri. spia: ogni gradino lo legge anche un registro morto."""
    f = fnx.Fnx()
    f.nome, f.clock = 'catena', 'clk'
    sel, x = f.registro('sel', quanti, 1), f.registro('x', 16, 0)
    dati = [f.registro(f'd{j}', 16, j) for j in range(quanti)]
    v = x
    for j in range(quanti):
        v = f.op('mux', 16, [f.op('extract', 1, [sel], [j]), dati[j], v])
        if spia:
            f.prossimo(f.registro(f'spia{j}', 16, 0), v)
    f.prossimo(sel, f.op('add', quanti, [sel, sel]))
    f.prossimo(x, v)
    for d in dati:
        f.prossimo(d, f.op('add', 16, [d, x]))
    f.uscita('o', x)
    return fnx.leggi_testo(f.testo())


def catene(_s=0):
    """§3.1 e §3.2: le catene di mux si raccolgono, come nella fase 2 (P1 non ne ha), e lo stato morto si toglie prima: se no i registri morti
    che leggono i gradini le nascondono. In memoria e su disco."""
    conta = collections.Counter()
    for spia, F in ((False, 1), (False, 2), (True, 1), (True, 2)):
        f, vivo = catena_di_mux(60, spia), catena_di_mux(60)
        div = (lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(1))) if F == 2 else None
        o = C.Opzioni(2, 2, 1, (1,), (1,), tieni_parole=True)
        d1, p1, _i = CF.compila_fpga(vivo, F, k=4, L=14, divisione=div, sposta=False, tab=TAB)
        doc, prog, info = C.compila(f, F, o, divisione=div)
        with tempfile.TemporaryDirectory() as d:
            su_disco = C.compila_su_disco(None, os.path.join(d, 'x'), F, o, divisione=div, detto=lambda *_: None, f=f)[:2]
        mux = info['fronte'].info['catene']['mux']
        bene = doc['vcpl'] == d1['vcpl'] and sequenza(prog) == sequenza(p1) and su_disco == (doc, prog) and mux == 60
        bene = bene and esegui(f, doc, prog, 70, 1, tolti=info['tolti']) is None and len(info['tolti']) == 60 * spia
        conta['come nella fase 2' if bene else 'SBAGLIATO'] += 1
        conta[f'catena, spie {spia}, F {F}: VCPL {doc["vcpl"]}, fase 2 {d1["vcpl"]}, mux raccolti {mux}'] += not bene
    return conta


def big_trees(seed):
    """trees of up to 900 readers, where moving subtrees makes the Vcycle shorter and each parameter of the move counts. -> (chip, NX, NY, L)."""
    r, f = random.Random(seed), fnx.Fnx()
    f.nome, f.clock = 'big_trees', 'clk'
    regs = [f.registro(f'r{j}', 16, j) for j in range(r.choice([8, 30, 80]))]
    for t in range(r.choice([1, 2, 4])):
        level = [r.choice(regs) for _ in range(r.choice([200, 500, 900]))]
        ops = r.choice([['xor', 'add', 'sub'], ['mul', 'add']])
        while len(level) > 1:
            level = [f.op(r.choice(ops), 16, level[i:i + 2]) if i + 1 < len(level) else level[i] for i in range(0, len(level), 2)]
        f.prossimo(regs[t], level[0])
    for a, b in zip(regs[4 if len(regs) > 4 else 1:], regs):
        f.prossimo(a, f.op('add', 16, [b, a]))
    for x in regs[:4]:
        if not f.regs[x].get('next'):
            f.prossimo(x, regs[5])
    f.uscita('o', f.op('xor', 16, [regs[0], regs[1]]))
    f.uscita('q', regs[-1])
    return fnx.leggi_testo(f.testo()), *r.choice([(2, 1), (2, 2), (3, 2), (4, 4)]), r.choice([3, 14])


def one_tree(seed, n, regs):
    """one tree of `n` leaves."""
    r, f = random.Random(seed), fnx.Fnx()
    f.nome, f.clock = 'one_tree', 'clk'
    regs, ops = [f.registro(f'r{j}', 16, j) for j in range(regs)], ['add', 'mul', 'sub']
    level = [f.op(r.choice(ops), 16, [r.choice(regs), r.choice(regs)]) for _ in range(n)]
    while len(level) > 1:
        level = [f.op(r.choice(ops), 16, level[i:i + 2]) if i + 1 < len(level) else level[i] for i in range(0, len(level), 2)]
    f.prossimo(regs[0], level[0])
    for a, b in zip(regs[1:], regs):
        f.prossimo(a, f.op('add', 16, [b, a]))
    f.uscita('o', regs[0])
    return fnx.leggi_testo(f.testo())


def moves(_s=0):
    """§3.8: the trees move as in phase 2. The parameters of the move are the same ones, whatever they are; on bigger chips, where each parameter
    counts, the program is the same. When the Vcycle does not get shorter the partition stays the one before the move (phase 2 may keep the moved one)."""
    count, real, seen = collections.Counter(), C.SP.sposta, []

    def recorded(*a, **k):
        x = inspect.signature(real).bind(*a, **k)
        x.apply_defaults()
        seen.append({n: v for n, v in x.arguments.items() if n not in ('W', 'div', 'prova', 'errori', 'primo')})      # chip, partition, how to try: not parameters
        return real(*a, **k)
    C.SP.sposta = recorded
    try:
        for name, (f, NX, NY, L) in {**{f'big trees {s}': big_trees(s) for s in (102, 21, 6, 89)}, 'one tree': (one_tree(2, 200, 8), 4, 3, 3)}.items():
            seen.clear()
            o = C.Opzioni(NX, NY, 1, (1,), (1,), L, tieni_parole=True, sposta=True)
            d1, p1, _i = CF.compila_fpga(f, 1, k=NX * NY, L=L, divisione=None, sposta=True, tab=TAB)
            d2, p2, info = C.compila(f, 1, o, True)
            o.sposta = False
            still = C.compila(f, 1, o, True)[:2]
            shorter = d2['vcpl'] < still[0]['vcpl']
            right = d1['vcpl'] == d2['vcpl'] and ((d2, p2) == still if not shorter else sequenza(p1) == sequenza(p2) and 'spostati' in info['scelti'][0])
            right = right and len(seen) == 2 and seen[0] == seen[1] and len(seen[0]) == 3 and shorter == (name in ('big trees 102', 'big trees 21', 'big trees 6'))
            count[('as in phase 2, shorter' if shorter else 'same Vcycle: the partition stays') if right else 'SBAGLIATO'] += 1
            count[f'{name}: Vcycle {d2["vcpl"]}, phase 2 {d1["vcpl"]}, without moving {still[0]["vcpl"]}, parameters {seen}'] += not right
    finally:
        C.SP.sposta = real
    return count


def library_from_nothing(_s=0):
    """the C++ library is built once, in a folder that does not exist yet or that is empty, and the file is used again after that."""
    return _library(True) + _library(False)


def _library(new_folder):
    count, before = collections.Counter(), (tempi.COSTRUITI, tempi._so)
    with tempfile.TemporaryDirectory() as d:
        try:
            tempi.COSTRUITI, tempi._so = os.path.join(d, 'new', 'folder') if new_folder else d, None
            first = tempi.libreria()
            files = os.listdir(tempi.COSTRUITI)
            when = [os.stat(os.path.join(tempi.COSTRUITI, x)).st_mtime_ns for x in files]
            same, tempi._so = tempi.libreria(), None
            again = tempi.libreria()
            right = same is first and again is not first and len(files) == 1 and files[0].endswith('.so')
            right = right and [os.stat(os.path.join(tempi.COSTRUITI, x)).st_mtime_ns for x in os.listdir(tempi.COSTRUITI)] == when
        finally:
            tempi.COSTRUITI, tempi._so = before
    count['library built once' if right else 'SBAGLIATO'] += 1
    return count


def memory_packing(_s=0):
    """§3.4: the memories are refused only when no arrangement exists, or after the written number of steps.
    `_pack` against every arrangement of 2,000 small cases, then chips that the first arrangement refuses."""
    count = collections.Counter()
    for s in range(2000):
        rng = random.Random(s)
        places, n = rng.randint(1, 3), rng.randint(1, 7)
        words = sorted((rng.randint(1, 100 if s % 2 else 60) for _ in range(n)), reverse=True)
        fits = lambda where: all(sum(w for w, b in zip(words, where) if b == q) <= 100 for q in range(places))
        exists = any(fits(w) for w in itertools.product(range(places), repeat=n))
        where, stopped = dividi4._pack(words, range(places), 100)
        right = not stopped and (where is not None) == exists and (where is None or fits(where))
        count[('packed' if exists else 'no arrangement') if right else 'SBAGLIATO'] += 1
        # with room to spare the biggest go first, each in the fullest place that has room for it: written again here
        left, first = [100] * places, []
        for w in words:
            b = min((b for b in range(places) if left[b] >= w), key=lambda b: left[b], default=None)
            if b is None:
                break
            left[b] -= w
            first.append(b)
        if len(first) == n:
            load = lambda x: sorted(sum(w for w, b in zip(words, x) if b == q) for q in range(places))
            count['fullest place first' if where and load(where) == load(first) else 'SBAGLIATO'] += 1
    doc = C.compila(idle_memories((9000, 8000, 7000, 6000)), 1, C.Opzioni(4, 1, 2, (1,)), tieni_stato=True)[0]     # room to spare: no second arrangement
    where = collections.defaultdict(list)
    for n, x in doc['memorie'].items():
        where[x['core']].append(n)
    count['idle memories where there is most room' if sorted(where.values()) == [['m0', 'm3'], ['m1', 'm2']] else 'SBAGLIATO'] += 1
    second = dividi4._repack
    try:
        dividi4._repack = None                                # full to the last word: still no second arrangement
        C.compila(idle_memories((20000, 12768)), 1, C.Opzioni(2, 1, 2, (1,)), tieni_stato=True)
        count['full to the last word'] += 1
    except C.ErroreCompila4:
        count['SBAGLIATO'] += 1
    finally:
        dividi4._repack = second
    big = sorted((9032 + 130 * j for j in range(30)), reverse=True)     # 327,510 words in ten cores of 32,768
    count['stops after the written steps' if dividi4._pack(big, range(10), 32768) == (None, True) else 'SBAGLIATO'] += 1
    limit = dividi4.PACK_STEPS
    try:
        for dividi4.PACK_STEPS, stopped in ((0, True), (1, False)):                                   # one place, two memories: one choice to change
            count['the limit counts the changed choices' if dividi4._pack([60, 60], [0], 100) == (None, stopped) else 'SBAGLIATO'] += 1
    finally:
        dividi4.PACK_STEPS = limit
    for used, idle, NX, N, why in (                           # why: None if it must compile, else a piece of the refusal
            ([3000] * 8, [30000], 32, 4, None), ([4000] * 4, [30000], 16, 4, None), ([10000] * 4, [30000], 16, 4, None), ([4000] * 2, [30000], 8, 4, None),
            ([], [8300, 8200] + [4150] * 14, 8, 1, None), ([8400, 8200, 4300, 4100], [], 2, 1, None), ([], [9000] * 3 + [7000] * 3, 3, 1, None),
            ([14833, 13288, 9182, 11031, 10551], [], 4, 2, None), ([], [11960, 11960, 10977, 10977, 10158], 4, 2, None),
            ([], [16300, 12781, 12781, 8676, 8676, 8246, 8246, 7104] + [5169] * 3 + [4862] * 3 + [3781] * 4, 16, 4, None),         # not with the fullest core first
            ([], [21659, 18951, 14713, 14490, 13232, 12095, 11974, 7438, 7158, 6463, 6063, 5656, 4681, 4607, 3885, 3499, 3442, 2826, 831], 20, 4, None),        # these two: only
            ([], [24369, 19898, 16600, 14861, 14521, 12954, 12832, 12290, 11300, 9070, 8424, 7084, 5456, 4948, 4342, 4019, 3472, 2960, 2340, 2146, 2111, 448], 24, 4, None),       # with many steps
            ([], [15741, 15164, 13683, 12637, 12410, 12410, 11879, 11879, 11757, 11757, 11034, 10237, 10237, 4606, 4447, 4447], 24, 4, None),       # not from the smallest up
            ([10000] * 3, [], 2, 1, 'le memorie (30000 parole) non stanno in 2 core da 16384 parole'),        # N 1: one URAM is enough for the biggest one
            ([], [4000 + 7 * j for j in range(30)] + [20000] * 10, 10, 1, None),       # it fits only if the biggest go first
            ([], [2000 + 91 * j for j in range(30)], 4, 1, 'le memorie (99585 parole) non stanno in 4 core da 16384 parole'),         # many steps, but no room at all
            ([], big, 40, 4, 'none found in two searches of 100000 steps and one core by core: there may be one')):
        f, o = chip_memorie(len(used + idle), used + idle, len(used)), C.Opzioni(NX, 1, N, (1, 2), L=3)
        try:
            doc, prog, _i = C.compila(f, 1, o, tieni_stato=True)
        except C.ErroreCompila4 as e:
            right = why and str(e).count(why) == 2 and ('may be one' in why) == ('may be one' in str(e))
            count['refused, and it says why' if right else 'SBAGLIATO'] += 1
            count[f'{used} {idle}: {str(e)[:200]}'] += not right
            continue
        e = 'compiled' if why else esegui(f, doc, prog, 30, 1, python=True)
        count['compiled after a second arrangement' if e is None else 'SBAGLIATO'] += 1
        count[f'{used} {idle}: {e}'] += e is not None
    return count


def level_against_best(s):
    """§3.4: `_level` against every place of a few big memories, with the small ones poured in level. -> how many times the instructions of the best one its
    fullest core has; None if no arrangement exists, 0 if it found none, -1 if it is wrong."""
    r = random.Random(s)
    places, small, room = r.randint(2, 3), r.randint(20, 300), 16384
    total = max(places, int(places * room * r.uniform(.4, .88)) - 8 * small)
    cuts = sorted(r.sample(range(1, total), r.randint(0, 4)))
    big, best = [min(room, b - a) for a, b in zip([0, *cuts], [*cuts, total])], None
    for where in itertools.product(range(places), repeat=len(big)):                                   # the big ones weigh 6 and the small ones 10, 8 words each
        left = [room - sum(w for w, b in zip(big, where) if b == q) for q in range(places)]
        if min(left) < 0 or sum(x // 8 for x in left) < small:
            continue
        load = [6 * where.count(q) for q in range(places)]
        t = next(t for t in range(0, 10 * small + 99, 2) if t >= max(load) and sum(min(x // 8, (t - y) // 10) for x, y in zip(left, load)) >= small)
        best = t if best is None else min(t, best)
    order = sorted([(w, 6) for w in big] + [(8, 10)] * small, reverse=True)
    where = best and dividi4._level([w for w, _i in order], [i for _w, i in order], range(places), room, collections.Counter(), (6 * len(big) + 10 * small) / places)
    if best is None or where is None:                         # no arrangement, or too full for the few steps: `_pack` alone says whether they fit
        return None if best is None else 0
    words, load = [0] * places, [0] * places
    for (w, i), b in zip(order, where):
        words[b] += w
        load[b] += i
    return max(load) / best if max(words) <= room else -1


def level_memories(_s=0):
    """§3.4: the instructions of the memories do not pile up: `level_against_best`; then chips where a core is too full with the first arrangement, or with a
    second one that counts only the words."""
    count = collections.Counter()
    for s in range(500):
        x = level_against_best(s)
        count['no arrangement' if x is None else 'none found' if x == 0 else 'SBAGLIATO' if x < 0 else 'level' if x <= 1.11 else 'less level'] += 1
    count['SBAGLIATO'] += count['level'] < 480 or count['less level'] + count['none found'] > 5
    big, O = [8185, 7172, 8179, 5960, 5047, 7672, 5203, 5255, 4983], C.Opzioni
    for name, f, F, o, again in (                             # again: the FPGAs that need the second try
            ('all used, N 1', many_memories(big, [], 560), 1, O(4, 1, 1, (1,)), 0),
            ('one idle, N 4', many_memories([], [32000], 900), 1, O(4, 4, 4, (1,)), 0),
            ('too long, N 1', many_memories([13458, 10068], [], 508), 1, O(2, 1, 1, (1,)), 1),
            ('too long, N 4', many_memories([19224, 1811, 30466], [], 414), 1, O(8, 1, 4, (1,)), 1),
            ('too long, N 4, one idle', many_memories([19224, 1811, 30466], [100], 414), 1, O(8, 1, 4, (1,)), 1),
            ('too long, two FPGAs, with both ways to split', many_memories([13458, 10068] * 2, [], 1016), 2, O(2, 1, 1, (1,), (2, 1)), 2),
            ('too many registers, N 4', many_memories([20856, 8616, 1138, 21732], [], 174, True), 1, O(8, 1, 4, (1,)), 1),
            ('too many registers, only the second seed fits', many_memories([12892, 13967], [], 256, True), 1, O(2, 1, 1, (1, 2, 3)), 3)):
        try:
            doc, prog, i = C.compila(f, F, o, tieni_stato=True)
            e = esegui(f, doc, prog, 12, 1) or (None if sum('level' in r for r in i['candidati']) == again else 'not the tries expected')
        except C.ErroreCompila4 as x:
            e = str(x)[:250]
        count['compiled and equal' if e is None else 'SBAGLIATO'] += 1
        count[f'{name}: {e}'] += e is not None
    return count


def busy_cores(_s=0):
    """§3.4: the ceiling also counts what is already in the core. Two cores with as many words, one full of other instructions: the memories go to the other."""
    count = collections.Counter()
    W = types.SimpleNamespace(memorie={j: {'P': 100, 'n': 1} for j in range(10)})
    g = types.SimpleNamespace(memoria_di={j: j for j in range(10)}, pesi=[10] * 10 + [60, 1])       # ten memories, then one vertex of 60 instructions and one of 1
    parts, _mem = dividi4._repack(W, g, [0] * 10 + [0, 1], 2, range(2), 16384, 'x')
    load = [sum(w for w, b in zip(g.pesi, parts) if b == q) for q in range(2)]
    count['level with the others' if max(load) <= 90 and parts[10:] == [0, 1] else 'SBAGLIATO'] += 1
    return count


def together(_s=0):
    """§3.2: `memory_groups` against `dividi_fpga`, which stops when two sinks that must stay together are in different FPGAs; the operations of a group are
    those that `dividi_fpga` puts in the FPGA where the group is alone."""
    count = collections.Counter()
    for s in range(60):
        r = random.Random(s)
        f = tied_memories([[r.randint(2, 40) for _ in range(r.randint(1, 3))] for _ in range(r.randint(1, 4))], [9] * (s % 3), 8 * (s % 2)) if s % 2 else \
            read_and_written(r) if s % 4 else circuito_grande(r)
        g = ANT.anticipa(f)[0]
        d = DF.dividi_fpga(g, 8, a_caso=r)
        groups, free = fronte.memory_groups(g, d)
        inside = [set() for _ in range(8)]                    # the operations of the groups that start in each FPGA
        for (words, keys, size, home), p in zip(groups, [q % 7 for q in range(len(groups))]):
            others = {k: 7 for k in d.blocco_pozzo}
            try:
                alone = DF.dividi_fpga(g, 8, fissa={**others, **dict.fromkeys(keys, p)})
            except DF.ErroreDividiFpga as x:
                count['SBAGLIATO'] += 1
                count[f'seed {s}: {x}'] += 1
                continue
            inside[home] |= alone.ops[p]
            mine = sorted((x['profondita'] * -(-x['larghezza'] // 16) for i, x in g.mems.items() if alone.fpga_mem[i] == p), reverse=True)
            right = mine == words and len(alone.ops[p]) == size and all(d.blocco_pozzo[k] == home for k in keys)
            count['group' if right else 'SBAGLIATO'] += 1
        count['operations of no group' if [len(x - y) for x, y in zip(d.ops, inside)] == free else 'SBAGLIATO'] += 1
    return count


def table_of_addresses(K, depth, through=False, hold=False, before=False):
    """a table read at an input, its data in K address registers, and one cycle later each of them reads its own memory; `through` a small one, which says where;
    `hold`: the registers can also keep what they have; `before`: each memory is read at an address that also comes from what it said the cycle before."""
    f = fnx.Fnx()
    f.nome, f.clock = 'table', 'clk'
    a, d, count, t = f.ingresso('a', 4), f.ingresso('d', 16), f.registro('count', 16, 1), f.memoria('table', 16, 16, 'table')
    f.prossimo(count, f.op('add', 16, [count, d]))
    f.scrivi(t, f.op('extract', 1, [count], [0]), f.op('extract', 4, [count], [1]), count)
    x = f.op('memr', 16, [t, a])
    for k in range(K):
        at, out, m = f.registro(f'at{k}', 12, k), f.registro(f'out{k}', 16, 0), f.memoria(f'm{k}', 16, depth, f'm{k}')
        new = f.op('extract', 12, [f.op('add', 16, [x, f.op('const', 16, [], [7 * k])])], [0])
        f.prossimo(at, f.op('mux', 12, [f.op('extract', 1, [d], [3]), at, new]) if hold else new)
        where = at
        if through:
            where = f.op('memr', 16, [f.memoria(f'small{k}', 16, 8, f'small{k}'), at])
            for _j in range(60):                              # who visits an operation again for each reader never ends
                where = f.op('add', 16, [where, where])
            where = f.op('extract', 12, [where], [0])
        if before:
            where = f.op('xor', 12, [where, f.op('extract', 12, [out], [0])])
        f.prossimo(out, f.op('memr', 16, [m, where]))
        f.scrivi(m, f.op('extract', 1, [count], [k % 16]), at, out if k % 2 else count)
        f.uscita(f'o{k}', out)
    return fnx.leggi_testo(f.testo())


def two_banks(together, apart, tables=False):
    """memories that one register reads together at the address of another register, so each read must be anticipated to separate them, and memories read
    apart, each at an address of its own that comes from one table, so theirs must not. together, apart: their words.
    tables: the first ones too, each at an address from its own table."""
    f = fnx.Fnx()
    f.nome, f.clock = 'banks', 'clk'
    a, c = f.ingresso('a', 4), f.registro('c', 15, 1)
    f.prossimo(c, f.op('add', 15, [c, c]))
    en, low, value = f.op('extract', 1, [c], [0]), f.op('extract', 4, [c], [0]), None
    wide = f.op('concat', 16, [en, c])

    def read(name, at, words):
        m = f.memoria(name, 16, words, name)
        f.scrivi(m, en, c, wide)
        return f.op('memr', 16, [m, at])
    for k, w in enumerate(together):
        at = c
        if tables:
            at, t = f.registro(f'xat{k}', 15, k), f.memoria(f'table{k}', 15, 16, f'table{k}')
            f.scrivi(t, en, low, c)
            f.prossimo(at, f.op('memr', 15, [t, a]))
        x = read(f'x{k}', at, w)
        value = x if value is None else f.op('xor', 16, [value, x])
    out, t = f.registro('x', 16, 0), f.memoria('table', 15, 16, 'table')
    f.prossimo(out, value)
    f.uscita('ox', out)
    f.scrivi(t, en, low, c)
    where = f.op('memr', 15, [t, a])
    for k, w in enumerate(apart):
        at, y = f.registro(f'at{k}', 15, k), f.registro(f'y{k}', 16, 0)
        f.prossimo(at, f.op('add', 15, [where, f.op('const', 15, [], [k])]))
        f.prossimo(y, read(f'm{k}', at, w))
        f.uscita(f'oy{k}', y)
    return fnx.leggi_testo(f.testo())


def own_memories(_s=0):
    """§3.2: with `separate_reads` no memory is tied to one that the chip does not read with it; a chip that is refused without."""
    count = collections.Counter()

    def tied(f, reads):
        g = ANT.anticipa(f, solo=reads)[0]
        return [{name for t, name in keys if t == 'm'} for _w, keys, _n, _h in fronte.memory_groups(g, DF.dividi_fpga(g, 1))[0]]
    for s in range(-4, 900):
        f = [circuito, circuito_largo, circuito_grande][s % 3](random.Random(s)) if s >= 0 else table_of_addresses(4, 100, s == -1, s == -3, s == -4)
        if f.mems:
            chip, every, reads = tied(f, []), ANT.anticipabili(f), fronte.separate_reads(f)
            count['as in the chip' if all(any(x <= y for y in chip) for x in tied(f, reads)) else 'SBAGLIATO'] += 1
            count['tied by the reads'] += not all(any(x <= y for y in chip) for x in tied(f, every))
            for i in {*every} & DF.dividi_fpga(f, 1).ops[0] - reads:                                  # what is left out would tie more, or nearly always
                count['a read left out for a reason' if not all(any(x <= y for y in chip) for x in tied(f, [*reads, i])) else 'left out for nothing'] += 1
    count['SBAGLIATO'] += count['tied by the reads'] < 7 or count['left out for nothing'] > 19             # their memories are together already
    limits, f = [], table_of_addresses(12, 4000, before=True)
    fronte.spread_memories(f, DF.dividi_fpga(f, 2), lambda words, limit=None: limits.append(limit) or True)
    count['a short search for each FPGA' if {*limits} == {fronte.SPLIT_STEPS} else 'SBAGLIATO'] += 1
    o, lines = C.Opzioni(2, 1, 1, (1,)), []
    try:
        doc, prog, info = C.compila(f, 2, o)
        count['compiled and equal' if esegui(f, doc, prog, 30, 1) is None else 'SBAGLIATO'] += 1
        f = table_of_addresses(12, 4000)
        doc, prog, info = C.compila(f, 2, o, detto=lines.append)
        e = esegui(f, doc, prog, 30, 1)
        count['compiled and equal' if e is None and lines[1] == 'memories moved to FPGAs with more room' else 'SBAGLIATO'] += 1
        with tempfile.TemporaryDirectory() as d:              # its partition, saved, gives the same program
            fronte.salva_divisione(info['fronte'].divisione, os.path.join(d, 'x'))
            again = C.compila(f, 2, o, divisione=fronte.divisione_da_file(os.path.join(d, 'x'), 2))
        count['the same from its partition' if again[1] == prog else 'SBAGLIATO'] += 1
    except (C.ErroreCompila4, fronte.ErroreFronte) as e:
        count['SBAGLIATO'] += 1
        count[str(e)[:200]] += 1
    return count


def linked_memories(links, words, now):
    """memory k with `words[k]` words; links: (k, j, how): k is read with j by the same register, written with what j reads, or read where j says.
    now: all the addresses come from an input, so no read can be anticipated and the links hold."""
    f = fnx.Fnx()
    f.nome, f.clock = 'linked', 'clk'
    a, x = f.ingresso('a', 12), f.registro('x', 12, 1)
    f.prossimo(x, f.op('xor', 12, [a, x]))
    mems, how = [f.memoria(f'm{k}', 16, w, f'm{k}') for k, w in enumerate(words)], {k: (j, what) for k, j, what in links}

    def read(k, at):
        return f.op('memr', 16, [mems[k], at])
    for k, m in enumerate(mems):
        j, what = how.get(k, (None, ''))
        other, at, out = None if j is None else read(j, a if now else x), a if now or k % 3 == 0 else x, f.registro(f'r{k}', 16, k)
        value = read(k, f.op('extract', 12, [other], [2]) if what == 'where' else at)
        f.prossimo(out, f.op('xor', 16, [value, other]) if what == 'with' else value)
        f.scrivi(m, f.op('extract', 1, [a], [k % 12]), x, other if what == 'written' else f.op('concat', 16, [f.op('const', 4, [], [k % 16]), x]))
        f.uscita(f'o{k}', out)
    return fnx.leggi_testo(f.testo())


def certain_chip(s):
    """LEGGIMI, "dove il posto è certo", with the groups counted from how the chip is made: not one memory over the limit, and the front finds the room."""
    r, count = random.Random(s), collections.Counter()
    F, M, N, most, tie = r.randint(2, 8), r.randint(1, 4), r.choice([1, 2, 4]), r.choice([1500, 4000]), r.choice([0, .1, .3, .5])
    room, words, links, group, total = 32768 if N > 1 else 16384, [], [], [], 0
    while True:                                               # group[k]: the first memory of its group
        w, j = r.randint(most // 2, most), r.randrange(len(words)) if words and r.random() < tie else None
        heavy = collections.Counter(group)
        for k, x in enumerate(words):
            heavy[group[k]] += x - 1
        if j is not None:
            heavy[group[j]] += w
        if total + w > F * (M * (room - max([w, *words])) - max([w, *heavy.values()])):
            break
        total += w
        if j is not None:
            links.append((len(words), j, r.choice(['with', 'written', 'where'])))
        group.append(len(words) if j is None else group[j])
        words.append(w)
    if len(words) < F:
        return collections.Counter({'too small': 1})
    f, o = linked_memories(links, words, s % 2 == 0), C.Opzioni(N * M, 1, N)
    d, there = fronte.prepara(f, F, fits=o.fits).divisione, [[] for _ in range(F)]
    for k, w in enumerate(words):
        there[d.blocco_pozzo['m', f'm{k}']].append(w)
    count['room, as the limit says' if all(map(o.fits, there)) else 'SBAGLIATO'] += 1
    apart = any(d.blocco_pozzo['m', f'm{k}'] != d.blocco_pozzo['m', f'm{j}'] for k, j, _how in links)
    count['SBAGLIATO'] += apart and s % 2 == 0
    count['linked, in different FPGAs' if apart else 'linked, together' if links else 'without links'] += 1
    return +count


def second_partition(_s=0):
    """§3.2: when the partition is done again, on which reads and from where; what stays when nothing is found; what the refusal says."""
    count, real = collections.Counter(), fronte.spread_memories
    for F, N, M, f, most in ((2, 1, 2, table_of_addresses(12, 4000), 4000), (4, 1, 2, table_of_addresses(14, 4000, hold=True), 4000), (8, 4, 1, table_of_addresses(12, 4000), 4000),
                             (3, 2, 1, table_of_addresses(10, 4000, True, True), 4008),              # most: the biggest group; here a memory and the small one that says where
                             (4, 1, 2, two_banks([4000] * 8, [4000] * 10), 4000), (4, 1, 3, two_banks([4000] * 12, [4000] * 13), 4000)):         # some reads yes, some no
        o, asked, lines = C.Opzioni(N * M, 1, N, (1,)), [], []
        every, few = ANT.anticipa(f)[0], ANT.anticipa(f, solo=fronte.separate_reads(f))[0]
        right = [(DF.impronta(g), DF.dividi_fpga(g, F).blocco_pozzo) for g in (every, few)]
        for answers in ('real', 'the first', 'none'):
            asked.clear()

            def spread(g, d, fits, answers=answers, asked=asked):
                asked.append((d.impronta, d.blocco_pozzo))
                return real(g, d, fits) if answers == 'real' else dict(d.blocco_pozzo) if answers == 'the first' else None
            try:
                fronte.spread_memories = spread
                got = fronte.prepara(f, F, fits=o.fits, detto=lines.append).divisione
            finally:
                fronte.spread_memories = real
            fine = asked == (right[:1] if answers == 'the first' else right) and got.impronta == right[answers == 'real'][0]
            count[f'{answers}: as it must' if fine and (answers == 'real' or got.blocco_pozzo == right[0][1]) else 'SBAGLIATO'] += 1
        count['the biggest group' if f'kept together has {most} words' in lines[-2] else 'SBAGLIATO'] += 1
        try:
            doc, prog, _info = C.compila(f, F, o)
            e = esegui(f, doc, prog, 30, 1)
        except C.ErroreCompila4 as x:
            e = str(x)[:200]
        count['compiled and equal' if e is None else 'SBAGLIATO'] += 1
        count[f'{F} {N}: {e}'] += e is not None
    f, lines = two_banks([4000] * 10, [4000] * 5, True), []   # 20,016 words together with the reads all anticipated, 40,000 without those of the tables: it says the smallest
    fronte.prepara(f, 2, fits=C.Opzioni(1, 1, 1).fits, detto=lines.append)
    count['the smallest of the two' if 'kept together has 20016 words' in lines[1] else 'SBAGLIATO'] += 1
    count['SBAGLIATO'] += max(sum(x[0]) for x in fronte.memory_groups(*(lambda g: (g, DF.dividi_fpga(g, 2)))(ANT.anticipa(f, solo=fronte.separate_reads(f))[0]))[0]) != 40000
    return +count


def rooms(_s=0):
    """§3.2 and §3.4: `memories_fit`, and `_pack` with a ceiling, against every arrangement of small cases."""
    count = collections.Counter()
    for s in range(3000):
        r = random.Random(s)
        N, places = r.choice([1, 2]), r.randint(1, 3)
        most = r.choice([16384, 32768])
        words = sorted((r.randint(1, most) if r.random() < .6 else r.randint(1, 9000) for _ in range(r.randint(1, 6))), reverse=True)
        if s % 10 == 0:                                       # full to the last word
            cuts = [r.randint(1, most - 1) for _ in range(places)]
            words = sorted(cuts + [most - x for x in cuts], reverse=True)
        room, weights = 32768 if N > 1 or words[0] > 16384 else 16384, [r.randint(1, 9) for _ in words]
        busy, ceiling = {b: r.randint(0, 9) for b in range(places)}, r.randint(9, 30)

        def right(where, ceiling=None):
            return all(sum(w for w, b in zip(words, where) if b == q) <= room and
                       (ceiling is None or busy[q] + sum(w for w, b in zip(weights, where) if b == q) <= ceiling) for q in range(places))
        every = list(itertools.product(range(places), repeat=len(words)))
        fit = any(map(right, every))
        count['room' if fit else 'no room'] += 1
        count['SBAGLIATO'] += C.Opzioni(places, N, N).fits(r.sample(words, len(words))) != fit
        under = any(right(w, ceiling) for w in every)
        for fullest in (True, False):
            where, stopped = dividi4._pack(words, range(places), room, weights, busy, ceiling, fullest)
            count['under the ceiling' if under else 'nothing under the ceiling'] += 1
            count['SBAGLIATO'] += stopped or (where is not None) != under or bool(where) and not right(where, ceiling)
    for places, big, small in ((3, 17000, 0), (5, 16385, 16383), (8, 20000, 12768)):       # one more than half a core each: as many as the cores, whatever the words
        o, words = C.Opzioni(4 * places, 1, 4), [big] * places + [small] * places
        count['cores, not words' if o.fits(words) and not o.fits([big, *words[:places]]) else 'SBAGLIATO'] += 1
    count['SBAGLIATO'] += min(count[k] for k in ('room', 'no room', 'under the ceiling', 'nothing under the ceiling')) < 300
    return count


def three_ways(_s=0):
    """§3.2 and §3.4: the three ways to look for an arrangement. `_fill` and `_core_by_core` against every choice of small cases; cases that one way alone finds."""
    count = collections.Counter()
    for s in range(3000):
        r = random.Random(s)
        words, places, room = sorted((r.choice([r.randint(1, 60), 20, 35]) for _ in range(r.randint(1, 7))), reverse=True), r.randint(1, 3), r.randint(60, 100)
        many = collections.Counter(words)
        some = dividi4._fill(list(many), many, room)
        free = [room - words[0] - sum(x) for n in range(len(words)) for x in itertools.combinations(words[1:], n)]
        right = some[words[0]] and all(n <= many[w] for w, n in some.items()) and room - sum(w * n for w, n in some.items()) == min(x for x in free if x >= 0)
        count['the least room left' if right else 'SBAGLIATO'] += 1
        fit = any(all(sum(w for w, b in zip(words, x) if b == q) <= room for q in range(places)) for x in itertools.product(range(places), repeat=len(words)))
        for way, where in (('one core at a time', dividi4._core_by_core(words, range(places), room)), ('all three', dividi4._anywhere(words, range(places), room)[0])):
            right = where is None or fit and None not in where and all(sum(w for w, b in zip(words, where) if b == q) <= room for q in range(places))
            count[way if where else f'{way}: none'] += 1
            count['SBAGLIATO'] += not right or way == 'all three' and fit != bool(where)
    empty = ([10638] * 4 + [6830] * 12, 4)                    # with the fullest core first two big ones go together
    core = ([14507, 12224, 11280, 9704, 9704, 9599, 9419, 9419, 9030, 8370, 8141, 7284, 6468], 4)
    full = ([17484, 16368, 15419, 15091, 14616, 9591, 7751, 6937, 6937, 5954, 5954, 5954], 4)
    count['needs the fullest core first' if not dividi4._core_by_core(full[0], range(4), 32768) else 'SBAGLIATO'] += 1
    for name, (words, places), ways in (('the fullest core first', full, (True, False)), ('the emptiest core first', empty, (False, True)), ('one core at a time', core, (False, False))):
        alone = tuple(bool(dividi4._pack(words, range(places), 32768, fullest=x, limit=1000)[0]) for x in (True, False))
        where, stopped = dividi4._anywhere(words, range(places), 32768, 1000)
        right = alone == ways and where and not stopped and max(collections.Counter({b: 0 for b in range(places)} | {b: sum(w for w, q in zip(words, where) if q == b) for b in where}).values()) <= 32768
        count[f'needs {name}' if right else 'SBAGLIATO'] += 1
        count['room in one FPGA' if C.Opzioni(4 * places, 1, 4).fits(words, 1000) else 'SBAGLIATO'] += 1
    count['the first way that finds one' if dividi4._anywhere([60, 30, 20], range(2), 100) == ([1, 1, 0], False) else 'SBAGLIATO'] += 1
    count['the biggest ones, among equals' if dividi4._fill([60, 40, 30, 10], {60: 1, 40: 1, 30: 1, 10: 1}, 105) == {60: 1, 40: 1} else 'SBAGLIATO'] += 1
    many = {w: 1 for w in range(200, 100, -1)}                # it stops: 2 tries are the first size and the first that goes with it
    steps, core_by_core = dividi4.CORE_STEPS, dividi4._core_by_core
    try:
        dividi4.CORE_STEPS = 2
        count['300 ways to fill a core' if steps == 300 and dividi4._fill(list(many), many, 350) == {200: 1, 150: 1} and dividi4._fill([60, 50, 30, 25], collections.Counter([60, 50, 30, 25]), 119) ==
              {60: 1, 50: 1} else 'SBAGLIATO'] += 1
        dividi4._core_by_core = lambda *_: None               # each of the first two searches stops where it must
        words = [48, 46, 35, 27, 26, 16]
        for limit, right in ((1, False), (2, True)):
            count['the limit arrives' if (dividi4._anywhere(words, range(2), 100, limit)[0] is not None) == right else 'SBAGLIATO'] += 1
        for some in (words, words[::-1], words[3:] + words[:3]):                                    # in any order
            count['the limit arrives' if [C.Opzioni(2, 2, 2).fits([327 * w for w in some], x) for x in (0, 1, 2)] == [False, False, True] else 'SBAGLIATO'] += 1
    finally:
        dividi4.CORE_STEPS, dividi4._core_by_core = steps, core_by_core
    return count


def certain(s):
    """LEGGIMI: when all the words are at most F x (C x (room of a core - biggest memory) - biggest group), a split is found without changing any choice."""
    r, count, steps = random.Random(s), collections.Counter(), fronte.SPLIT_STEPS
    F, M, N, most = r.randint(1, 8), r.randint(1, 8), r.choice([1, 2, 4]), r.choice([100, 2000, 8000])
    groups = [[r.randint(1, most) for _ in range(r.choice([1, 1, r.randint(1, 6)]))] for _ in range(3000)]
    room, total, chosen = 32768 if N > 1 else 16384, 0, []
    for g in groups:
        if total + sum(g) > F * (M * (room - most) - 6 * most):
            break
        total += sum(g)
        chosen.append((g, [('m', f'm{len(chosen)}')], 10, r.randrange(F)))
    if not chosen:
        return collections.Counter({'too small': 1})
    try:
        fronte.SPLIT_STEPS = 0
        count['found' if split_found((chosen, F, C.Opzioni(N * M, 1, N))) == 'found' else 'SBAGLIATO'] += 1
    finally:
        fronte.SPLIT_STEPS = steps
    return count


def certain_room(_s=0):
    return sum(map(certain, range(120)), collections.Counter())


def ceilings(_s=0):
    """§3.2 and §3.4: the first ceiling is 1.1 times the average, each one is 10 % higher than the one before."""
    count, asked = collections.Counter(), []
    pack, spread, groups = dividi4._pack, fronte._spread, fronte.memory_groups
    try:
        W = types.SimpleNamespace(memorie={j: {'P': 100, 'n': 1} for j in range(40)})
        g = types.SimpleNamespace(memoria_di={j: j for j in range(40)}, pesi=[10] * 40)
        dividi4._pack = lambda *a, **k: (asked.append(a[5]) or None, False) if len(a) > 5 else pack(*a, **k)
        dividi4._repack(W, g, [0] * 40, 4, range(4), 16384, 'x')
        for n in range(3):
            count['cores' if abs(asked[n] - 110 * 1.1 ** n) < 1e-6 else 'SBAGLIATO'] += 1
        asked.clear()
        fronte.memory_groups = lambda _g, _d: ([([1], [('m', j)], 10, 0) for j in range(40)], [0] * 4)
        fronte._spread = lambda *a: asked.append(a[4]) or ([0] * 40 if len(asked) == 1 else None)
        fronte.spread_memories(None, types.SimpleNamespace(F=4, blocco_pozzo={}), None)
        for n, x in enumerate((400, 110, 121, 133.1)):        # the first one without a ceiling: is there a split at all?
            count['FPGAs' if abs(asked[n] - x) < 1e-6 else 'SBAGLIATO'] += 1
    finally:
        dividi4._pack, fronte._spread, fronte.memory_groups = pack, spread, groups
    return count


def sure_split(s, fill):
    """groups of memories cut from the memory cores of F FPGAs, so an arrangement exists. -> (groups, F, options)"""
    r = random.Random(s)
    F, M, N, same, size, cut = r.choice([2, 3, 4, 8]), r.choice([1, 2, 4]), r.choice([1, 4]), r.choice([None, 0, 1, 2, 3]), r.choice([500, 900, 1000, 1900, 4000]), []
    for p in range(F):
        wide, shape, words = N == 1 and r.random() < .4, r.randrange(4) if same is None else same, []
        room = int((32768 if N > 1 or wide else 16384) * fill)
        for q in range(M):
            left = room
            if wide and q == 0:                               # the memory that gives twice the room to its FPGA
                words.append(r.randint(16385, max(16385, room)))
                left -= words[0]
            if left < 10:
                continue
            if shape == 0:                                    # all as big as the others
                words += [size] * (left // size)
            elif shape == 1:                                  # up to three in each core
                sizes = [r.uniform(.6, 1) for _ in range(r.choice([1, 2, 3]))]
                words += [max(1, int(left * x / sum(sizes))) for x in sizes]
            elif shape == 2:                                  # any size
                cuts = sorted(r.sample(range(1, left), min(left - 1, r.choice([0, 2, 19]))))
                words += [b - a for a, b in zip([0, *cuts], [*cuts, left])]
            else:                                             # a big one and many small
                big, small = max(1, int(left * r.uniform(.4, .75))), r.choice([300, 900, 1500])
                words += [big] + [small] * ((left - big) // small)
        r.shuffle(words)
        together = r.choice([1, 1, 2] if shape == 1 else [1, 1, 5, 30, 200])       # up to so many that must stay in the same FPGA
        while words:
            n = r.choice([1, together])
            cut.append((words[:n], p))
            words = words[n:]
    home = r.choice([lambda p: p, lambda _p: r.randrange(F), lambda _p: 0])                          # where they start: as cut, anywhere, all in one
    groups = [(sorted(w, reverse=True), [('m', f'm{j}')], r.randint(1, 40), home(p) if r.random() < .8 else r.randrange(F)) for j, (w, p) in enumerate(cut)]
    r.shuffle(groups)
    return groups, F, C.Opzioni(N * M, 1, N)


def same_mix(s, fill):
    """all the memory cores hold the same one or two mixes of sizes, for example a big memory and two smaller ones: the best place for the first is not the fullest
    core. An arrangement exists, and `fill` of the words is used. -> like `sure_split`"""
    r = random.Random(s)
    F, M, N, tie, mixes = r.choice([1, 2, 3, 4, 8]), r.choice([4, 6, 8, 12]), r.choice([1, 4]), r.choice([1, 1, 2, 3, 4, 6]), []
    room, used = 32768 if N > 1 else 16384, r.randint(math.ceil(M * fill), M)
    for _ in range(r.choice([1, 1, 2])):
        k, big = r.choice([2, 3, 3, 4, 5]), r.uniform(.34, .75)
        parts = r.choice([[big] + [(1 - big) / (k - 1)] * (k - 1), [r.uniform(.3, 1) for _ in range(k)], [.4, .4] + [.2 / k] * k])
        mixes.append([int(room * fill * M / used * x / sum(parts)) for x in parts])
    cut = []
    for p in range(F):
        words = [x for q in range(used) for x in mixes[q % len(mixes)]]
        if r.random() < .3:
            r.shuffle(words)
        cut += [(words[j:j + tie], r.randrange(F)) for j in range(0, len(words), tie)]
    r.shuffle(cut)
    return [(sorted(w, reverse=True), [('m', f'm{j}')], 10, home) for j, (w, home) in enumerate(cut)], F, C.Opzioni(N * M, 1, N)


def full_cores(s, spare, M=24, each=1):
    """8 FPGAs, N 4: banks of memories so big that at most `each` go in a core, whatever their words; `spare` memory cores left in each FPGA."""
    r, cut = random.Random(s), []
    for _p in range(8):
        many = each * (M - spare)
        a, b = sorted(r.sample(range(1, many), 2))
        cut += [[r.choice([16400, 20480, 24576, 32768]) if each == 1 else r.randint(32768 // (each + 1) + 1, 32768 // each) for _ in range(n)] for n in (a, b - a, many - b)]
    r.shuffle(cut)
    return [(sorted(w, reverse=True), [('m', f'm{j}')], 10, r.randrange(8)) for j, w in enumerate(cut)], 8, C.Opzioni(4 * M, 1, 4)


def bank_beside(s):
    """N 1: a bank that stays together and fits only beside a memory of more than 16,384 words, which is somewhere else; and single ones. -> like `sure_split`"""
    r = random.Random(s)
    k, F, size, single, big = r.choice([2, 4]), r.choice([2, 3]), r.choice([500, 900, 1500, 1800]), r.choice([1000, 2000]), r.choice([17000, 20000, 24000])
    bank = [size] * int((32768 * k * .85 - big) // size)
    singles = [[single]] * int(16384 // single * k * (F - 1) * r.uniform(.5, .9))
    return [(w, [('m', f'm{j}')], 10, h) for j, (w, h) in enumerate(zip([[big], bank, *singles], [0, 1, *(r.randrange(F) for _ in singles)]))], F, C.Opzioni(k, 1, 1)


def split_found(case):
    """does `spread_memories` find a split of `sure_split` or of the others like it? -> 'found', 'not found' or 'SBAGLIATO'"""
    groups, F, o = case
    real = fronte.memory_groups
    fronte.memory_groups = lambda _g, _d: (list(groups), [0] * F)
    try:
        after = fronte.spread_memories(None, types.SimpleNamespace(F=F, blocco_pozzo={}), o.fits)
    finally:
        fronte.memory_groups = real
    if after is None:
        return 'not found'
    there = [sorted((w for words, keys, _n, _h in groups if after[keys[0]] == p for w in words), reverse=True) for p in range(F)]
    rooms = [32768 if o.N > 1 or w and w[0] > 16384 else 16384 for w in there]                       # not `o.fits`, which has chosen them
    return 'found' if all(not w or dividi4._anywhere(w, range(o.NX * o.NY // o.N), room, 1000)[0] for w, room in zip(there, rooms)) else 'SBAGLIATO'


def mix_uno(s):
    """§3.2 and §3.4: the same for `same_mix`, up to 75 % of the words."""
    what = split_found(same_mix(s, (.5, .6, .7, .75)[s % 4]))
    return collections.Counter({what: 1} if what == 'found' else {'SBAGLIATO': 1, f'seme {s}: {what}': 1})


def split_uno(s):
    """§3.2: memories that have room in the FPGAs are not refused, whatever their shape."""
    what = split_found(bank_beside(s) if s % 5 == 4 else sure_split(s, (.5, .7, .8, .9)[s % 5]))
    return collections.Counter({what: 1} if what == 'found' else {'SBAGLIATO': 1, f'seme {s}: {what}': 1})


FEW_SPLITS = 1438, 4, 14, 19, 63, 139, 164, 254, 359, 434, 463                   # quick ones, that the first search alone or another order do not find


def sure_splits(_s=0):
    """§3.2: a few cases of `split_uno`, and what each search asks. The others are in `room`."""
    count = sum(map(split_uno, FEW_SPLITS), collections.Counter())
    real, spread, asked = fronte.memory_groups, fronte._spread, []
    groups = [([900] * 32, [('m', 'bank')], 1, 0)] + [([1000], [('m', f'm{j}')], 1, j % 4) for j in range(40)]
    try:                                                      # 3 of the 10 neighbours of the bank fit beside it, only the other 7 move
        fronte.memory_groups = lambda _g, _d: (list(groups), [0] * 4)
        after = fronte.spread_memories(None, types.SimpleNamespace(F=4, blocco_pozzo={}), C.Opzioni(2, 2, 4).fits)
        count['only those that must move' if sum(after[keys[0]] != home for _w, keys, _n, home in groups) == 7 else 'SBAGLIATO'] += 1
        some = [([9], 'c'), ([5, 5], 'b'), ([16384, 1], 'a'), ([16385], 'wide'), ([20000, 1], 'wider'), ([9000, 9000], 'tied')]
        fronte.memory_groups = lambda _g, _d: ([(w, [n], 10, 0) for w, n in some], [0, 0])
        for first in (1, 2, 3, 4, 5):                         # the first call that finds something: the ceilings after it ask in the same way
            asked.clear()
            fronte._spread = lambda groups, _free, _F, _fits, _ceiling, stay, wide, first=first: asked.append((*(k[0] for _w, k, _n, _h in groups), stay, wide)) or ([0] * 6 if len(asked) == first else None)
            fronte.spread_memories(None, types.SimpleNamespace(F=2, blocco_pozzo={}), None)
            order, plain = ('wider', 'wide', 'tied', 'a', 'b', 'c'), ('wider', 'tied', 'a', 'wide', 'b', 'c')
            right = [(*order, True, 16384), (*order, False, 16384), (*plain, True, math.inf), (*plain, False, math.inf)][:first]
            right += right[-1:] * 7 if first < 5 else []
            count['searches in order' if asked == right else 'SBAGLIATO'] += 1
        fronte._spread = spread                               # without `stay`: the wide ones apart, the others together
        def put(wide):
            return fronte._spread([(w, 0, 1, 1) for w in ([20000, 5], [20000, 5], [9000, 9000], [16384], [100])], [0] * 3, 3, lambda _w, _limit: True, 9, False, wide)
        count['where the second and the fourth search put them' if (put(16384), put(math.inf)) == ([0, 1, 0, 0, 0], [0] * 5) else 'SBAGLIATO'] += 1
    finally:
        fronte.memory_groups, fronte._spread = real, spread
    return count


def second_try(_s=0):
    """§3.4: which FPGAs get the second try: those where no seed fits, and at least one because of a full core."""
    count, full = collections.Counter(), ('ErroreParti: x', 'ErroreCompila: programmi oltre 4096 parole: {}')
    for errors, again in (((None, full[0]), False), ((full[1], None), False), ((full[0], full[0]), True), ((full[1], full[1]), True), (('ErroreDividi: x', full[0]), True),
                          (('ErroreDividi: x', 'ErroreCompila: x'), False)):
        asked = []

        def fai(some, level, errors=errors, asked=asked):
            asked.append((list(some), level))
            return [{'p': p, **({'errore': x} if x and p != 1 else {})} for p in some for x in errors]
        ris = C.candidates([0, 1, 2], fai)
        right = asked == [([0, 1, 2], False)] + ([([0, 2], True)] if again else []) and len(ris) == 6 + 4 * again
        count[('again' if again else 'once') if right else 'SBAGLIATO'] += 1
    return count


def split_memories(_s=0):
    """§3.2: the memories moved between the FPGAs. `spread_memories` against every split of small cases; then chips that the split of phase 2 refuses."""
    count, real = collections.Counter(), fronte.memory_groups
    try:
        for s in range(1500):
            r = random.Random(s)
            F, n = r.randint(2, 3), r.randint(1, 6)
            groups = sorted(((sorted((r.randint(1, 60) for _ in range(r.randint(1, 2))), reverse=True), [('m', f'm{j}'), ('r', f'r{j}')], r.randint(1, 50), r.randrange(F))
                             for j in range(n)), key=lambda x: (max(x[0]) <= 40, -sum(x[0])))
            fronte.WIDE = 40
            free = [r.randint(0, 40) for _ in range(F)]       # operations of no group
            fronte.memory_groups = lambda _g, _d, groups=groups, free=free: (groups, free)
            fits = lambda words, _limit=None, s=s: sum(words) <= (100 if s % 2 or max(words) <= 40 else 150)           # like N 1: a big memory brings more room
            inside = lambda where: all(fits(w) for w in ([x for g, p in zip(groups, where) if p == q for x in g[0]] for q in range(F)) if w)
            load = lambda where: max(free[q] + sum(g[2] for g, p in zip(groups, where) if p == q) for q in range(F))
            best = min((load(w) for w in itertools.product(range(F), repeat=n) if inside(w)), default=None)
            before = {('o', 0): 1, **{k: home for _w, keys, _n, home in groups for k in keys}}
            after = fronte.spread_memories(None, types.SimpleNamespace(F=F, blocco_pozzo=before), fits)
            if after is None:
                count['no split' if best is None else 'SBAGLIATO'] += 1
                continue
            where = [after[keys[0]] for _w, keys, _n, _h in groups]
            right = inside(where) and all(after[k] == p for (_w, keys, _n, _h), p in zip(groups, where) for k in keys) and after[('o', 0)] == 1 and set(after) == set(before)
            count['split' if right and load(where) <= 1.1 * best + 1e-9 else 'SBAGLIATO'] += 1
            there, ops, top, first = [[] for _ in range(F)], list(free), max(1.1 * (sum(free) + sum(g[2] for g in groups)) / F, *free, min(free) + max(g[2] for g in groups)), []
            for words, _keys, size, home in groups:           # each one stays if it can, if not it goes where there are fewer words: written again here
                able = [q for q in sorted(range(F), key=lambda q: (q != home, sum(there[q]), q)) if fits(there[q] + words) and ops[q] + size <= top]
                if not able:
                    break
                there[able[0]] += words
                ops[able[0]] += size
                first.append(able[0])
            else:
                count['stays if it can' if where == first else 'SBAGLIATO'] += 1
        groups, tried = [([x], [('m', x)], 1, x == 45) for x in (55, 45, 40, 30, 30)], []        # the last one fits nowhere until the second one has changed
        fits = lambda w, few: tried.append(few) or sum(w) <= 100
        count['1,000 changed choices'] += fronte.SPLIT_STEPS == dividi4.FEW_STEPS == 1000
        for steps in range(10):
            fronte.SPLIT_STEPS = steps
            found = fronte._spread(groups, [0, 0], 2, fits, 5, True, 100)
            count['the limit counts the changed choices' if (found is not None) == (steps >= 5) and set(tried) == {steps} else 'SBAGLIATO'] += 1
            tried.clear()
    finally:
        fronte.memory_groups, fronte.SPLIT_STEPS, fronte.WIDE = real, 1000, 16384
    O = C.Opzioni
    for name, f, F, o in (
            ('used and idle', *room_case(9)[:3]), ('four FPGAs', *room_case(17)[:3]),
            ('read together, N 1: they need the room of the big one', tied_memories([[11000] * 3, [20000]]), 2, O(2, 1, 1, (1,))),
            ('a bank of small ones that stay together', tied_memories([[900] * 32] + [[1000]] * 40, (), 60), 4, O(2, 2, 4, (1,))),
            ('the same with eight FPGAs', tied_memories([[900] * 32] + [[1000]] * 80, (), 60), 8, O(2, 2, 4, (1,))),
            ('written one from the other', tied_memories([[5000, 1250]] * 4, [30000]), 2, O(4, 1, 4, (1,))),
            ('many operations each', tied_memories([[x] for x in (1000, 2000, 500, 500, 500, 1000, 1000, 500, 1000, 1000, 1000, 500)], [16383, 10536, 9580, 12492], 1500), 2, O(4, 1, 4, (1,))),
            ('second arrangement in two FPGAs', many_memories([9000, 8000, 7000, 6000] * 2, [23000, 24000] * 2), 2, O(4, 2, 2, (1,)))):
        said = []
        try:
            doc, prog, _i = C.compila(f, F, o, tieni_stato=True, detto=said.append)
            e = esegui(f, doc, prog, 20, 1, python=True)
        except C.ErroreCompila4 as x:
            e = str(x)[:250]
        moved = any('moved' in x for x in said)
        count[('moved, compiled and equal' if moved else 'compiled and equal') if e is None else 'SBAGLIATO'] += 1
        count[f'{name}: {e}'] += e is not None
    count['SBAGLIATO'] += count['moved, compiled and equal'] < 7 or not count['1,000 changed choices']
    said = []                                                 # too many words for all the FPGAs: the partition of before, and the refusal says why
    try:
        C.compila(many_memories([30000] * 3, []), 2, O(4, 1, 4, (1,)), detto=said.append)
        count['SBAGLIATO'] += 1
    except C.ErroreCompila4 as x:
        count['no split: refused, and it says so' if 'non stanno' in str(x) and any('no partition found' in y for y in said) else 'SBAGLIATO'] += 1
    real = DF.dividi_fpga
    for home in 0, 1:                                         # no core with memory, the only memory in the first FPGA or in the last: another partition cannot help
        said, DF.dividi_fpga = [], lambda g, F, home=home, **_kw: real(g, F, a_caso=random.Random(home))
        try:
            C.compila(many_memories([200], []), 2, O(2, 1, 4, (1,)), detto=said.append)
            count['SBAGLIATO'] += 1
        except C.ErroreCompila4 as x:
            refused = 'nessun core con memoria' in str(x) and str(x).startswith(f'FPGA {home}:')
            count['no core for a memory: refused at once' if refused and not any('partition' in y for y in said) else 'SBAGLIATO'] += 1
        finally:
            DF.dividi_fpga = real
    f = many_memories([16000] * 4, [])                        # a split given by hand is not changed: the refusal says for which FPGA
    try:
        C.compila(f, 4, O(4, 2, 8, (1,)), divisione=lambda g: DF.dividi_fpga(g, 4, a_caso=random.Random(1)))
        count['SBAGLIATO'] += 1
    except C.ErroreCompila4 as x:
        count['given split: refused as it is' if 'non stanno' in str(x) else 'SBAGLIATO'] += 1
    return count


def old_files(_s=0):
    """`togli_vecchi` leaves no program and no candidate of an earlier run, whatever the order in which the folder lists its files."""
    count, listed = collections.Counter(), os.listdir
    for place in range(4):                                    # the lock file, which stays, is listed at each place
        with tempfile.TemporaryDirectory() as d:
            out = os.path.join(d, 'x')
            os.makedirs(out + '.lavoro')
            old = ['x.fnxp.json', 'x.fnxp.bin', 'x.rapporto.json', 'x.tolti.txt'] + [os.path.join('x.lavoro', n) for n in ('cand-7-6-2.pkl', 'fpga7.pkl', 'unito.pkl')]
            for n in old:
                open(os.path.join(d, n), 'w', encoding='utf-8').close()

            def in_order(folder, place=place):
                names = sorted(listed(folder))
                names.remove('occupato')
                return names[:place] + ['occupato'] + names[place:]
            os.listdir = in_order
            try:
                C.togli_vecchi(out).close()
            finally:
                os.listdir = listed
            left = sorted(listed(d) + listed(out + '.lavoro'))
        count['no old program is left' if left == ['occupato', 'x.lavoro'] else 'SBAGLIATO'] += 1
    return count


def malformed_document(_s=0):
    """§3.9: a document that the model of the ISA refuses is not written, even if the check of the program accepts it (a start value given twice)."""
    count, real = collections.Counter(), documento.unisci

    def twice(*a):
        doc, prog = real(*a)
        core = next(x for x in doc['core'] if x['init'])
        core['init'] = core['init'][:1] + core['init']
        return doc, prog
    documento.unisci = twice
    try:
        for s, processes in ((3, 1), (4, 2)):
            f, F, o, kw = caso(s)
            with tempfile.TemporaryDirectory() as d:
                try:
                    C.compila_su_disco(None, os.path.join(d, 'x'), F, o, processi=processes, detto=lambda *_: None, f=f, **kw)
                    e = 'no error'
                except modello_rif.ErroreModello as x:
                    e = str(x)
                written = [n for n in os.listdir(d) if '.fnxp.' in n or n.endswith('.rapporto.json')]
            right = 'ripetuto' in e and not written
            count['malformed document: not written' if right else 'SBAGLIATO'] += 1
            count[f'seed {s}: {e}, written {written}'] += not right
    finally:
        documento.unisci = real
    return count


def limiti():
    """§3.4 e §3.7, ai bordi: quello che ci sta compila e gira come l'interprete, quello che non ci sta si rifiuta con il motivo di ogni seme."""
    conta = collections.Counter()
    lungo = fnx.Fnx()
    lungo.nome, lungo.clock = 'lungo', 'clk'
    a, b = lungo.registro('a', 16, 1), lungo.registro('b', 16, 2)
    v = a
    for j in range(4200):
        v = lungo.op('add', 16, [v, b])
    lungo.prossimo(a, v)
    lungo.prossimo(b, a)
    lungo.uscita('o', a)
    lungo = fnx.leggi_testo(lungo.testo())
    senza = fnx.Fnx()
    senza.nome, senza.clock = 'senza', 'clk'
    a, b = senza.registro('a', 16, 1), senza.registro('b', 16, 2)
    senza.prossimo(a, senza.op('add', 16, [a, b]))
    senza.prossimo(b, senza.op('xor', 16, [a, b]))
    senza.uscita('o', a)
    senza = fnx.leggi_testo(senza.testo())
    poche = 'le memorie non stanno in 1 core'                 # memorie senza istruzioni: contate da `dividi4`, le altre da O8
    for nome, f, NX, N, parola in (                           # parola: il motivo del rifiuto; un numero: compila, con quel W
            ('programma oltre 4.096', lungo, 1, 1, 'programmi oltre 4096'),
            ('2 memorie da 20.000, un core', chip_memorie(2, 20000), 1, 1, 'le memorie (40000 parole) non stanno'),
            ('2 memorie da 20.000, N 2, un core con memoria', chip_memorie(2, 20000), 2, 2, 'le memorie (40000 parole) non stanno'),
            ('2 memorie da 20.000, N 1, un core per una', chip_memorie(2, 20000), 2, 1, 32768),
            ('2 memorie da 10.000, N 1: basta una URAM', chip_memorie(2, 10000), 2, 1, 16384),
            ('2 memorie da 10.000, N 2: due URAM in un core solo', chip_memorie(2, 10000), 2, 2, 32768),
            ('memorie e meno di N core', chip_memorie(1, 100), 2, 4, 'nessun core con memoria'),
            ('senza memorie e meno di N core: N non conta', senza, 2, 4, 16384),
            ('memorie senza istruzioni, in tutto 45.000, un core con memoria', chip_memorie(3, 15000, 1), 2, 2, poche),
            ('memorie senza istruzioni, in tutto 45.000, due core con memoria', chip_memorie(3, 15000, 1), 4, 2, 32768),
            ('memorie senza istruzioni, in tutto 60.000: metà per core', chip_memorie(4, 15000, 1), 4, 2, 32768),
            ('idle memories that fit only when the biggest go first', idle_memories((6000, 6000, 6000, 14000, 32000)), 4, 2, 32768),
            ('idle memories of 48 bits: 15,000 words each, two per core', wide_memories(1, 3, 5000), 4, 2, 32768),
            ('idle memories of 48 bits: five do not fit in two cores', wide_memories(1, 4, 5000), 4, 2, 'le memorie non stanno in 2 core'),
            ('N 3, che non è una potenza di 2', chip_memorie(4, 100), 6, 3, 32768),
            ('12 memories, whose names are not in alphabetical order', chip_memorie(12, 100), 2, 1, 16384)):
        o = C.Opzioni(NX, 1, N, (1, 2), L=3)
        try:
            doc, prog, info = C.compila(f, 1, o, tieni_stato=True)
        except C.ErroreCompila4 as e:
            e = str(e)
            bene = isinstance(parola, str) and e.count(parola) == 2 and all(f'({q}, 2, ' in e for q in o.semi) and 'controllo' not in e
            conta['rifiutati con il motivo di ogni seme' if bene else 'SBAGLIATO'] += 1
            conta[f'{nome}: {e[:200]}'] += not bene
            continue
        e = 'compilato oltre i limiti' if isinstance(parola, str) else esegui(f, doc, prog, 30, 1, python=True)
        if e is None and doc['W'] != parola:
            e = f'W {doc["W"]} invece di {parola}'
        con = {d['core'] for d in doc['memorie'].values()}
        if e is None and N > 1 and not con <= {c for c in range(NX) if c % N == 0}:
            e = f'memorie nei core {sorted(con)}'
        conta['al limite, compilati e uguali' if e is None else 'SBAGLIATO'] += 1
        conta[f'{nome}: {e}'] += e is not None
    for NX, NY, N in ((6, 4, 3), (5, 4, 5), (3, 3, 3)):       # N senza un passo di O8, su più righe: passo 1
        f = circuito_grande(random.Random(1), 6)
        doc, prog, _i = C.compila(f, 1, C.Opzioni(NX, NY, N, (1,), L=3), tieni_stato=True)
        con = {d['core'] for d in doc['memorie'].values()}
        bene = esegui(f, doc, prog, 30, 1) is None and all((c % NX + c // NX) % N == 0 for c in con)
        conta['N qualunque su più righe' if bene else 'SBAGLIATO'] += 1
        conta[f'toro {NX} x {NY}, N {N}: memorie nei core {sorted(con)}'] += not bene
    for value in (0, 5):                                      # a constant output, alone in its FPGA: its core must still be declared
        f = fnx.Fnx()
        f.nome, f.clock = 'constant', 'clk'
        a = f.registro('a', 16, 3)
        f.prossimo(a, f.op('add', 16, [a, a]))
        f.uscita('a', a)
        f.uscita('z', f.op('const', 16, [], [value]))
        f = fnx.leggi_testo(f.testo())
        doc, prog, _i = C.compila(f, 2, C.Opzioni(2, 2, 1, (1,)), divisione=lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(3)))
        ok = esegui(f, doc, prog, 5, 1) is None and doc['uscite']['z']['parole'][0][0] != doc['uscite']['a']['parole'][0][0]
        conta['constant output alone' if ok else 'SBAGLIATO'] += 1
    # posti fissi (§3.4): quelli misurati da O8 per N 2, 4 e 8; per ogni N sono k // N, e per gli altri N quelli con x + y multiplo di N
    for NX, NY in ((4, 4), (8, 8), (12, 8), (18, 18), (5, 7)):
        for N in range(1, 10):
            p = dividi4.posti_memoria(NX, NY, N)
            bene = len(set(p)) == NX * NY // N and p == sorted(p) and (N not in o8.PASSO or p == o8.posti_memoria(NX * NY, NX, NY, N))
            if N not in o8.PASSO and (NX % N == 0 or NY % N == 0):
                bene = bene and all((c % NX + c // NX) % N == 0 for c in p)
            if N not in o8.PASSO and NX % N == 0:
                bene = bene and all(sum(c // NX == y for c in p) == NX // N for y in range(NY))
            conta['posti fissi giusti' if bene else 'SBAGLIATO'] += 1
            conta[f'posti fissi, toro {NX} x {NY}, N {N}'] += not bene
    wrong = [(NX, NY, N) for NX in range(1, 13) for NY in range(1, 13) for N in range(1, min(13, NX * NY + 1))      # and on every small torus, against
             if dividi4.posti_memoria(NX, NY, N) != sorted(controlla4.posti_con_memoria(NX, NY, N))]                # those of the check, written apart
    conta['fixed places on every small torus' if not wrong else 'SBAGLIATO'] += 1
    conta[f'fixed places different from those of the check: {wrong[:3]}'] += bool(wrong)
    # i posti sul toro guardano il traffico: meglio di 20 disposizioni a caso, con e senza memorie
    for N, quante in ((1, 0), (4, 6)):
        f = circuito_grande(random.Random(1), quante)
        q = fronte.prepara(f, 1).fpga[0]
        div = dividi4.dividi(q.W, {}, 4, 4, N)
        costo = lambda posto: sum(D.salti(posto(div.core[d]), posto(c), 4, 4) for x, d in D.produttori(q.W).items() if d in div.core
                                  for c in {div.core[k] for k, i in enumerate(q.W.istr) if k in div.core and any(i.get(y) == x for y in D.CAMPI_REG)}
                                  if c != div.core[d])
        a_caso = [costo(random.Random(j).sample(range(16), 16).__getitem__) for j in range(20)]
        bene = costo(lambda c: c) < min(a_caso)
        conta['posti sul toro meglio del caso' if bene else 'SBAGLIATO'] += 1
        conta[f'posti sul toro, N {N}: {costo(lambda c: c)}, a caso {sorted(a_caso)[:3]}'] += not bene
    real, f = RD._parti, circuito_grande(random.Random(1))    # §3.4: if KaHyPar moves an instruction that is fixed, everything stops
    RD._parti = lambda weights, nets, k, seed, eps, fixed=None: ([(x + (fixed is not None)) % k for x in real(weights, nets, k, seed, eps, fixed)[0]], 0)
    try:
        C.compila(f, 2, C.Opzioni(2, 2, 1, (1,)))
        e = 'accepted'
    except C.ErroreCompila4 as x:
        e = str(x)
    finally:
        RD._parti = real
    conta['fixed instruction moved: refused' if 'vertice fermo' in e else 'SBAGLIATO'] += 1
    conta[f'fixed instruction moved: {e[:100]}'] += 'vertice fermo' not in e
    # pochi vertici, o vertici senza legami: divisi in parti uguali senza KaHyPar (§3.4)
    f = fnx.Fnx()
    f.nome, f.clock = 'soli', 'clk'
    i = [f.ingresso(f'i{j}', 16) for j in range(8)]
    for j in range(16):                                       # nessuna legge il risultato di un'altra
        x = f.registro(f'r{j}', 16, j)
        f.prossimo(x, f.op('add', 16, [i[j // 4], i[4 + j % 4]]))
    f.uscita('o', i[0])
    q = fronte.prepara(fnx.leggi_testo(f.testo()), 1).fpga[0]
    for NX, NY in ((2, 2), (3, 2), (6, 6)):
        carico = sorted(collections.Counter(dividi4.dividi(q.W, {}, NX, NY).core.values()).values())
        bene = len(carico) == min(NX * NY, sum(carico)) and carico[-1] - carico[0] <= 1
        conta['istruzioni senza legami in parti uguali' if bene else 'SBAGLIATO'] += 1
        conta[f'istruzioni senza legami su {NX} x {NY}: {carico}'] += not bene
    for n, linked, NX, NY in ((16, 0, 2, 2), (14, 0, 2, 1), (16, 4, 2, 2), (14, 4, 2, 1)):  # urgent work without connections, alone or with other work
        f = unlinked(n, linked)
        try:
            e = esegui(f, *no_empty_partition(lambda: C.compila(f, 2, C.Opzioni(NX, NY, 1, (1,))))[:2], 20, 1)  # noqa: B023
        except C.ErroreCompila4 as x:
            e = str(x)
        conta['urgent work without connections' if e is None else 'SBAGLIATO'] += 1
        conta[f'{n} registers without connections, {linked} with: {e}'] += e is not None
    # l'ultima porta (§3.9): passa solo il programma chiesto, fatto con i candidati scelti
    o = C.Opzioni(2, 1, 1, (1,), L=3)
    doc, prog, info = C.compila(senza, 1, o)
    fatti = [(0, doc['vcpl'])]
    C.ferma_se_sbagliato(doc, 1, o, info['scelti'], fatti, {})
    for cosa, a in ({**{f'{k} diverso': (dict(doc, **{k: doc[k] + 1}), fatti, {}) for k in ('F', 'NX', 'NY', 'L', 'R', 'Rn', 'vcpl')},
                     'un altro candidato': (doc, [(0, doc['vcpl'] + 1)], {}), 'un errore': (doc, fatti, {0: 'x'})}).items():
        try:
            C.ferma_se_sbagliato(a[0], 1, o, info['scelti'], a[1], a[2])
            conta['SBAGLIATO'] += 1
            conta[f'ultima porta: passa con {cosa}'] += 1
        except C.ErroreCompila4:
            conta['ultima porta chiusa'] += 1
    # il prefisso delle copie fra FPGA è riservato (§3.2, documento.da_sola)
    f = fnx.Fnx()
    f.nome, f.clock = 'nomi', 'clk'
    x, a, b = f.ingresso('x:a', 16), f.registro('a', 16, 0), f.registro('b', 16, 0)
    f.prossimo(a, f.op('add', 16, [b, x]))
    f.prossimo(b, a)
    f.uscita('o', b)
    f = fnx.leggi_testo(f.testo())
    doc, prog, _i = C.compila(f, 1, C.Opzioni(2, 1, 1, (1,)))      # con una FPGA sola è un ingresso come gli altri
    e = esegui(f, doc, prog, 20, 1)
    conta['ingresso x:a con una FPGA' if e is None else 'SBAGLIATO'] += 1
    try:
        C.compila(f, 2, C.Opzioni(2, 1, 1, (1,)))
        conta['SBAGLIATO'] += 1
        conta['un ingresso x:a è accettato'] += 1
    except fronte.ErroreFronte:
        conta['nome riservato rifiutato'] += 1
    for quante in (65536, 65537):                             # caselle di una FPGA: il numero sta in 16 bit (ISA §2)
        f = fnx.Fnx()
        f.nome, f.clock = 'caselle', 'clk'
        a, b = f.registro('a', 16 * quante, 1), f.registro('b', 16 * quante, 0)
        f.prossimo(a, b)
        f.prossimo(b, a)
        f.uscita('o', f.op('extract', 16, [b], [0]))
        try:
            r = fronte.prepara(fnx.leggi_testo(f.testo()), 2, lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(1)), tieni_parole=True)
            bene = max(r.info['caselle']) == quante == 65536
        except fronte.ErroreFronte as e:
            bene = quante > 65536 and 'più di 65.536 caselle' in str(e)
        conta['caselle al limite' if bene else 'SBAGLIATO'] += 1
        conta[f'{quante} caselle: giudizio sbagliato'] += not bene
    f = fnx.Fnx()                                             # the same limit when only one of the two FPGAs, first or second, has that many slots
    f.nome, f.clock = 'slots', 'clk'
    a, b = f.registro('a', 16 * 65537, 1), f.registro('b', 16 * 65537, 0)
    f.prossimo(a, b)
    f.prossimo(b, b)
    f.uscita('o', f.op('extract', 16, [a], [0]))
    f = fnx.leggi_testo(f.testo())
    for p in (0, 1):
        try:
            fronte.prepara(f, 2, lambda g: DF.dividi_fpga(g, 2, fissa={('r', 'a'): 1 - p, ('r', 'b'): p, ('o', 0): 1 - p}), tieni_parole=True)     # noqa: B023
            e = 'accepted'
        except fronte.ErroreFronte as x:
            e = str(x)
        conta['too many slots in one FPGA only' if 'più di 65.536 caselle' in e else 'SBAGLIATO'] += 1
        conta[f'65,537 slots in FPGA {p}: {e}'] += 'più di 65.536 caselle' not in e
    # proprio al limite si compila, una parola più in là no
    o = C.Opzioni(1, 1, 1, (1,), L=3)
    giusto, lunga = documento.P_MAX, max(map(len, C.compila(senza, 1, o)[1].values()))
    for tetto, sta in ((lunga, True), (lunga - 1, False)):
        documento.P_MAX = tetto
        try:
            C.compila(senza, 1, o)
            e = True
        except C.ErroreCompila4 as x:
            e = 'programmi oltre' not in str(x)
        finally:
            documento.P_MAX = giusto
        conta['programma proprio al limite' if e == sta else 'SBAGLIATO'] += 1
    for f, N in ((chip_memorie(1, 32768), 2), (chip_memorie(2, 16384, 1), 2), (chip_memorie(2, 16384), 2), (chip_memorie(1, 32768), 1)):
        doc, prog, _i = C.compila(f, 1, C.Opzioni(2, 1, N, (1,), L=3), tieni_stato=True)
        conta['memoria proprio al limite' if esegui(f, doc, prog, 20, 1) is None else 'SBAGLIATO'] += 1
    C.Opzioni(2048, 1, 1, (1,), L=1, R=2, Rn=1)
    C.compila(senza, 8, C.Opzioni(1, 1, 1, (1,), L=1))
    # una divisione fra le FPGA fatta per un altro chip o per un altro numero di FPGA
    altro = ANT.anticipa(catene_mux.catene_mux(circuito_grande(random.Random(2)))[0])[0]
    for divisione in (lambda g: DF.dividi_fpga(g, 3), lambda _g: DF.dividi_fpga(altro, 2)):
        try:
            C.compila(circuito_grande(random.Random(1)), 2, C.Opzioni(2, 1, 1, (1,)), divisione=divisione)
            conta['SBAGLIATO'] += 1
            conta['divisione sbagliata accettata'] += 1
        except fronte.ErroreFronte:
            conta['divisione sbagliata rifiutata'] += 1
    # parametri fuori dai limiti dell'ISA: rifiutati uno per uno, prima di compilare
    buoni = dict(NX=2, NY=2, N=1, semi=(1,), passi=(2,), L=14, R=2048, Rn=256)
    for k, v in (('NX', 0), ('NY', 0), ('NX', 1025), ('N', 0), ('semi', ()), ('passi', ()), ('passi', (3,)), ('L', 0), ('R', 1), ('R', 2049),
                 ('Rn', 0), ('Rn', 3), ('Rn', 2048), ('F', 0), ('F', 9), ('osserva', ['non_c_è']), ('2049 cores', dict(NX=683, NY=3))):
        with tempfile.TemporaryDirectory() as d:
            try:
                o = C.Opzioni(**{**buoni, **({k: v} if k in buoni else v if k == '2049 cores' else {})})
                C.compila_su_disco(None, os.path.join(d, 'x'), v if k == 'F' else 1, o, osserva=v if k == 'osserva' else (), detto=lambda *_: None, f=senza)
                e = 'accettato'
            except Exception as x:                            # qualunque altro errore vuol dire che il parametro è passato
                e = str(x)
        bene = 'non nel chip' in e if k == 'osserva' else e.startswith('parametri: ')
        conta['parametri sbagliati rifiutati' if bene else 'SBAGLIATO'] += 1
        conta[f'parametro {k} = {v}: {e[:100]}'] += not bene
    return conta


def riparto_uno(s):
    """§3.6, rimedio (b): dopo ogni riparto nessun altro core è più fuori di prima, in nessuna delle due parti; i conti tenuti aggiornati
    spostando sono quelli che si trovano ricontando tutto da capo; padroni, copie e arrivi dei SEND contati sono quelli che `tempi.nodi` mette
    davvero con la divisione nuova, ognuno nella sua parte del banco; e ogni posto contato per un ingresso o una costante c'è davvero."""
    f, F, o, kw = caso(4 * s + 3)
    conta, vero = collections.Counter(), registri4._riparti
    margine = lambda t: t - max(1, t // 32)

    def fuori(u):                                             # quanto è fuori: pipeline, rete, tutto (scritto a parte da _Conti.eccesso)
        return [max(0, v - t) for v, t in zip((u[0], u[1], sum(u)), (margine(o.R - o.Rn), margine(o.Rn), margine(o.R)))]

    def tutto(K):                                             # core -> [pipeline, rete, costanti], da capo
        u = collections.defaultdict(lambda: [0, 0, 0])
        for x in set(K.lettori) | set(K.next_di):             # una parola di stato occupa un registro anche se nessuno la legge
            for c, (parte, q) in K._posti(x, K.lettori.get(x, {}), K.padrone.get(x, K.core.get(K.prod.get(x)))).items():
                u[c][parte] += q
        for k, d in enumerate(K.W.istr):
            if d['rd'] is not None and k in K.core:
                u[K.core[k]][0] += 1 if d['rd'] in K.uscite else K.peso_op
        return u

    def veri(K, div):                                         # (valore, core, parte): contati da _Conti, e nei nodi del calendario
        Q = tempi.nodi(K.W, div, o.L, {})
        parole = {x for x, n in K.next_di.items() if n in K.prod and n not in K.kost}      # le altre hanno il padrone dove capita
        contati, nodi = set(), {(x, Q.padrone[x], 0) for x in parole} | {(x, c, 1) for x in parole for c in Q.copie[x]}
        nodi |= {(z.x, z.dest, 1) for z in Q.nodi if z.tipo == 'invio'}
        for x in parole | {z.x for z in Q.nodi if z.tipo == 'invio'} | (set(K.lettori) & set(K.prod) - set(K.kost)):
            contati |= {(x, c, parte) for c, (parte, _q) in K._posti(x, K.lettori.get(x, {}), K.padrone.get(x, K.core.get(K.prod.get(x)))).items()}
        # ingressi e costanti: ogni posto contato c'è davvero, in quella parte. Quelli che servono solo a scrivere un padrone non sono contati
        in_piu = {(x, c, parte) for quali in (K.ingressi, K.kost) for x in quali if K.lettori.get(x)
                  for c, (parte, _q) in K._posti(x, K.lettori[x], None).items()}
        amounts = {(x, c, q) for x in parole | set(K.ingressi) | set(K.kost) if K.lettori.get(x) or x in parole     # state, inputs, constants: one whole register
                   for c, (_p, q) in K._posti(x, K.lettori.get(x, {}), K.padrone.get(x)).items() if q != 1}
        in_piu -= {(x, c, 0) for c, xs in Q.ingr.items() for x in xs} | {(x, c, 2) for c, xs in Q.cost.items() for x in xs}
        readers = collections.defaultdict(collections.Counter)                   # who reads what, recounted from the partition
        for k, d in enumerate(K.W.istr):
            if d['nome'] != 'SET':
                for x in {d[c] for c in CAMPI_REG if c in d}:
                    readers[x][K.core[k]] += 1
        wrong_readers = {(x, -1, 'readers') for x in set(readers) | set(K.lettori) if readers.get(x, {}) != K.lettori.get(x, {})}
        not_all = {(x, c, 'missing') for quali in (K.ingressi, K.kost) for x in quali for c in set(readers.get(x, ())) - set(K._posti(x, K.lettori[x], None))}
        return contati ^ nodi | in_piu | not_all | amounts | wrong_readers

    calendari, sistema, scegli = [0], registri4.sistema, registri4.scegli      # quanti ne ha visti `sistema` fin qui
    delays, attesi = collections.Counter(), set()             # core -> delays already tried; cores that must go to fix (b) in this round

    def daccapo(*a, **q):
        calendari[0] = 0
        delays.clear()
        return sistema(*a, **q)

    def conta_calendari(P, W, R, Rn):                         # in every round: whoever does not fit goes to fix (b), unless its only trouble is too
        calendari[0] += 1                                     # many arrivals and it still has one of the 4 delays to try
        out = scegli(P, W, R, Rn)
        attesi.clear()
        for c in out:
            a, b, k = P.parti[c]
            arrivi = P.picco[c][1]
            if b - arrivi < Rn and a + min(b, Rn) + k <= R and a <= R - Rn and delays[c] < 4:
                delays[c] += 1
            else:
                attesi.add(c)
        return out

    def riparti(W, g, P, div, male, R, Rn):
        visti, classe = [], registri4._Conti
        conta['chi va al rimedio b, controllato'] += 1
        conta['chi va al rimedio b, controllato dopo il primo giro'] += calendari[0] > 1
        if set(male) != attesi:
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: al rimedio b vanno {sorted(male)}, attesi {sorted(attesi)}'] += 1

        def conti(*a):
            K = classe(*a)
            visti.append((K, {c: list(v) for c, v in K.usa.items()}, tutto(K)))
            return K
        registri4._Conti = conti
        try:
            r = vero(W, g, P, div, male, R, Rn)
        finally:
            registri4._Conti = classe
        (K, prima, da_capo), = visti
        ora = tutto(K)
        conta['riparti'] += 1
        conta['riparti con istruzioni spostate'] += bool(r[1])
        for k, c in div.core.items():                         # si va in un core vicino, o in quello che non sta
            if r[0].core[k] != c and r[0].core[k] not in male and D.salti(c, r[0].core[k], div.NX, div.NY) > RG.V_SERIE:
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: istruzione spostata dal core {c} al {r[0].core[k]}, lontano'] += 1
        x = veri(K, r[0])
        if x:
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: {len(x)} posti contati diversi da quelli veri, per esempio {sorted(x, key=str)[:3]}'] += 1
        for c in set(prima) | set(K.usa):
            a, b = prima.get(c, [0, 0, 0]), K.usa.get(c, [0, 0, 0])
            if c not in male and sum(fuori(b)) > sum(fuori(a)) + 1e-6:
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: core {c} più fuori di prima, {a} -> {b}'] += 1
            if any(abs((b[i] - a[i]) - (ora[c][i] - da_capo[c][i])) > 1e-6 for i in range(3)):
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}: core {c}, conti {a} -> {b}, da capo {da_capo[c]} -> {ora[c]}'] += 1
        return r
    registri4._riparti, registri4.sistema, registri4.scegli = riparti, daccapo, conta_calendari
    try:
        C.compila(f, F, o, **kw)
    except morti.ErroreMorti:
        pass
    except C.ErroreCompila4 as e:
        if not motivo(e):
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: {str(e)[:200]}'] += 1
    finally:
        registri4._riparti, registri4.sistema, registri4.scegli = vero, sistema, scegli
    return conta


def _senza_ritardi():
    """toglie il rimedio (a): nessun SEND parte più tardi. -> come rimetterlo."""
    vero = tempi.tempi
    tempi.tempi = lambda P, NX, NY, L, _testa=None: vero(P, NX, NY, L, None)
    return lambda: setattr(tempi, 'tempi', vero)


SOLO_INSIEME = (35, 364, 1383, 2056)       # semi di `caso` che stanno solo spostando chi scrive una parola insieme a chi la legge (§3.6 b)
SOLO_VIA = (95, 635, 699, 1155)            # semi che stanno solo portando via da un core chi legge una copia
RITARDI_E_ALBERI = (5875, 6115)            # semi che stanno solo con i rimedi, dove lo spostamento di alberi non ha da dove partire


def rimedi(_s=0):
    """§3.6: chip che stanno nei registri solo grazie a un rimedio. (a) con R e Rn veri: una somma larga 200 parole con gli addendi fatti in
    altri core; senza ritardare i SEND non sta. (b) i semi qui sopra."""
    conta, r = collections.Counter(), random.Random(1)
    f = fnx.Fnx()
    f.nome, f.clock = 'somma', 'clk'
    reg = [f.registro(f'r{j}', 16, r.getrandbits(16)) for j in range(300)]

    def parola():
        v = r.choice(reg)
        for _ in range(3):
            v = f.op(r.choice(['add', 'xor', 'mul', 'sub']), 16, [v, r.choice(reg)])
        return v
    largo = f.op('add', 3200, [f.op('concat', 3200, [parola() for _ in range(200)]) for _ in range(2)])
    for j, x in enumerate(reg):
        f.prossimo(x, f.op('xor', 16, [f.op('extract', 16, [largo], [16 * (j % 200)]), r.choice(reg)]))
    f.uscita('o', reg[0])
    f, o = fnx.leggi_testo(f.testo()), C.Opzioni(2, 2, 1, (1,))
    try:
        doc, prog, info = C.compila(f, 1, o)
        x = info['scelti'][0]
        e = esegui(info['f'], doc, prog, 10, 1)
        conta['a: sta con i SEND ritardati' if e is None and x['ritardi'] else 'SBAGLIATO'] += 1
    except C.ErroreCompila4 as e:
        conta['SBAGLIATO'] += 1
        conta[f'a: {str(e)[:200]}'] += 1
    rimetti = _senza_ritardi()
    try:
        C.compila(f, 1, o)
        conta['SBAGLIATO'] += 1
        conta['a: sta anche senza ritardi, il caso non prova niente'] += 1
    except C.ErroreCompila4:
        conta['a: senza ritardi non sta'] += 1
    finally:
        rimetti()
    for s in SOLO_INSIEME + SOLO_VIA + RITARDI_E_ALBERI:
        c = caso_uno(s, True if s in RITARDI_E_ALBERI else None)
        conta['b: stanno' if c['eseguiti'] and not c['SBAGLIATO'] else 'SBAGLIATO'] += 1
    return conta


def _parole_tenute():
    """guasto: le parole che nessuno legge viaggiano anche se si è chiesto di toglierle."""
    vero = fronte._caselle
    fronte._caselle = lambda r, g, _tieni: vero(r, g, True)
    return lambda: setattr(fronte, '_caselle', vero)


def disco_ferma(s):
    """un programma guasto non esce mai: dove il controllo in memoria trova errori, `compila` si ferma e la strada su disco si ferma con gli
    stessi errori, senza lasciare un programma scritto."""
    conta = collections.Counter()
    f, F, o, kw = caso(s)
    by_part = lambda e: {k: v for k, v in ast.literal_eval(e.split(': ', 1)[1]).items()} if e.startswith('controllo del programma finito: {') else e
    nomi = ('costante cambiata', 'una destinazione della casella manca', 'memorie nei primi core invece che nei posti fissi')
    for nome, metti in [(g[0], g[2]) for g in GUASTI if g[0] in nomi] + [('parole tenute', _parole_tenute)]:
        togli = metti()
        try:
            errori = C.compila(f, F, o, ferma=False, **kw)[2]['errori']
            if not errori:
                continue
            attesi = f'controllo del programma finito: {errori}'
            conta[f'fermati: {nome}'] += 1
            for strada in ('memoria', 'disco'):
                with tempfile.TemporaryDirectory() as d:
                    try:
                        if strada == 'memoria':
                            C.compila(f, F, o, **kw)
                        else:
                            C.compila_su_disco(None, os.path.join(d, 'x'), F, o, processi=1 + s % 2, detto=lambda *_: None, f=f, **kw)
                        e = 'nessun errore'
                    except C.ErroreCompila4 as x:
                        e = str(x)
                    scritti = [n for n in os.listdir(d) if '.fnxp.' in n]
                if scritti:
                    conta['SBAGLIATO'] += 1
                    conta[f'seme {s}, {nome}: il programma guasto è rimasto scritto, {scritti}'] += 1
                if by_part(e) != by_part(attesi):             # with two processes the FPGAs end in any order
                    conta['SBAGLIATO'] += 1
                    conta[f'seme {s}, {nome}, {strada}: {e[:150]}, attesi {attesi[:150]}'] += 1
        except morti.ErroreMorti:
            pass
        except C.ErroreCompila4 as x:
            if not motivo(x):
                conta['SBAGLIATO'] += 1
                conta[f'seme {s}, {nome}: {str(x)[:200]}'] += 1
        finally:
            togli()
    return conta


def opzioni(_s=0):
    """`main` passa davvero ogni opzione al compilatore, e la divisione data è quella usata (e solo per il suo chip)."""
    conta = collections.Counter()

    def guarda(bene, cosa):
        conta['giuste' if bene else 'SBAGLIATO'] += 1
        if not bene:
            conta[f'non passa: {cosa}'] += 1
    with tempfile.TemporaryDirectory() as d:
        u, chip, used = os.path.join(d, 'x'), os.path.join(d, 'chip.fnx'), []
        f = circuito_grande(random.Random(1))
        morti_ = [f.registro(n, 16, 0) for n in ('guardato', 'morto', 'morto2')]
        for x in morti_:
            f.prossimo(x, f.op('add', 16, [x, x]))
        with open(chip, 'w', encoding='utf-8') as h:
            h.write(f.testo())

        def corri(*a, output=('--uscita', u)):
            """-> (errore o None, rapporto, stato tolto)."""
            prima = sys.argv
            sys.argv = ['compila4.py', chip, *output, *map(str, a)]
            real = C.compila_su_disco

            def record_processes(*b):
                used.append(b[7])
                return real(*b)
            C.compila_su_disco = record_processes
            try:
                with contextlib.redirect_stdout(io.StringIO()):
                    C.main()
            except SystemExit as e:
                return str(e), None, None
            finally:
                sys.argv, C.compila_su_disco = prima, real
            with open(u + '.rapporto.json', encoding='utf-8') as h, open(u + '.tolti.txt', encoding='utf-8') as t:
                return None, json.load(h), t.read().split()

        def letta():
            with open(u + '.lavoro/divisione.json', encoding='utf-8') as h:
                return json.load(h)
        e, r, tolti = corri('--F', 2, '--toro', '3x2', '--memorie-ogni', 5, '--semi', 2, 4, '--anche-un-passo', '--sposta', '--osserva', 'guardato',
                            '--L', 9, '--R', 1024, '--Rn', 128, '--processi', 3)
        guarda(used == [3], f'--processi 3: {used}')
        guarda(not e and r['opzioni'] == {'NX': 3, 'NY': 2, 'N': 5, 'semi': [2, 4], 'passi': [2, 1], 'L': 9, 'R': 1024, 'Rn': 128,
                                          'tieni_parole': False, 'sposta': True, 'exchange': 0, 'batches_per_pair': 2, 'row_cost': 0}, f'opzioni: {e} {r and r["opzioni"]}')
        guarda(r and r['F'] == 2 and {(c['p'], c['seme'], c['passi']) for c in r['candidati']} == {(p, s, q) for p in (0, 1) for s in (2, 4) for q in (1, 2)},
               'candidati diversi da quelli chiesti')
        guarda(tolti == ['morto', 'morto2'] and r['stato_tolto'] == 2, f'--osserva: tolti {tolti}')
        x = letta()
        x['blocco_pozzo'] = [(t, i, 1 - b) for t, i, b in x['blocco_pozzo']]              # le due FPGA scambiate
        nome = os.path.join(d, 'scambiata.json')
        with open(nome, 'w', encoding='utf-8') as h:
            json.dump(x, h)
        e, r, tolti = corri('--F', 2, '--toro', '3x2', '--semi', 3, '--passi', 1, '--osserva', 'guardato', '--tieni-parole', '--divisione', nome)
        guarda(not e and sorted(map(tuple, letta()['blocco_pozzo'])) == sorted(x['blocco_pozzo']), f'--divisione: {e}')
        guarda(r and (r['opzioni']['passi'], r['opzioni']['tieni_parole'], r['opzioni']['sposta']) == ([1], True, False), 'passi 1, parole tenute')
        e, _r, _t = corri('--F', 3, '--toro', '3x2', '--osserva', 'guardato', '--divisione', nome)
        guarda(e and 'divisione per 2 FPGA' in e, f'--divisione per un altro numero di FPGA: {e}')
        e, _r, _t = corri('--F', 2, '--toro', '3x2', '--divisione', nome)                 # un altro chip: `guardato` non c'è più
        guarda(e and 'impronta' in e, f'--divisione di un altro chip: {e}')
        with C.togli_vecchi(u):                                                            # another compilation is writing with this name
            e, _r, _t = corri('--F', 1, '--toro', '3x2')
        guarda(e and e.startswith('NON COMPILATO') and 'sta scrivendo' in e, f'name in use: {e}')
        e, r, tolti = corri('--F', 1, '--toro', '3x2', '--tieni-stato-morto', '--processi', 1, '--passi', 2)
        guarda(not e and tolti == [] and r['F'] == 1, f'--tieni-stato-morto: {e} {tolti}')
        guarda(r and r['opzioni'] == {'NX': 3, 'NY': 2, 'N': 4, 'semi': [1, 2, 3], 'passi': [2], 'L': 14, 'R': 2048, 'Rn': 256, 'tieni_parole': False,
                                      'sposta': False, 'exchange': 0, 'batches_per_pair': 2, 'row_cost': 0}, f'valori di serie: {r and r["opzioni"]}')
        e, r, _t = corri('--toro', '3x2')
        guarda(not e and r['F'] == 8, f'valore di serie di --F: {e} {r and r["F"]}')
        guarda(used[-1] == 2, f'default of --processi: {used[-1]}')
        with contextlib.redirect_stderr(io.StringIO()):
            e, _r, _t = corri('--F', 1)
            guarda(e == '2', f'without --toro: {e}')
            e, _r, _t = corri('--F', 1, '--toro', '3x2', output=())
            guarda(e == '2', f'without --uscita: {e}')
            for wrong in (('--tieni-stato-morto', '--osserva', 'guardato'), ('--passi', 1, '--anche-un-passo'), ('--processi', 0), ('--toro', '3'),
                          ('--toro', '3x2x1')):
                before = len(used)
                e, _r, _t = corri('--F', 1, '--toro', '3x2', *wrong)
                guarda(e == '2' and len(used) == before, f'{wrong} accepted: {e}')           # 2: argparse stops it, before compiling
        with open(chip, 'w', encoding='utf-8') as h:                                       # §3.1: it stops and says so
            h.write(constant_only().testo())
        e, _r, _t = corri('--F', 1, '--toro', '2x1')
        guarda(e and e.startswith('NON COMPILATO') and '--osserva' in e, f'only a constant output: {e}')
        with open(chip, 'w', encoding='utf-8') as h:                                       # due banchi, e un solo core con memoria
            h.write(chip_memorie(1, 40000).testo())
        e, _r, _t = corri('--F', 1, '--toro', '2x1', '--memorie-ogni', 2)
        guarda(e and e.startswith('NON COMPILATO') and 'non stanno in 1 core da 32768 parole' in e, f'memoria troppo grande: {e}')
    return conta


def _die(_x):
    os.kill(os.getpid(), signal.SIGKILL)


def killed_process(_s=0):
    """a killed process is reported: the compiler neither hangs nor goes on without it."""
    try:
        done = list(PR.in_processi(_die, [1], 1))
    except PR.ErroreProcesso:
        return collections.Counter({'killed process reported': 1})
    return collections.Counter({'SBAGLIATO': 1, f'killed process not reported: {done}': 1})


def _mark(a):
    """a job that writes when it starts and when it ends."""
    name, i = a
    for sign in ('+', '-'):
        with open(name, 'a', encoding='utf-8') as h:
            h.write(sign)
        time.sleep(.05 * (sign == '+') * (1 + i % 2))


def process_counts(_s=0):
    """§3.2, memory: every FPGA and every candidate in its own process, and never more processes at once than requested."""
    count, real = collections.Counter(), PR.in_processi
    with tempfile.TemporaryDirectory() as d:
        name = os.path.join(d, 'marks')
        for wanted in (1, 2, 3):
            open(name, 'w', encoding='utf-8').close()
            done = len(list(real(_mark, [(name, i) for i in range(7)], wanted)))
            alive = most = 0
            with open(name, encoding='utf-8') as h:
                for sign in h.read():
                    alive += 1 if sign == '+' else -1
                    most = max(most, alive)
            count['never more processes than requested' if (done, most) == (7, wanted) else 'SBAGLIATO'] += 1

        open(name, 'w', encoding='utf-8').close()             # a child whose parent died before it could ask to die with it: it does nothing
        here, there = multiprocessing.Pipe(duplex=False)
        orphan = multiprocessing.get_context('fork').Process(target=PR._figlio, args=(_mark, (name, 0), there, -1))
        orphan.start()
        orphan.join()
        ok = orphan.exitcode == 1 and not os.path.getsize(name) and not here.poll()
        count['child without its parent: stops' if ok else 'SBAGLIATO'] += 1

        def record(fun, jobs, wanted, *a):                    # to a file: legalization is started by a child
            jobs = list(jobs)
            with open(name, 'a', encoding='utf-8') as h:
                h.write(f'{fun.__name__} {len(jobs)} {wanted}\n')
            return real(fun, jobs, wanted, *a)
        open(name, 'w', encoding='utf-8').close()
        PR.in_processi = record
        try:
            C.compila_su_disco(None, os.path.join(d, 'x'), 3, C.Opzioni(2, 2, 1, (1, 2)), processi=2, detto=lambda *_: None, f=circuito_grande(random.Random(1)),
                               divisione=lambda g: DF.dividi_fpga(g, 3, a_caso=random.Random(1)))
        finally:
            PR.in_processi = real
        with open(name, encoding='utf-8') as h:
            lines = h.read().splitlines()
        ok = lines == ['_fronte 1 1', '_una 3 2', '_lavoro 6 2', '_controllo 3 2']
        count['one process per FPGA and per candidate' if ok else 'SBAGLIATO'] += 1
        count[f'processes: {lines}'] += not ok
    return count


OLD = ('.fnxp.json', '.fnxp.bin', '.rapporto.json', '.tolti.txt')


def disk_again(_s=0):
    """the command line has the two roads that start only before a refusal: a chip whose memories move to another FPGA, one that needs the second try."""
    count = collections.Counter()
    for s in DISK_CASES:
        count += disco_uno(s)
    count['SBAGLIATO'] += count['stesso programma'] != len(DISK_CASES)
    return count


DISK_CASES = {-1: lambda: (*room_case(9), dict(tieni_stato=True)),
              -2: lambda: (many_memories([12892, 13967], [], 256, True), 1, C.Opzioni(2, 1, 1, (1, 3, 2)), {}),      # only the last seed fits
              -3: lambda: (many_memories([13458, 10068], [], 508), 1, C.Opzioni(2, 1, 1, (1,), (2, 1)), dict(tieni_stato=True)),         # both ways to split
              -4: lambda: (table_of_addresses(12, 4000), 2, C.Opzioni(2, 1, 1, (1,)), {})}                                               # the second partition


def disco_uno(s):
    """la strada della riga di comando (`compila_su_disco`) dà lo stesso programma, le stesse scelte o lo stesso rifiuto di `compila`; il
    file scritto si rilegge ed è uguale all'interprete; dopo un rifiuto non resta un programma vecchio."""
    f, F, o, kw = DISK_CASES[s]() if s in DISK_CASES else caso(s)
    o.sposta = o.sposta or s % 3 == 0
    conta = collections.Counter()

    def male(cosa):
        conta['SBAGLIATO'] += 1
        conta[f'seme {s}: {cosa}'] += 1

    def prova(fun):
        try:
            return fun(), None
        except morti.ErroreMorti:
            return None, 'stato tutto morto'
        except C.ErroreCompila4 as e:
            return None, motivo(e) or f'SBAGLIATO {e}'
    a, ea = prova(lambda: C.compila(f, F, o, **kw))
    with tempfile.TemporaryDirectory() as d:
        u = os.path.join(d, 'x')
        for n in OLD:                                         # un programma di prima
            with open(u + n, 'w', encoding='utf-8') as h:
                h.write('{}')
        os.mkdir(u + '.lavoro')
        with open(u + '.lavoro/cand-0-2-99.pkl', 'wb') as h:           # e un suo candidato
            pickle.dump({'vcpl': 0, 'istruzioni': 0, 'parte': {'prog': {}}}, h)
        b, eb = prova(lambda: C.compila_su_disco(None, u, F, o, processi=1 + s % 2, detto=lambda *_: None, f=f, **kw))
        if ea != eb:
            male(f'in memoria {ea}, su disco {eb}')
        elif ea:
            conta['stesso rifiuto'] += 1
            if 'SBAGLIATO' in ea:
                male(ea)
            left = [n for n in OLD if os.path.exists(u + n) and (n != '.tolti.txt' or ea == 'stato tutto morto')]      # the names are written before the refusal
            if left:
                male(f'dopo un rifiuto resta il programma di prima: {left}')
        else:
            chi = lambda scelti: [x and (x['seme'], x['passi'], x['vcpl'], x.get('spostati')) for x in scelti]
            if a[0] != b[0] or a[1] != b[1] or chi(a[2]['scelti']) != chi(b[2]['scelti']):
                male(f'programmi diversi: {chi(a[2]["scelti"])} e {chi(b[2]["scelti"])}')
            try:
                e = esegui_programma(a[2]['f'], modello_rif.Programma.da_file(u), 20, s)
            except modello_rif.ErroreModello as x:
                e = str(x)
            if e:
                male(e)
            attesi = {f'cand-{q["p"]}-{q["passi"]}-{q["seme"]}.pkl': q['vcpl'] for q in a[2]['candidati'] if 'errore' not in q}
            su_disco = {}
            for n in os.listdir(u + '.lavoro'):               # §3.7: restano tutti, la seconda parte sceglie fra loro
                if n.startswith('cand-') and 'spostato' not in n:
                    with open(os.path.join(u + '.lavoro', n), 'rb') as h:
                        q = pickle.load(h)
                    su_disco[n] = q['vcpl'] if q['parte']['prog'] or not q['istruzioni'] else None
            with open(u + '.lavoro/chip.fnx', encoding='utf-8') as h, open(u + '.lavoro/stati.json', encoding='utf-8') as g:
                if h.read() != a[2]['fronte'].chip.testo() or json.load(g) != json.loads(json.dumps(a[2]['fronte'].stati)):
                    male('chip.fnx o stati.json diversi')
            for p, x in enumerate(a[2]['fronte'].pezzi):
                if x is not None:
                    with open(u + f'.lavoro/pezzo{p}.fnx', encoding='utf-8') as h:
                        if h.read() != x.testo():
                            male(f'pezzo{p}.fnx diverso')
            with open(u + '.tolti.txt', encoding='utf-8') as h:       # §3.1: registers and memories, all of them
                removed = h.read().splitlines()
            if removed != a[2]['tolti']:
                male(f'removed state in the file {removed}, in memory {a[2]["tolti"]}')
            conta['removed memories, written in the file'] += len(set(removed) & {d['nome'] for d in f.mems.values()})
            if b[2]['vcpl_prima_dello_spostamento'] != max(x['vcpl'] for x in a[2]['prima_di_spostare'] if x):
                male('VCPL prima dello spostamento diverso')
            left = [n for n in os.listdir(u + '.lavoro') if n.startswith(('unito', 'w'))]
            if left:
                male(f'temporary files left on disk: {left}')
            if su_disco != attesi:
                male(f'candidati su disco {su_disco}, attesi {attesi}')
            conta['candidati rimasti su disco'] += len(su_disco)
            conta['stesso programma'] += 1
            conta['stesso programma, con alberi spostati'] += any(x and 'spostati' in x for x in a[2]['scelti'])
    return conta


def _discendenti(pid):
    figli = collections.defaultdict(list)
    for n in filter(str.isdigit, os.listdir('/proc')):
        try:
            with open(f'/proc/{n}/stat', encoding='utf-8') as h:
                stato, padre = h.read().rsplit(')', 1)[1].split()[:2]
        except OSError:
            continue
        if stato != 'Z':
            figli[int(padre)].append(int(n))
    out, coda = [], [pid]
    while coda:
        nuovi = figli[coda.pop()]
        out += nuovi
        coda += nuovi
    return out


def _stato(n):
    try:
        with open(f'/proc/{n}/stat', encoding='utf-8') as h:
            return h.read().rsplit(')', 1)[1].split()[0]
    except OSError:
        return 'Z'


def _uccidi(p):
    """uccide il processo p appena ha dei figli. -> i figli ancora vivi dopo 2 s (e li ferma)."""
    figli = []
    while not figli and p.poll() is None:                     # fra un lavoro e l'altro per un attimo non ce ne sono
        figli = _discendenti(p.pid)
    if not figli:
        return ['il processo è finito prima']
    p.send_signal(signal.SIGKILL)
    p.wait()
    p.stdout.close()
    fine = time.time() + 2
    vivi = figli
    while vivi and time.time() < fine:
        time.sleep(.05)
        vivi = [n for n in figli if _stato(n) != 'Z']
    for n in vivi:
        os.kill(n, signal.SIGKILL)
    return vivi


def riga_di_comando():
    """la riga di comando vera: parametri sbagliati, nome già occupato, padre ucciso a metà e corsa dopo con altri parametri."""
    conta = collections.Counter()

    def guarda(bene, cosa):
        conta['giuste' if bene else 'SBAGLIATO'] += 1
        if not bene:
            conta[f'non passa: {cosa}'] += 1
    with tempfile.TemporaryDirectory() as d:
        u, chip = os.path.join(d, 'x'), os.path.join(d, 'chip.fnx')
        with open(chip, 'w', encoding='utf-8') as h:
            h.write(circuito_grande(random.Random(1)).testo())
        riga = lambda *a: [sys.executable, os.path.join(QUI, 'compila4.py'), chip, '--uscita', u, *a]
        corri = lambda *a: subprocess.run(riga(*a), capture_output=True, text=True, check=False)
        c_e = lambda: os.path.exists(u + '.fnxp.json')
        r = corri('--F', '2', '--toro', '3x2', '--semi', '1')
        guarda(r.returncode == 0 and c_e(), f'compila: {r.stderr[-300:]}')
        for sbagliata in (('--F', '9', '--toro', '3x2'), ('--F', '2', '--toro', '3x2', '--R', '3000')):
            corri('--F', '2', '--toro', '3x2', '--semi', '1')
            r = corri(*sbagliata)
            guarda(r.returncode != 0 and 'NON COMPILATO' in r.stderr and not c_e(), f'{sbagliata}: {r.stderr[-300:]}, resta un programma: {c_e()}')
        corri('--F', '2', '--toro', '3x2', '--semi', '1')
        r = corri('--F', '2', '--toro', '3x2', '--semi', '1', '--passi', '3')      # a line written wrong: it does not start, and the old program stays
        guarda(r.returncode != 0 and c_e(), f'--passi 3: code {r.returncode}, the old program is there: {c_e()}')
        with C.togli_vecchi(u):
            r = corri('--F', '2', '--toro', '3x2', '--semi', '1')
            guarda(r.returncode != 0 and 'sta scrivendo' in r.stderr, f'nome occupato: {r.stderr[-300:]}')
        p = subprocess.Popen(riga('--F', '2', '--toro', '4x4', '--semi', *map(str, range(1, 200))), stdout=subprocess.PIPE, text=True)
        for x in p.stdout:                                    # il primo candidato è scritto: i prossimi sono in corso
            if 'seme' in x:
                break
        r = corri('--F', '2', '--toro', '3x2', '--semi', '1')      # a real compilation keeps its name until it ends
        guarda(r.returncode != 0 and 'sta scrivendo' in r.stderr and p.poll() is None, f'name in use by a running compilation: {r.stderr[-300:]}, first one {p.poll()}')
        guarda(not _uccidi(p), 'compilazione uccisa: i suoi processi restano vivi')
        p = subprocess.Popen([sys.executable, '-c', 'import sys, time; sys.path.insert(0, sys.argv[1]); import processi; '
                              'print("via", flush=True); list(processi.in_processi(lambda _x: time.sleep(60), [1, 2], 2))', QUI],
                             stdout=subprocess.PIPE, text=True)
        p.stdout.readline()
        guarda(not _uccidi(p), 'padre ucciso: due figli che durano 60 s restano vivi')
        r = corri('--F', '2', '--toro', '3x2', '--L', '3', '--semi', '1')
        p = modello_rif.Programma.da_file(u) if c_e() else None
        guarda(r.returncode == 0 and p and (p.NX, p.NY, p.L) == (3, 2, 3), f'corsa dopo: {r.stderr[-300:]}')
    f, F, o, kw = caso(0)                                     # l'ultimo confronto, da solo
    doc, _p, info = C.compila(f, F, o, **kw)
    fatti = [x and (x['p'], x['vcpl']) for x in info['parti']]
    altri = [x and (x[0], x[1] - 1) for x in fatti]           # più corto del Vcycle della macchina: si vede solo guardando ogni FPGA
    C.ferma_se_sbagliato(doc, F, o, info['scelti'], fatti, {})
    for cambio, q in (({'NX': doc['NX'] + 1}, fatti), ({'L': doc['L'] + 1}, fatti), ({'F': F + 1}, fatti), ({'Rn': 2 * doc['Rn']}, fatti),
                      ({'vcpl': doc['vcpl'] + 1}, fatti), ({}, altri)):
        try:
            C.ferma_se_sbagliato(dict(doc, **cambio), F, o, info['scelti'], q, {})
            guarda(False, f'programma diverso da quello chiesto accettato: {cambio}, {q}')
        except C.ErroreCompila4:
            guarda(True, '')
    return conta


def prova_morti(chip):
    """P4: la funzione contro il programma `togli_morti.py`, file per file; un chip senza uscite vere è rifiutato."""
    conta = collections.Counter()
    testi = []
    for s in range(60):
        testi.append((f'seme {s}', circuito(random.Random(s)).testo()))
    for nome in chip:
        with open(nome, encoding='utf-8') as h:
            testi.append((nome, h.read()))
    with tempfile.TemporaryDirectory() as d:
        for nome, t in testi:
            a, b = os.path.join(d, 'a.fnx'), os.path.join(d, 'b.fnx')
            with open(a, 'w', encoding='utf-8') as h:
                h.write(t)
            subprocess.run([sys.executable, '-I', os.path.join(percorsi.LAB, 'lr10-fnxir', 'togli_morti.py'), a, b], check=True,
                           stdout=subprocess.DEVNULL)
            with open(b, encoding='utf-8') as h:
                atteso = h.read()
            f = fnx.leggi_testo(t)
            stato = len(f.regs) + len(f.mems)
            g = fnx.leggi_testo(atteso)
            try:
                mio, tolti = morti.togli(f)
            except morti.ErroreMorti:
                conta['rifiutati' if not (g.regs or g.mems) else 'SBAGLIATO'] += 1
                continue
            ok = mio.testo() == atteso and f.testo() == fnx.leggi_testo(t).testo() and (g.regs or g.mems)
            conta['uguali' if ok else 'SBAGLIATO'] += 1
            conta['tolgono qualcosa'] += bool(tolti)
            if not ok or len(g.regs) + len(g.mems) + len(tolti) != stato:
                conta[f'{nome}: diverso'] += 1
                conta['SBAGLIATO'] += 1
    # osserva: resta quello che si osserva e quello che lo calcola
    f = fnx.Fnx()
    f.nome, f.clock = 'o', 'clk'
    i = f.ingresso('i', 4)
    r = {n: f.registro(n, 4, 0) for n in ('a', 'b', 'c')}
    f.prossimo(r['a'], i)
    f.prossimo(r['b'], f.op('add', 4, [r['a'], r['b']]))
    f.prossimo(r['c'], r['a'])
    f.uscita('vivo', f.op('const', 1, [], [1]))
    f = fnx.leggi_testo(f.testo())
    try:
        morti.togli(f)
        conta['SBAGLIATO'] += 1
    except morti.ErroreMorti:
        conta['chip con la sola uscita costante, rifiutato'] += 1
    tolti = morti.togli(f, ['b'])[1]
    conta['uguali' if tolti == ['c'] else 'SBAGLIATO'] += 1
    f = fnx.Fnx()                                             # un chip senza stato non ha niente da togliere
    f.nome, f.clock = 's', 'clk'
    x = f.ingresso('i', 4)
    f.uscita('o', f.op('add', 4, [x, x]))
    f = fnx.leggi_testo(f.testo())
    g, tolti = morti.togli(f)
    conta['uguali' if (g.testo(), tolti) == (f.testo(), []) else 'SBAGLIATO'] += 1
    f = fnx.Fnx()                                             # anche una memoria: restano lei e il registro che la scrive
    f.nome, f.clock = 'm', 'clk'
    a, b, m = f.registro('a', 4, 0), f.registro('b', 4, 0), f.memoria('m', 4, 16, 'm')
    f.prossimo(a, f.op('add', 4, [a, f.op('const', 4, [], [1])]))
    f.prossimo(b, a)
    f.scrivi(m, f.op('const', 1, [], [1]), a, a)
    f.uscita('vivo', f.op('const', 1, [], [1]))
    tolti = morti.togli(fnx.leggi_testo(f.testo()), ['m'])[1]
    conta['uguali' if tolti == ['b'] else 'SBAGLIATO'] += 1
    return conta


# ---- P6: guasti ----

def nei_semi(prova, *semi):
    """la prova sempre sugli stessi semi: per i guasti che si vedono in pochi circuiti."""
    return lambda _s: sum((prova(s) for s in semi), collections.Counter())


def catene_prima():
    """guasto: le catene di mux si cercano prima di togliere lo stato morto."""
    vero = morti.togli
    morti.togli = lambda f, osserva=(): vero(catene_mux.catene_mux(f)[0], osserva)
    return lambda: setattr(morti, 'togli', vero)


def ritardi_a_tutti():
    """guasto: se una rete è piena si ritardano i SEND verso ogni core, non solo verso quello."""
    return testo(registri4, "z.tipo == 'invio' and z.dest in margine and (z.dest, z.x) in P.prima:\n                testa[z.n] = max(0, P.prima[(z.dest, z.x)] - T.durata(z, L) - MARGINI[margine[z.dest]])",
                 "margine and z.tipo == 'invio' and (z.dest, z.x) in P.prima:\n                testa[z.n] = max(0, P.prima[(z.dest, z.x)] - T.durata(z, L) - MARGINI[max(margine.values())])")()


def arrivi_tardi():
    """guasto: quello che arriva da fuori (ingressi, altre FPGA) si legge solo dal ciclo 5."""
    vero = tempi.tempi

    def tempi_(P, NX, NY, L, testa=None):
        fuori = {(c, x) for c, xs in P.ingr.items() for x in xs}
        return vero(P, NX, NY, L, {**{z.n: 5 for z in P.nodi if any((z.core, x) in fuori for x in z.legge)}, **(testa or {})})
    tempi.tempi = tempi_
    return lambda: setattr(tempi, 'tempi', vero)

def testo(modulo, vecchio, nuovo):
    """guasto: una riga del codice cambiata (il modulo si riesegue col testo guasto)."""
    def metti():
        with open(modulo.__file__, encoding='utf-8') as h:
            buono = h.read()
        if buono.count(vecchio) != 1:
            raise AssertionError(f'{modulo.__name__}: {vecchio!r} c\'è {buono.count(vecchio)} volte')
        exec(compile(buono.replace(vecchio, nuovo), modulo.__file__, 'exec'), modulo.__dict__)
        return lambda: exec(compile(buono, modulo.__file__, 'exec'), modulo.__dict__)
    return metti


def dopo_nodi(cambia):
    """guasto: il grafo delle dipendenze di `tempi.nodi` cambiato."""
    def metti():
        vero = tempi.nodi

        def nodi(W, div, L, esporta, exchange=0):
            P = vero(W, div, L, esporta, exchange)
            cambia(P, W)
            return P
        tempi.nodi = nodi
        return lambda: setattr(tempi, 'nodi', vero)
    return metti


def _senza_archi(da, a):
    def cambia(P, W):
        nome = lambda z: W.istr[z.k]['nome'] if z.tipo == 'op' else None
        for z in P.nodi:
            if nome(z) == da:
                for s, _c in z.succ:
                    s.pred -= nome(s) == a
                z.succ = [(s, c) for s, c in z.succ if nome(s) != a]
    return cambia


def spezza(quali):
    """guasto: un'istruzione che deve stare con le altre del suo gruppo va in un altro core."""
    def metti():
        vero = dividi4.dividi

        def dividi(W, *a, **kw):
            div = vero(W, *a, **kw)
            for k, d in enumerate(W.istr):
                if d['nome'] in quali:
                    div.core[k] = (div.core[k] + 1) % (div.NX * div.NY)
                    break
            return div
        dividi4.dividi = dividi
        return lambda: setattr(dividi4, 'dividi', vero)
    return metti


def fuori_dal_toro():
    """guasto: il primo SEND del programma finito va a un core che non esiste."""
    vero = documento.unisci

    def unisci(parti, F, stati):
        doc, prog = vero(parti, F, stati)
        for fc, parole in sorted(prog.items()):
            for i, w in enumerate(parole):
                nome, v = ISA.decodifica(TAB, w)
                if nome == 'SEND':
                    prog = {**prog, fc: parole[:i] + [ISA.codifica(TAB, 'SEND', **dict(v, core=doc['NX'] * doc['NY'] + 1))] + parole[i + 1:]}
                    return doc, prog
        return doc, prog
    documento.unisci = unisci
    return lambda: setattr(documento, 'unisci', vero)


def larghezza_cambiata():
    vero = documento.unisci

    def unisci(parti, F, stati):
        doc, prog = vero(parti, F, stati)
        n = sorted(doc['registri'])[0] if doc['registri'] else None
        if n:
            doc['registri'][n]['w'] += 1
        return doc, prog
    documento.unisci = unisci
    return lambda: setattr(documento, 'unisci', vero)


GUASTI = [                                                    # (nome, regola del piano, guasto[, prova che lo deve prendere])
    ('stato morto: il next dei registri vivi non si segue', '3.1', testo(morti, "pila.append(f.regs[x]['next'])", 'pass')),
    ('stato morto: le scritture delle memorie vive non si seguono', '3.1', testo(morti, 'pila += s\n', 'pass\n')),
    ('letture anticipate: divisione rifatta senza quella di prima', '3.2', testo(fronte, 'fissa=d.blocco_pozzo)\n    pezzi', 'fissa={k: 0 for k in d.blocco_pozzo})\n    d.fpga_reg = {i: 1 % F for i in d.fpga_reg}\n    pezzi')),
    ('numero della parola preso dalla posizione', '3.3', testo(fronte, "for j, y in enumerate(i['parole']):", "for j, y in enumerate(sorted(i['parole'], key=lambda y: y not in usati)):")),
    ('un `next` non conta come lettura', '3.3', testo(fronte, "letti |= {n for s in W.stato.values() for n in s['next']}", 'pass')),
    ('un\'uscita non conta come lettura', '3.3', testo(fronte, 'return letti | {x for _n, _w, xs in W.uscite for x in xs}', 'return letti')),
    ('memorie nei primi core invece che nei posti fissi', '3.4', testo(dividi4, 'return sorted(tutti[:k // N])', 'return list(range(k // N))')),
    ('memorie dove capita con N > 1', '3.4', testo(dividi4, 'if N > 1 and W.memorie:\n        pezzo', 'if False:\n        pezzo')),
    ('catena di riporto spezzata', '3.4', spezza(('ADDC', 'SUBB', 'GETC'))),
    ('una LLD in un altro core', '3.4', spezza(('LLD',))),
    ('un SEND dura un ciclo meno del vero', '3.5', testo(tempi, 'return L + z.h + 1 if', 'return L + z.h if')),
    ('un risultato si legge un ciclo prima', '3.5', testo(tempi, 'i32(c for z in zs for _s, c in z.succ)', 'i32(max(0, c - 1) for z in zs for _s, c in z.succ)')),
    ('LLD dopo una LST', '3.5', dopo_nodi(_senza_archi('LLD', 'LST'))),
    ('LST in ordine sbagliato', '3.5', dopo_nodi(_senza_archi('LST', 'LST'))),
    ('un tetto solo per i registri', '3.6', testo(registri4, 'if up > Rp or un > Rn or up + un + len(k) > R:', 'if up + un + len(k) > R:')),
    ('registro libero prima dell\'ultima lettura', '3.6', testo(registri4, 'fine = INF if z.scrive in uscite else max(z.t, ultima.get((z.core, z.scrive), -1))', 'fine = INF if z.scrive in uscite else max(z.t, ultima.get((z.core, z.scrive), -1) - 1)')),
    ('registro di un\'uscita riusato', '3.6', testo(registri4, 'fine = INF if z.scrive in uscite else max(', 'fine = max(')),
    ('costanti sopra i registri della rete', '3.6', testo(registri4, 'list(range(Rp + un, R))', 'list(range(Rp, R))')),
    ('arrivi dei SEND nella parte della pipeline', '3.6', testo(registri4, 'vn[z.dest].append((z.t, z.x, ultima[(z.dest, z.x)]))', 'vp[z.dest].append((z.t, z.x, ultima[(z.dest, z.x)]))')),
    ('riparto: spezza i gruppi', '3.6', testo(registri4, 'istr = [sorted(q for v in vs for q in g.gruppi[v]) for vs, _a in gruppi]', 'istr = [sorted(g.gruppi[v][0] for v in vs) for vs, _a in gruppi]')),
    ('valore iniziale di un arrivo preso dalla parola 0', '3.9', testo(documento, 'v = _parola(stati[rn][1], j)', 'v = _parola(stati[rn][1], 0)')),
    ('costante cambiata', '3.9', testo(documento, "for x, v in cs.items():\n            if v:\n                init[c][Pn.reg[(c, x)]] = v", "for x, v in cs.items():\n            if v:\n                init[c][Pn.reg[(c, x)]] = v ^ 1")),
    ('base della memoria sbagliata', '3.9', testo(documento, 'prog = {c: parole for (_f, c), parole in COMPILA._programma(Pn, W, membase, tab).items()}', 'prog = {c: parole for (_f, c), parole in COMPILA._programma(Pn, W, {m: 0 for m in membase}, tab).items()}')),
    ('una destinazione della casella manca', '3.9', testo(documento, 'scambi[casella[(rn, j)]] += posti', 'scambi[casella[(rn, j)]] += posti[1:]')),
    ('caselle scambiate fra due parole', '3.9', testo(documento, 'casella = {rj: (o, s) for (o, s), rj in caselle.items()}', 'casella = dict(zip(sorted(caselle.values()), sorted(caselle)[1:] + sorted(caselle)[:1]))')),
    ('un SEND verso un core che non esiste', '3.9', fuori_dal_toro),
    ('una larghezza cambiata nel documento', '3.9', larghezza_cambiata),
    ('il primo passo della divisione non si fa', '3.4', testo(dividi4, '    if not urg:\n', '    if True:\n'), divisione_uno),
    ('un passo solo, ma scritto come due', '3.4', testo(dividi4, '    fermi = {v: parti[i] for v, i in num.items()}', '    fermi = {0: 0}'), divisione_uno),
    ('il seme non conta', '3.4', testo(dividi4, 'pezzo, km1, urgenti = _pezzi(W, g, esporta, k, seme,', 'pezzo, km1, urgenti = _pezzi(W, g, esporta, k, 1,'), divisione_uno),
    ('scelto il candidato più lungo', '3.7', testo(C, 'scelti[p] = min(buoni, key=key)', 'scelti[p] = max(buoni, key=key)'), caso_uno),
    ('a parità vince l\'ultimo XSEND più tardi', '3.7', testo(C, "return r['vcpl'], r['ultimo_xsend'],", "return r['vcpl'], -r['ultimo_xsend'],"), caso_uno),
    ('limite del programma tolto', '3.7', testo(documento, 'if len(x) > P_MAX}', 'if False}'), lambda _s: limiti()),
    ('limite della memoria tolto', '3.7', testo(dividi4, 'room, new = parole_per_core(W), list(pezzo)', 'room, new = 1 << 20, list(pezzo)'), lambda _s: limiti()),
    ('spostata la FPGA più svelta', '3.8', testo(C, 'p = max(vive, key=lambda p: (scelti[p][by], -p))', 'p = min(vive, key=lambda p: (scelti[p][by], -p))'), caso_uno),
    ('spostamento tenuto anche se peggiora', '3.8', testo(C, '    if info[by] >= r[by]:\n        return None\n', ''), caso_uno),
    ('riparto: un tetto solo', '3.6', testo(registri4, 'return max(0, a - self.tetti[0]) + max(0, b - self.tetti[1]) + max(0, a + b + k - self.tetti[2])', 'return max(0, a + b + k - self.tetti[2])'), riparto_uno),
    ('riparto: il core d\'arrivo non si guarda', '3.6', testo(registri4, 'for a, v in delta.items() if a != c):', 'for a, v in delta.items() if a not in (c, d)):'), riparto_uno),
    ('riparto: le copie di una parola spostata non si contano', '3.6', testo(registri4, 'o2 = arrivo if self.next_di[x] in scritti else o', 'o2 = o'), riparto_uno),
    ('gli errori del controllo non fermano', '3.9', testo(C, '    if errori:\n        raise', '    if False:\n        raise'), disco_ferma),
    ('su disco gli errori di una FPGA si perdono', '3.9', testo(C, '                errori[p] = e\n', '                pass\n'), disco_ferma),
    ('su disco gli errori degli scambi si perdono', '3.9', testo(C, "            errori['scambi'] = e\n", '            pass\n'), disco_ferma),
    ('su disco il controllo non sa N', '3.9', testo(C, 'controlli = [(lav, unito, p, o.N,', 'controlli = [(lav, unito, p, 1,'), disco_ferma),
    ('su disco il controllo accetta le parole non lette', '3.9', testo(C, 'controlli = [(lav, unito, p, o.N, not o.tieni_parole)', 'controlli = [(lav, unito, p, o.N, False)'), disco_ferma),
    ('rimedio a: i SEND non partono più tardi', '3.6', testo(registri4, 'testa[z.n] = max(0, P.prima[(z.dest, z.x)] - T.durata(z, L) - MARGINI[margine[z.dest]])', 'testa[z.n] = 0'), rimedi),
    ('rimedio b: chi scrive una parola non va insieme a chi la legge', '3.6', testo(registri4, '            out.append((frozenset({v} | chi[x]), None))', '            pass'), rimedi),
    ('riparto: copie contate nella pipeline', '3.6', testo(registri4, '{c: (1, 1) for c in lettori if c != padrone}', '{c: (0, 1) for c in lettori if c != padrone}'), riparto_uno),
    ('riparto: arrivi contati nella pipeline', '3.6', testo(registri4, '{c: (1, self.peso_inv) for c in lettori if c != padrone}', '{c: (0, self.peso_inv) for c in lettori if c != padrone}'), riparto_uno),
    ('spostamento fermato dopo la prima FPGA', '3.8', testo(C, '        scelti[p] = nuovo\n', '        scelti[p] = nuovo\n        return provate\n'), caso_uno),
    ('la riga di comando ignora i semi', '3', testo(C, 'Opzioni(NX, NY, x.memorie_ogni, x.semi,', 'Opzioni(NX, NY, x.memorie_ogni, [1],'), opzioni),
    ('la riga di comando ignora --osserva', '3.1', testo(C, 'x.tieni_stato_morto, x.osserva,', 'x.tieni_stato_morto, (),'), opzioni),
    ('la riga di comando ignora --divisione', '3', testo(C, 'if x.divisione else None', 'if False else None'), opzioni),
    ('divisione accettata per un altro chip', '3', testo(fronte, "if x['impronta'] != DF.impronta(g):", 'if False:'), opzioni),
    ('su disco solo il primo seme', '3.7', testo(C, 'for s in o.semi for passi in o.passi for p in some]', 'for s in o.semi[:1] for passi in o.passi for p in some]'), disco_uno),
    ('su disco lo spostamento non si tiene', '3.8', testo(C, "            nuovo = some[0] if some else None\n", "            nuovo = dict(r) if some else None\n"), disco_uno),
    ('il programma vecchio resta', '3.9', testo(C, '            os.remove(n)\n', '            pass\n'), disco_uno),
    ('il chip si compila con lo stato morto, ma si dice tolto', '3.1', testo(C, 'f, tolti = togli_morti(f, osserva)\n    fr =', '_f, tolti = togli_morti(f, osserva)\n    fr ='), caso_uno),
    ('i nomi tolti non sono tutti scritti', '3.1', testo(C, "for n in tolti))", "for n in tolti[:1]))"), opzioni),
    ('divisione accettata per un altro numero di FPGA', '3', testo(fronte, "if x['F'] != F:", 'if False:'), opzioni),
    ('un ingresso con il nome di una copia fra FPGA è accettato', '3.2', testo(fronte, '    if nomi_x:\n', '    if False:\n'), lambda _s: limiti()),
    ('restano anche le letture anticipate che non servono', '3.2', testo(fronte, 'g, letture = ANT.anticipa(f, solo=tagliate, images=r.images)', 'pass'), caso_uno),
    ('nelle copie manca il posto del padrone', '3.3', testo(documento, '[ws.get(j, y) for j, y in', '[ws.get(j, [0, 0, 0]) for j, y in')),
    ('senza memorie N conta', '3.4', testo(dividi4, 'if N > 1 and W.memorie:\n        pezzo', 'if N > 1:\n        pezzo'), lambda _s: limiti()),
    ('con le memorie, meno di N core si accettano', '3.4', testo(dividi4, 'M = k // N\n', 'M = max(1, k // N)\n'), lambda _s: limiti()),
    ('memorie senza istruzioni non contate', '3.4', testo(dividi4, 'if uso[b] + p > o8.W_MEM:', 'if False:'), lambda _s: limiti()),
    ('memorie senza istruzioni nel core 0', '3.4', testo(dividi4, 'b = min(sorted(con), key=lambda q: uso[q])', 'b = 0'), lambda _s: limiti()),
    ('posti fissi diversi da quelli di O8', '3.4', testo(dividi4, 'o8.PASSO.get(N, 1)', '1'), lambda _s: limiti()),
    ('posti sul toro scelti senza guardare il traffico', '3.4', testo(dividi4, 'pos = o8.posti(traffico, k, NX, NY, con, fissi)', 'pos = o8.posti({}, k, NX, NY, con, fissi)'), lambda _s: limiti()),
    ('memoria di un core con N > 1: la regola di oggi', '3.7', testo(dividi4, 'return o8.W_MEM if N > 1 and W.memorie else parole_per_core(W)', 'return parole_per_core(W)'), lambda _s: limiti()),
    ('memoria di un core con N 1: sempre due URAM', '3.7', testo(dividi4, 'return o8.W_MEM if N > 1 and W.memorie else parole_per_core(W)', 'return o8.W_MEM'), lambda _s: limiti()),
    ("nell'errore il motivo di un seme solo", '3.7', testo(C, 'sta nei limiti: {motivi}', 'sta nei limiti: {motivi[:1]}'), lambda _s: limiti()),
    ('i candidati non scelti si cancellano', '3.7', testo(C, '            del parti\n', "            del parti\n            [os.remove(os.path.join(lav, n)) for n in os.listdir(lav) if n.startswith('cand-') and n not in {r['file'] for r in scelti if r}]\n"), disco_uno),
    ('costanti prima nella rete', '3.6', testo(registri4, 'list(range(up, Rp)) + list(range(Rp + un, R))', 'list(range(Rp + un, R)) + list(range(up, Rp))'), caso_uno),
    ('ingressi nella parte della rete', '3.6', testo(registri4, '    for c, xs in P.ingr.items():\n        fp[c] += xs', '    for c, xs in P.ingr.items():\n        fn[c] += xs'), caso_uno),
    ('riparto: ingressi contati nella rete', '3.6', testo(registri4, 'return {c: (0, 1) for c in lettori}\n', 'return {c: (1, 1) for c in lettori}\n'), riparto_uno),
    ('riparto: costanti contate nella rete', '3.6', testo(registri4, 'return {c: (2, 1) for c in lettori}\n', 'return {c: (1, 1) for c in lettori}\n'), riparto_uno),
    ('riparto: si spostano anche le memorie', '3.6', testo(registri4, 'not in visti and not vs & con_mem and', 'not in visti and'), nei_semi(riparto_uno, 8, 19, 238)),
    ('riparto: in core lontani', '3.6', testo(registri4, 'D.salti(c, d, NX, NY) <= V]', 'True]'), riparto_uno),
    ('al più 3 giri di rimedi invece di 8', '3.6', testo(registri4, 'GIRI = 8\n', 'GIRI = 3\n'), caso_uno),
    ('spostamento di alberi: il riparto cambia la divisione sotto', '3.8', testo(C, 'tab, riparti=False, exchange', 'tab, exchange'), nei_semi(caso_uno, 15, 710, 1165)),
    ('un Rn fuori dai limiti accettato', '3', testo(C, '            if not bene:\n', "            if not bene and not cosa.startswith('Rn'):\n"), lambda _s: limiti()),
    ('si osserva uno stato che non c\'è, senza dirlo', '3.1', testo(morti, '    if sconosciuti:\n', '    osserva = [n for n in osserva if n in di_nome]\n    if False:\n'), lambda _s: limiti()),
    ('ultimo XSEND: preso il primo', '3.7', testo(C, "ultimo = max((z.t for z in P.nodi", "ultimo = min((z.t for z in P.nodi"), caso_uno),
    ('spostamento tenuto anche se non scende', '3.8', testo(C, 'if info[by] >= r[by]:', 'if info[by] > r[by]:'), caso_uno),
    ('il rimedio a anche per chi ha la pipeline piena', '3.6', testo(registri4, 'if solo_rete and copie < Rn and', 'if copie < Rn and'), riparto_uno),
    ('il rimedio a anche per chi ha troppe copie', '3.6', testo(registri4, 'if solo_rete and copie < Rn and', 'if solo_rete and'), riparto_uno),
    ('un core pieno fino all\'ultimo registro si rifiuta', '3.6', testo(registri4, 'up + un + len(k) > R:', 'up + un + len(k) >= R:'), caso_uno),
    ('una FPGA da sola: un ingresso con una parola in meno', '4 P8', testo(documento, 'range(-(-w // 16))', 'range(w // 16)'), caso_uno),
    ('esce un programma con altri parametri', '3.9', testo(C, '    if diversi:\n', '    if False:\n'), lambda _s: limiti()),
    ('esce un programma fatto con altri candidati', '3.9', testo(C, "    if fatti != attesi or", "    if"), lambda _s: limiti()),
    ('istruzioni senza legami, tutte nel primo core', '3.4', testo(dividi4, '        carico[q] += p\n', '        pass\n'), lambda _s: limiti()),
    ('un programma proprio al limite si rifiuta', '3.7', testo(documento, 'if len(x) > P_MAX}', 'if len(x) >= P_MAX}'), lambda _s: limiti()),
    ('una memoria proprio al limite si rifiuta', '3.7', testo(documento, 'if max(uso.values(), default=0) > W_core:', 'if max(uso.values(), default=0) >= W_core:'), lambda _s: limiti()),
    ('valore di serie di --memorie-ogni', '3', testo(C, "'--memorie-ogni', type=int, default=4", "'--memorie-ogni', type=int, default=2"), opzioni),
    ('valore di serie di --F', '3', testo(C, "'--F', type=int, default=8", "'--F', type=int, default=4"), opzioni),
    ('--osserva insieme a --tieni-stato-morto', '3.1', testo(C, 'if x.tieni_stato_morto and x.osserva:', 'if False:'), opzioni),
    ('--anche-un-passo together with --passi 1', '4 P8', testo(C, 'if x.anche_un_passo and x.passi == 1:', 'if False:'), opzioni),
    ('--processi 0 accepted', '3.2', testo(C, '    if x.processi < 1:', '    x.processi = max(1, x.processi)\n    if False:'), opzioni),
    ('a malformed torus is accepted', '3.4', testo(C, "        a.error(f'--toro {x.toro}", "        NX = NY = 3\n        str(f'--toro {x.toro}"), opzioni),
    ('small case: KaHyPar even with no more urgent vertices than cores', '3.4', testo(dividi4, 'if len(vs) <= k or not archi_u:', 'if not archi_u:'), divisione_uno),
    ('KaHyPar does not see all the nets of the urgent work', '3.4', testo(dividi4, 'if len(p) >= 2]', 'if len(p) >= 3]'), divisione_uno),
    ('a core with only a constant output is not declared', '3.9', testo(documento, '    core |= set(Pn.posto_uscita.values())\n', ''), lambda _s: limiti()),
    ('rebalance: an owner counts as two registers', '3.6', testo(registri4, 'padrone: (0, 1)}', 'padrone: (0, 2)}'), riparto_uno),
    ('rebalance: readers are not updated', '3.6', testo(registri4, '                self.lettori[x][arrivo] += 1\n', '                self.lettori[x][arrivo] += 2\n'), riparto_uno),
    ('limite delle caselle tolto', '3.9', testo(fronte, 'if max(len(c) for c in casella) > 0x10000:', 'if False:'), lambda _s: limiti()),
    ('i candidati di una corsa vecchia restano', '3.7', testo(C, "n.startswith(('cand-', 'fpga', 'unito'))", "n.startswith(('fpga', 'unito'))"), disco_uno),
    ('una divisione data di un altro chip si accetta', '3', testo(fronte, '    if d.F != F or d.impronta != DF.impronta(g):\n', '    if False:\n'), lambda _s: limiti()),
    ('lunghezza del programma: quella del core più corto', '3.7', testo(C, "programma=max((len(v)", "programma=min((len(v)"), caso_uno),
    ('nessuna uscita dipende da uno stato, e si va avanti', '3.1', testo(morti, 'if stati and not any(i in vivi for i in stati):', 'if False:'), lambda _s: prova_morti([])),
    ('catene di mux cercate prima di togliere lo stato morto', '3.1', catene_prima, catene),
    ('catene di mux non raccolte', '3.2', testo(fronte, "f, r.info['catene'] = catene_mux.catene_mux(f)", "r.info['catene'] = {'catene': 0, 'mux': 0, 'piu_lunga': 0}"), catene),
    ('parole non bilanciate', '3.2', testo(fronte, 'bilancia.bilancia(legalizza.legalizza(W))[0]', 'legalizza.legalizza(W)'), uguale_uno),
    ('LUT non fuse', '3.2', testo(fronte, 'return LUT.fondi(bilancia.bilancia(legalizza.legalizza(W))[0])[0]', 'return bilancia.bilancia(legalizza.legalizza(W))[0]'), uguale_uno),
    ('memorie senza istruzioni sempre nel primo core con memoria', '3.4', testo(dividi4, 'b = min(sorted(con), key=lambda q: uso[q])', 'b = min(con)'), memory_packing),
    ('posti fissi con N 3: passo 2', '3.4', testo(dividi4, 'o8.PASSO.get(N, 1)', 'o8.PASSO.get(N, 2)'), lambda _s: limiti()),
    ('posti fissi con N 3: passo 0', '3.4', testo(dividi4, 'o8.PASSO.get(N, 1)', 'o8.PASSO.get(N, 0)'), lambda _s: limiti()),
    ('con N 1 le memorie per la strada di N > 1', '3.4', testo(dividi4, 'if N > 1 and W.memorie:\n        pezzo', 'if W.memorie:\n        pezzo'), uguale_uno),
    ('un core del toro resta vuoto', '3.4', testo(dividi4, 'time.time(), NX * NY, D.Grafo(W)', 'time.time(), NX * NY - (NX * NY > 1), D.Grafo(W)'), divisione_uno),
    ('gli arrivi non sono pronti dal ciclo 0', '3.5', arrivi_tardi, uguale_uno),
    ('rimedio a: ritardati i SEND verso tutti i core', '3.6', ritardi_a_tutti, caso_uno),
    ('rimedio b: chi legge una copia non se ne va', '3.6', testo(registri4, '            out.append((frozenset(chi[x]), None))\n', ''), rimedi),
    ('spostamento di alberi: il riparto si fa anche quando non si deve', '3.8', testo(registri4, 'if da_ripartire and riparti:', 'if da_ripartire:'), nei_semi(caso_uno, 15, 710, 1165)),
    ('spostamento di alberi: se non può partire si ferma tutto', '3.8', testo(C, '    except registri4.ErroreParti: ', '    except ZeroDivisionError: '), rimedi),
    ('su disco il controllo non si fa', '3.9', testo(C, 'not o.tieni_parole) for p in vive]', 'not o.tieni_parole) for p in []]'), disco_ferma),
    ('default FPGA partition: random instead of KaHyPar', '3.2', testo(fronte, 'DF.dividi_fpga(g, F, alfa=alfa)\n    if not', "DF.dividi_fpga(g, F, a_caso=__import__('random').Random(4))\n    if not"), uguale_uno),
    ('default FPGA partition: balances something else', '3.2', testo(fronte, 'DF.dividi_fpga(g, F, alfa=alfa)\n    if not', 'DF.dividi_fpga(g, F, alfa=0.0)\n    if not'), uguale_uno),
    ('all FPGAs legalized in a single process', '3.2', testo(fronte, 'if cartella and processi > 1:', 'if False:'), process_counts),
    ('more processes at once than requested', '3.2', testo(PR, 'len(vivi) < quanti', 'len(vivi) <= quanti'), process_counts),
    ('the command line ignores --processi', '3', testo(C, 'if x.divisione else None, x.processi, lambda', 'if x.divisione else None, 1, lambda'), opzioni),
    ('N 1: local search placement with 8 cores', '3.4', testo(dividi4, 'elif math.factorial(k) <= D.', 'elif math.factorial(k) < D.'), divisione_uno),
    ('N 1: still exhaustive placement with 9 cores', '3.4', testo(dividi4, 'elif math.factorial(k) <= D.TUTTE_LE_DISPOSIZIONI:', 'elif k <= 9:'), divisione_uno),
    ('up to 20 rounds of fixes while the message says 8', '3.6', testo(registri4, 'if passo == giri:', 'if passo == 20:'), caso_uno),
    ('up to 7 rounds of fixes while the message says 8', '3.6', testo(registri4, 'if passo == giri:', 'if passo == 7:'), caso_uno),
    ('moved instructions are not counted', '3.6', testo(registri4, "                info['spostate'] += mosse\n", ''), caso_uno),
    ('rounds with fix a only are not counted', '3.6', testo(registri4, '        if da_ripartire and riparti:\n', '        passo -= not da_ripartire\n        if da_ripartire and riparti:\n'), nei_semi(caso_uno, 1851)),
    ('dead state: whatever another state reads is kept', '3.1', testo(morti, "    while pila:\n", "    pila += [a for r in f.regs.values() for a in f.nodi.get(r['next'], (0, 0, ()))[2] if a in f.regs]\n    while pila:\n"), lambda _s: prova_morti([])),
    ('--osserva keeps all the state', '3.1', testo(morti, '[di_nome[n] for n in osserva]', '(list(f.regs) + list(f.mems) if osserva else [])'), lambda _s: prova_morti([])),
    ('the command line ignores --tieni-stato-morto', '3.1', testo(C, 'x.F, o, x.tieni_stato_morto,', 'x.F, o, False,'), opzioni),
    ('slots also for words nobody reads', '3.3', testo(fronte, '                    chieste[rn].add(j)', '                    pass\n                chieste[rn].add(j)'), caso_uno),
    ('a register also for words nobody reads', '3.3', testo(fronte, 'if y in usati or tieni_parole:', 'if True:'), caso_uno),
    ('second step: urgent instructions are not fixed', '3.4', testo(dividi4, 'k, seme, eps, fermi)\n    if any(pezzo[v] != b for v, b in fermi.items()):', 'k, seme, eps)\n    if False:'), divisione_uno),
    ('with F 1 two steps differ from today', '3.4', testo(dividi4, 'return (*D._kahypar(g, k, seme, eps), 0)', 'return (*D._kahypar(g, k, seme + 1, eps), 0)'), uguale_uno),
    ('torus not a multiple of N: fewer cores with memory', '3.4', testo(dividi4, "    tutti += [c for c in range(k) if (c % NX + passo * (c // NX)) % N]", '    pass'), lambda _s: limiti()),
    ('memories without instructions: those already placed do not count', '3.4', testo(dividi4, '        uso[b] += p\n        dove', '        dove'), lambda _s: limiti()),
    ('owners in the network part', '3.6', testo(registri4, '        fp[o].append(x)\n', '        fn[o].append(x)\n'), caso_uno),
    ('copies in the pipeline part', '3.6', testo(registri4, '            fn[c].append(x)\n', '            fp[c].append(x)\n'), caso_uno),
    ('the same seed for all the FPGAs', '3.7', testo(C, '    return scelti\n\n\ndef sposta_una', "    for p in vive:\n        scelti[p] = next((r for r in risultati if r['p'] == p and 'errore' not in r and r['seme'] == scelti[vive[0]]['seme']), scelti[p])\n    return scelti\n\n\ndef sposta_una"), caso_uno),
    ('default of --semi', '3.7', testo(C, 'default=[1, 2, 3]', 'default=[1, 2]'), opzioni),
    ('the command line ignores --sposta', '3.8', testo(C, 'x.Rn, x.tieni_parole, x.sposta', 'x.Rn, x.tieni_parole, False'), opzioni),
    ('the command line ignores --tieni-parole', '3.3', testo(C, 'x.Rn, x.tieni_parole, x.sposta', 'x.Rn, False, x.sposta'), opzioni),
    ('the command line ignores --passi', '3.4', testo(C, 'else (x.passi,)', 'else (2,)'), opzioni),
    ('the command line ignores --anche-un-passo', '4 P8', testo(C, '(2, 1) if x.anche_un_passo', '(2,) if x.anche_un_passo'), opzioni),
    ('the command line ignores --memorie-ogni', '3', testo(C, 'Opzioni(NX, NY, x.memorie_ogni,', 'Opzioni(NX, NY, 4,'), opzioni),
    ('the command line swaps the sides of the torus', '3', testo(C, 'o = Opzioni(NX, NY,', 'o = Opzioni(NY, NX,'), opzioni),
    ('the command line ignores --L', '3', testo(C, 'x.L, x.R, x.Rn, x.tieni_parole', '14, x.R, x.Rn, x.tieni_parole'), opzioni),
    ('the command line ignores --R', '3', testo(C, 'x.L, x.R, x.Rn, x.tieni_parole', 'x.L, 2048, x.Rn, x.tieni_parole'), opzioni),
    ('the command line ignores --Rn', '3', testo(C, 'x.L, x.R, x.Rn, x.tieni_parole', 'x.L, x.R, 256, x.tieni_parole'), opzioni),
    ('the command line ignores --F', '3', testo(C, 'compila_su_disco(x.fnx, x.uscita, x.F,', 'compila_su_disco(x.fnx, x.uscita, 2,'), opzioni),
    ('the FPGA partition is not saved', '3', testo(C, '    if fr.divisione is not None:', '    if False:'), opzioni),
    ('candidates are not written to disk', '3.7', testo(C, "        if 'errore' not in r:\n            with open(os.path.join(cartella, nome), 'wb')", "        if 'errore' not in r and da is not None:\n            with open(os.path.join(cartella, nome), 'wb')"), disco_uno),
    ('ISA version 1 in the document', '3.9', testo(documento, "doc = {'isa': 2,", "doc = {'isa': 1,"), caso_uno),
    ('always Rn 256 in the document', '3.9', testo(documento, "'Rn': Rn, 'L': L, 'W'", "'Rn': 256, 'L': L, 'W'"), caso_uno),
    ('the program is not written', '3.9', testo(C, '        modello_rif.scrivi_file(uscita, doc, prog, ISA.leggi_tabella(), images=True)\n', ''), disco_uno),
    ('programma scritto prima del controllo', '3.9', testo(C, '        ferma_se_sbagliato(doc, F, o, scelti, fatti, errori)\n        detto(', '        modello_rif.scrivi_file(uscita, doc, prog, ISA.leggi_tabella(), images=True)\n        ferma_se_sbagliato(doc, F, o, scelti, fatti, errori)\n        detto('), disco_ferma),
    ('F 1: with two steps the partition differs from today', '3.4', testo(dividi4, '    if not urg:\n', '    eps *= 1.2 if passi == 2 and not urg else 1\n    if not urg:\n'), uguale_uno),
    ('idle memories counted in entries instead of words', '3.4', testo(dividi4, '            sole[m] = p\n', "            sole[m] = d['P']\n"), lambda _s: limiti()),
    ('removed memories are not written in the file', '3.1', testo(C, "        with open(uscita + '.tolti.txt'", "        tolti = [n for n in tolti if n[0] != 'm']\n        with open(uscita + '.tolti.txt'"), disco_uno),
    ('nothing alive: it stops without saying so', '3.1', testo(C, '    except (ErroreCompila4, morti.ErroreMorti, fronte', '    except morti.ErroreMorti:\n        sys.exit(0)\n    except (ErroreCompila4, fronte'), opzioni),
    ('trees moved with other parameters than today', '3.8', testo(C, "SP.sposta(W, r['div'], prova,", "SP.sposta(W, r['div'], prova, S=8, V=1, passi=1,"), uguale_uno),
    *((f'trees moved with {x}', '3.8', testo(C, "SP.sposta(W, r['div'], prova,", f"SP.sposta(W, r['div'], prova, {x},"), moves)
      for x in ('S=64', 'S=127', 'S=256', 'V=3', 'V=5', 'passi=2', 'passi=7', 'passi=9')),
    ('trees moved together with the memories', '3.8', testo(C.SP, 'if vs & con_mem or vs & gia:', 'if vs & gia:'), nei_semi(caso_uno, 142)),
    ('urgent work without connections given to KaHyPar', '3.4', testo(dividi4, 'if len(vs) <= k or not archi_u:', 'if len(vs) <= k:'), lambda _s: limiti()),
    ('another P in the document', '3.9', testo(documento, "'P': P_MAX", "'P': 65535"), caso_uno),
    ('N 1: no second arrangement of the memories', '3.4', testo(dividi4, 'return _repack(W, g, pezzo, k, range(k), room, e)', 'raise'), memory_packing),
    ('N > 1: no second arrangement of the memories', '3.4', testo(dividi4, 'return (*_repack(W, g, pezzo, k, con, o8.W_MEM, e), set(con))', 'raise'), memory_packing),
    ('second arrangement: in all the cores', '3.4', testo(dividi4, 'return (*_repack(W, g, pezzo, k, con, o8.W_MEM, e), set(con))', 'return (*_repack(W, g, pezzo, k, range(k), o8.W_MEM, e), set(con))'), memory_packing),
    ('second arrangement: only the memories move, not their instructions', '3.4', testo(dividi4, '        pezzo[v] = mem[m]\n', '        pass\n'), memory_packing),
    ('second arrangement: the first try only', '3.4', testo(dividi4, 'if not where or steps > limit:', 'if True:'), memory_packing),
    ('second arrangement: the smallest first', '3.4', testo(dividi4, 'order = sorted(words, key=lambda m: (-words[m], m))', 'order = sorted(words, key=lambda m: (words[m], m))'), memory_packing),
    ('is there an arrangement: the emptiest core first', '3.4', testo(dividi4, 'sorted(some.items(), reverse=fullest)', 'sorted(some.items(), reverse=False)'), memory_packing),
    ('is there an arrangement: only the fullest core first', '3.4', testo(dividi4, 'for fullest in (True, False):', 'for fullest in (True,):'), three_ways),
    ('is there an arrangement: only the emptiest core first', '3.4', testo(dividi4, 'for fullest in (True, False):', 'for fullest in (False,):'), three_ways),
    ('is there an arrangement: not one core at a time', '3.4', testo(dividi4, '    where = _core_by_core(words, places, room)\n', '    where = None\n'), three_ways),
    ('is there an arrangement: a core is filled with the first try', '3.4', testo(dividi4, 'if not best[0] or tries > CORE_STEPS:', 'if tries > len(some) + 1:'), three_ways),
    ('is there an arrangement: more tries for each core', '3.4', testo(dividi4, 'CORE_STEPS = 300 ', 'CORE_STEPS = 900 '), three_ways),
    ('second arrangement: one way only', '3.4', testo(dividi4, 'where, stopped = _anywhere(sizes, places, room) ', 'where, stopped = _pack(sizes, places, room) '), memory_packing),
    ('memories in an FPGA: one way only', '3.2', testo(dividi4, 'return _anywhere(sorted(words, reverse=True), range(places), room, limit)[0]', 'return _pack(sorted(words, reverse=True), range(places), room, limit=limit)[0]'), three_ways),
    ('is there room: the biggest memory counted once', '3.2', testo(dividi4, 'places * (room - max(words)):', 'places * room - max(words):'), rooms),
    ('second arrangement: 1,000 changed choices', '3.4', testo(dividi4, '_anywhere(sizes, places, room) ', '_anywhere(sizes, places, room, FEW_STEPS) '), memory_packing),
    ('second arrangement: fewer choices with the emptiest core first', '3.4', testo(dividi4, 'fullest=fullest, limit=limit)', 'fullest=fullest, limit=limit if fullest or limit is not None else PACK_STEPS // 10)'), memory_packing),
    ('memories tied to those of the cycle before', '3.2', testo(fronte, 'if len(few) < len(letture):', 'if False:'), own_memories),
    ('the second partition also when the first has room', '3.2', testo(fronte, 'few = letture if other else separate_reads(f)', 'few = separate_reads(f)'), second_partition),
    ('the second partition starts with all in one FPGA', '3.2', testo(fronte, 'tried.append((h, DF.dividi_fpga(h, F, alfa=alfa)))', 'tried.append((h, DF.dividi_fpga(h, F, fissa={k: 0 for k in d.blocco_pozzo})))'), second_partition),
    ('the second partition only with two FPGAs', '3.2', testo(fronte, 'if len(few) < len(letture):', 'if len(few) < len(letture) and F == 2:'), second_partition),
    ('the second partition anticipates no read', '3.2', testo(fronte, 'ANT.anticipa(f, solo=few)', 'ANT.anticipa(f, solo=())'), second_partition),
    ('second try: only the first two seeds, on the command line', '3.4', testo(C, 'None, level) for s in o.semi', 'None, level) for s in (o.semi[:2] if level else o.semi)'), disk_again),
    ('the second partition not on the command line', '3.2', testo(fronte, 'if len(few) < len(letture):', 'if len(few) < len(letture) and not cartella:'), disk_again),
    ('nothing found: the second partition stays', '3.2', testo(fronte, '                if other:\n                    g, letture = h, some\n', '                g, letture, d = h, some, tried[1][1]\n'), second_partition),
    ('memories tied by a read that nobody uses', '3.2', testo(fronte, 'used & set(ANT.anticipabili(f))', 'set(ANT.anticipabili(f))'), own_memories),
    ('memories tied to those of the cycle before, through another read', '3.2', testo(fronte, '                stack.append(i)\n', ''), own_memories),
    ('a read left out twice', '3.2', testo(fronte, '            if i in good:\n', '            if True:\n'), own_memories),
    ('the search in each FPGA is not short', '3.2', testo(fronte, 'known[key] = fits(words, limit)', 'known[key] = fits(words)'), own_memories),
    ('the second partition cannot be given back', '3.2', testo(fronte, "    divisione.impronta = x['impronta']\n", ''), own_memories),
    ('second try: only the first way to split', '3.4', testo(C, '[r for p in some for passi in o.passi for', '[r for p in some for passi in (o.passi[:1] if level else o.passi) for'), level_memories),
    ('second try: only the first way to split, on the command line', '3.4', testo(C, 'for s in o.semi for passi in o.passi for p in some]', 'for s in o.semi for passi in (o.passi[:1] if level else o.passi) for p in some]'), disk_again),
    ('memories moved between FPGAs: the fourth search spreads the wide ones', '3.2', testo(fronte, 'where = _spread(groups, free, d.F, room, top, stay, wide)', 'where = _spread(groups, free, d.F, room, top, stay, WIDE)'), sure_splits),
    ('memories moved between FPGAs: the wide groups, not the wide memories, are spread', '3.2', testo(fronte, 'max(words) > wide else -1', 'sum(words) > wide else -1'), sure_splits),
    ('second arrangement: the fullest core first', '3.4', testo(dividi4, 'weights, busy, ceiling, False, FEW_STEPS)', 'weights, busy, ceiling, True, FEW_STEPS)'), level_memories),
    ('second arrangement: the instructions do not count', '3.4', testo(dividi4, 'where = _level(sizes, weights, places, room, busy, o8.TOLLERANZA_ISTR * sum(g.pesi) / k) or where', 'pass'), level_memories),
    ('second arrangement: only the first ceiling', '3.4', testo(dividi4, '        ceiling *= HIGHER\n', '        break\n'), level_memories),
    ('second arrangement: the ceiling grows three times at once', '3.4', testo(dividi4, 'HIGHER = 1.1 ', 'HIGHER = 3.0 '), level_memories),
    ('second arrangement: other instructions in the core do not count', '3.4', testo(dividi4, '            busy[b] += g.pesi[v]\n', '            pass\n'), busy_cores),
    ('program too long: no second arrangement', '3.4', testo(C, "FULL = registri4.ErroreParti.__name__, f'{COMPILA.ErroreCompila.__name__}: {documento.TOO_LONG}'", 'FULL = registri4.ErroreParti.__name__'), level_memories),
    ('too many registers: no second arrangement', '3.4', testo(C, "FULL = registri4.ErroreParti.__name__, f'", "FULL = f'"), level_memories),
    ('second try only with N 1', '3.4', testo(C, '        if level and not W.memorie:', '        if level and (o.N > 1 or not W.memorie):'), level_memories),
    ('second try only with one FPGA', '3.4', testo(C, 'fai(left, True) if left else []', 'fai(left, True) if left and len(vive) == 1 else []'), level_memories),
    ('second try also where a seed fits', '3.4', testo(C, 'if all(why) and any(e.startswith(FULL)', "if any((e or '').startswith(FULL)"), second_try),
    ('second try after any refusal', '3.4', testo(C, ' and any(e.startswith(FULL) for e in why)]', ']'), second_try),
    ('second try: only the first seed', '3.4', testo(C, 'for p in some for passi in o.passi for s in o.semi for r in', 'for p in some for passi in o.passi for s in (o.semi[:1] if level else o.semi) for r in'), level_memories),
    ('second try: only the first seed, on the command line', '3.4', testo(C, 'None, level) for s in o.semi', 'None, level) for s in (o.semi[:1] if level else o.semi)'), disk_again),
    ('memories that find no other FPGA: the compiler stops', '3.2', testo(fronte, '            if other:\n                d = DF', '            if not other:\n                raise ErroreFronte("no")\n            if other:\n                d = DF'), split_memories),
    ('second try: not on the command line', '3.4', testo(C, 'for r in compila_una(q, o, seme, passi, tab, level)]', 'for r in compila_una(q, o, seme, passi, tab, False)]'), disk_again),
    ('second arrangement: the first ceiling is the average', '3.4', testo(dividi4, 'busy, o8.TOLLERANZA_ISTR * sum(g.pesi) / k)', 'busy, sum(g.pesi) / k)'), ceilings),
    ('memories not moved between FPGAs, on the command line', '3.2', testo(C, 'processi=processi, detto=detto, fits=o.fits, images=True)', 'processi=processi, detto=detto, images=True)'), disk_again),
    ('memories moved between FPGAs: those of more than 16,384 words not first', '3.2', testo(fronte, '(max(x[0]) <= wide, -sum(x[0]))', '-sum(x[0])'), sure_splits),
    ('memories moved between FPGAs: the biggest memory first, not the biggest group', '3.2', testo(fronte, '(max(x[0]) <= wide, -sum(x[0]))', '-max(x[0])'), sure_splits),
    ('memories moved between FPGAs: only the searches where they stay if they can', '3.2', testo(fronte, '((WIDE, True), (WIDE, False), (math.inf, True), (math.inf, False))', '((WIDE, True), (math.inf, True))'), sure_splits),
    ('memories moved between FPGAs: only the searches where they never stay', '3.2', testo(fronte, '((WIDE, True), (WIDE, False), (math.inf, True), (math.inf, False))', '((WIDE, False), (math.inf, False))'), sure_splits),
    ('memories moved between FPGAs: the second search first', '3.2', testo(fronte, '((WIDE, True), (WIDE, False), (math.inf, True), (math.inf, False))', '((WIDE, False), (WIDE, True), (math.inf, True), (math.inf, False))'), sure_splits),
    ('memories moved between FPGAs: only the searches with the wide ones first', '3.2', testo(fronte, '((WIDE, True), (WIDE, False), (math.inf, True), (math.inf, False))', '((WIDE, True), (WIDE, False))'), sure_splits),
    ('memories moved between FPGAs: only the searches in order of words', '3.2', testo(fronte, '((WIDE, True), (WIDE, False), (math.inf, True), (math.inf, False))', '((math.inf, True), (math.inf, False))'), sure_splits),
    ('memories moved between FPGAs: the second search puts the big ones together', '3.2', testo(fronte, 'sign = 1 if stay or max(words) > wide else -1', 'sign = 1 if stay else -1'), sure_splits),
    ('memories moved between FPGAs: the second search spreads all of them', '3.2', testo(fronte, 'sign = 1 if stay or max(words) > wide else -1', 'sign = 1'), sure_splits),
    ('memories moved between FPGAs: the operations kept level only in the first search', '3.2', testo(fronte, 'while ceiling < top:', 'while ceiling < top and stay:'), sure_splits),
    ('second try: not with a memory without instructions', '3.4', testo(dividi4, "    try:\n        if level:\n            raise ErroreDividi(LEVEL)\n        return _memorie_o8", "    try:\n        if level and not sole:\n            raise ErroreDividi(LEVEL)\n        return _memorie_o8"), level_memories),
    ('memories moved between FPGAs: the operations do not count', '3.2', testo(fronte, 'if load[p] + size <= ceiling and fits(', 'if fits('), split_memories),
    ('memories moved between FPGAs: only the operations of the memories count', '3.2', testo(fronte, 'steps = [], [choices(0)], 0\n    while len', 'steps = [], [choices(0)], 0\n    load = [0] * F\n    while len'), split_memories),
    ('memories moved between FPGAs: the first ceiling is the average', '3.2', testo(fronte, 'max(HIGHER * top / d.F,', 'max(top / d.F,'), ceilings),
    ('memories moved between FPGAs: the ceiling grows three times at once', '3.2', testo(fronte, '        ceiling *= HIGHER\n', '        ceiling *= 3\n'), split_memories),
    ('memories moved without those that they write', '3.2', testo(fronte, "[v for w in x['scritture'] for v in w]) for i, x in g.mems", "[]) for i, x in g.mems"), split_memories),
    ('no second arrangement with more FPGAs, N > 1', '3.4', testo(dividi4, "        return _memorie_o8(g, pezzo, k, M, gruppi, sole)\n    except ErroreDividi as e:\n", "        return _memorie_o8(g, pezzo, k, M, gruppi, sole)\n    except ErroreDividi as e:\n        if any(x['nome'].startswith('x:') for x in W.ingressi.values()):\n            raise\n"), split_memories),
    ('memories not moved between FPGAs', '3.2', testo(fronte, '            if other:\n                d = DF', '            if False:\n                d = DF'), split_memories),
    ('memories moved without what reads them', '3.2', testo(fronte, 'for (_w, keys, _n, _h), p in zip(groups, where) for key in keys', 'for (_w, keys, _n, _h), p in zip(groups, where) for key in keys[:1]'), split_memories),
    ('memories moved between FPGAs: none stays where it was', '3.2', testo(fronte, '(stay and p != home, sign', '(sign'), split_memories),
    ('memories moved between FPGAs: to the one with most words', '3.2', testo(fronte, 'sign * sum(there[p]), p)', '-sum(there[p]), p)'), split_memories),
    ('memories moved between FPGAs: the first try only', '3.2', testo(fronte, 'if not where or steps > SPLIT_STEPS:', 'if True:'), split_memories),
    ('memories moved between FPGAs: more changed choices', '3.2', testo(fronte, 'SPLIT_STEPS = 1000 ', 'SPLIT_STEPS = 3000 '), split_memories),
    ('memories moved also in a split given by hand', '3.2', testo(fronte, 'if not divisione:', 'if True:'), split_memories),
    ('second arrangement: ten times the steps', '3.4', testo(dividi4, 'PACK_STEPS = 100000', 'PACK_STEPS = 1000000'), memory_packing),
    ('second arrangement: it gives up without saying so', '3.4', testo(dividi4, 'return None, bool(where)', 'return None, False'), memory_packing),
    ('trees moved on two FPGAs at most', '3.8', testo(C, '        if p in provate:', '        if p in provate or len(provate) == 2:'), nei_semi(caso_uno, 1217)),
    ('on disk with more processes the errors of an FPGA are lost', '3.9', testo(C, 'if e:\n                    errori[p]', 'if e and processi == 1:\n                    errori[p]'), disco_ferma),
    ('a malformed document is written', '3.9', testo(C, '        modello_rif.scrivi_file(uscita, doc, prog, ISA.leggi_tabella(), images=True)\n',
     "        with __import__('unittest.mock').mock.patch.object(modello_rif, 'Programma'):\n            modello_rif.scrivi_file(uscita, doc, prog, ISA.leggi_tabella(), images=True)\n"), malformed_document),
    ('from the second round on, a network full of copies is delayed', '3.6', testo(registri4, 'if solo_rete and copie < Rn and', 'if solo_rete and (copie < Rn or passo > 1) and'), riparto_uno),
]


QUANTI = {divisione_uno: 12, disco_uno: 40, disco_ferma: 25}                    # circuiti per ogni pezzo di 100 semi; le prove senza seme una volta


def without_fault(a):
    """-> why the test of a fault fails when there is no fault: then it would catch anything."""
    try:
        c = a[0](0)
    except Exception as e:                                    # noqa: B902
        return f'{type(e).__name__}: {e}'
    return [k for k in c if k != 'SBAGLIATO'][:5] if c['SBAGLIATO'] or c['semi uguali'] else None


def has_seeds(fault):
    """does its test change with the seed? If not, one run says it all."""
    return len(fault) < 4 or fault[3] in (caso_uno, riparto_uno, uguale_uno) or fault[3] in QUANTI


def guasto_uno(a):
    """un guasto su molti circuiti: -> (nome, contatori)."""
    i, semi = a
    nome, regola, metti, *prova = GUASTI[i]
    conta = collections.Counter()
    togli = metti()
    try:
        if prova:                                             # una regola di scelta: il programma resta giusto, la guarda una prova apposta
            for s in semi if prova[0] in (caso_uno, riparto_uno, uguale_uno) else list(semi)[:QUANTI.get(prova[0], 0)] or [0]:
                try:
                    c = prova[0](s)
                except Exception as e:                        # senza guasto la prova finisce: qui il compilatore si è fermato
                    c = {'SBAGLIATO': 1, 'semi uguali': 0}
                    conta[f'si ferma ({type(e).__name__})'] += 1
                conta['presi'] += bool(c['SBAGLIATO'] or c['semi uguali'])
                conta['prove'] += 1
            return f'{regola} {nome}', conta
        for s in semi:
            f, F, o, kw = caso(s)
            try:
                doc, prog, info = C.compila(f, F, o, ferma=False, **kw)
            except (morti.ErroreMorti, C.ErroreCompila4) as e:
                if isinstance(e, C.ErroreCompila4) and not motivo(e):
                    conta['si ferma (ErroreCompila4)'] += 1
                    conta['presi'] += 1
                else:
                    conta['rifiutati'] += 1
                continue
            except Exception as e:                            # il compilatore si ferma da solo: non esce un programma
                conta[f'si ferma ({type(e).__name__})'] += 1
                conta['presi'] += 1
                continue
            try:
                diverso = esegui(info['f'], doc, prog, 20, s)
            except (modello_rif.ErroreModello, KeyError) as e:
                diverso = str(e)
            conta['programmi'] += 1
            if info['errori']:
                conta['presi dal controllo a parte'] += 1
                conta['presi'] += 1
                conta['eseguiti e diversi'] += bool(diverso)
            elif diverso:
                conta['SFUGGITI al controllo a parte'] += 1
                conta[f'seme {s}: {diverso[:120]}'] += 1
    finally:
        togli()
    return f'{regola} {nome}', conta


def _a_pezzi(a):
    fun, semi = a
    tot = collections.Counter()
    for s in semi:
        tot += fun(s)
    return tot


def gira(quanti_insieme, fun, da, quanti, titolo):
    t0 = time.time()
    tot = collections.Counter()
    for _x, c in PR.in_processi(_a_pezzi, [(fun, range(s, min(s + 25, da + quanti))) for s in range(da, da + quanti, 25)], quanti_insieme):
        tot += c
    print(f'{titolo}: {time.time() - t0:.0f} s')
    for k, v in sorted(tot.items(), key=lambda kv: (kv[0].startswith('seme'), kv[0])):
        print(f'   {v:6d}  {k}')
    sys.stdout.flush()
    return tot


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('quale', nargs='?', default='tutte', choices=['caso', 'uguale', 'room', 'mano', 'morti', 'divisione', 'riparto', 'disco', 'comando', 'golden', 'guasti', 'tutte'])
    a.add_argument('--quanti', type=int, default=2000)
    a.add_argument('--da', type=int, default=0)
    a.add_argument('--processi', type=int, default=4)
    a.add_argument('--chip', nargs='*', default=[])
    x = a.parse_args()
    vuole = lambda n: x.quale in (n, 'tutte')
    male = []
    tempi.libreria()                                          # costruite una volta sola, prima dei processi
    veloce.libreria()
    if vuole('mano'):
        c = a_mano()
        print('P2, caso a mano:', dict(+c))
        male += ['mano'] * bool(c['SBAGLIATO'])
        c = first_contents()
        print('P2, first contents of the memories:', dict(+c))
        male += ['first contents'] * bool(c['SBAGLIATO'])
        c = big_memories()
        print('P2, memories bigger than a core:', dict(+c))
        male += ['big memories'] * bool(c['SBAGLIATO'])
        c = killed_process()
        print('P2, killed process:', dict(+c))
        male += ['killed process'] * bool(c['SBAGLIATO'])
        c = process_counts()
        print('P2, processes:', dict(+c))
        male += ['processes'] * bool(c['SBAGLIATO'])
        c = rimedi()
        print('P2, chip che stanno solo con un rimedio:', dict(+c))
        male += ['rimedi'] * bool(c['SBAGLIATO'])
        c = catene()
        print('P1 e P2, catene di mux:', dict(+c))
        male += ['catene'] * bool(c['SBAGLIATO'])
        c = moves()
        print('P1, trees moved on bigger chips:', dict(+c))
        male += ['moves'] * bool(c['SBAGLIATO'])
        c = library_from_nothing()
        print('P2, C++ library:', dict(+c))
        male += ['library'] * bool(c['SBAGLIATO'])
        c = old_files()
        print('P2, files of an earlier run:', dict(+c))
        male += ['old files'] * bool(c['SBAGLIATO'])
        c = malformed_document()
        print('P2, malformed document:', dict(+c))
        male += ['malformed document'] * bool(c['SBAGLIATO'])
        c = memory_packing()
        print('P2, memories that are hard to place:', dict(+c))
        male += ['memory packing'] * bool(c['SBAGLIATO'])
        c = level_memories()
        print('P2, instructions of the memories kept level:', dict(+c))
        male += ['level memories'] * bool(c['SBAGLIATO'])
        c = together()
        print('P2, what moves together with a memory:', dict(+c))
        male += ['together'] * bool(c['SBAGLIATO'])
        c = rooms()
        print('P2, room for the memories, against every arrangement:', dict(+c))
        male += ['rooms'] * bool(c['SBAGLIATO'])
        c = second_partition()
        print('P2, the second partition:', dict(+c))
        male += ['second partition'] * bool(c['SBAGLIATO'])
        c = sum(map(certain_chip, range(60)), collections.Counter())
        print('P2, chips where room is certain:', dict(+c))
        male += ['certain chip'] * bool(c['SBAGLIATO'])
        c = own_memories()
        print('P2, memories tied as in the chip:', dict(+c))
        male += ['own memories'] * bool(c['SBAGLIATO'])
        c = three_ways()
        print('P2, three ways to look for room:', dict(+c))
        male += ['three ways'] * bool(c['SBAGLIATO'])
        c = certain_room()
        print('P2, where room is certain:', dict(+c))
        male += ['certain room'] * bool(c['SBAGLIATO'])
        c = ceilings()
        print('P2, ceilings:', dict(+c))
        male += ['ceilings'] * bool(c['SBAGLIATO'])
        c = sure_splits()
        print('P2, groups of memories that have room in the FPGAs:', dict(+c))
        male += ['sure splits'] * bool(c['SBAGLIATO'])
        c = second_try()
        print('P2, who gets the second try:', dict(+c))
        male += ['second try'] * bool(c['SBAGLIATO'])
        c = busy_cores()
        print('P2, instructions already in the cores:', dict(+c))
        male += ['busy cores'] * bool(c['SBAGLIATO'])
        c = split_memories()
        print('P2, memories moved between FPGAs:', dict(+c))
        male += ['split memories'] * bool(c['SBAGLIATO'])
        c = limiti()
        print('P2, ai limiti del core:', dict(+c))
        male += ['limiti'] * bool(c['SBAGLIATO'])
    if vuole('divisione'):
        c = gira(x.processi, divisione_uno, x.da, 100, 'P2, divisione in due passi: lavoro urgente e semi')
        male += ['divisione'] * bool(c['SBAGLIATO'] or not c['un passo solo: urgenti non in parti uguali'] or c['semi uguali'])
    if vuole('morti'):
        c = prova_morti(x.chip)
        print('P4, stato morto:', dict(+c))
        male += ['morti'] * bool(c['SBAGLIATO'] or not c['tolgono qualcosa'] or not c['rifiutati'])
    if vuole('uguale'):
        c = gira(x.processi, uguale_uno, x.da, max(300, x.quanti // 4), 'P1, opzioni spente contro il compilatore della fase 2')
        male += ['uguale'] * bool(c['SBAGLIATO'] or not c['uguali con F = 1'] or not c['uguali con F > 1, default partition'] or not c['same, with trees moved'])
    if vuole('caso'):
        c = gira(x.processi, caso_uno, x.da, x.quanti, 'P2, circuiti a caso contro l\'interprete')
        servono = ['rimedio a, SEND ritardati', 'rimedio a, senza non sta', 'rimedio b, istruzioni spostate', 'parole non lette tolte', 'alberi spostati',
                   'due passi con lavoro urgente', 'scelta decisa dall\'ultimo XSEND']
        male += ['caso'] * bool(c['SBAGLIATO'] or (x.quanti >= 2000 and (c['eseguiti'] < 1000 or not all(c[k] for k in servono))))
    if vuole('riparto'):
        c = gira(x.processi, riparto_uno, x.da, x.quanti // 4, 'P2, rimedio b: due tetti in ogni core')
        male += ['riparto'] * bool(c['SBAGLIATO'] or not c['riparti con istruzioni spostate'])
    if vuole('room'):
        c = gira(x.processi, room_uno, x.da, max(100, x.quanti // 10), 'P2, chips made to have room for their memories')
        male += ['room'] * bool(c['SBAGLIATO'])
        c = gira(x.processi, split_uno, x.da, x.quanti, 'P2, groups of memories that have room in the FPGAs')
        male += ['room'] * bool(c['SBAGLIATO'])
        c = gira(x.processi, mix_uno, x.da, max(100, x.quanti // 4), 'P2, the same mix of memories in every core')
        male += ['room'] * bool(c['SBAGLIATO'])
    if vuole('disco'):
        c = gira(x.processi, disco_uno, x.da, max(100, x.quanti // 10), 'P2, la strada della riga di comando contro quella in memoria')
        male += ['disco'] * bool(c['SBAGLIATO'] or not c['stesso programma, con alberi spostati'] or not c['stesso rifiuto'] or
                               not c['removed memories, written in the file'])
        c = disk_again()
        print('P2, memories moved and second try, on the command line too:', dict(+c))
        male += ['disk_again'] * bool(c['SBAGLIATO'])
        c = gira(x.processi, disco_ferma, x.da, max(100, x.quanti // 10), 'P2, programmi guasti: si fermano tutte e due le strade, con gli stessi errori')
        male += ['disco_ferma'] * bool(c['SBAGLIATO'] or sum(k.startswith('fermati') for k in c) < 4)
    if vuole('comando'):
        c = opzioni()
        print('P2, opzioni della riga di comando:', dict(+c))
        male += ['opzioni'] * bool(c['SBAGLIATO'])
        c = riga_di_comando()
        print('P2, riga di comando vera:', dict(+c))
        male += ['comando'] * bool(c['SBAGLIATO'])
    if vuole('golden'):
        import golden                                         # it uses this file
        t0, c = time.time(), golden.check_all(x.processi)
        print(f'fixed fingerprints of what comes out: {time.time() - t0:.0f} s', dict(+c))
        male += ['golden'] * bool(c['SBAGLIATO'])
    if vuole('guasti'):
        t0, tot = time.time(), {}
        tests = list({fault[3]: fault[0] for fault in GUASTI if len(fault) > 3}.items())
        for (_f, name), bad in PR.in_processi(without_fault, tests, x.processi):
            if bad:
                print(f'   the test of this fault fails without any fault: {name}: {bad}')
                male += ['a test fails without any fault']
        lavori = [(i, range(q, q + 100)) for i, fault in enumerate(GUASTI) for q in range(x.da, x.da + (300 if has_seeds(fault) else 100), 100)]
        for _l, (nome, c) in PR.in_processi(guasto_uno, lavori, x.processi, lambda a: GUASTI[a[0]][0]):
            tot.setdefault(nome, collections.Counter()).update(c)
        print(f'P6, guasti: {time.time() - t0:.0f} s')
        for nome, c in sorted(tot.items()):
            preso = c['presi'] and not c['SFUGGITI al controllo a parte']
            print(f'   {"preso    " if preso else "SFUGGITO "} {nome}: {dict(c)}')
            male += [nome] * (not preso)
    print('TUTTO BENE' if not male else f'NON PASSA: {male}')
    sys.exit(bool(male))


if __name__ == '__main__':
    main()
