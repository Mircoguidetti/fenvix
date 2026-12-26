"""Prove del core v4 (V = 1) in Verilator, contro il modello C++ (che `prove_modello.py` confronta con quello Python).

Uso: python3 prove4.py [--veloce] [--processi 4] [nome della prova ...]
Ogni prova è una lista di casi indipendenti: (funzione, argomenti). Ogni caso torna un dizionario di conti o alza un errore.
`--veloce`: un decimo dei casi, per i guasti e per chi cambia il codice.
"""
import argparse
import collections
import json
import multiprocessing
import os
import random
import sys
import time
import traceback

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, 'modello'), os.path.join(QUI, 'banco')]
import carica4  # noqa: E402
import denso4  # noqa: E402
import genera_v4 as G  # noqa: E402
import prove_modello  # noqa: E402
import rtl4  # noqa: E402
from carica4 import MV, a_core, a_macchina  # noqa: E402

ISA, TAB = MV.ISA, denso4.TAB
# configurazioni dell'RTL: NX, NY, L, DP, misure della macchina. DP >= L + 8 nella seconda (un'apertura troppo
# presto si vede solo così); CN = 1 e memorie strette nella terza
CONF = [dict(NX=2, NY=2, L=4, DP=2), dict(NX=3, NY=2, L=3, DP=12, DT=3), dict(NX=1, NY=1, L=3, DP=1, CN=1, NLOT=32, DT=2),
        dict(NX=4, NY=3, L=14, DP=2), dict(NX=2, NY=3, L=7, DP=3, CN=2)]
LONTANI = dict(NX=2, NY=1, L=3, DP=1, DT=12)                    # molti registri fra raccolta, consegna e core
LENTI = dict(NX=2, NY=1, L=3, DP=16, DT=1)                      # i core leggono molto dopo il passo e la consegna scrive subito: l'apertura è al limite
SENZA = dict(NX=2, NY=2, L=4, DP=2, SENZA_MEM=0b0110)            # due core senza memoria locale
VALIDA = True                                                    # `guasti4.py` lo spegne: i programmi sono sempre gli stessi
GRANDE = dict(NX=12, NY=8, L=14, DP=3)


def limiti(conf):
    return {k: v for k, v in conf.items() if k in carica4.LIMITI}


def valida(car, seme):
    """due Vcycle nel modello del contratto, che controlla anche le regole che si vedono solo eseguendo (ISA §2.5, §5.1, §8): il
    modello C++ e l'RTL eseguono anche un programma vietato, e sarebbero d'accordo fra loro."""
    if VALIDA:
        m = MV.Macchina(car.p, seme)
        m.corsa(2, ingressi(m, seme))


def macchina(doc, istr, conf, seme, **par):
    car = carica4.Caricatore(doc, istr, limiti(conf))
    valida(car, seme)
    return rtl4.Macchina(car, seme, DP=conf['DP'], **par)


def trasporto(r):
    return dict(ritardo=(1, r.choice([1, 1, 5, 40, 300])), sfalsa=r.choice([0, 0, 10, 200]), pronta=r.choice([1, 1, .5, .1]))


def ingressi(m, seme):
    return lambda k: {n: random.Random(f'{seme} {k} {n}').getrandbits(x['w']) for n, x in m.p.ingressi.items()}


def nop_spezzati(doc, istr, r):
    """gli stessi programmi con i NOP lunghi fatti di NOP da 1, e riempiti fino all'ultimo ciclo del periodo: la lettura
    del programma deve dare una parola nuova a ogni ciclo, anche fra un periodo e l'altro."""
    uno, out = ISA.codifica(TAB, 'NOP', n=1), {}
    for fc, w in istr.items():
        if r.random() < .5:
            t, v = 0, []
            for x in w:
                nome, q = ISA.decodifica(TAB, x)
                v += [uno] * q['n'] if nome == 'NOP' else [x]
                t += q['n'] if nome == 'NOP' else 1
            if t <= doc['vcpl'] - doc['L']:                     # il modello non vuole NOP emessi negli ultimi L - 1 cicli
                v += [uno] * (doc['vcpl'] - doc['L'] - t) + [ISA.codifica(TAB, 'NOP', n=doc['L'])]
            w = v
        out[fc] = w
    return out


def corse(m, r, seme, giri, N=(1, 1, 2, 5, 20), n1=True):
    """corse a caso: ingressi fermi, a flusso o reattivi, maschera, depositi, tempo morto, trasporto vuoto o no."""
    p, inp = m.p, ingressi(m, seme)
    rea = lambda k, u: {n: (v + 3 * sum((u or {}).values())) & 0xFFFF for n, v in inp(k).items()}
    for g in range(giri):
        modo = r.choice(['fermi', 'flusso', 'flusso'] + ['reattivo'] * 2 * p.reattivo)
        mas = r.choice([0, 0, 1 << r.randrange(16), 0xFFFF]) if p.ferma else 0
        if modo == 'fermi':
            m.scrivi_ingressi_fermi(inp(r.randrange(1 << 20)))
        m.corsa(r.choice(N), maschera=mas, **{'fermi': {}, 'flusso': dict(ingressi=inp), 'reattivo': dict(reattivo=rea)}[modo])
        if r.random() < .3:
            m.passa(r.randrange(300))
        if r.random() < .2:
            m.svuota()
        if r.random() < .3 and p.registri:
            n = r.choice(sorted(p.registri))
            m.deposita({n: r.getrandbits(p.registri[n]['w'])},
                       {(q, r.randrange(x['profondita'])): r.getrandbits(x['w']) for q, x in p.memorie.items()})
        if n1 and g == giri - 1:
            m.confronta_n1()
    m.svuota()


# ---------------------------------------------------------------------------------------------------- prove
def caso_circuito(seme, conf, giri=6):
    """un circuito di `isa-v4/genera_v4.py`."""
    r = random.Random(f'circuito {seme}')
    try:
        doc, istr = G.compila(G.Circuito(seme), seme, voli=1, NX=conf['NX'], NY=conf['NY'], L=conf['L'])
        if doc['Rn'] != 256:
            return dict(saltati=1)
    except G.NonSta:
        return dict(saltati=1)
    m = macchina(doc, nop_spezzati(doc, istr, r), conf, seme, **trasporto(r))
    corse(m, r, seme, giri)
    return dict(programmi=1, **m.conti)


def caso_denso(seme, conf, giri=5, **par):
    r = random.Random(f'denso {seme}')
    par.setdefault('F', r.choice([1, 2, 2, 3]))
    par.setdefault('senza_mem', conf.get('SENZA_MEM', 0))
    doc, istr, cont = denso4.genera(seme, NX=conf['NX'], NY=conf['NY'], L=conf['L'], fermata=r.random() < .8,
                                    densita=r.choice([1, 1, .9, .5]), **par)
    m = macchina(doc, nop_spezzati(doc, istr, r), conf, seme, **trasporto(r))
    for c in range(conf['NX'] * conf['NY']) if 'SENZA_MEM' in conf else ():
        assert m.leggi_host(0, a_core(c, carica4.SP_CTL, carica4.CTL_MEM)) == (0 if conf['SENZA_MEM'] >> c & 1 else m.p.W), f'memoria dichiarata dal core {c}'
    corse(m, r, seme, giri)
    return dict(programmi=1, istruzioni=sum(v for k, v in cont.items() if k.isupper()),
                **{'i ' + k: v for k, v in cont.items()}, **m.conti)


def caso_partenza(seme, conf, j, corsa):
    """ripartenza da una fotografia con un j e un numero di corsa scritti dall'host, anche a cavallo del giro dei due conti."""
    r = random.Random(f'partenza {seme}')
    doc, istr, _ = denso4.genera(seme, F=2, NX=conf['NX'], NY=conf['NY'], L=conf['L'])
    m = macchina(doc, istr, conf, seme, **trasporto(r))
    m.corsa(3, ingressi(m, seme))
    m.svuota()
    foto = m.fotografia()
    foto['j'], m.corsa_n = j, corsa
    m.ripristina(foto)
    f2 = m.fotografia()
    assert f2 == foto, 'la fotografia dopo il ripristino è diversa'
    corse(m, r, seme, 6, N=(1, 2, 3, 4))
    return dict(programmi=1, **m.conti)


def caso_ricarica(seme, conf):
    """un caricamento dopo delle corse riporta la macchina allo stato di partenza (ISA §5.6): stesse uscite della prima volta."""
    r = random.Random(f'ricarica {seme}')
    doc, istr, _ = denso4.genera(seme, F=2, NX=conf['NX'], NY=conf['NY'], L=conf['L'])
    m = macchina(doc, istr, conf, seme, **trasporto(r))
    inp = ingressi(m, seme)
    prima = m.corsa(4, inp)
    corse(m, r, seme, 2)
    m.ricarica()
    assert m.corsa(4, inp) == prima, 'dopo un caricamento le uscite sono diverse'
    m.azzera(r.randrange(3 * m.p.vcpl))
    assert m.corsa(4, inp) == prima, 'dopo un reset a metà corsa e un caricamento le uscite sono diverse'
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def caso_dopo_muto(seme, conf, quanti):
    """un programma che non manda niente, e poi un altro caricato senza reset: a motore fermo la raccolta non deve cominciare i passi nuovi."""
    doc, istr, _ = denso4.genera(seme, F=1, NX=conf['NX'], NY=conf['NY'], L=conf['L'])
    m = macchina(doc, istr, conf, seme)
    muto = carica4.Caricatore(*a_mano(conf, {(0, 0): [(0, 'SET', dict(rd=1, v=1))]}, []), limiti(conf))
    m.scrivi_host(0, muto.scritture(0))
    m.solo_rtl(quanti)
    m.ricarica()
    m.corsa(5, ingressi(m, seme))
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def a_mano(conf, istr, lotti, X=1, Q=2, vcpl=None, registri=None, uscite=None, ingr=None, init=(), F=1, cassetta=None):
    """documento v4 scritto a mano. istr: {(f, c): [(ciclo, nome, campi)]} in ordine di ciclo."""
    parole, fine = {}, 1
    for fc, ii in istr.items():
        w, t = [], 0
        for q, nome, v in sorted(ii, key=lambda x: x[0]):
            if q > t:
                w.append(ISA.codifica(TAB, 'NOP', n=q - t))
            w.append(ISA.codifica(TAB, nome, **(v if nome in MV.SENZA_U else dict(v, u=0))))
            t = q + 1
        parole[fc], fine = w, max(fine, t)
    core = [dict(fpga=f, core=c, Rd=0, init=[list(x) for x in init] if (f, c) == (0, 0) else [], tabella=[0] * 32,
                 cassetta=(cassetta or {}).get((f, c), [])) for f in range(F) for c in range(conf['NX'] * conf['NY'])]
    doc = dict(isa=4, voli=1, F=F, NX=conf['NX'], NY=conf['NY'], R=2048, Rn=256, Rnd=0, W=64, P=4096, L=conf['L'], Cp=256, X=X, Q=Q,
               vcpl=vcpl or fine + conf['L'] + X, core=core, lotti=lotti, registri=registri or {}, uscite=uscite or {},
               memorie={}, ingressi=ingr or {}, condizioni=[])
    return doc, parole


