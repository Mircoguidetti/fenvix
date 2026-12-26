"""Il compilatore v4, prima parte (docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md §3): FNX-IR -> programma ISA v2 per F FPGA, scambio a
fine Vcycle.

  stato morto -> divisione fra le FPGA -> per FPGA: parole di 16 bit, LUT, parole non lette -> per FPGA e seme: divisione fra i core in due
  passi, memorie in 1 core su N, tempi, registri in due parti -> il seme col Vcycle più corto -> alberi spostati sulla FPGA più lenta ->
  unione -> controllo del programma finito (controlla4.py, sempre).

Uso: python compila4.py CHIP.fnx --F 8 --toro 12x8 --memorie-ogni 4 --semi 1 2 3 --uscita NOME
     [--exchange X] [--batches K] [--row-cost C] [--passi 1] [--anche-un-passo] [--sposta] [--tieni-stato-morto | --osserva NOME ...] [--tieni-parole] [--divisione FILE] [--processi N]
Scrive NOME.fnxp.json, NOME.fnxp.bin, NOME.tolti.txt (nomi dello stato tolto), NOME.rapporto.json, NOME.batches.json
(i lotti, `batches.py`), e nella cartella NOME.lavoro/ i pezzi, la
divisione fra le FPGA e tutti i candidati.
"""
import argparse
import fcntl
import json
import os
import pickle
import resource
import sys
import time
from fractions import Fraction

import percorsi  # noqa: F401
import isa as ISA
import modello_rif
import fnx
import batches
from batches import number
import calendario as CAL
import compila as COMPILA
import compila_fpga as CF
import check_batches
import controlla4
import dividi as D
import dividi4
import documento
import fronte
import morti
import processi as PR
import program_images
import registri4
import split_memories
import sposta as SP


class ErroreCompila4(Exception):
    pass


NON_STA = (COMPILA.ErroreCompila, CAL.ErroreCalendario, D.ErroreDividi)      # un candidato fuori dai limiti: si butta, con il motivo


class Opzioni:
    def __init__(self, NX, NY, N=4, semi=(1, 2, 3), passi=(2,), L=14, R=2048, Rn=256, tieni_parole=False, sposta=False,
                 exchange=0, batches_per_pair=2, row_cost=0):
        row_cost = Fraction(row_cost)
        for bene, cosa in ((NX >= 1 and NY >= 1 and NX * NY <= 2048, f'toro {NX} x {NY}: da 1 a 2.048 core (ISA §1)'),
                           (N >= 1, f'memorie in 1 core su {N}'),
                           (semi and passi and set(passi) <= {1, 2}, f'semi {semi}, passi {passi}'),
                           (L >= 1, f'L {L}'), (2 <= R <= 2048, f'R {R}: al più 2.048 (ISA §1)'),
                           (Rn >= 1 and 2 * Rn <= R and not Rn & (Rn - 1), f'Rn {Rn}: potenza di 2, al più R / 2 (ISA v2 §1)'),
                           (0 <= exchange <= 10**6, f'exchange {exchange}: from 0 to 1,000,000'),
                           (1 <= batches_per_pair <= batches.MAX_BATCHES, f'batches {batches_per_pair}: from 1 to {batches.MAX_BATCHES} per pair of FPGAs'),
                           (0 <= row_cost <= 1000 and row_cost.denominator <= 10**9, f'row cost {row_cost}: from 0 to 1,000, with at most 9 decimals')):       # `batches.cut` counts in 64 bits
            if not bene:
                raise ErroreCompila4(f'parametri: {cosa}')
        self.NX, self.NY, self.N, self.semi, self.passi = NX, NY, N, tuple(semi), tuple(passi)
        self.L, self.R, self.Rn, self.tieni_parole, self.sposta = L, R, Rn, tieni_parole, sposta
        self.exchange, self.batches_per_pair, self.row_cost = exchange, batches_per_pair, row_cost

    def fits(self, words, limit=None):
        """have these memories room in one FPGA?"""
        return dividi4.memories_fit(words, self.NX * self.NY, self.N, limit)


