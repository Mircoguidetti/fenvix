"""Prove automatiche P1, P2, P4 e P6 del piano (circuiti piccoli). P3, P7 e P8 usano compila4.py ed esegui.py.

Uso: python prove.py [caso | uguale | mano | morti | divisione | riparto | disco | comando | guasti | tutte] [--quanti N] [--da SEME] [--processi 4] [--chip FILE.fnx ...]
Esce con 1 se una prova non passa.
"""
import argparse
import collections
import contextlib
import io
import json
import os
import pickle
import random
import signal
import subprocess
import sys
import tempfile
import time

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
import calendario as CAL  # noqa: E402
from test_anticipa import circuito  # noqa: E402
import compila4 as C  # noqa: E402
import controlla4  # noqa: E402
import dividi4  # noqa: E402
import documento  # noqa: E402
import fronte  # noqa: E402
import morti  # noqa: E402
import processi as PR  # noqa: E402
import registri as RG  # noqa: E402
import registri4  # noqa: E402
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

    def guarda(*a, **q):
        non_stavano.clear()
        r = sistema(*a, **q)
        conta['core con costanti anche nella rete'] += sum(v[0] + v[2] > o.R - o.Rn for v in r[0].parti.values())
        for male in guarda_registri(r[0], r[2], o.R, o.Rn):
            conta['SBAGLIATO'] += 1
            conta[f'seme {s}: registri, {male}'] += 1
        return r

    def fuori(P, W, R, Rn):                                   # un core sta se e solo se sta nei tre limiti, anche pieno fino all'ultimo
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
    registri4.sistema, registri4.scegli, tempi.tempi = guarda, fuori, ritardi
    try:
        doc, prog, info = C.compila(f, F, o, **kw)
    except morti.ErroreMorti:
        return collections.Counter({'rifiutato: nessuno stato arriva a un\'uscita': 1})
    except C.ErroreCompila4 as e:
        if not motivo(e):
            return collections.Counter({'SBAGLIATO': 1, f'seme {s}: {str(e)[:200]}': 1})
        return collections.Counter({motivo(e): 1})
    finally:
        registri4.sistema, registri4.scegli, tempi.tempi = sistema, scegli, tempi_
    e = esegui(f, doc, prog, 20, s, python=s % 4 == 0, tolti=info['tolti'])
    if not e and F > 1 and s % 4 == 1:                        # come P8: ogni FPGA da sola contro il suo pezzo, con le parole che arrivano a caso
        for x in filter(None, info['parti']):
            e = e or esegui(info['fronte'].pezzi[x['p']], *documento.da_sola(x, info['fronte'].stati), 10, s)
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
    """P1: con le opzioni spente le stesse istruzioni agli stessi cicli del compilatore della fase 2."""
    r = random.Random(s)
    f = circuito(r)
    F, L = r.choice([1, 1, 2, 3, 4]), r.choice([3, 14])
    k, NX, NY = r.choice([(1, 1, 1), (2, 2, 1), (4, 2, 2), (6, 3, 2), (9, 3, 3), (12, 4, 3)])
    div = lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(s))
    o = C.Opzioni(NX, NY, 1, (1,), (1,), L, tieni_parole=True)
    d1, p1, _i = CF.compila_fpga(f, F, k=k, L=L, divisione=div if F > 1 else None, sposta=False, tab=TAB)
    d2, p2, info = C.compila(f, F, o, True, divisione=div if F > 1 else None)
    if any(x and x['giri'] for x in info['scelti']):
        return collections.Counter({'con un rimedio, non confrontati': 1})
    if d1['vcpl'] != d2['vcpl'] or sequenza(p1) != sequenza(p2):
        return collections.Counter({'SBAGLIATO': 1, f'seme {s}: diverso dalla fase 2 (F {F}, k {k}, L {L})': 1})
    return collections.Counter({'uguali': 1, f'uguali con {"F = 1" if F == 1 else "F > 1"}': 1})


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
    div = {(p, seme): dividi4.dividi(W, q.esporta, NX, NY, 1, seme, p) for p in (1, 2) for seme in (1, 2)}
    tot = sum(1 for k, u in urgente.items() if u and W.istr[k]['nome'] != 'SET')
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
    conta['due passi: urgenti in parti uguali'] += 1
    if div[2, 1].core == div[2, 2].core:
        conta['semi uguali'] += 1
    else:
        conta['semi diversi, divisioni diverse'] += 1
    return conta