def caso_ingressi(seme, conf, breve):
    """gli ingressi a flusso con l'host avanti di Q gruppi, e un gruppo diverso a ogni corsa anche per lo stesso Vcycle.
    `breve`: pochi posti, letti anche negli ultimi cicli del periodo, quando il gruppo dopo il prossimo aspetta di entrare
    (ISA §5.2, apertura). Altrimenti un lotto lungo: la fermata ferma il motore mentre si scrive ancora quello del Vcycle
    dopo, e subito riparte una corsa, o l'host scrive ingressi fermi: niente di vecchio deve restare (ISA §5.2, §5.6)."""
    r = random.Random(f'ingressi {seme}')
    n, L = 3 if breve else 224, conf['L']                       # tutti i posti in un core: un passo per parola
    V = 5 * L + 8 + r.randrange(8) + breve * (30 + conf['DP'])     # breve: la fermata fa in tempo ad arrivare senza pause
    x = [(0, 'XRCV', dict(rd=1, posto=r.randrange(n))), (1, 'XRCV', dict(rd=2, posto=n - 1)), (L + 1, 'ADD', dict(rd=3, a=1, b=2)),
         (2 * L + 1, 'XSEND', dict(slot=0, a=3)), (2 * L + 2, 'XSEND', dict(slot=1, a=4)),
         *((V - L - q, 'XRCV', dict(rd=5 + q, posto=n - 1 - q)) for q in range(3))]
    voci = [dict(ingresso=['i', q], posti=[[0, q]]) for q in range(n)]
    # con Q = 1 il gruppo dopo arriva a periodo già cominciato: la fermata può passargli davanti
    Q, rit = (4, 1) if breve else r.choice([(1, 20), (1, 20), (2, 3), (4, 60)])
    doc, istr = a_mano(conf, {(0, 0): x}, [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=voci),
                                           dict(tipo='uscita', da=0, a='host', voci=[dict(casella=0, uscita=['o', 0])]),
                                           *(dict(tipo='fermata', da=0, a=a, voci=[dict(casella=1)]) for a in (0, 'host'))],
                       Q=Q, uscite={'o': dict(w=16, parole=[[0, 0, 3]])}, ingr={'i': dict(w=16 * n)},
                       init=[(4, 1)], vcpl=V)
    m = macchina(doc, istr, conf, seme, ritardo=(1, rit))
    if breve:
        m.corsa(20, ingressi(m, seme))
        assert m.conti['pause'] <= 1, f'{m.conti["pause"]} pause con gli ingressi sempre in anticipo'
    for g in range(6 if breve else 12):
        m.corsa(r.choice([1, 2, 9]), ingressi(m, f'{seme} {g}'), maschera=1)        # con 2 o 9 l'host ha già mandato il gruppo dopo
        if r.random() < .4:
            m.passa(r.randrange(3))
            m.scrivi_ingressi_fermi(ingressi(m, seme)(r.randrange(1000)))
            m.corsa(2)
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def caso_uscite(seme, conf):
    """tante parole in uscita, sparse in tre lotti, tutte in fondo al periodo: la raccolta resta indietro anche dopo la fine
    della corsa, e con una porta in uscita lenta ogni lotto ha più copie in attesa."""
    r, L, nc, n = random.Random(f'uscite {seme}'), conf['L'], conf['NX'] * conf['NY'], 48
    V = nc * n + 2 * n + 3 * L
    istr = {(0, c): [(q, 'ADD', dict(rd=100 + q, a=10, b=200 + q)) for q in range(n)] + [(n, 'ADD', dict(rd=10, a=10, b=1))] +
            [(V - L - n + q, 'XSEND', dict(slot=1000 * c + q, a=100 + q)) for q in range(n)] for c in range(nc)}
    tutte = [dict(casella=1000 * c + q, uscita=[f'o{c}', q]) for c in range(nc) for q in range(n)]
    r.shuffle(tutte)
    doc, istr = a_mano(conf, istr, [dict(tipo='uscita', da=0, a='host', voci=[v for v in tutte if int(v['uscita'][0][1:]) % 3 == k])
                                    for k in range(min(3, nc))], Q=r.choice([1, 2, 3, 4]), vcpl=V,
                       uscite={f'o{c}': dict(w=16 * n, parole=[[0, c, 100 + q] for q in range(n)]) for c in range(nc)},
                       registri={f'r{c}': dict(w=16, padrone=[[0, c, 10]], copie=[]) for c in range(nc)})
    for k in doc['core']:
        k['init'] = [[1, 257], [10, k['core']]] + [[200 + q, 64 * q + k['core']] for q in range(n)]
    m = macchina(doc, istr, conf, seme, pronta=r.choice([1, .1, .02]), ritardo=(1, r.choice([1, 50])))
    for _ in range(4):
        m.corsa(r.choice([1, 1, 4, 8]))
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def caso_corto(seme, conf, quante):
    """periodi lunghi quanto L, con programmi di `quante` parole: la coda del programma gira a ogni periodo."""
    L, r = conf['L'], random.Random(f'corto {seme}')
    x = [(q, 'ADD', dict(rd=10 + q, a=10 + q, b=1)) for q in range(quante)]
    doc, istr = a_mano(conf, {(0, c): x for c in range(0, conf['NX'] * conf['NY'], 2)}, [], vcpl=L + quante - 1,
                       init=[(1, 3)] + [(10 + q, q) for q in range(quante)],
                       registri={f'r{c}_{q}': dict(w=16, padrone=[[0, c, 10 + q]], copie=[]) for q in range(quante)
                                 for c in range(0, conf['NX'] * conf['NY'], 2)})
    for k in doc['core']:
        k['init'] = [[1, 3]] + [[10 + q, q] for q in range(quante)]
    m = macchina(doc, istr, conf, seme)
    for _ in range(3):
        m.corsa(r.choice([1, 7, 50]))
    m.confronta_n1()
    assert m.conti['pause'] == 0, 'pause in un programma che non aspetta niente'
    return dict(programmi=1, **m.conti)


def caso_senza_pause(seme, conf):
    """con ingressi fermi, Q = 4 e un X che copre lo scambio vero, non ci sono pause (progetto §3). X si prende dal
    limite calcolato dal caricatore, e lo scambio misurato non lo supera mai."""
    rit = random.Random(f'senza {seme}').choice([1, 20, 70])
    for X in (60, 100, 160, 260, 420):
        doc, istr, _ = denso4.genera(seme, F=2 + seme % 2, NX=conf['NX'], NY=conf['NY'], L=conf['L'], X=X, Q=4)
        car = carica4.Caricatore(doc, istr, limiti(conf))
        if car.scambio_massimo(rit, conf['DP']) <= X:
            break
    else:
        return dict(saltati=1)
    valida(car, seme)
    m = rtl4.Macchina(car, seme, DP=conf['DP'], ritardo=(rit, rit))
    m.scrivi_ingressi_fermi(ingressi(m, seme)(0))
    m.corsa(12)
    m.svuota()
    m.confronta_n1()
    c = m.conti
    assert c['pause'] == 0, f'{c["pause"]} pause con X = {X} e scambio al più {car.scambio_massimo(rit, conf["DP"])}'
    assert c['scambio_max'] <= X, c
    return dict(programmi=1, **{k: v for k, v in c.items() if k != 'scambio_max'}, scambio_max=c['scambio_max'] - rit)


def caso_partenza_piena(seme, conf):
    """molte scadenze nei primi cicli del periodo: l'agenda si legge una voce per ciclo, quindi all'avvio la FPGA può fare qualche
    pausa corta; dal secondo periodo in poi nessuna (progetto §3)."""
    gruppi, n = 4, 6
    lotti = [dict(tipo='ingresso', da='host', a=0, scadenza=1 + 3 * g, voci=[dict(ingresso=['i', g * n + i], posti=[[0, g * n + i]])])
             for g in range(gruppi) for i in range(n)]
    q = gruppi * n
    doc, istr = a_mano(conf, {(0, 0): [(q + 3 * gruppi + i, 'XRCV', dict(rd=1 + i, posto=i)) for i in range(q)]}, lotti,
                       ingr={'i': dict(w=16 * q)}, vcpl=200)
    m = macchina(doc, istr, conf, seme)
    m.scrivi_ingressi_fermi(ingressi(m, seme)(0))
    m.corsa(1)
    una = m.conti['pause']
    m.corsa(10)
    assert 0 < una == m.conti['pause'] - una, m.conti
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def caso_anticipo(seme, conf):
    """la FPGA 1 parte molto dopo la 0, che non aspetta niente da lei: i suoi lotti di stato arrivano con un periodo di anticipo, e
    devono aspettare che la copia sia libera (ISA §5.2) mentre il core la legge fino all'ultimo ciclo permesso."""
    r, L, n = random.Random(f'anticipo {seme}'), conf['L'], 4
    V = 8 * L + r.randrange(30)
    a = [(q, 'ADD', dict(rd=10 + q, a=10 + q, b=1)) for q in range(n)] + [(L + q, 'XSEND', dict(slot=q, a=10 + q)) for q in range(n)]
    b = [(t, 'XRCV', dict(rd=20 + t % 64, posto=r.randrange(n))) for t in range(V - L + 1)]
    v0 = [r.getrandbits(16) for _ in range(n)]
    doc, istr = a_mano(conf, {(0, 0): a, (1, 0): b}, [dict(tipo='stato', da=0, a=1, scadenza=0, voci=[
        dict(casella=q, stato=[f'r{q}', 0], posti=[[0, q]]) for q in range(n)])], F=2, Q=r.choice([2, 3, 4]), vcpl=V,
        init=[(1, 7919)] + [(10 + q, v0[q]) for q in range(n)], cassetta={(1, 0): [[q, v0[q]] for q in range(n)]},
        registri={f'r{q}': dict(w=16, padrone=[[0, 0, 10 + q]], copie=[]) for q in range(n)})
    m = macchina(doc, istr, conf, seme, sfalsa=3 * V)
    for _ in range(12):
        m.corsa(r.choice([3, 6]))
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def caso_attimo_j(seme, conf):
    """due FPGA che partono a distanza sempre diversa: a volte il lotto di stato è guardato proprio nel ciclo in cui j cambia. Se restasse
    chiuso entrerebbe un periodo dopo, tardi per la prima XRCV: qui, con quel periodo lungo, non ci devono essere pause."""
    L = conf['L']
    lontano = conf['DP'] + 3 * conf.get('DT', 1)                # i registri che allungano lo scambio
    V = 8 * L + 60 + lontano + seme
    doc, istr = a_mano(conf, {(0, 0): [(0, 'ADD', dict(rd=10, a=10, b=1)), (L, 'XSEND', dict(slot=0, a=10))], (1, 0): [(0, 'XRCV', dict(rd=20, posto=0))]},
                       [dict(tipo='stato', da=0, a=1, scadenza=0, voci=[dict(casella=0, stato=['r', 0], posti=[[0, 0]])])], F=2, vcpl=V, Q=4,
                       init=[(1, 7919), (10, 5)], cassetta={(1, 0): [[0, 5]]}, registri={'r': dict(w=16, padrone=[[0, 0, 10]], copie=[])})
    m = macchina(doc, istr, conf, seme, sfalsa=V - 2 * L - 30 - lontano)
    for _ in range(400):
        m.corsa(3)
    assert m.conti['pause'] == 0, f'{m.conti["pause"]} pause: un lotto arrivato in tempo è entrato tardi'
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def caso_attimo_ingresso(seme, conf):
    """come `caso_attimo_j`, con un gruppo di ingressi mandato dall'host: arriva ogni volta un po' più tardi rispetto a j, e un gruppo che resta
    chiuso entra un periodo dopo, cioè tardi per la XRCV del primo ciclo. Con questi trasporti non ci devono essere pause."""
    L, conti = conf['L'], collections.Counter()
    V = 8 * L + 60 + conf['DP'] + 3 * conf.get('DT', 1)
    doc, istr = a_mano(conf, {(0, 0): [(0, 'XRCV', dict(rd=20, posto=0))]},
                       [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])], vcpl=V, Q=2, ingr={'i': dict(w=16)})
    for rit in range(V - 72, V - 8):                           # con Q = 2 il gruppo k parte col credito di k - 2: arriva due trasporti dopo
        m = macchina(doc, istr, conf, seme, ritardo=(rit, rit + 1))
        m.scrivi_ingressi_fermi(ingressi(m, seme)(0))
        m.corsa(24, ingressi(m, seme))
        m.svuota()
        m.confronta_n1()
        conti.update(m.conti)
        assert m.conti['pause'] == 0, f'trasporto {rit}: {m.conti["pause"]} pause: un gruppo arrivato in tempo è entrato tardi'
    return dict(programmi=64, **conti)