def senza_non_lette(q):
    """il FNX-W che va ai core: le parole che nessuno legge non sono più ingressi, quindi non prendono un posto. Il numero delle altre sta
    in q.arrivi, mai nella posizione dentro questa lista."""
    if not q.esterni:
        return q.W
    import copy
    W = copy.copy(q.W)
    W.ingressi = {i: dict(d, parole=[x for x in d['parole'] if x in q.arrivi]) if d['nome'].startswith(CF.COPIA) else d
                  for i, d in q.W.ingressi.items()}
    return W


def candidato(q, W, div, o, tab, riparti=True, exchange=0):
    """tempi, registri e documento di una FPGA con una divisione data. exchange: quanto pesano gli `XSEND` nei tempi (0: il calendario di oggi)."""
    P, div, info = registri4.sistema(W, div, o.L, q.esporta, o.R, o.Rn, riparti=riparti, exchange=exchange)
    x = documento.parte(q, div, P, tab, dividi4.parole_locali(W, o.N), o.R, o.Rn, o.L)
    if q.images:
        x['images'] = q.images                                             # chi unisce le parti rimette il contenuto; `documento.da_sola` si ferma
    ultimo = max((z.t for z in P.nodi if z.tipo == 'xinvio'), default=-1)
    sends = sorted((z.t, z.core, z.dest, q.receivers[z.dest]) for z in P.nodi if z.tipo == 'xinvio')
    ends = batches.ends(sends, batches.cut(sends, o.batches_per_pair, o.row_cost), o.row_cost)
    info.update(exchange=exchange, sends=sends, period=batches.period(P.vcpl, ends, o.L, o.exchange))
    info.update(vcpl=P.vcpl, ultimo_xsend=ultimo, km1=div.km1, programma=max((len(v) for v in x['prog'].values()), default=0),
                istruzioni=len(P.nodi), piano=P)
    return x, div, info


def compila_una(q, o, seme, passi, tab, level=False):
    """una FPGA, un seme. -> lista di dict, uno per calendario: quello di oggi e, con --exchange, quello che fa partire presto gli `XSEND`. Ognuno con
    la parte del documento, o con il motivo per cui non sta. level: as in `dividi4.dividi`."""
    t0, out = time.time(), []
    W = senza_non_lette(q)
    r = {'p': q.p, 'seme': seme, 'passi': passi, **({'level': True} if level else {})}
    try:
        if level and not W.memorie:
            raise D.ErroreDividi('no memories to place in another way')
        div = dividi4.dividi(W, q.esporta, o.NX, o.NY, o.N, seme, passi, level=level)
    except NON_STA as e:
        return [dict(r, errore=f'{type(e).__name__}: {e}', secondi=time.time() - t0)]
    r['urgenti'] = div.urgenti
    if level and o.exchange:
        r['again'] = True                                    # its files must not cover those of the first arrangement
    for exchange in (0, o.exchange) if o.exchange else (0,):
        try:
            x, new, info = candidato(q, W, div, o, tab, exchange=exchange)
        except NON_STA as e:
            out.append(dict(r, exchange=exchange, errore=f'{type(e).__name__}: {e}', secondi=time.time() - t0))
        else:
            info.pop('piano')
            out.append(dict(r, parte=x, div=new, **info, secondi=time.time() - t0))
        t0 = time.time()
    return out


FULL = registri4.ErroreParti.__name__, f'{COMPILA.ErroreCompila.__name__}: {documento.TOO_LONG}'      # a core with too many registers or instructions


def candidates(vive, fai):
    """every candidate of every FPGA. Where none fits because a core is full, the same seeds once more with the memories placed in the other way.
    fai(FPGAs, level) -> their candidates."""
    ris = fai(vive, False)
    today = {p: [r.get('errore') for r in ris if r['p'] == p and not r.get('exchange')] for p in vive}       # also if the schedule that sends early fits: §2.4 of the batches
    left = [p for p, why in today.items() if all(why) and any(e.startswith(FULL) for e in why)]
    return ris + (fai(left, True) if left else [])