def chip_memorie(quante, profondita, lette=None):
    """`quante` memorie da 16 bit; solo le prime `lette` (di serie tutte) hanno istruzioni, le altre non le legge e non le scrive nessuno."""
    f = fnx.Fnx()
    f.nome, f.clock = 'memorie', 'clk'
    i = f.registro('i', 15, 0)
    mem = [f.memoria(f'm{j}', 16, profondita, f'm{j}') for j in range(quante)][:lette]
    v = f.op('const', 16, [], [1])
    for m in mem:
        v = f.op('add', 16, [v, f.op('memr', 16, [m, i])])
    f.prossimo(i, f.op('extract', 15, [f.op('add', 16, [v, f.op('concat', 16, [f.op('const', 1, [], [0]), i])])], [0]))
    for m in mem:
        f.scrivi(m, f.op('extract', 1, [i], [0]), i, v)
    f.uscita('o', i)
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
            ('N 3, che non è una potenza di 2', chip_memorie(4, 100), 6, 3, 32768)):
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
                 ('Rn', 0), ('Rn', 3), ('Rn', 2048), ('F', 0), ('F', 9), ('osserva', ['non_c_è'])):
        with tempfile.TemporaryDirectory() as d:
            try:
                o = C.Opzioni(**{**buoni, **({k: v} if k in buoni else {})})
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
        in_piu -= {(x, c, 0) for c, xs in Q.ingr.items() for x in xs} | {(x, c, 2) for c, xs in Q.cost.items() for x in xs}
        return contati ^ nodi | in_piu

    calendari, sistema, scegli = [0], registri4.sistema, registri4.scegli      # quanti ne ha visti `sistema` fin qui

    def daccapo(*a, **q):
        calendari[0] = 0
        return sistema(*a, **q)

    def conta_calendari(*a):
        calendari[0] += 1
        return scegli(*a)

    def riparti(W, g, P, div, male, R, Rn):
        visti, classe = [], registri4._Conti
        if calendari[0] == 1:                                 # al primo giro va al rimedio (b) chi non sta, tranne chi ha solo troppi arrivi
            attesi = set()
            for c, (a, b, k) in P.parti.items():
                arrivi = P.picco[c][1]
                sta = a <= R - Rn and b <= Rn and a + b + k <= R
                basta_ritardare = b - arrivi < Rn and a + min(b, Rn) + k <= R and a <= R - Rn
                if not sta and not basta_ritardare:
                    attesi.add(c)
            conta['chi va al rimedio b, controllato'] += 1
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
            conta[f'seme {s}: {len(x)} posti contati diversi da quelli veri, per esempio {sorted(x)[:3]}'] += 1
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
                            C.compila_su_disco(None, os.path.join(d, 'x'), F, o, detto=lambda *_: None, f=f, **kw)
                        e = 'nessun errore'
                    except C.ErroreCompila4 as x:
                        e = str(x)
                    scritti = [n for n in os.listdir(d) if '.fnxp.' in n]
                if scritti:
                    conta['SBAGLIATO'] += 1
                    conta[f'seme {s}, {nome}: il programma guasto è rimasto scritto, {scritti}'] += 1
                if e != attesi:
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
        u, chip = os.path.join(d, 'x'), os.path.join(d, 'chip.fnx')
        f = circuito_grande(random.Random(1))
        morti_ = [f.registro(n, 16, 0) for n in ('guardato', 'morto', 'morto2')]
        for x in morti_:
            f.prossimo(x, f.op('add', 16, [x, x]))
        with open(chip, 'w', encoding='utf-8') as h:
            h.write(f.testo())

        def corri(*a):
            """-> (errore o None, rapporto, stato tolto)."""
            prima = sys.argv
            sys.argv = ['compila4.py', chip, '--uscita', u, *map(str, a)]
            try:
                with contextlib.redirect_stdout(io.StringIO()):
                    C.main()
            except SystemExit as e:
                return str(e), None, None
            finally:
                sys.argv = prima
            with open(u + '.rapporto.json', encoding='utf-8') as h, open(u + '.tolti.txt', encoding='utf-8') as t:
                return None, json.load(h), t.read().split()

        def letta():
            with open(u + '.lavoro/divisione.json', encoding='utf-8') as h:
                return json.load(h)
        e, r, tolti = corri('--F', 2, '--toro', '3x2', '--memorie-ogni', 5, '--semi', 2, 4, '--anche-un-passo', '--sposta', '--osserva', 'guardato',
                            '--L', 9, '--R', 1024, '--Rn', 128)
        guarda(not e and r['opzioni'] == {'NX': 3, 'NY': 2, 'N': 5, 'semi': [2, 4], 'passi': [2, 1], 'L': 9, 'R': 1024, 'Rn': 128,
                                          'tieni_parole': False, 'sposta': True}, f'opzioni: {e} {r and r["opzioni"]}')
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
        e, r, tolti = corri('--F', 1, '--toro', '3x2', '--tieni-stato-morto')
        guarda(not e and tolti == [] and r['F'] == 1, f'--tieni-stato-morto: {e} {tolti}')
        guarda(r and r['opzioni'] == {'NX': 3, 'NY': 2, 'N': 4, 'semi': [1, 2, 3], 'passi': [2], 'L': 14, 'R': 2048, 'Rn': 256, 'tieni_parole': False,
                                      'sposta': False}, f'valori di serie: {r and r["opzioni"]}')
        e, r, _t = corri('--toro', '3x2')
        guarda(not e and r['F'] == 8, f'valore di serie di --F: {e} {r and r["F"]}')
        with contextlib.redirect_stderr(io.StringIO()):
            e, _r, _t = corri('--F', 1, '--toro', '3x2', '--tieni-stato-morto', '--osserva', 'guardato')
        guarda(e, '--osserva insieme a --tieni-stato-morto accettato')
        with open(chip, 'w', encoding='utf-8') as h:                                       # si ferma già la legalizzazione della fase 2
            h.write(chip_memorie(1, 40000).testo())
        e, _r, _t = corri('--F', 1, '--toro', '2x1', '--memorie-ogni', 2)
        guarda(e and e.startswith('NON COMPILATO') and 'memoria m0: 40000 × 1 parole, più di 32.768' in e, f'memoria troppo grande: {e}')
    return conta