def caso_attimo_avvio(seme, conf, giri=40):
    """corse di un Vcycle, una dietro l'altra: il gruppo di ingressi del Vcycle dopo, già mandato dall'host, arriva o si sta scrivendo proprio
    mentre la FPGA si ferma e riparte. È vecchio: non deve entrare né contare, neanche se è guardato nel ciclo in cui cambiano corsa e
    stato, o se le sue ultime parole sono ancora fra la tabella e le cassette."""
    r, L, conti = random.Random(f'avvio {seme}'), conf['L'], collections.Counter()
    for g in range(giri):
        n = r.choice([1, 2, 3, r.randrange(4, 60)])
        x = [(0, 'XRCV', dict(rd=1, posto=0)), (1, 'XRCV', dict(rd=2, posto=n - 1)), (L + 1, 'ADD', dict(rd=3, a=1, b=2)), (2 * L + 1, 'XSEND', dict(slot=0, a=4))]
        doc, istr = a_mano(conf, {(0, 0): x}, [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', q], posti=[[0, q]]) for q in range(n)]),
                                               *(dict(tipo='fermata', da=0, a=a, voci=[dict(casella=0)]) for a in (0, 'host'))],
                           Q=r.choice([2, 3]), ingr={'i': dict(w=16 * n)}, init=[(4, 1)], registri={'s': dict(w=16, padrone=[[0, 0, 3]], copie=[])})
        m = macchina(doc, istr, conf, seme, ritardo=(1, r.choice([3, 60, 120])))
        for k in range(80):
            m.corsa(3, ingressi(m, f'{seme} {g} {k}'), maschera=1)
            if r.random() < .5:
                m.passa(r.randrange(3))
                m.scrivi_ingressi_fermi(ingressi(m, seme)(r.randrange(1000)))
                m.corsa(1)
        m.svuota()
        m.confronta_n1()
        conti.update(m.conti)
    return dict(programmi=giri, **conti)


def _con_X(conf, fai, rit, seme=1):
    """un programma con l'X che il caricatore calcola: `fai(X)` dà (doc, istruzioni, VCPL che serve). Con quell'X lo scambio misurato
    resta sotto, e dopo il primo periodo non ci sono pause (progetto §3)."""
    X, V = 1, 0
    for _ in range(200):
        doc, istr, serve = fai(X, V)
        if serve > doc['vcpl']:
            V = serve
            continue
        try:
            car = carica4.Caricatore(doc, istr, limiti(conf))
            lim = car.scambio_massimo(rit, conf['DP'])
        except carica4.NonAdatto as e:                          # il lavoro della raccolta o della consegna non sta nel periodo
            if 'passi di raccolta in' not in str(e) and 'nessun X' not in str(e):
                raise
            V = doc['vcpl'] * 17 // 16 + 1
            continue
        if lim <= X:
            break
        X = lim
    else:
        return None
    valida(car, seme)
    m = rtl4.Macchina(car, seme, DP=conf['DP'], ritardo=(rit, rit))
    if car.p.ingressi:
        m.scrivi_ingressi_fermi(ingressi(m, seme)(0))
    m.corsa(1)
    una = m.conti['pause']
    m.corsa(12)
    m.svuota()
    m.confronta_n1()
    c = m.conti
    assert c['scambio_max'] <= lim, f'scambio misurato {c["scambio_max"]}, al più {lim}'
    assert c['pause'] == 2 * una, f'pause dopo il primo periodo: {c}'
    return dict(programmi=1, **{k: v for k, v in c.items() if k != 'scambio_max'}, scambio_max=c['scambio_max'] - rit)