def ordine(r):
    """il Vcycle più corto; a parità l'ultimo XSEND più presto, poi due passi prima di uno, poi il seme."""
    return r['vcpl'], r['ultimo_xsend'], -r['passi'], r['seme']


def order_by_period(r):
    """with --exchange: the shortest period; then as above, then the schedule of today."""
    return r['period'], *ordine(r), r['exchange'] > 0


def scegli(risultati, F, vive, key=ordine):
    """per ogni FPGA il candidato migliore fra quelli che stanno; errore con tutti i motivi se una FPGA non ne ha."""
    scelti = [None] * F
    for p in vive:
        buoni = [r for r in risultati if r['p'] == p and 'errore' not in r]
        if not buoni:
            motivi = [(r['seme'], r['passi'], r['errore'][:300]) for r in risultati if r['p'] == p and 'level' not in r]
            raise ErroreCompila4(f'FPGA {p}: nessun candidato sta nei limiti: {motivi}')
        scelti[p] = min(buoni, key=key)
    return scelti


def sposta_una(q, r, o, tab, by):
    """spostamento di alberi (`fase2/compilatore/sposta.py`) partendo dal candidato r. -> candidato nuovo, o None se non scende.
    by: che cosa deve scendere, 'vcpl' o 'period'. `sposta.py` guarda il campo `vcpl`: gli si passa quello sotto quel nome."""
    W, t0 = senza_non_lette(q), time.time()

    def prova(div):
        x, _d, info = candidato(q, W, div, o, tab, riparti=False, exchange=r['exchange'])
        return x, None, dict(info, vcpl=info[by], own_vcpl=info['vcpl'])
    try:
        div, (x, _n, info), inf = SP.sposta(W, r['div'], prova, errori=NON_STA)
    except registri4.ErroreParti:                                # la partenza stava solo grazie a uno spostamento più i ritardi
        return None
    info['vcpl'] = info.pop('own_vcpl')
    if info[by] >= r[by]:
        return None
    info.pop('piano')
    return dict(r, parte=x, div=div, **info, spostati=inf['istruzioni'], secondi_sposta=time.time() - t0)


def _lavoro(a):
    """un processo: legge la FPGA dal disco, scrive i candidati sul disco, torna solo i numeri. by: quale strada, se si spostano gli alberi; level: as in `compila_una`."""
    cartella, p, o, seme, passi, da, by, level = a
    with open(os.path.join(cartella, f'fpga{p}.pkl'), 'rb') as h:
        q = pickle.load(h)
    tab = ISA.leggi_tabella()
    if da is None:                                            # with X = 0 the names are those of always
        new = [(r, f'cand-{p}-{passi}-{seme}{"-again" if r.get("again") else ""}{"-early" if r.get("exchange") else ""}.pkl') for r in compila_una(q, o, seme, passi, tab, level)]
    else:
        with open(os.path.join(cartella, da), 'rb') as h:
            r = sposta_una(q, pickle.load(h), o, tab, by)
        new = [(r, f'cand-{p}-spostato{"-" + by if o.exchange else ""}.pkl')] if r else []
    for r, nome in new:
        if 'errore' not in r:
            with open(os.path.join(cartella, nome), 'wb') as h:
                pickle.dump(r, h, protocol=4)
    memory = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024
    return [dict({k: v for k, v in r.items() if k not in ('parte', 'div', 'sends')}, file=nome, memoria=memory) for r, nome in new]


def _controllo(a):
    cartella, uscita, p, N, tolte = a
    with open(os.path.join(cartella, f'fpga{p}.pkl'), 'rb') as h:
        W = pickle.load(h).W
    with open(uscita, 'rb') as h:
        doc, prog = pickle.load(h)
    e, conti, porta = controlla4.controlla_fpga(doc, prog, p, W, N, tolte=tolte)
    return p, e, conti, porta, {s['nome']: s['init'] for s in W.stato.values()}