def disco_uno(s):
    """la strada della riga di comando (`compila_su_disco`) dà lo stesso programma, le stesse scelte o lo stesso rifiuto di `compila`; il
    file scritto si rilegge ed è uguale all'interprete; dopo un rifiuto non resta un programma vecchio."""
    f, F, o, kw = caso(s)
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
        with open(u + '.fnxp.json', 'w', encoding='utf-8') as h:       # un programma di prima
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
            if os.path.exists(u + '.fnxp.json'):
                male('dopo un rifiuto resta il programma di prima')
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
            if b[2]['vcpl_prima_dello_spostamento'] != max(x['vcpl'] for x in a[2]['prima_di_spostare'] if x):
                male('VCPL prima dello spostamento diverso')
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
        with C.togli_vecchi(u):
            r = corri('--F', '2', '--toro', '3x2', '--semi', '1')
            guarda(r.returncode != 0 and 'sta scrivendo' in r.stderr, f'nome occupato: {r.stderr[-300:]}')
        p = subprocess.Popen(riga('--F', '2', '--toro', '4x4', '--semi', *map(str, range(1, 200))), stdout=subprocess.PIPE, text=True)
        for x in p.stdout:                                    # il primo candidato è scritto: i prossimi sono in corso
            if 'seme' in x:
                break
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

        def nodi(W, div, L, esporta):
            P = vero(W, div, L, esporta)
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
    ('scelto il candidato più lungo', '3.7', testo(C, 'scelti[p] = min(buoni, key=ordine)', 'scelti[p] = max(buoni, key=ordine)'), caso_uno),
    ('a parità vince l\'ultimo XSEND più tardi', '3.7', testo(C, "return r['vcpl'], r['ultimo_xsend'],", "return r['vcpl'], -r['ultimo_xsend'],"), caso_uno),
    ('limite del programma tolto', '3.7', testo(documento, 'if len(x) > P_MAX}', 'if False}'), lambda _s: limiti()),
    ('limite della memoria tolto', '3.7', testo(dividi4, 'mem = D._memorie(W, g, pezzo, k, parole_per_core(W))', 'mem = D._memorie(W, g, pezzo, k, 1 << 20)'), lambda _s: limiti()),
    ('spostata la FPGA più svelta', '3.8', testo(C, "p = max(vive, key=lambda p: (scelti[p]['vcpl'], -p))", "p = min(vive, key=lambda p: (scelti[p]['vcpl'], -p))"), caso_uno),
    ('spostamento tenuto anche se peggiora', '3.8', testo(C, "    if info['vcpl'] >= r['vcpl']:\n        return None\n", "    info['vcpl'] += 1\n"), caso_uno),
    ('riparto: un tetto solo', '3.6', testo(registri4, 'return max(0, a - self.tetti[0]) + max(0, b - self.tetti[1]) + max(0, a + b + k - self.tetti[2])', 'return max(0, a + b + k - self.tetti[2])'), riparto_uno),
    ('riparto: il core d\'arrivo non si guarda', '3.6', testo(registri4, 'for a, v in delta.items() if a != c):', 'for a, v in delta.items() if a not in (c, d)):'), riparto_uno),
    ('riparto: le copie di una parola spostata non si contano', '3.6', testo(registri4, 'o2 = arrivo if self.next_di[x] in scritti else o', 'o2 = o'), riparto_uno),
    ('gli errori del controllo non fermano', '3.9', testo(C, "        raise ErroreCompila4(f'controllo del programma finito: {errori}')", '        pass'), disco_ferma),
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
    ('su disco solo il primo seme', '3.7', testo(C, 'for s in o.semi for passi in o.passi for p in vive]', 'for s in o.semi[:1] for passi in o.passi for p in vive]'), disco_uno),
    ('su disco lo spostamento non si tiene', '3.8', testo(C, '            sposta_finche_scende(scelti, vive, fai)\n', '            sposta_finche_scende(list(scelti), vive, fai)\n'), disco_uno),
    ('il programma vecchio resta', '3.9', testo(C, '            os.remove(n)\n', '            pass\n'), disco_uno),
    ('il chip si compila con lo stato morto, ma si dice tolto', '3.1', testo(C, 'f, tolti = morti.togli(f, osserva)\n    fr =', '_f, tolti = morti.togli(f, osserva)\n    fr ='), caso_uno),
    ('i nomi tolti non sono tutti scritti', '3.1', testo(C, "for n in tolti))", "for n in tolti[:1]))"), opzioni),
    ('divisione accettata per un altro numero di FPGA', '3', testo(fronte, "if x['F'] != F:", 'if False:'), opzioni),
    ('un ingresso con il nome di una copia fra FPGA è accettato', '3.2', testo(fronte, '    if nomi_x:\n', '    if False:\n'), lambda _s: limiti()),
    ('restano anche le letture anticipate che non servono', '3.2', testo(fronte, 'g, letture = ANT.anticipa(f, solo=tagliate)', 'pass'), caso_uno),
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
    ('i candidati non scelti si cancellano', '3.7', testo(C, '        del parti\n', "        del parti\n        [os.remove(os.path.join(lav, n)) for n in os.listdir(lav) if n.startswith('cand-') and n not in {r['file'] for r in scelti if r}]\n"), disco_uno),
    ('costanti prima nella rete', '3.6', testo(registri4, 'list(range(up, Rp)) + list(range(Rp + un, R))', 'list(range(Rp + un, R)) + list(range(up, Rp))'), caso_uno),
    ('ingressi nella parte della rete', '3.6', testo(registri4, '    for c, xs in P.ingr.items():\n        fp[c] += xs', '    for c, xs in P.ingr.items():\n        fn[c] += xs'), caso_uno),
    ('riparto: ingressi contati nella rete', '3.6', testo(registri4, 'return {c: (0, 1) for c in lettori}\n', 'return {c: (1, 1) for c in lettori}\n'), riparto_uno),
    ('riparto: costanti contate nella rete', '3.6', testo(registri4, 'return {c: (2, 1) for c in lettori}\n', 'return {c: (1, 1) for c in lettori}\n'), riparto_uno),
    ('riparto: si spostano anche le memorie', '3.6', testo(registri4, 'not in visti and not vs & con_mem and', 'not in visti and'), nei_semi(riparto_uno, 8, 19, 238)),
    ('riparto: in core lontani', '3.6', testo(registri4, 'D.salti(c, d, NX, NY) <= V]', 'True]'), riparto_uno),
    ('al più 3 giri di rimedi invece di 8', '3.6', testo(registri4, 'GIRI = 8\n', 'GIRI = 3\n'), caso_uno),
    ('spostamento di alberi: il riparto cambia la divisione sotto', '3.8', testo(C, 'tab, riparti=False)', 'tab, riparti=True)'), nei_semi(caso_uno, 15, 710, 1165)),
    ('un Rn fuori dai limiti accettato', '3', testo(C, '            if not bene:\n', "            if not bene and not cosa.startswith('Rn'):\n"), lambda _s: limiti()),
    ('si osserva uno stato che non c\'è, senza dirlo', '3.1', testo(morti, '    if sconosciuti:\n', '    osserva = [n for n in osserva if n in di_nome]\n    if False:\n'), lambda _s: limiti()),
    ('ultimo XSEND: preso il primo', '3.7', testo(C, "ultimo = max((z.t for z in P.nodi", "ultimo = min((z.t for z in P.nodi"), caso_uno),
    ('spostamento tenuto anche se non scende', '3.8', testo(C, "if info['vcpl'] >= r['vcpl']:", "if info['vcpl'] > r['vcpl']:"), caso_uno),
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
    ('limite delle caselle tolto', '3.9', testo(fronte, 'if max(len(c) for c in casella) > 0x10000:', 'if False:'), lambda _s: limiti()),
    ('i candidati di una corsa vecchia restano', '3.7', testo(C, "n.startswith(('cand-', 'fpga', 'unito'))", "n.startswith(('fpga', 'unito'))"), disco_uno),
    ('una divisione data di un altro chip si accetta', '3', testo(fronte, '    if d.F != F or d.impronta != DF.impronta(g):\n', '    if False:\n'), lambda _s: limiti()),
    ('lunghezza del programma: quella del core più corto', '3.7', testo(C, "programma=max((len(v)", "programma=min((len(v)"), caso_uno),
    ('nessuna uscita dipende da uno stato, e si va avanti', '3.1', testo(morti, 'if stati and not any(i in vivi for i in stati):', 'if False:'), lambda _s: prova_morti([])),
    ('catene di mux cercate prima di togliere lo stato morto', '3.1', catene_prima, catene),
    ('catene di mux non raccolte', '3.2', testo(fronte, "f, r.info['catene'] = catene_mux.catene_mux(f)", "r.info['catene'] = {'catene': 0, 'mux': 0, 'piu_lunga': 0}"), catene),
    ('parole non bilanciate', '3.2', testo(fronte, 'bilancia.bilancia(legalizza.legalizza(W))[0]', 'legalizza.legalizza(W)'), uguale_uno),
    ('LUT non fuse', '3.2', testo(fronte, 'return LUT.fondi(bilancia.bilancia(legalizza.legalizza(W))[0])[0]', 'return bilancia.bilancia(legalizza.legalizza(W))[0]'), uguale_uno),
    ('memorie senza istruzioni sempre nel primo core con memoria', '3.4', testo(dividi4, 'b = min(sorted(con), key=lambda q: uso[q])', 'b = min(con)'), lambda _s: limiti()),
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
    ('programma scritto prima del controllo', '3.9', testo(C, '        ferma_se_sbagliato(doc, F, o, scelti, fatti, errori)\n        detto(', '        modello_rif.scrivi_file(uscita, doc, prog, ISA.leggi_tabella())\n        ferma_se_sbagliato(doc, F, o, scelti, fatti, errori)\n        detto('), disco_ferma),
]