def caso_scambio(forma, conf):
    """i casi in cui un lotto di stato o la fermata aspettano di più, trovati dai revisori. `fondo`: tanti XSEND in fondo al periodo, che
    fanno partire tardi i passi di quello dopo. `misto`: un passo che prende insieme valori vecchi e appena arrivati."""
    L, nc, quale, n = conf['L'], conf['NX'] * conf['NY'], forma[0], forma[1]
    fermata, F = 'fermata' in forma, 1 if 'una' in forma else 2

    def fai(X, V):
        ii, lotti, usc = {(0, c): [] for c in range(nc)}, [], {}
        s = max(L, 1 + n)
        if quale == 'fondo':
            n2 = forma[2]
            V = max(V, nc * (n + n2) + 5)
            for c in range(nc):
                ii[(0, c)] = [(1 + q, 'XSEND', dict(slot=1000 * c + q, a=2)) for q in range(n)] + \
                             [(V - L - n2 + q, 'XSEND', dict(slot=1000 * c + 500 + q, a=2)) for q in range(n2)]
                for nome, b, quanti in (('p', 0, n), ('t', 500, n2)):
                    usc[f'{nome}{c}'] = dict(w=16 * quanti, parole=[[0, c, 2]] * quanti)
                    lotti.append([dict(casella=1000 * c + b + q, uscita=[f'{nome}{c}', q]) for q in range(quanti)])
        else:
            V = max(V, 3 * n + 5 * L + 400)
            for c in range(3):
                ii[(0, c)] = [(1 + q, 'XSEND', dict(slot=1000 * c + q, a=2)) for q in range(n)]
                usc[f'o{c}'] = dict(w=32 * n, parole=[[0, 3 if q % 2 else c, 2] for q in range(2 * n)])
                lotti.append([dict(casella=3000 + 3 * (q // 2) + c if q % 2 else 1000 * c + q // 2, uscita=[f'o{c}', q]) for q in range(2 * n)])
            ii[(0, 3)] = [(1 + q, 'XSEND', dict(slot=3000 + q, a=2)) for q in range(3 * n)]
        ii[(0, 0)] += [(0, 'ADD', dict(rd=10, a=10, b=1)), (s, 'XSEND', dict(slot=60000, a=10))]
        lotti = [dict(tipo='uscita', da=0, a='host', voci=v) for v in lotti]
        if fermata:
            lotti += [dict(tipo='fermata', da=0, a=a, voci=[dict(casella=60000)]) for a in (*range(F), 'host')]
            serve = s + L + X
        else:
            scad = max(0, s + L + X - V)
            serve = scad + L
            ii[(1, 0)] = [(scad, 'XRCV', dict(rd=20, posto=0))]
            lotti.append(dict(tipo='stato', da=0, a=1, scadenza=scad, voci=[dict(casella=60000, stato=['r', 0], posti=[[0, 0]])]))
        doc, istr = a_mano(conf, ii, lotti, X=X, Q=4, F=F, vcpl=V, uscite=usc, registri={'r': dict(w=16, padrone=[[0, 0, 10]], copie=[])},
                           cassetta={} if fermata else {(1, 0): [[0, 7]]})
        for k in doc['core']:
            k['init'] = [[1, 3], [2, 9]] + ([[10, 7]] if (k['fpga'], k['core']) == (0, 0) else [])
        return doc, istr, serve
    out = _con_X(conf, fai, 60)
    assert out, 'nessun X'
    return out


def caso_consegna_piena(conf):
    """lotti di stato da 32 parole che vanno tutte a un core: la consegna fa un passo per parola. Se in un periodo non ci sta, il
    caricatore dice che nessun X basta (e i valori restano giusti); se ci sta, l'X calcolato basta."""
    L, nc, nl = conf['L'], conf['NX'] * conf['NY'], 16
    n, ini = 32 * nl, collections.defaultdict(lambda: [[1, 257]])

    def fai(X, V):
        ii, lotti, cas = collections.defaultdict(list), [], collections.defaultdict(list)
        base = max(L, (n + nc - 1) // nc)
        for q in range(n):
            c, k = q % nc, q // nc
            ii[(0, c)] += [(k, 'ADD', dict(rd=100 + k, a=100 + k, b=1)), (base + k, 'XSEND', dict(slot=q, a=100 + k))]
            if [100 + k, q] not in ini[(0, c)]:
                ini[(0, c)].append([100 + k, q])
        s = base + (n - 1) // nc
        V = max(V, s + 2 * L + 2)
        scad = min(max(0, s + L + X - V), V - L)
        for i in range(nl):
            dest, b = i % nc, i // nc * 32
            lotti.append(dict(tipo='stato', da=0, a=1, scadenza=scad,
                              voci=[dict(casella=i * 32 + q, stato=[f'r{i * 32 + q}', 0], posti=[[dest, b + q]]) for q in range(32)]))
            cas[(1, dest)] += [[b + q, i * 32 + q] for q in range(32)]
        for c in range(min(nc, nl)):
            ii[(1, c)] = [(scad, 'XRCV', dict(rd=20, posto=0))]
        doc, istr = a_mano(conf, ii, lotti, X=X, Q=4, F=2, vcpl=V, cassetta=cas,
                           registri={f'r{q}': dict(w=16, padrone=[[0, q % nc, 100 + q // nc]], copie=[]) for q in range(n)})
        for k in doc['core']:
            k['init'] = ini[(k['fpga'], k['core'])]
        return doc, istr, (s + L + X + L + 1) // 2 + 1
    doc, istr, _ = fai(1, 0)
    assert doc['vcpl'] < n
    car = carica4.Caricatore(doc, istr, limiti(conf))
    assert len(car.avvisi) == 1 and 'cicli di consegna' in car.avvisi[0], car.avvisi
    try:
        car.scambio_massimo(60, conf['DP'])
    except carica4.NonAdatto as e:
        assert 'nessun X' in str(e)
    else:
        raise AssertionError('un X per una consegna che non sta nel periodo')
    m = macchina(doc, istr, conf, 1, ritardo=(60, 60))
    m.corsa(20)
    m.svuota()
    out = _con_X(conf, lambda X, V: fai(X, max(V, n + 3 * nl)), 60)      # quanto basta, giusto
    assert out, 'nessun X'
    return out


def caso_sfasate(na, nl, conf):
    """la FPGA 0 parte in ritardo, perché all'avvio aspetta la sua agenda (`na` ingressi con scadenza 0); la 1 no, e aspetta un lotto della 0
    con una consegna lunga (`nl` lotti da 256 posti). Il ritardo della 0 è nell'X calcolato: neanche il secondo periodo ha pause."""
    L = conf['L']

    def fai(X, V):
        V = max(V, 2 * L + X)
        ii = {(0, 0): [(0, 'ADD', dict(rd=10, a=10, b=1)), (L, 'XSEND', dict(slot=0, a=10))], **{(1, c): [(0, 'XRCV', dict(rd=20, posto=0))] for c in range(nl)}}
        lotti = [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', q], posti=[[q % 4, q]])]) for q in range(na)]
        lotti += [dict(tipo='stato', da=0, a=1, scadenza=0, voci=[dict(casella=0, stato=['r', 0], posti=[[c, q] for q in range(256)])]) for c in range(nl)]
        doc, istr = a_mano(conf, ii, lotti, X=X, Q=4, F=2, vcpl=V, registri={'r': dict(w=16, padrone=[[0, 0, 10]], copie=[])}, init=[(1, 3), (10, 7)],
                           ingr={'i': dict(w=16 * na)}, cassetta={(1, c): [[q, 7] for q in range(256)] for c in range(nl)})
        return doc, istr, V
    out = _con_X(conf, fai, 60)
    assert out, 'nessun X'
    return out


def caso_xsend(seme, conf):
    """programmi a caso pieni di XSEND, in lotti di stato a caso e nella fermata, col periodo più corto che l'X calcolato permette."""
    r, L, nc = random.Random(f'xsend {seme}'), conf['L'], conf['NX'] * conf['NY']
    ns, corpo, regs, ini, xs = r.randint(5, 60), {}, {}, collections.defaultdict(list), []
    for f in range(2):
        for c in range(nc):
            n = r.choice([ns, ns, r.randint(1, ns), 0]) if f + c else ns
            k, v = min(n, r.randint(1, 8)), []
            ini[(f, c)].append([1, r.getrandbits(16) | 1])
            for q in range(k):
                v.append((q, 'ADD', dict(rd=100 + q, a=100 + q, b=1)))
                ini[(f, c)].append([100 + q, r.getrandbits(16)])
                regs[f'r{f}_{c}_{q}'] = dict(w=16, padrone=[[f, c, 100 + q]], copie=[])
            t, fitto = k + L - 1, r.choice([1, 1, .6])
            for i in range(n):
                t += 1
                while r.random() > fitto:
                    t += 1
                q = r.randrange(k)
                v.append((t, 'XSEND', dict(slot=1000 * c + i, a=100 + q)))
                xs.append((f, c, 1000 * c + i, q))
            corpo[(f, c)] = v
    fermata, dove = r.random() < .5, r.randrange(corpo[(0, 0)][-1][0] + 2)
    if fermata:                                                 # al suo posto a caso, prima, in mezzo o dopo gli altri
        occ = {t for t, *_ in corpo[(0, 0)]}
        dove = next(t for t in range(dove, 10 ** 6) if t not in occ)
        corpo[(0, 0)].append((dove, 'XSEND', dict(slot=60000, a=2)))
        ini[(0, 0)].append([2, r.getrandbits(16)])
    posti, lotto, cas, nl = collections.Counter(), collections.defaultdict(list), collections.defaultdict(list), r.randint(1, 12)
    for f, c, slot, q in xs:
        g, cc = 1 - f, r.randrange(nc)
        if posti[(g, cc)] < 256:
            lotto[(f, r.randrange(nl), r.randrange(2))].append(dict(casella=slot, stato=[f'r{f}_{c}_{q}', 0], posti=[[cc, posti[(g, cc)]]]))
            cas[(g, cc)].append([posti[(g, cc)], ini[(f, c)][1 + q][1]])
            posti[(g, cc)] += 1
    mandati = {z['casella'] + 10 ** 6 * f for (f, *_), v in lotto.items() for z in v}
    corpo = {fc: [x for x in v if x[1] != 'XSEND' or x[2]['slot'] == 60000 or x[2]['slot'] + 10 ** 6 * fc[0] in mandati] for fc, v in corpo.items()}
    lotti = [dict(tipo='stato', da=f, a=1 - f, scadenza=s, voci=r.sample(v, len(v)) if r.random() < .5 else v) for (f, _i, s), v in lotto.items()]
    lotti += [dict(tipo='fermata', da=0, a=a, voci=[dict(casella=60000)]) for a in (0, 1, 'host')] if fermata else []
    r.shuffle(lotti)
    fine, libero = max(t for v in corpo.values() for t, *_ in v), r.choice([1, 2, 11, 60])

    def fai(X, V):
        V = max(V, fine + L + libero)
        ii = {fc: list(v) for fc, v in corpo.items()}
        for fc, pp in cas.items():
            occ = {t for t, *_ in ii[fc]}
            vuoti = [t for t in range(1, V - L + 1) if t not in occ]
            ii[fc] += [(t, 'XRCV', dict(rd=500 + i, posto=pp[i][0])) for i, t in enumerate(vuoti[:len(pp)])]
        doc, istr = a_mano(conf, ii, lotti, X=X, Q=4, F=2, vcpl=V, registri=regs, cassetta=cas)
        for k in doc['core']:
            k['init'] = ini[(k['fpga'], k['core'])]
        ultimi = {(f, x[2]['slot']): x[0] for (f, _c), v in ii.items() for x in v if x[1] == 'XSEND'}
        serve = max(ultimi[(x['da'], z['casella'])] + L + X - (x.get('scadenza', 0)) for x in lotti for z in x['voci'])
        return doc, istr, serve
    try:
        return _con_X(conf, fai, r.choice([1, 30, 120]), seme) or dict(saltati=1)
    except carica4.NonAdatto:                                   # code oltre XF
        return dict(saltati=1)


# ---------------------------------------------------------------------------------------------------- ai limiti dichiarati (§2.7)
def _limite(doc, istr, conf, corse=(3, 1, 4), **par):
    m = macchina(doc, istr, conf, 1, **par)
    inp = ingressi(m, 1) if doc['ingressi'] else None
    for N in corse:
        m.corsa(N, inp)
    m.svuota()
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def limite_programma():
    """4.096 parole di programma in un periodo pieno."""
    conf, n = CONF[0], 4096
    x = [(q, 'ADD', dict(rd=10 + q % 1700, a=1, b=2)) for q in range(n - 1)] + [(n - 1, 'ADD', dict(rd=5, a=5, b=1))]
    doc, istr = a_mano(conf, {(0, 0): x}, [], vcpl=n - 1 + conf['L'], init=[(1, 3), (2, 7), (5, 0)],
                       registri={'r': dict(w=16, padrone=[[0, 0, 5]], copie=[])})
    return _limite(doc, istr, conf)


def limite_periodo():
    """VCPL 65.535, con un NOP di più di 65.000 cicli."""
    x = [(0, 'ADD', dict(rd=5, a=5, b=1)), (65530, 'ADD', dict(rd=6, a=6, b=1))]
    doc, istr = a_mano(CONF[0], {(0, 0): x}, [], vcpl=65535, init=[(1, 3), (6, 0), (5, 0)],
                       registri={n: dict(w=16, padrone=[[0, 0, q]], copie=[]) for n, q in (('r', 5), ('s', 6))})
    return _limite(doc, istr, CONF[0])


def limite_memoria(W):
    """prima e ultima parola, e quelle in mezzo, di memorie di ogni misura (anche non potenze di 2)."""
    conf, L = CONF[0], CONF[0]['L']
    ind = sorted({0, W - 1, W // 2, min(W - 1, 64), min(W - 1, 127)})
    n = len(ind)
    x = [(k, 'LLD', dict(rd=20 + k, a=2, base=q)) for k, q in enumerate(ind)]
    x += [(n + L + k, 'ADD', dict(rd=40 + k, a=20 + k, b=3)) for k in range(n)]
    x += [(2 * (n + L) + k, 'LST', dict(a=3 if q >= 3 else 2, base=q - 3 if q >= 3 else q, b=40 + k, c=3)) for k, q in enumerate(ind)]
    doc, istr = a_mano(conf, {(0, 1): x}, [])
    doc['W'], doc['core'][1]['init'] = W, [[2, 0], [3, 3]]
    doc['memorie'] = {'m': dict(fpga=0, core=1, base=0, w=16, parole_per_voce=1, profondita=W)}
    doc['loadable'] = ['m']
    return _limite(doc, istr, conf)


def limite_indice():
    """indirizzi di memoria tutti dal registro, fino a 32.767 (la base è 0)."""
    conf, L, ind = CONF[0], CONF[0]['L'], [0, 63, 64, 255, 256, 4095, 4096, 16384, 32767]
    n = len(ind)
    x = [(k, 'LLD', dict(rd=20 + k, a=100 + k, base=0)) for k in range(n)]
    x += [(n + L + k, 'ADD', dict(rd=40 + k, a=20 + k, b=200 + k)) for k in range(n)]
    x += [(2 * (n + L) + k, 'LST', dict(a=100 + k, base=0, b=40 + k, c=3)) for k in range(n)]
    doc, istr = a_mano(conf, {(0, 1): x}, [])
    doc['W'], doc['core'][1]['init'] = 32768, [[3, 1]] + [[100 + k, q] for k, q in enumerate(ind)] + [[200 + k, k + 1] for k in range(n)]
    doc['memorie'] = {'m': dict(fpga=0, core=1, base=0, w=16, parole_per_voce=1, profondita=32768)}
    doc['loadable'] = ['m']
    return _limite(doc, istr, conf)


def limite_tabelle():
    """più di 2.048 passi di raccolta e di consegna: una parola per passo."""
    conf, nc, n = CONF[3], 12, 250
    L = conf['L']
    ii = {(0, k): [(q, 'XRCV', dict(rd=100 + q, posto=q)) for q in range(n)] +
          [(n + L + q, 'XSEND', dict(slot=1000 * k + q, a=100 + q)) for q in range(n)] for k in range(nc)}
    lotti = [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', k * n + q], posti=[[k, q]]) for k in range(nc) for q in range(n)])]
    lotti += [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1000 * k + q, uscita=[f'o{k}', q]) for q in range(n)]) for k in range(nc)]
    doc, istr = a_mano(conf, ii, lotti, Q=2, vcpl=4000, ingr={'i': dict(w=16 * n * nc)},
                       uscite={f'o{k}': dict(w=16 * n, parole=[[0, k, 100 + q] for q in range(n)]) for k in range(nc)})
    car = carica4.Caricatore(doc, istr, limiti(conf))
    assert len(car.raccolta[0]) > 2048 and len(car.consegna[0]) > 2048, (len(car.raccolta[0]), len(car.consegna[0]))
    return _limite(doc, istr, conf)


def limite_corsa():
    """70.000 Vcycle in una corsa, e una da 2^32 - 1 fermata dalla maschera (ISA §2.6)."""
    conf, L = CONF[0], CONF[0]['L']
    r = {'r': dict(w=16, padrone=[[0, 0, 10]], copie=[])}
    m = macchina(*a_mano(conf, {(0, 0): [(0, 'ADD', dict(rd=10, a=10, b=1))]}, [], vcpl=L, init=[(1, 1), (10, 0)], registri=r), conf, 1)
    m.corsa(70000)
    assert m.j == 70000 and m.leggi_registro('r') == 70000 & 0xFFFF
    m.confronta_n1()
    x = [(0, 'ADD', dict(rd=10, a=10, b=1)), (L, 'SLICE', dict(rd=11, a=10, lo=9, w=1)), (2 * L, 'XSEND', dict(slot=0, a=11))]
    m = macchina(*a_mano(conf, {(0, 0): x}, [dict(tipo='fermata', da=0, a=a, voci=[dict(casella=0)]) for a in (0, 'host')], vcpl=40,
                         init=[(1, 1), (10, 0)], registri=r), conf, 1)
    m.corsa(2 ** 32 - 1, maschera=1)
    assert m.j == 512, m.j
    m.corsa(300)
    m.svuota()
    m.confronta_n1()
    return dict(programmi=2, **m.conti)


def limite_coda(n):
    """n XSEND per core in fondo al periodo, un passo per parola: l'ultimo passo cade a ogni distanza dalla fine del periodo."""
    conf, L, nc, k = CONF[0], CONF[0]['L'], 4, 0
    for V in range(max(4 * n + 1, 2 * L + n + 1), 4 * n + 30):
        ii = {(0, c): [(0, 'ADD', dict(rd=10, a=10, b=11))] + [(V - L - n + q, 'XSEND', dict(slot=100 * c + q, a=20 + q)) for q in range(n)]
              for c in range(nc)}
        doc, istr = a_mano(conf, ii, [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=100 * c + q, uscita=[f'o{c}', q]) for q in range(n)])
                                      for c in range(nc)], Q=4, vcpl=V, uscite={f'o{c}': dict(w=16 * n, parole=[[0, c, 20 + q] for q in range(n)])
                                                                               for c in range(nc)},
                           registri={f'r{c}': dict(w=16, padrone=[[0, c, 10]], copie=[]) for c in range(nc)})
        for z in doc['core']:
            z['init'] = [[11, 1], [10, 0]] + [[20 + q, 100 * z['core'] + q] for q in range(n)]
        m = macchina(doc, istr, conf, 1)
        m.corsa(6)
        m.corsa(1)
        m.svuota()
        m.confronta_n1()
        k += 1
    return dict(programmi=k, **m.conti)


def limite_lungo():
    """VCPL 65.535 con scadenze, XRCV, XSEND e fermata oltre il ciclo 32.768 e oltre il 61.440, su due FPGA."""
    conf, V = CONF[0], 65535
    L = conf['L']
    ii = lambda f: [*((q, 'XSEND', dict(slot=q, a=30 + q)) for q in range(3)), (33000, 'XRCV', dict(rd=20, posto=0)), (33010, 'XRCV', dict(rd=21, posto=1)),
                    (33020, 'ADD', dict(rd=22, a=20, b=21)), (62000, 'XRCV', dict(rd=23, posto=2)), (62010, 'XRCV', dict(rd=24, posto=3)),
                    (62020, 'ADD', dict(rd=25, a=23, b=24)), (62030, 'ADD', dict(rd=10, a=10, b=25)), (V - L - 300, 'XSEND', dict(slot=100, a=10)),
                    (V - L - 299, 'XSEND', dict(slot=101, a=22)), *([(V - L - 298, 'XSEND', dict(slot=102, a=3))] if f == 0 else [])]
    lotti = [dict(tipo='fermata', da=0, a=a, voci=[dict(casella=102)]) for a in (0, 1, 'host')]
    for f in range(2):
        lotti += [dict(tipo='stato', da=f, a=1 - f, scadenza=62000, voci=[dict(casella=100, stato=[f'r{f}', 0], posti=[[0, 2]])]),
                  dict(tipo='ingresso', da='host', a=f, scadenza=33000, voci=[dict(ingresso=[f'i{f}', q], posti=[[0, q]]) for q in range(2)]),
                  dict(tipo='ingresso', da='host', a=f, scadenza=62010, voci=[dict(ingresso=[f'z{f}', 0], posti=[[0, 3]])]),
                  dict(tipo='uscita', da=f, a='host', voci=[dict(casella=101, uscita=[f'o{f}', 0])]),
                  dict(tipo='uscita', da=f, a='host', voci=[dict(casella=q, uscita=[f'c{f}', q]) for q in range(3)])]
    doc, istr = a_mano(conf, {(f, 0): ii(f) for f in range(2)}, lotti, F=2, Q=2, vcpl=V,
                       ingr={**{f'i{f}': dict(w=32) for f in range(2)}, **{f'z{f}': dict(w=16) for f in range(2)}},
                       registri={f'r{f}': dict(w=16, padrone=[[f, 0, 10]], copie=[]) for f in range(2)},
                       uscite={**{f'o{f}': dict(w=16, parole=[[f, 0, 22]]) for f in range(2)},
                               **{f'c{f}': dict(w=48, parole=[[f, 0, 30 + q] for q in range(3)]) for f in range(2)}},
                       cassetta={(f, 0): [[2, 5 + 1 - f]] for f in range(2)})
    for k in doc['core']:
        if k['core'] == 0:
            k['init'] = [[10, 5 + k['fpga']], [30, 1], [31, 2], [32, 3]] + ([[3, 1]] if k['fpga'] == 0 else [])
    return _limite(doc, istr, conf, corse=(2, 1), ritardo=(1, 100), sfalsa=50)


def limite_agenda():
    """un lotto che arriva fra le due scadenze, 300 e 1.030: il motore deve aspettare alla seconda. Con 10 bit di ciclo aspetterebbe al 6 del
    periodo, prima che serva, e a 1.030 leggerebbe un valore vecchio."""
    conf, V = CONF[0], 5000
    a = [(300, 'ADD', dict(rd=10, a=10, b=1)), (301, 'ADD', dict(rd=11, a=11, b=1)), (310, 'XSEND', dict(slot=0, a=10)), (4000, 'XSEND', dict(slot=1, a=11))]
    b = [(300, 'XRCV', dict(rd=20, posto=0)), (1030, 'XRCV', dict(rd=21, posto=1))]
    doc, istr = a_mano(conf, {(0, 0): a, (1, 0): b}, [dict(tipo='stato', da=0, a=1, scadenza=(300, 1030)[i], voci=[
        dict(casella=i, stato=[f'r{i}', 0], posti=[[0, i]])]) for i in (0, 1)], F=2, Q=2, vcpl=V, init=[(1, 7), (10, 100), (11, 200)],
        registri={f'r{i}': dict(w=16, padrone=[[0, 0, 10 + i]], copie=[]) for i in (0, 1)}, cassetta={(1, 0): [[0, 100], [1, 200]]})
    return _limite(doc, istr, conf, ritardo=(4800, 4800))


def limite_ritorno():
    """DT = 12: la corsa finisce con l'ultimo valore ancora in viaggio fra la coda e la raccolta, e la dopo comincia subito."""
    conf = LONTANI
    x = [(0, 'ADD', dict(rd=10, a=10, b=1)), (3, 'ADD', dict(rd=11, a=10, b=1)), (17, 'XSEND', dict(slot=0, a=11))]
    doc, istr = a_mano(conf, {(0, 0): x}, [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=0, uscita=['o', 0])])], Q=4, vcpl=20,
                       uscite={'o': dict(w=16, parole=[[0, 0, 11]])}, init=[(10, 3), (1, 1)], registri={'r': dict(w=16, padrone=[[0, 0, 10]], copie=[])})
    return _limite(doc, istr, conf, corse=(1, 2, 1, 3, 1, 1))


def limite_fila():
    """una coda degli XSEND con più di 256 valori, contati e visti."""
    conf, n = CONF[0], 150
    L, quanti = conf['L'], lambda c: n if c else 420
    chi = lambda q: 100 + q % 50 if q % 3 else 11
    ii = {(0, c): [(0, 'ADD', dict(rd=11, a=10, b=1)), (1, 'ADD', dict(rd=10, a=10, b=1))] +
          [(L + 2 + q, 'XSEND', dict(slot=1000 * c + q, a=chi(q))) for q in range(quanti(c))] for c in range(4)}
    lotti = [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1000 * c + q, uscita=[f'o{c}', q]) for q in range(quanti(c))]) for c in (1, 2, 3, 0)]
    doc, istr = a_mano(conf, ii, lotti, Q=2, vcpl=1500, registri={f'r{c}': dict(w=16, padrone=[[0, c, 10]], copie=[]) for c in range(4)},
                       uscite={f'o{c}': dict(w=16 * quanti(c), parole=[[0, c, chi(q)] for q in range(quanti(c))]) for c in range(4)})
    for k in doc['core']:
        k['init'] = [[1, 3], [10, k['core']]] + [[100 + q, 1000 * k['core'] + q] for q in range(50)]
    m = macchina(doc, istr, conf, 1)
    m.corsa(4)
    m.svuota()
    m.confronta_n1()
    assert m.car.picco[0] >= m.riempimento_max() > 256, (m.car.picco[0], m.riempimento_max())
    return dict(programmi=1, **m.conti)


def limite_primi():
    """12 lotti di ingresso da 80 parole, ognuno a un core solo: l'ultimo comincia al passo 880 della consegna."""
    ii = {(0, c): [(300 + q, 'XRCV', dict(rd=100 + q, posto=q)) for q in range(240)] for c in range(4)}
    lotti = [dict(tipo='ingresso', da='host', a=0, scadenza=300, voci=[dict(ingresso=[f'i{g}', q], posti=[[g % 4, g // 4 * 80 + q]]) for q in range(80)])
             for g in range(12)]
    return _limite(*a_mano(CONF[0], ii, lotti, Q=2, vcpl=1400, ingr={f'i{g}': dict(w=1280) for g in range(12)}), CONF[0], ritardo=(1, 300))


def limite_righe():
    """un lotto da 255 righe in uscita e uno in ingresso, Q = 4: 1.020 righe sulle 1.024 di ogni memoria."""
    conf, r = CONF[3], random.Random(5)
    L, nc, n = conf['L'], 12, 680
    tot = nc * n                                                # 8.160 = 255 x 32
    istr = {(0, c): [(0, 'XRCV', dict(rd=1, posto=7)), (1, 'XRCV', dict(rd=9, posto=8)), (2, 'ADD', dict(rd=10, a=10, b=2))] +
            [(L + 4 + 2 * q, 'XSEND', dict(slot=1000 * c + q, a=300 + q % 7 if q % 5 == 0 else 1 if q % 3 else 9)) for q in range(n)]
            for c in range(nc)}
    vi = [dict(ingresso=['i', q], posti=[]) for q in range(tot)]
    for c in range(nc):
        for posto in (7, 8):
            vi[r.choice([0, 31, 32, tot - 1 - c * 2 - posto, r.randrange(tot), 128 * 32 + c])]['posti'].append([c, posto])
    lotti = [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1000 * c + q, uscita=[f'o{c}', q]) for q in range(n) for c in range(nc)]),
             dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=vi)]
    doc, istr = a_mano(conf, istr, lotti, Q=4, vcpl=2 * n + 3 * L + 40, ingr={'i': dict(w=16 * tot)}, uscite={
        f'o{c}': dict(w=16 * n, parole=[[0, c, 300 + q % 7 if q % 5 == 0 else 1 if q % 3 else 9] for q in range(n)]) for c in range(nc)},
        registri={f'r{c}': dict(w=16, padrone=[[0, c, 10]], copie=[]) for c in range(nc)})
    for k in doc['core']:
        k['init'] = [[2, 257], [10, k['core']]] + [[300 + q, r.getrandbits(16)] for q in range(7)]
    return _limite(doc, istr, conf, pronta=.3, ritardo=(1, 200))


def limite_lotti(seme):
    """64 lotti in arrivo e 64 in partenza su ogni FPGA, Q = 4, porte e crediti lenti: la coda dei lotti da mandare si riempie."""
    conf, r = CONF[0], random.Random(f'lotti {seme}')
    L, nc = conf['L'], 4
    istr, lotti, regs = {}, [], {}
    for f in range(2):
        for c in range(nc):
            v = [(q, 'ADD', dict(rd=100 + q, a=100 + q, b=1)) for q in range(16)]
            v += [(16 + L + q, 'XSEND', dict(slot=100 * c + q, a=100 + q)) for q in range(16)]
            v += [(40 + L + q, 'XRCV', dict(rd=10 + q, posto=q)) for q in range(16)]
            istr[(f, c)] = v
            for q in range(16):
                regs[f'r{f}_{c}_{q}'] = dict(w=16, padrone=[[f, c, 100 + q]], copie=[])
                lotti.append(dict(tipo='stato', da=f, a=1 - f, scadenza=0, voci=[dict(casella=100 * c + q, stato=[f'r{f}_{c}_{q}', 0], posti=[[c, q]])]))
    r.shuffle(lotti)
    v0 = lambda f, c, q: 1000 * f + 100 * c + q
    doc, istr = a_mano(conf, istr, lotti, Q=4, F=2, vcpl=90, registri=regs,
                       cassetta={(f, c): [[q, v0(1 - f, c, q)] for q in range(16)] for f in range(2) for c in range(nc)})
    for k in doc['core']:
        k['init'] = [[1, 257]] + [[100 + q, v0(k['fpga'], k['core'], q)] for q in range(16)]
    return _limite(doc, istr, conf, corse=(12, 1, 6), pronta=.2, ritardo=(1, 300))


def limite_uscite():
    """64 lotti di uscita con Q = 4 verso un host che non aspetta nessuno: più di 64 lotti nella fila da mandare."""
    conf = CONF[0]
    L, nc = conf['L'], 4
    istr = {(0, c): [(q, 'ADD', dict(rd=100 + q, a=10, b=200 + q)) for q in range(16)] + [(17, 'ADD', dict(rd=10, a=10, b=1))] +
            [(20 + L + q, 'XSEND', dict(slot=100 * c + q, a=100 + q)) for q in range(16)] for c in range(nc)}
    lotti = [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=100 * c + q, uscita=[f'o{c}_{q}', 0])]) for q in range(16) for c in range(nc)]
    doc, istr = a_mano(conf, istr, lotti, Q=4, vcpl=90, uscite={f'o{c}_{q}': dict(w=16, parole=[[0, c, 100 + q]]) for c in range(nc) for q in range(16)},
                       registri={f'r{c}': dict(w=16, padrone=[[0, c, 10]], copie=[]) for c in range(nc)})
    for k in doc['core']:
        k['init'] = [[1, 257], [10, 7]] + [[200 + q, q + 64 * k['core']] for q in range(16)]
    return _limite(doc, istr, conf, corse=(12, 6), pronta=.05, ritardo=(1, 300))