def sposta_finche_scende(scelti, vive, fai, by='vcpl'):
    """spostamento di alberi sulla FPGA più lenta, una volta per FPGA, finché scende. fai(p, candidato) -> candidato nuovo o None.
    Cambia `scelti`; -> le FPGA provate."""
    provate = []
    while True:
        p = max(vive, key=lambda p: (scelti[p][by], -p))
        if p in provate:
            return provate
        provate.append(p)
        nuovo = fai(p, scelti[p])
        if nuovo is None:
            return provate
        scelti[p] = nuovo


def choose(results, F, live, o, move, only_today=False):
    """the candidate of each FPGA, with the trees moved if asked (PIANO-lotti-invii.md §2.4). move(p, candidate, by) -> new candidate or None.
    -> (chosen, chosen before moving, FPGAs tried). With --exchange and --sposta two whole roads are followed, the one that looks at the period and the
    one of today: moving trees goes down a step at a time, so the first may end higher. only_today: the program that would come out without --exchange."""
    def road(some, key, by):
        chosen = scegli(some, F, live, key)
        before = list(chosen)
        return chosen, before, sposta_finche_scende(chosen, live, lambda p, r: move(p, r, by), by) if o.sposta else []
    those = [r for r in results if not r.get('exchange')]
    if only_today or not o.exchange:
        return road(those, ordine, 'vcpl')
    new = road(results, order_by_period, 'period')
    if o.sposta and today_fits(results, live):
        today = road(those, ordine, 'vcpl')
        if max(today[0][p]['period'] for p in live) <= max(new[0][p]['period'] for p in live):
            return today
    return new


def make_batches(doc, prog, o, vcpls, sends, words):
    """-> (what goes in NOME.batches.json, errors of its check, warnings, facts)."""
    x = batches.content(doc, vcpls, sends, words, o.exchange, o.batches_per_pair, o.row_cost)
    return x, *check_batches.check(doc, prog, x, o.exchange, o.batches_per_pair, o.row_cost)


TRY_TODAY = 'beyond the limits of the v4 core: {}; trying the program of today'


def today_fits(results, live):
    """has every FPGA a candidate with the schedule of today?"""
    return all(any(r['p'] == p and 'errore' not in r and not r['exchange'] for r in results) for p in live)


def only_v4(errori):
    """does the finished program go beyond the limits of the v4 core, and nothing else is wrong?"""
    return [*errori] == ['batches'] and check_batches.LIMITS.issuperset(errori['batches'])


def words_of(part):
    """{(FPGA, slot): (register, word)} of one part."""
    return {(part['p'], s): rj for rj, s in part['caselle'].items()}


def ferma_se_sbagliato(doc, F, o, scelti, fatti, errori):
    """l'ultima porta: il programma esce solo senza errori del controllo, con i parametri chiesti e con i candidati scelti.
    fatti: per FPGA (numero, VCPL) della parte che è entrata nel programma, None se la FPGA è vuota."""
    if errori:
        raise ErroreCompila4(f'controllo del programma finito: {errori}' + only_v4(errori) * ('; these are limits of the v4 core: a longer --exchange, other --batches '
                             'or fewer FPGAs may help; without --exchange they only warn'))
    chiesti = {'F': F, 'NX': o.NX, 'NY': o.NY, 'L': o.L, 'R': o.R, 'Rn': o.Rn}
    diversi = {k: (doc[k], v) for k, v in chiesti.items() if doc[k] != v}
    if diversi:
        raise ErroreCompila4(f'il programma ha parametri diversi da quelli chiesti (nel programma, chiesti): {diversi}')
    attesi = [(r['p'], r['vcpl']) if r else None for r in scelti]
    if fatti != attesi or doc['vcpl'] != max(v for _p, v in filter(None, attesi)):
        raise ErroreCompila4(f'il programma non è fatto con i candidati scelti: (FPGA, VCPL) {fatti}, scelti {attesi}, macchina {doc["vcpl"]}')