QUANTI = {divisione_uno: 12, disco_uno: 40, disco_ferma: 25}                    # circuiti per ogni pezzo di 100 semi; le prove senza seme una volta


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
    a.add_argument('quale', nargs='?', default='tutte', choices=['caso', 'uguale', 'mano', 'morti', 'divisione', 'riparto', 'disco', 'comando', 'guasti', 'tutte'])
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
        try:                                              # un processo ucciso si vede, non blocca il compilatore
            list(PR.in_processi(lambda _x: os.kill(os.getpid(), 9), [1], 1))
            male.append('processo morto')
        except PR.ErroreProcesso as e:
            print('processo ucciso:', e)
        c = rimedi()
        print('P2, chip che stanno solo con un rimedio:', dict(+c))
        male += ['rimedi'] * bool(c['SBAGLIATO'])
        c = catene()
        print('P1 e P2, catene di mux:', dict(+c))
        male += ['catene'] * bool(c['SBAGLIATO'])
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
        male += ['uguale'] * bool(c['SBAGLIATO'] or not c['uguali con F = 1'] or not c['uguali con F > 1'])
    if vuole('caso'):
        c = gira(x.processi, caso_uno, x.da, x.quanti, 'P2, circuiti a caso contro l\'interprete')
        servono = ['rimedio a, SEND ritardati', 'rimedio a, senza non sta', 'rimedio b, istruzioni spostate', 'parole non lette tolte', 'alberi spostati',
                   'due passi con lavoro urgente', 'scelta decisa dall\'ultimo XSEND']
        male += ['caso'] * bool(c['SBAGLIATO'] or (x.quanti >= 2000 and (c['eseguiti'] < 1000 or not all(c[k] for k in servono))))
    if vuole('riparto'):
        c = gira(x.processi, riparto_uno, x.da, x.quanti // 4, 'P2, rimedio b: due tetti in ogni core')
        male += ['riparto'] * bool(c['SBAGLIATO'] or not c['riparti con istruzioni spostate'])
    if vuole('disco'):
        c = gira(x.processi, disco_uno, x.da, max(100, x.quanti // 10), 'P2, la strada della riga di comando contro quella in memoria')
        male += ['disco'] * bool(c['SBAGLIATO'] or not c['stesso programma, con alberi spostati'] or not c['stesso rifiuto'])
        c = gira(x.processi, disco_ferma, x.da, max(100, x.quanti // 10), 'P2, programmi guasti: si fermano tutte e due le strade, con gli stessi errori')
        male += ['disco_ferma'] * bool(c['SBAGLIATO'] or sum(k.startswith('fermati') for k in c) < 4)
    if vuole('comando'):
        c = opzioni()
        print('P2, opzioni della riga di comando:', dict(+c))
        male += ['opzioni'] * bool(c['SBAGLIATO'])
        c = riga_di_comando()
        print('P2, riga di comando vera:', dict(+c))
        male += ['comando'] * bool(c['SBAGLIATO'])
    if vuole('guasti'):
        t0, tot = time.time(), {}
        lavori = [(i, range(q, q + 100)) for i in range(len(GUASTI)) for q in range(x.da, x.da + 300, 100)]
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