def limite_senza_posti(Q):
    """un lotto di ingresso che nessun core legge (ISA §8), prima di uno che si legge."""
    conf, L = CONF[0], CONF[0]['L']
    x = [(q, 'XRCV', dict(rd=1 + q, posto=q)) for q in range(3)] + [(3 + L, 'ADD', dict(rd=10, a=1, b=2)), (3 + 2 * L, 'XSEND', dict(slot=0, a=10))]
    lotti = [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=[n, q], posti=[[0, q]] if n == 'i' else []) for q in range(3)])
             for n in 'zi'] + [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=0, uscita=['o', 0])])]
    doc, istr = a_mano(conf, {(0, 0): x}, lotti, Q=Q, uscite={'o': dict(w=16, parole=[[0, 0, 10]])}, ingr={'i': dict(w=48), 'z': dict(w=48)})
    return _limite(doc, istr, conf, ritardo=(1, 20 * Q))


def limite_fpga(seme):
    """otto FPGA, tutti i lotti fra loro."""
    doc, istr, _ = denso4.genera(seme, F=8, NX=2, NY=2, L=4, registri=10)
    return _limite(doc, istr, CONF[0], ritardo=(1, 60), sfalsa=100, pronta=.5)


SCAMBIO = [(('fondo', 40, 40), CONF[3]), (('fondo', 20, 60), CONF[3]), (('fondo', 30, 30), CONF[0]), (('misto', 20), CONF[0]),
           (('misto', 100), CONF[0]), (('misto', 60), CONF[1]), (('fondo', 40, 40, 'fermata', 'una'), CONF[3]),
           (('fondo', 40, 5, 'fermata'), CONF[3]), (('fondo', 30, 30, 'fermata', 'una'), CONF[0]), (('misto', 60, 'fermata'), CONF[1])]