def compila(f, F, o, tieni_stato=False, osserva=(), divisione=None, detto=lambda *_: None, ferma=True):
    """tutto in questo processo (chip piccoli, prove). -> (doc, istruzioni, info). ferma=False: gli errori del controllo finale in
    info['errori'] invece di un'eccezione (serve solo alle prove con i guasti)."""
    tab = ISA.leggi_tabella()
    tolti = []
    if not tieni_stato:
        f, tolti = togli_morti(f, osserva)
    fr = fronte.prepara(f, F, divisione, tieni_parole=o.tieni_parole, detto=detto, fits=o.fits, images=True, split=True)
    vive = [q.p for q in fr.fpga if q]
    set_receivers(fr)
    ris = candidates(vive, lambda some, level: [r for p in some for passi in o.passi for s in o.semi for r in compila_una(fr.fpga[p], o, s, passi, tab, level)])
    for only_today in (False, True):
        scelti, prima, provate = choose(ris, F, vive, o, lambda p, r, by: sposta_una(fr.fpga[p], r, o, tab, by), only_today)
        parti = [r and r['parte'] for r in scelti]
        doc, prog = documento.unisci(parti, F, fr.stati)
        doc['memorie'] = split_memories.join(doc['memorie'], fr.big)
        doc = program_images.attach(doc, fr.images, fr.derivati)
        program_images.check(doc, fr.di, fr.images, fr.letture)
        errori, conti = controlla4.controlla(doc, prog, {p: fr.fpga[p].W for p in vive}, o.N, not o.tieni_parole, tab)
        exchange, wrong, warnings, facts = make_batches(doc, prog, o, {p: scelti[p]['vcpl'] for p in vive}, {p: scelti[p]['sends'] for p in vive},
                                                        {k: v for x in parti if x for k, v in words_of(x).items()})
        if wrong:
            errori = dict(errori, batches=wrong)
        if only_today or not only_v4(errori) or not today_fits(ris, vive):
            break
        detto(TRY_TODAY.format(', '.join(sorted(wrong))))
    for x in warnings:
        detto(x)
    if ferma:
        ferma_se_sbagliato(doc, F, o, scelti, [x and (x['p'], x['vcpl']) for x in parti], errori)
    return doc, prog, {'errori': errori, 'f': f, 'fronte': fr, 'tolti': tolti, 'scelti': scelti, 'candidati': ris, 'prima_di_spostare': prima, 'provate_a_spostare': provate, 'conti': conti, 'parti': parti, 'batches': exchange, 'batches_facts': facts}


def set_receivers(fr):
    """in every FPGA, who receives each of its slots."""
    who = batches.receivers(fr.fpga)
    for q in filter(None, fr.fpga):
        q.receivers = who[q.p]


def togli_morti(f, osserva):
    """`morti.togli` su un circuito che può avere il contenuto iniziale delle memorie: quello delle memorie tolte se ne va con loro."""
    f, images = f.take_images()
    f, tolti = morti.togli(f, osserva)
    return f.with_images({n: x for n, x in images.items() if n not in set(tolti)}), tolti