LIMITE = [(limite_programma, ()), (limite_periodo, ()), *((limite_memoria, (W,)) for W in (1, 100, 32768)), (limite_righe, ()),
          (limite_indice, ()), (limite_tabelle, ()), (limite_corsa, ()), (limite_lungo, ()), (limite_agenda, ()),
          (limite_ritorno, ()), (limite_fila, ()), (limite_primi, ()), *((limite_coda, (n,)) for n in (1, 2, 5, 9)),
          *((limite_lotti, (s,)) for s in range(3)), (limite_uscite, ()), *((limite_senza_posti, (q,)) for q in (1, 4)),
          *((limite_fpga, (s,)) for s in range(4))]


def caso_comandi(seme, conf):
    """comandi dell'host a motore in corsa (ISA §6.1): non fanno niente e accendono il bit 0; le letture dei registri della
    macchina vanno. A motore fermo il bit si spegne scrivendoci 1."""
    r = random.Random(f'comandi {seme}')
    doc, istr, _ = denso4.genera(seme, F=1, NX=conf['NX'], NY=conf['NY'], L=conf['L'])
    m = macchina(doc, istr, conf, seme)
    reg = lambda n: a_macchina(carica4.Z_REG, n)
    c = r.randrange(conf['NX'] * conf['NY'])
    vietati = [(1, a_core(c, 0, r.randrange(2048)), 0x1ABCD), (1, a_core(c, 1, r.randrange(64)), 0xABCD),
               (1, a_core(c, 2, r.randrange(8)), 0), (1, a_core(c, 3, 32), 1), (1, a_core(c, 3, 33), 2), (1, a_core(c, 3, r.randrange(32)), 0),
               (1, a_core(c, 3, 8192 + r.randrange(512)), 0xABCD), (0, a_core(c, 0, 5), 0),
               (1, reg(carica4.M_VCPL), 3), (1, reg(carica4.M_AVVIO), 99), (1, reg(carica4.M_J), 5), (1, reg(carica4.M_N), 1),
               (1, reg(carica4.M_MASCHERA), 0xFFFF), (1, reg(carica4.M_CORSA), 9), (1, reg(carica4.M_FERMI), 1),
               (1, reg(carica4.M_FERMATA), 0), (1, reg(carica4.M_NAGENDA), 0), (1, reg(carica4.M_NRACCOLTA), 0),
               (1, reg(carica4.M_NSTATO), 9), (1, reg(carica4.M_RND), 0), (1, reg(carica4.M_Q), 7), (1, reg(carica4.M_ERRORI), 0xFF),
               *((1, a_macchina(z, 0), 0xFFFFFFFFFFFFFFFF) for z in range(1, 6))]
    inp = ingressi(m, seme)
    m.comando(0, 9, 0, reg(carica4.M_STATO))                    # una lettura della macchina in corsa non è un errore
    m.corsa(1, inp)
    assert m.leggi_host(0, reg(carica4.M_ERRORI)) == 0, 'una lettura permessa accende un errore'
    m.errori_ammessi(True)
    quando = 8
    for s, a, d in vietati:
        m.comando(0, quando, s, a, d)
        quando += r.randint(1, 4)
    stato = m.comando(0, 40, 0, reg(carica4.M_STATO))
    j = m.comando(0, m.p.vcpl * 3 + 60, 0, reg(carica4.M_J))
    m.corsa(8 + quando // m.p.vcpl, inp)
    assert m.letto(stato) == 2, 'lettura dello stato in corsa'
    assert m.letto(j) in (3, 4, 5), m.letto(j)
    assert m.leggi_host(0, reg(carica4.M_ERRORI)) == 1, 'comando vietato non segnalato'
    m.scrivi_host(0, [(reg(carica4.M_ERRORI), 0xFE)])
    assert m.leggi_host(0, reg(carica4.M_ERRORI)) == 1, 'il bit 0 si è spento scrivendo gli altri'
    m.scrivi_host(0, [(reg(carica4.M_ERRORI), 1)])
    assert m.leggi_host(0, reg(carica4.M_ERRORI)) == 0
    m.errori_ammessi(False)
    m.corsa(3, inp)
    assert m.leggi_host(0, reg(carica4.M_FERMI)) == 0
    m.scrivi_ingressi_fermi(inp(0))
    t0, t1 = (m.comando(0, x, 0, reg(carica4.M_CICLO)) for x in (20, 32))
    mas = 0x5A5A if m.p.ferma else 0
    m.corsa(3, maschera=mas)
    assert 0 < (m.letto(t1) - m.letto(t0)) % m.p.vcpl <= 12, (m.letto(t0), m.letto(t1))
    assert m.leggi_host(0, reg(carica4.M_FERMI)) == 1 and m.leggi_host(0, reg(carica4.M_MASCHERA)) == mas
    m.confronta_n1()
    # i registri della macchina si rileggono come sono stati scritti
    for n in (carica4.M_VCPL, carica4.M_FERMATA, carica4.M_NAGENDA, carica4.M_NRACCOLTA, carica4.M_NSTATO, carica4.M_RND, carica4.M_Q):
        atteso = dict((a, d) for a, d in m.car.scritture(0))[reg(n)]
        assert m.leggi_host(0, reg(n)) == atteso, n
    assert m.leggi_host(0, reg(carica4.M_FATTI)) == m.conti['vcycle'] and m.leggi_host(0, reg(carica4.M_STATO)) == 0
    assert m.leggi_host(0, reg(carica4.M_CORSA)) == 4 and m.leggi_host(0, reg(carica4.M_N)) == 3
    for (f, c), w in istr.items():
        assert [m.leggi_host(0, a_core(c, 2, i)) for i in range(len(w))] == w, 'programma riletto diverso'
        k = m.p.core[(f, c)]
        assert [m.leggi_host(0, a_core(c, 3, i)) for i in (*range(32), 32, 33)] == [*k['tabella'], len(w), k['Rd']]
        for x in (0, 1791, 1792, 2047, *(r.randrange(2048) for _ in range(20))):       # valore e riporto, tutti e due i banchi
            m._scrivi_reg(0, c, x, r.getrandbits(17))
        for x in (0, 63):
            m._scrivi_mem(0, c, x, r.getrandbits(16))
    m.confronta_n1()                                            # niente corse dopo: i registri sono a caso
    return dict(programmi=1, comandi=len(vietati), **m.conti)


def caso_errori(seme, conf, quale):
    """i segnali di errore si accendono: si carica apposta un programma o una tabella sbagliata."""
    doc, istr, _ = denso4.genera(seme, F=1, NX=conf['NX'], NY=conf['NY'], L=conf['L'], fermata=False)
    m = macchina(doc, istr, conf, seme)
    N, L = conf['NX'] * conf['NY'], conf['L']
    if quale == 'arrivo':                                       # chi riceve crede che i posti siano meno di Q
        doc, istr, _ = denso4.genera(seme, F=2, NX=conf['NX'], NY=conf['NY'], L=L, Q=4)
        m = macchina(doc, istr, conf, seme, sfalsa=2000)
        m.scrivi_host(1, [(a_macchina(0, carica4.M_Q), 1)])
        m.errori_ammessi(True)
        try:
            m.corsa(20, ingressi(m, seme))
        except rtl4.DifferenzaRTL:
            pass
        assert m.leggi_host(1, a_macchina(0, carica4.M_ERRORI)) & 128, 'un lotto oltre Q non è segnalato'
        return dict(programmi=1)
    send = lambda t, a: [ISA.codifica(TAB, 'NOP', n=x) for x in (t,) if x] + [ISA.codifica(TAB, 'SEND', core=a, rd=2000, a=1, u=0)]
    nuovo = {c: [] for c in range(N)}
    scritture, bit = [(a_macchina(0, carica4.M_NRACCOLTA), 0)], {'lunga': 4, 'x': 1, 'y': 2, 'arrivi': 3, 'vuota': 4, 'piena': 5, 'secca': 6, 'arrivo': 7}[quale]
    if quale == 'x':                                            # 0 -> 2 e 1 -> 2 sullo stesso collegamento nello stesso ciclo
        nuovo[0], nuovo[1] = send(0, 2), send(1, 2)
    elif quale == 'y':
        nuovo[0], nuovo[conf['NX']] = send(0, 2 * conf['NX']), send(1, 2 * conf['NX'])
    elif quale == 'arrivi':
        nuovo[0], nuovo[1] = send(0, 1), send(1, 1)
    elif quale == 'vuota':                                      # più parole dei cicli del periodo
        nuovo[0] = [ISA.codifica(TAB, 'NOP', n=1)] * 40
    elif quale == 'lunga':                                      # il periodo finisce in mezzo a un NOP
        nuovo[0] = [ISA.codifica(TAB, 'SET', rd=1, v=1, u=0), ISA.codifica(TAB, 'NOP', n=39), ISA.codifica(TAB, 'SET', rd=2, v=1, u=0)]
    elif quale == 'piena':
        nuovo[0] = [ISA.codifica(TAB, 'XSEND', slot=0, a=0, u=0)] * (m.car.lim['XF'] + 1)
    elif quale == 'secca':
        scritture += [(a_macchina(2, k), w) for k, w in enumerate(m.car.parole_raccolta((0, 0, 0, False, [(0, True, 0)])))]
        scritture += [(a_macchina(0, carica4.M_NRACCOLTA), 1)]
    scritture += [(a_core(c, 2, i), x) for c, w in nuovo.items() for i, x in enumerate(w)]
    scritture += [(a_core(c, 3, 32), len(w)) for c, w in nuovo.items()]
    scritture += [(a_macchina(0, carica4.M_NAGENDA), 0), (a_macchina(0, carica4.M_VCPL), len(nuovo[0]) + L + 8 if quale not in ('vuota', 'lunga') else 30)]
    m.scrivi_host(0, scritture)
    m.errori_ammessi(True)
    m.solo_rtl(2)
    e = m.leggi_host(0, a_macchina(0, carica4.M_ERRORI))
    assert e == 1 << bit, f'{quale}: errori {e:#x}, atteso il bit {bit}'
    return dict(programmi=1)


def caso_rifiuti(_seme, conf):
    """§2.7 del progetto: quello che il caricatore rifiuta, e quello al limite che accetta."""
    L = conf['L']
    vuoto = lambda **k: a_mano(conf, {(0, 0): [(0, 'SET', dict(rd=1, v=1))]}, [], **k)

    def rifiuta(doc, istr, pezzo, lim=None):
        try:
            carica4.Caricatore(doc, istr, dict(limiti(conf), **(lim or {})))
        except carica4.NonAdatto as e:
            assert pezzo in str(e), f'{pezzo!r} non è in {e}'
            return
        raise AssertionError(f'accettato: {pezzo}')
    d, i = vuoto()
    car = carica4.Caricatore(d, i, limiti(conf))
    # il core costruito e il programma devono andare d'accordo: ogni misura cambiata si rifiuta, o si accetta se è più grande
    letto = rtl4.Macchina(car, DP=conf['DP']).leggi_host
    reg = {a: letto(0, a) for a in (*(a_macchina(carica4.Z_REG, x) for x in (carica4.M_MISURE, carica4.M_MISURE2, carica4.M_MISURE3)),
                                    *(a_core(c, carica4.SP_CTL, carica4.CTL_MEM) for c in range(conf['NX'] * conf['NY'])))}
    lim = car.lim
    m1, m2, m3 = (a_macchina(carica4.Z_REG, x) for x in (carica4.M_MISURE, carica4.M_MISURE2, carica4.M_MISURE3))
    assert reg[m1] == L | conf['NX'] << 8 | conf['NY'] << 16 | 64 << 24 | lim['CP'] << 40, hex(reg[m1])
    assert reg[m2] == lim['CN'] | lim['NLOT'] << 8 | lim['NAG'] << 16 | lim['XF'] << 32 | lim['NRIGHE'] << 48, hex(reg[m2])
    assert reg[m3] == lim['NRAC'] | lim['NCON'] << 16 | 4096 << 32 | lim['DT'] << 48 | conf['DP'] << 56, hex(reg[m3])
    car.controlla_misure(reg.get)
    uguali = [(m1, 0), (m1, 8), (m1, 16), (m2, 0), (m3, 48)]
    almeno = [(m1, 24), (m1, 40), (m2, 8), (m2, 16), (m2, 48), (m3, 0), (m3, 16)]
    casi = [(a, reg[a] + s * (1 << b), False) for a, b in uguali for s in (1, -1)] + \
           [(a, reg[a] - (1 << b), False) for a, b in almeno] + [(a, reg[a] + (1 << b), True) for a, b in almeno] + \
           [(m2, reg[m2] + (256 - lim['XF'] << 32), True),          # XF: contano i posti che il programma usa, qui nessuno, e non il limite di chi carica
            (m3, reg[m3] ^ 1 << 56, True), (a_core(0, carica4.SP_CTL, carica4.CTL_MEM), 0, True)]     # DP non cambia i valori; il core 0 non usa la memoria
    for a, v, bene in casi:
        try:
            car.controlla_misure({**reg, a: v}.get)
        except carica4.NonAdatto:
            assert not bene, f'rifiutato un core più grande: {a:#x} {v:#x}'
        else:
            assert bene, f'accettato un core diverso: {a:#x} {v:#x}'
    x = [(0, 'LLD', dict(rd=1, a=2, base=0))]
    rifiuta(*a_mano(conf, {(0, 0): x}, [], init=[(2, 0)]), 'senza memoria', dict(SENZA_MEM=1))
    con = carica4.Caricatore(*a_mano(conf, {(0, 0): x}, [], init=[(2, 0)]), limiti(conf))
    try:
        con.controlla_misure({**reg, a_core(0, carica4.SP_CTL, carica4.CTL_MEM): 0}.get)
    except carica4.NonAdatto as e:
        assert 'non ha la memoria' in str(e), e
    else:
        raise AssertionError('accettato un programma con LLD su un core costruito senza memoria')
    dm, im = vuoto()
    rifiuta(dict(dm, memorie={'m': dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=8)}), im, 'senza memoria', dict(SENZA_MEM=1))
    rifiuta(d, i, 'NLOT', dict(NLOT=65))
    rifiuta(d, i, 'CN = 9', dict(CN=9))
    rifiuta(d, i, 'XF = 300', dict(XF=300))
    rifiuta(d, i, 'XF = 1', dict(XF=1))
    rifiuta(d, i, 'DT = 0', dict(DT=0))
    rifiuta(dict(d, voli=2), i, 'voli = 2')
    rifiuta(dict(d, Rn=512), i, 'Rn 512')
    rifiuta(dict(d, R=1024), i, 'R 1024')
    rifiuta(dict(d, L=2), i, 'L = 2')
    rifiuta(dict(d, vcpl=65536), i, 'VCPL')
    carica4.Caricatore(dict(d, vcpl=65535), i, limiti(conf))
    rifiuta(dict(d, Q=5), i, 'Q 5')
    lungo = {(0, 0): [ISA.codifica(TAB, 'NOP', n=1)] * 4097}
    rifiuta(dict(d, vcpl=5000, P=8192), lungo, '4097 parole')
    ing = lambda n, k=0: [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', q + 200 * k], posti=[[k, q]]) for q in range(n)])]
    lotto = lambda ll, w: a_mano(conf, {(0, 0): [(0, 'SET', dict(rd=1, v=1))]}, ll, ingr={'i': dict(w=16 * w)})
    rifiuta(*lotto(ing(9), 9), 'consegna', dict(NCON=8))
    assert 'ingresso i, parola 8: nessun core la usa' in carica4.Caricatore(*lotto(ing(8), 9), limiti(conf)).avvisi
    carica4.Caricatore(*lotto(ing(8), 8), dict(limiti(conf), NCON=8))
    rifiuta(*lotto(ing(1), 1), 'agenda', dict(NAG=0))
    rifiuta(*lotto(ing(40), 40), 'righe', dict(NRIGHE=2))
    rifiuta(*lotto(ing(1), 1), 'lotti in arrivo', dict(NLOT=0))
    d2, i2 = lotto([dict(ing(1)[0], voci=[dict(ingresso=['i', 0], posti=[[0, 256]])])], 1)
    rifiuta(dict(d2, Cp=300), i2, 'cassetta')
    # code degli XSEND: un core solo che ne emette uno per ciclo, fra due lotti a parole alterne; la raccolta tiene il passo
    # con un core per ciclo, ma non quando altri core la occupano
    n, nc = 100, conf['NX'] * conf['NY']
    if nc >= 2:
        ii = {(0, c): [(q, 'XSEND', dict(slot=1000 * c + q, a=1)) for q in range(n)] for c in range(nc)}
        usc = {f'o{c}': dict(w=16 * n, parole=[[0, c, 1]] * n) for c in range(nc)}
        ll = [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1000 * c + q, uscita=[f'o{c}', q]) for q in range(n)]) for c in range(nc)]
        dd, istr = a_mano(conf, ii, ll, uscite=usc, vcpl=2000)
        for k in dd['core']:
            k['init'] = [[1, 5]]
        car = carica4.Caricatore(dd, istr, limiti(conf))
        pieno = car.picco[0]
        assert pieno > 8, pieno
        # la coda del circuito si legge dal registro 19: bastano i posti che il programma usa, uno di meno no
        coda = lambda posti: {**reg, m2: reg[m2] + (posti - lim['XF'] << 32)}.get
        car.controlla_misure(coda(pieno))
        try:
            car.controlla_misure(coda(pieno - 1))
        except carica4.NonAdatto as e:
            assert f'XF = {pieno - 1}' in str(e), e
        else:
            raise AssertionError('accettato un programma che riempie la coda del circuito')
        rifiuta(dd, istr, 'coda degli XSEND', dict(XF=1 << (pieno - 1).bit_length() - 1))
        rifiuta(dict(dd, vcpl=n + L + 1), istr, 'ritardo cresce')
        m = macchina(dd, istr, conf, 0)                         # il conto è giusto: mai oltre
        m.corsa(3)
        m.svuota()
        m.confronta_n1()
        assert m.riempimento_max() <= pieno, (m.riempimento_max(), pieno)
        assert m.riempimento_max() >= pieno - carica4.MARGINE_CODA - m.car.lim['DT'], (m.riempimento_max(), pieno)
        return dict(programmi=1, **m.conti)
    return dict(programmi=1)


def caso_alu():
    """l'ALU copiata è uguale a quella della fase 3, riga per riga."""
    s = open(os.path.join(QUI, '..', 'fase3', 'rtl', 'fnx_core.sv')).read()
    t = open(os.path.join(QUI, 'rtl', 'fnx4_alu.sv')).read()
    s = s[s.index('  wire [15:0] A = rd0[15:0]'):s.index('  // memoria locale\n')].rstrip()
    t = t[t.index('  // --- inizio copia\n') + len('  // --- inizio copia\n'):t.index('  // --- fine copia')].rstrip()
    assert s == t, 'l\'ALU della fase 3 è cambiata: ricopiare il blocco in rtl/fnx4_alu.sv e rifare le prove'
    return dict(programmi=1)


def prove(f=1.0):
    n = lambda x: max(2, int(x * f))
    P = collections.OrderedDict()
    P['alu'] = [(caso_alu, ())]
    P['circuiti'] = [(caso_circuito, (s, CONF[s % len(CONF)])) for s in range(n(1000))]
    P['densi'] = [(caso_denso, (s, CONF[s % len(CONF)])) for s in range(n(400))]
    P['senza memoria'] = [(caso_denso, (s, SENZA)) for s in range(n(20))]
    P['toro 12x8'] = [(caso_denso, (9000 + s, GRANDE, 3), dict(F=1 + s % 2)) for s in range(n(8))]
    P['partenze'] = [(caso_partenza, (s, CONF[s % len(CONF)], j, c)) for s in range(n(10))
                     for j, c in ((7, 65533), (2 ** 32 - 5, 65535), (2 ** 32 - 1, 7), (2 ** 31 - 3, 32765))]
    P['ricarica'] = [(caso_ricarica, (s, CONF[s % len(CONF)])) for s in range(n(20))]
    P['dopo un programma muto'] = [(caso_dopo_muto, (s, c, q)) for s, c in enumerate(CONF) for q in (1, 2, 3)]
    P['ingressi a flusso'] = [(caso_ingressi, (s, CONF[s % len(CONF)], s // len(CONF) % 2 == 0)) for s in range(n(80))]
    P['uscite lunghe'] = [(caso_uscite, (s, CONF[s % len(CONF)])) for s in range(n(40))]
    P['periodi corti'] = [(caso_corto, (s, c, q)) for s, c in enumerate(CONF) for q in (1, 2, 3, 4, 5, 9)]
    P['senza pause'] = [(caso_senza_pause, (s, CONF[s % len(CONF)])) for s in range(n(60))]
    P['comandi in corsa'] = [(caso_comandi, (s, CONF[s % len(CONF)])) for s in range(n(20))]
    P['partenza piena'] = [(caso_partenza_piena, (s, c)) for s, c in enumerate(CONF)]
    P['stato in anticipo'] = [(caso_anticipo, (s, CONF[s % len(CONF)])) for s in range(n(25))] + [(caso_anticipo, (s, LENTI)) for s in range(3)]
    P['attimi'] = [(f, (s, CONF[c])) for f in (caso_attimo_j, caso_attimo_avvio) for s, c in ((0, 0), (1, 1), (2, 3))] + [(caso_attimo_avvio, (3, LONTANI))] + \
        [(caso_attimo_ingresso, (s, CONF[s])) for s in (0, 1, 3)]
    P['limiti'] = LIMITE
    P['scambio'] = [(caso_scambio, x) for x in SCAMBIO] + [(caso_consegna_piena, (c,)) for c in (CONF[3], CONF[0], CONF[1])] + \
        [(caso_sfasate, x) for x in ((24, 1, CONF[0]), (64, 4, CONF[0]), (64, 3, CONF[3]), (4, 1, GRANDE), (5, 1, GRANDE), (6, 1, GRANDE))]
    P['XSEND a caso'] = [(caso_xsend, (s, CONF[(0, 1, 3, 4)[s % 4]])) for s in range(n(200))]
    P['errori'] = [(caso_errori, (1, CONF[3], q)) for q in ('lunga', 'x', 'y', 'arrivi', 'vuota', 'piena', 'secca', 'arrivo')]
    P['rifiuti'] = [(caso_rifiuti, (0, c)) for c in CONF]
    return P


MASSIMI = ('scambio_max', 'pausa_max')


def _uno(x):
    nome, f, arg, kw = x
    try:
        return nome, arg, f(*arg, **kw), None
    except Exception as e:                                      # il caso che fallisce si rifà da solo con gli stessi argomenti
        return nome, arg, None, f'{type(e).__name__}: {e}\n{traceback.format_exc()[-600:]}'


def _costruisci(conf):
    lim = dict(carica4.LIMITI, **limiti(conf))
    rtl4.libreria(conf['NX'], conf['NY'], conf['L'], 64, conf['DP'], lim)


def corri(quali=None, frazione=1.0, processi=4, primo_errore=False, scrivi=print):
    """torna ({prova: conti}, [errori])."""
    P = prove(frazione)
    lavori = [(n, x[0], x[1], x[2] if len(x) > 2 else {}) for n, casi in P.items() if not quali or n in quali for x in casi]
    conti, errori = {n: collections.Counter() for n, *_ in lavori}, []
    with multiprocessing.get_context('fork').Pool(processi) as pool:
        usate = [c for c in [GRANDE] + CONF[::-1] if any(c in x[2] for x in lavori)]
        pool.map(_costruisci, usate, chunksize=1)               # prima le librerie, una per processo: poi nessuno aspetta
        for nome, arg, r, e in pool.imap_unordered(_uno, lavori):
            conti[nome]['casi'] += 1
            if e:
                errori.append((nome, arg, e))
                if primo_errore:
                    pool.terminate()
                    break
                continue
            for k, v in r.items():
                conti[nome][k] = max(conti[nome][k], v) if k in MASSIMI else conti[nome][k] + v
    return conti, errori


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('prove', nargs='*')
    a.add_argument('--veloce', action='store_true')
    a.add_argument('--processi', type=int, default=4)
    a.add_argument('--json')
    a = a.parse_args()
    t0 = time.time()
    conti, errori = corri(a.prove, .1 if a.veloce else 1.0, a.processi)
    for n, c in conti.items():
        print(f'{n}: ' + ', '.join(f'{k} {v}' for k, v in c.items() if not k.startswith('i ')))
    for n, arg, e in errori[:8]:
        print(f'ERRORE in {n} {arg}: {e}')
    print(f'{sum(c["casi"] for c in conti.values())} casi, {len(errori)} errori, {time.time() - t0:.0f} s')
    if a.json:
        json.dump({'conti': conti, 'errori': len(errori), 'secondi': round(time.time() - t0)}, open(a.json, 'w'), indent=1, ensure_ascii=False)
    sys.exit(bool(errori))