def togli_vecchi(uscita):
    """toglie il programma e i candidati di una corsa prima con lo stesso nome: se la compilazione si ferma non resta un programma vecchio.
    Il resto della cartella (pezzi, divisione fra le FPGA) resta finché la corsa nuova non lo riscrive.
    -> il file che tiene occupato il nome finché questo processo e i suoi figli sono vivi."""
    lav = uscita + '.lavoro'
    os.makedirs(lav, exist_ok=True)
    blocco = open(os.path.join(lav, 'occupato'), 'w', encoding='utf-8')
    try:
        fcntl.flock(blocco, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        blocco.close()
        raise ErroreCompila4(f'{uscita}: un\'altra compilazione sta scrivendo con questo nome') from None
    vecchi = [uscita + n for n in ('.fnxp.json', '.fnxp.bin', '.rapporto.json', '.tolti.txt', '.batches.json')]
    vecchi += [os.path.join(lav, n) for n in os.listdir(lav) if n.startswith(('cand-', 'fpga', 'unito'))]
    for n in vecchi:
        if os.path.exists(n):
            os.remove(n)
    return blocco


def _fronte(a):
    """stato morto, divisione fra le FPGA e parole, in un processo a parte: per un chip grande sono 10 GB che si liberano quando finisce.
    -> (stati, info, FPGA con lavoro, quanto stato è stato tolto, contenuti e letture anticipate, memorie tagliate), oppure l'errore da dare a chi compila."""
    nome_fnx, f, uscita, lav, F, o, tieni_stato, osserva, divisione, processi, detto = a
    if f is None:
        with open(nome_fnx, encoding='utf-8') as h:
            f = fnx.leggi_testo(h.read(), images=True)
    tolti = []
    try:
        if not tieni_stato:
            memorie = lambda f: len(f.take_images()[0].mems)
            prima = len(f.nodi), len(f.regs), memorie(f)
            f, tolti = togli_morti(f, osserva)
            detto(f'stato morto: operazioni {prima[0]} -> {len(f.nodi)}, registri {prima[1]} -> {len(f.regs)}, memorie {prima[2]} -> {memorie(f)}')
        with open(uscita + '.tolti.txt', 'w', encoding='utf-8') as h:
            h.write(''.join(n + '\n' for n in tolti))
        fr = fronte.prepara(f, F, divisione, tieni_parole=o.tieni_parole, cartella=lav, split=True, processi=processi, detto=detto, fits=o.fits, images=True)
    except (morti.ErroreMorti, fronte.ErroreFronte, PR.ErroreProcesso) as e:
        return e
    if fr.divisione is not None:
        fronte.salva_divisione(fr.divisione, os.path.join(lav, 'divisione.json'))
    vive = [q.p for q in fr.fpga if q]
    set_receivers(fr)
    for p in vive:
        with open(os.path.join(lav, f'fpga{p}.pkl'), 'wb') as h:
            pickle.dump(fr.fpga[p], h, protocol=4)
        with open(os.path.join(lav, f'pezzo{p}.fnx'), 'w', encoding='utf-8') as h:
            h.write(fr.pezzi[p].testo())
    with open(os.path.join(lav, 'chip.fnx'), 'w', encoding='utf-8') as h:
        h.write(fr.chip.testo())
    with open(os.path.join(lav, 'stati.json'), 'w', encoding='utf-8') as h:
        json.dump(fr.stati, h)
    return fr.stati, fr.info, vive, len(tolti), (fr.images, fr.derivati, fr.di if fr.images else None, fr.letture), fr.big


def compila_su_disco(nome_fnx, uscita, F, o, tieni_stato=False, osserva=(), divisione=None, processi=1, detto=print, f=None):
    """come `compila`, con un processo per FPGA e seme: per i chip grandi. f: il FNX-IR già letto (se no si legge nome_fnx)."""
    t0 = time.time()
    if not 1 <= F <= 8:
        raise ErroreCompila4(f'parametri: {F} FPGA, da 1 a 8 (ISA §1)')
    lav = uscita + '.lavoro'
    with togli_vecchi(uscita):
        (_a, r), = PR.in_processi(_fronte, [(nome_fnx, f, uscita, lav, F, o, tieni_stato, osserva, divisione, processi, detto)], 1,
                                  lambda _a: 'divisione fra le FPGA')
        if isinstance(r, Exception):
            raise r
        stati, info_f, vive, tolti, (images, derivati, di, letture), big = r
        detto(f'fronte: parole lette {info_f["lette"]}, non lette {info_f["non_lette"]}, caselle {info_f["caselle"]}; {time.time() - t0:.0f} s')

        def some_candidates(some, level):
            ris = []
            if level:
                detto(f'  FPGA {some}: a core is too full with every seed; once more with the memories placed in another way')
            lavori = [(lav, p, o, s, passi, None, None, level) for s in o.semi for passi in o.passi for p in some]
            for r in (r for _a, new in PR.in_processi(_lavoro, lavori, processi, lambda a: f'FPGA {a[1]}, seme {a[3]}, passi {a[4]}') for r in new):
                ris.append(r)
                early = f', early XSENDs: period {number(r["period"])}' if r.get('exchange') and 'errore' not in r else ''
                detto(f'  FPGA {r["p"]} seme {r["seme"]} passi {r["passi"]}: ' + (r['errore'][:300] if 'errore' in r else
                      f'VCPL {r["vcpl"]}, ultimo XSEND {r["ultimo_xsend"]}, urgenti {r["urgenti"]}, registri {r["massimi"]}, programma '
                      f'{r["programma"]}, rimedi {r["giri"]} giri ({r["ritardi"]} core ritardati, {r["spostate"]} istruzioni){early}')
                      + f'; {r["secondi"]:.0f} s, {r["memoria"]} MiB')
            return ris
        ris = candidates(vive, some_candidates)

        def fai(p, r, by):
            (_a, some), = PR.in_processi(_lavoro, [(lav, p, o, None, None, r['file'], by, False)], 1, lambda _a: f'spostamento, FPGA {p}')
            nuovo = some[0] if some else None
            what = ' (period)' if by == 'period' else ''
            detto(f'  spostamento di alberi, FPGA {p}{what}: {number(r[by])} -> {number(nuovo[by]) if nuovo else "non scende"}')
            return nuovo
        for only_today in (False, True):
            scelti, prima, _provate = choose(ris, F, vive, o, fai, only_today)
            prima_di_spostare = max(prima[p]['vcpl'] for p in vive)
            parti, sends, words = [None] * F, {}, {}
            for p in vive:
                with open(os.path.join(lav, scelti[p]['file']), 'rb') as h:
                    x = pickle.load(h)
                parti[p], sends[p] = x['parte'], x['sends']
                words.update(words_of(parti[p]))
            doc, prog = documento.unisci(parti, F, stati)
            doc['memorie'] = split_memories.join(doc['memorie'], big)
            doc = program_images.attach(doc, images, derivati)
            program_images.check(doc, di, images, letture)
            fatti = [x and (x['p'], x['vcpl']) for x in parti]
            del parti
            unito = os.path.join(lav, 'unito.pkl')
            with open(unito, 'wb') as h:
                pickle.dump((doc, prog), h, protocol=4)
            t1 = time.time()
            errori, conti, porta, iniziali = {}, {}, {}, {}
            controlli = [(lav, unito, p, o.N, not o.tieni_parole) for p in vive]
            for _a, (p, e, conti[p], porta[p], s) in PR.in_processi(_controllo, controlli, processi, lambda a: f'controllo della FPGA {a[2]}'):
                iniziali.update(s)
                if e:
                    errori[p] = e
            os.remove(unito)
            e = controlla4.controlla_scambi(doc, porta, iniziali, not o.tieni_parole)
            if e:
                errori['scambi'] = e
            exchange, e, warnings, facts = make_batches(doc, prog, o, {p: scelti[p]['vcpl'] for p in vive}, sends, words)
            if e:
                errori['batches'] = e
            if only_today or not only_v4(errori) or not today_fits(ris, vive):
                break
            detto(TRY_TODAY.format(', '.join(sorted(e))))
        ferma_se_sbagliato(doc, F, o, scelti, fatti, errori)
        detto(f'controllo del programma finito: 0 errori, {sum(c["istruzioni"] for c in conti.values())} istruzioni, {time.time() - t1:.0f} s')
        for x in warnings:
            detto(x)
        modello_rif.scrivi_file(uscita, doc, prog, ISA.leggi_tabella(), images=True)
        with open(uscita + '.batches.json', 'w', encoding='utf-8') as h:
            json.dump(exchange, h)
        rapporto = {'vcpl': doc['vcpl'], 'vcpl_prima_dello_spostamento': prima_di_spostare, 'F': F, 'opzioni': vars(o), 'fronte': info_f, 'stato_tolto': tolti,
                    'scelti': [r and {k: v for k, v in r.items()} for r in scelti], 'candidati': sorted(ris, key=lambda r: (r['p'], r['passi'], r['seme'])),
                    'conti': conti, 'batches': {k: v for k, v in exchange.items() if k != 'lotti'}, 'collection': facts, 'secondi': time.time() - t0}
        with open(uscita + '.rapporto.json', 'w', encoding='utf-8') as h:
            json.dump(rapporto, h, indent=1, default=number)
        if o.exchange:
            detto(f'period with an exchange of {o.exchange} cycles: {exchange["period"]}, {exchange["period_own_pace"]} if each FPGA restarts as soon as it can; '
                  f'{len(exchange["lotti"])} batches')
        detto(f'VCPL {doc["vcpl"]} (per FPGA {[r["vcpl"] if r else 0 for r in scelti]}, semi {[r["seme"] if r else 0 for r in scelti]}); {time.time() - t0:.0f} s')
        return doc, prog, rapporto


def _cost(text):
    if 'e' in text.lower():                                   # `Fraction` would write out 1e99999999, digit by digit
        raise ValueError(text)
    try:
        return Fraction(text)
    except ZeroDivisionError:
        raise ValueError(text) from None


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('fnx')
    a.add_argument('--F', type=int, default=8)
    a.add_argument('--toro', required=True, help='NXxNY, i core sono tutti: per esempio 12x8')
    a.add_argument('--memorie-ogni', type=int, default=4, help='memorie in 1 core su N; 1 = in tutti')
    a.add_argument('--semi', type=int, nargs='+', default=[1, 2, 3])
    a.add_argument('--passi', type=int, choices=[1, 2], default=2, help='passi della divisione fra i core')
    a.add_argument('--anche-un-passo', action='store_true', help='anche la divisione in un passo è un candidato')
    a.add_argument('--sposta', action='store_true', help='spostamento di alberi sulla FPGA più lenta')
    a.add_argument('--tieni-stato-morto', action='store_true')
    a.add_argument('--osserva', nargs='+', default=[], metavar='NOME')
    a.add_argument('--tieni-parole', action='store_true', help='anche le parole che nessuno legge viaggiano')
    a.add_argument('--divisione', help='divisione fra le FPGA già fatta (NOME.lavoro/divisione.json)')
    a.add_argument('--L', type=int, default=14)
    a.add_argument('--R', type=int, default=2048)
    a.add_argument('--Rn', type=int, default=256)
    a.add_argument('--exchange', type=int, default=0, metavar='X', help='cycles from the arrival of the last XSEND to when the other FPGA can start the next '
                   'Vcycle (collection, transport, delivery): chooses the program with the shortest period instead of the shortest VCPL')
    a.add_argument('--batches', type=int, default=2, metavar='K', help='at most K batches between two FPGAs, from 1 to 7 (2: within 1 %% of the best on both our chips)')
    a.add_argument('--row-cost', type=_cost, default=Fraction(0), metavar='C', help='cycles for a row of 64 bytes on the line of an FPGA; X is then without them')
    a.add_argument('--processi', type=int, default=2)
    a.add_argument('--uscita', required=True)
    x = a.parse_args()
    try:
        togli_vecchi(x.uscita).close()                            # subito: anche con parametri sbagliati non resta un programma vecchio
    except ErroreCompila4 as e:
        sys.exit(f'NON COMPILATO: {e}')
    if x.tieni_stato_morto and x.osserva:
        a.error('--osserva serve solo quando lo stato morto si toglie')
    if x.anche_un_passo and x.passi == 1:
        a.error('--anche-un-passo aggiunge un candidato alla divisione in due passi')
    try:
        NX, NY = (int(v) for v in x.toro.lower().split('x'))
    except ValueError:
        a.error(f'--toro {x.toro}: si scrive NXxNY, per esempio 12x8')
    if x.processi < 1:
        a.error('--processi: almeno 1')
    try:
        o = Opzioni(NX, NY, x.memorie_ogni, x.semi, (2, 1) if x.anche_un_passo else (x.passi,), x.L, x.R, x.Rn, x.tieni_parole, x.sposta,
                    x.exchange, x.batches, x.row_cost)
        compila_su_disco(x.fnx, x.uscita, x.F, o, x.tieni_stato_morto, x.osserva,
                         fronte.divisione_da_file(x.divisione, x.F) if x.divisione else None, x.processi, lambda *b: print(*b, flush=True))
    except (ErroreCompila4, morti.ErroreMorti, fronte.ErroreFronte, PR.ErroreProcesso) as e:
        sys.exit(f'NON COMPILATO: {e}')


if __name__ == '__main__':
    main()
