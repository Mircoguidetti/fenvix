"""Prove del contratto ISA v4 sul modello di riferimento: `python3 prove_v4.py [--programmi N] [--solo nome]`.

Ogni circuito a caso gira nel modello v4 e nell'interprete RTL: registri, memorie e uscite devono essere uguali a ogni
fermata, e le uscite a flusso uguali a ogni Vcycle. Ritardi dello scambio e pause sono a caso.
"""
import collections
import copy
import json
import os
import random
import sys
import tempfile

import genera_v4 as G
import modello_v4 as MV
from modello_v4 import ISA, ErroreV4, Macchina, Programma

CONTI = collections.Counter()


def confronta(m, it, cir, out, dove):
    """stato per nome a motore fermo; che ogni copia e ogni cassetta valga come il padrone lo controlla il modello."""
    for i in range(cir.nreg):
        v = m.leggi_registro(f'r{i}')
        assert v == it.R[i], f'{dove}: r{i} = {v}, atteso {it.R[i]}'
    for i in range(cir.nmem):
        assert m.leggi_memoria(f'm{i}') == it.M[i], f'{dove}: memoria {i}'
    if out is not None:
        for i, v in enumerate(out):
            assert m.leggi_uscita(f'u{i}') == v, f'{dove}: uscita {i}'


def un_programma(seme, voli, corse=6, **kw):
    """una vita intera: corse a flusso, ferme, reattive, con fermata, da 1 Vcycle; veleno, deposito, fotografia."""
    cir = G.Circuito(seme)
    r = random.Random(seme * 7 + voli)
    fatto = G.anticipa(cir) if r.random() < 0.5 else cir       # letture anticipate, come il compilatore vero
    try:
        doc, ist = G.compila(fatto, seme, voli, **kw)
    except G.NonSta:
        CONTI['non entra'] += 1
        return
    p = Programma(doc, ist)
    st, dur = doc['statistiche'], r.choice([1, 5, 60, 400])
    clock = a_clock_fermo if seme % 5 == 0 else lambda x: x     # §5.3: la strada B
    CONTI['programmi a clock fermo'] += seme % 5 == 0
    nuova = lambda: clock(Macchina(p, r.random(), (1, dur), r.choice([0, 0, 0.02, 0.2]), r.choice(['lotto', 'coppia', 'mittente']),
                             r.choice([0, 3, 300]), r.choice([0, 0, 32767, 40000, (1 << MV.BIT_CORSA) - r.randint(1, 4)])))
    m, it = nuova(), G.Interprete(cir)
    if r.random() < 0.3:                                        # vicino al giro dei numeri dei lotti (§5.1)
        foto = m.fotografia()
        m.ripristina({**foto, 'j': (1 << MV.BIT_K) - r.randint(1, 9)})
        CONTI['programmi che fanno il giro dei numeri'] += 1
    CONTI['programmi'] += 1
    CONTI[f'programmi con V = {voli}'] += 1
    CONTI['istruzioni'] += st['istruzioni']
    CONTI['programmi con istruzioni in tutti e due gli stadi'] += st['due_lati'] == 2
    CONTI['temporanei in doppia copia'] += st['doppi']
    CONTI['programmi con F > 1'] += p.F > 1
    CONTI['programmi con letture anticipate'] += bool(p.derivati)
    lista = lambda x: [x[f'i{i}'] for i in range(cir.ninp)]
    caso = lambda: {f'i{i}': r.getrandbits(16) for i in range(cir.ninp)}
    for q in range(corse):
        dove = f'seme {seme} voli {voli} corsa {q}'
        j0, n = m.j, r.choice([1, 1, 2, 3, 7, 12])
        modo = r.choice(['flusso', 'fermi', 'reattivo'] if p.reattivo else ['flusso', 'flusso', 'fermi', 'uno'])
        maschera = r.choice([0, 0, 1])
        attesi = {}
        if modo == 'fermi':
            v = caso()
            m.scrivi_ingressi_fermi(v)
            m.passa(r.choice([0, 0, 2 * dur]))
            fatte = m.corsa(n, maschera=maschera)
            ing = lambda k, _o: v
        elif modo == 'flusso':
            tutti = {k: caso() for k in range(j0, j0 + n + 1)}
            fatte = m.corsa(n, lambda k: tutti[k], maschera=maschera)
            ing = lambda k, _o: tutti[k]
        else:                                                   # l'ingresso di k + 1 dipende dalle uscite di k
            n, maschera = (1, 0) if modo == 'uno' else (n, maschera)
            sale = r.getrandbits(16)

            def ing(k, o):
                s = sum(o.values()) if o else 0
                return {f'i{i}': (s * 31 + sale + k * 7 + i) & 0xFFFF for i in range(cir.ninp)}
            fatte = m.corsa(n, reattivo=ing, maschera=maschera)
        out = None
        for k in range(j0, j0 + n):
            x = ing(k, attesi.get(k - 1))
            out, ferma = it.ciclo(lista(x))
            attesi[k] = {(f'u{i}', 0): v for i, v in enumerate(out)}
            if ferma & maschera:
                CONTI['fermate su un segnale prima di N'] += k < j0 + n - 1
                break
        assert m.j == k + 1, f'{dove} ({modo}): fermo al Vcycle {m.j}, atteso {k + 1}'
        assert fatte == attesi, f'{dove} ({modo}): uscite a flusso diverse'
        confronta(m, it, cir, out, f'{dove} ({modo})')
        CONTI['Vcycle'] += k + 1 - j0
        CONTI[f'corse {modo}'] += 1
        x = r.random()
        if x < 0.4:
            m.avvelena()
            CONTI['veleno'] += 1
        elif x < 0.6:                                           # deposito: un registro cambiato dall'host
            i, v, celle = r.randrange(cir.nreg), r.getrandbits(16), {}
            it.R[i] = v
            for q in range(cir.nmem):
                b, w = r.randrange(cir.prof), r.getrandbits(16)
                it.M[q][b] = celle[(f'm{q}', b)] = w
            m.deposita({f'r{i}': v}, celle)
            CONTI['depositi'] += 1
            CONTI['depositi con letture anticipate'] += bool(p.derivati)
        elif x < 0.8:                                           # fotografia in una macchina nuova e piena di veleno
            foto = m.fotografia()
            if r.random() < 0.7:                                # se no, nella macchina di prima
                m = nuova()
            m.ripristina(copy.deepcopy(foto))
            assert m.j == foto['j'], f'{dove}: numero del Vcycle dopo il ripristino'
            confronta(m, it, cir, out, f'{dove} (ripristinata)')
            m.avvelena()
            CONTI['fotografie'] += 1
    CONTI['pause'] += sum(g.pause for g in m.fpga)
    return p


def prova_caso(n=400):
    for s in range(n):
        for voli in (1, 2):
            un_programma(s, voli)
    assert CONTI['programmi'] > 1.8 * n and CONTI['fermate su un segnale prima di N'] > n / 8
    assert CONTI['programmi con istruzioni in tutti e due gli stadi'] > 0.8 * n
    for x in ('veleno', 'depositi', 'fotografie', 'corse reattivo', 'corse fermi', 'temporanei in doppia copia', 'pause',
              'depositi con letture anticipate'):
        assert CONTI[x] > n / 4, x


def prova_rete(n=60):
    """tori più grandi, dove gli scontri dopo una pausa sono possibili."""
    for s in range(1000, 1000 + n):
        un_programma(s, 2, corse=2, F=2, NX=4, NY=3)


def prova_codifica():
    """la parola v2 di ogni istruzione è la stessa parola v4 con u = 0; ogni campo va e torna."""
    v2, v4 = ISA.leggi_tabella(), ISA.leggi_tabella(MV.TABELLA)
    r = random.Random(1)
    assert set(v4) - set(v2) == {'XRCV'} and set(v2) <= set(v4)
    for nome, i in v4.items():
        assert ('u' in i.campi) == (nome not in MV.SENZA_U), nome
        for _ in range(200):
            v = {}
            for c in i.campi:
                lo, hi = (0, 2047) if c in ISA.REGISTRI else ISA.INTERVALLI[c]
                v[c] = r.choice([lo, hi, r.randint(lo, hi)])
            if 'lo' in v:
                v['w'] = r.randint(1, 16 - v['lo'])
            w = ISA.codifica(v4, nome, **v)
            assert ISA.decodifica(v4, w) == (nome, v)
            if nome in v2:
                w2 = ISA.codifica(v2, nome, **{c: x for c, x in v.items() if c != 'u'})
                assert ISA.decodifica(v4, w2) == (nome, {**v, 'u': 0} if 'u' in v else v), nome
                if 'u' in v:                                    # §7: u è il bit 0, in LLD il 15
                    assert ISA.codifica(v4, nome, **{**v, 'u': 1}) == w2 | 1 << (15 if nome == 'LLD' else 0), nome
    assert ISA.codifica(v4, 'XRCV', rd=1027, posto=513) == 25 << 59 | 1027 << 48 | 513 << 37
    # §5.1: i numeri dei lotti si leggono per differenza, anche a cavallo del giro
    assert [MV.vicino(x, 65534, 16) for x in (65533, 65535, 0, 3)] == [65533, 65535, 65536, 65539]
    assert (MV.BIT_K, MV.BIT_CORSA) == (32, 16)
    assert MV.vicino(65535, 65537, 16) == 65535 and MV.vicino(0, 0, 32) == 0


def prova_alu(n=150):
    """la mia ALU contro il modello v2 della fase 3 (rivisto a parte): stesso valore e stesso riporto."""
    import importlib.util
    import os
    spec = importlib.util.spec_from_file_location('rif_v2', os.path.join(MV.QUI, '..', 'fase3', 'modello', 'modello_rif.py'))
    rif = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(rif)
    tab, r = ISA.leggi_tabella(), random.Random(2)
    tavola = [r.getrandbits(16) for _ in range(32)]
    interessanti = [0, 1, 0x7FFF, 0x8000, 0xFFFF]
    val = lambda: r.choice(interessanti + [r.getrandbits(16)] * 4)
    for nome in tab:
        if nome in ('NOP', 'LLD', 'LST', 'SEND', 'XSEND'):
            continue
        for _ in range(n):
            regs = [val() for _ in range(4)]
            v = {c: {'rd': 9, 'a': 0, 'b': 1, 'c': 2, 'd': 3}.get(c) for c in tab[nome].campi}
            for c in v:
                if v[c] is None:
                    lo, hi = ISA.INTERVALLI[c]
                    v[c] = r.randint(lo, hi)
            if 'lo' in v:
                v['w'] = r.randint(1, 16 - v['lo'])
            doc = dict(isa=2, F=1, NX=1, NY=1, R=2048, Rn=256, W=16, P=16, L=1, vcpl=4, registri={}, uscite={},
                       memorie={}, core=[dict(fpga=0, core=0, init=[[i, x] for i, x in enumerate(regs)], tabella=tavola)])
            m = rif.Macchina(rif.Programma(doc, {(0, 0): [ISA.codifica(tab, nome, **v)]}))
            car = [r.getrandbits(1) for _ in range(4)]
            m.C[(0, 0)][:4] = car
            m.vcycle()
            mio = MV.alu(nome, v, *regs, car[2], car[0], tavola)
            assert mio == (m.V[(0, 0)][9], m.C[(0, 0)][9]), (nome, v, regs, car, mio)


# ---------------------------------------------------------------------------------------------- regole strette
TAB = ISA.leggi_tabella(MV.TABELLA)
K = 1500                                                        # una costante che vale 1, in ogni core fatto a mano


def I(nome, **v):
    if nome not in MV.SENZA_U:
        v.setdefault('u', 0)
    return ISA.codifica(TAB, nome, **v)


def doc_a_mano(core, vcpl=20, voli=2, **k):
    """core: {(f, c): [(ciclo, parola)]}; registri ecc. in k."""
    d = dict(isa=4, voli=voli, F=1, NX=3, NY=2, R=2048, Rn=256, Rnd=128, W=32, P=4096, L=3, Cp=8, X=1, Q=1, vcpl=vcpl,
             lotti=[], registri={}, uscite={}, ingressi={}, memorie=dict(
                 tutta=dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=32)) if (0, 0) in core else {})
    extra = k.pop('core_extra', {})
    d.update(k)
    d.setdefault('loadable', list(d['memorie']))
    ist, d['core'] = {}, []
    for (f, c), prog in core.items():
        w, t = [], 0
        for q, x in prog:
            if q > t:
                w.append(I('NOP', n=q - t))
            w.append(x)
            t = q + 1
        ist[(f, c)] = w
        d['core'].append(dict(dict(fpga=f, core=c, Rd=512, init=[[K, 1]], tabella=[0] * 32, cassetta=[]), **extra.get((f, c), {})))
    return d, ist


def fermate(casella=1, F=1, da=0, voci=None):
    """i lotti della fermata: a ogni FPGA e all'host (§5.1)."""
    return [dict(tipo='fermata', da=da, a=a, voci=voci or [dict(casella=casella)]) for a in [*range(F), 'host']]


def ferma_con(testo, core, N=3, **k):
    try:
        m = Macchina(Programma(*doc_a_mano(core, **k)))
        m.scrivi_ingressi_fermi({n: 0 for n in m.p.ingressi})
        m.corsa(N)
    except ErroreV4 as e:
        assert testo in str(e), f'atteso "{testo}", avuto "{e}"'
        CONTI['regole strette provate'] += 1
        return
    raise AssertionError(f'nessun errore: atteso "{testo}"')


def prova_regole():
    S = lambda r, v=1, u=0: I('SET', rd=r, v=v, u=u)
    Z = (0, 0)
    reg = lambda r: dict(registri={'q': dict(w=16, padrone=[[0, 0, r]], copie=[])})
    usc = lambda r: dict(uscite={'o': dict(w=16, parole=[[0, 0, r]])})
    # programma giusto: nessun errore
    Macchina(Programma(*doc_a_mano({Z: [(0, S(600)), (3, I('ADD', rd=700, a=600, b=600))]}))).corsa(3)
    ferma_con('scrittura in volo', {Z: [(0, S(600)), (2, I('ADD', rd=700, a=600, b=600))]})
    ferma_con('scrittura in volo', {Z: [(1, I('ADD', rd=700, a=10, b=10)), (19, S(11))]}, **reg(10))   # dal periodo prima
    # chi legge deve stare nello stesso Vcycle di chi scrive (§2.5): temporanei, e riporto di un posto di stato
    ferma_con('non scritto in questo Vcycle', {Z: [(1, I('ADD', rd=700, a=600, b=600)), (9, S(600))]})
    ferma_con('non scritto in questo Vcycle', {Z: [(1, I('GETC', rd=700, a=600)), (9, I('ADD', rd=600, a=K, b=K, u=1))]},
              **reg(600))
    Macchina(Programma(*doc_a_mano({Z: [(1, I('ADD', rd=600, a=K, b=K, u=1)), (4, I('GETC', rd=700, a=600, u=1))]},
                                   **reg(600)))).corsa(3)
    # latenze di LLD e XRCV: il valore si legge da t + L = 3, non prima
    for primo, k in ((I('LLD', rd=600, a=K, base=0), {}),
                     (I('XRCV', rd=600, posto=0), dict(ingressi={'i': dict(w=16)}, lotti=[
                         dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])]))):
        Macchina(Programma(*doc_a_mano({Z: [(0, primo), (3, I('OR', rd=700, a=600, b=600))]}, **k))).corsa(
            2, (lambda k: {'i': k}) if k else None)
        ferma_con('scrittura in volo', {Z: [(0, primo), (2, I('OR', rd=700, a=600, b=600))]}, **k)
    # SEND dell'ultimo stadio con h = 1: t + L + h + 1 <= VCPL
    Programma(*doc_a_mano({Z: [(15, I('SEND', core=1, rd=2000, a=K, u=1))], (0, 1): []}))
    ferma_con('ultimo stadio dopo la fine', {Z: [(16, I('SEND', core=1, rd=2000, a=K, u=1))], (0, 1): []})
    ferma_con('due effetti', {Z: [(0, S(600)), (1, S(600))]})
    ferma_con('ultimo stadio dopo la fine', {Z: [(18, S(600, u=1))]})
    ferma_con('ultimo stadio dopo la fine', {Z: [(18, S(600))]}, voli=1)
    ferma_con('ultimo stadio dopo la fine', {Z: [(18, I('LST', a=K, base=0, b=K, c=K))]})
    ferma_con('u = 1 con voli = 1', {Z: [(0, S(600, u=1))]}, voli=1)
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, S(600))]}, **reg(600))
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, I('LUT', rd=600, a=K, b=K, c=K, d=K, f=0))]}, **reg(600))
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, S(600))]}, **usc(600))
    ferma_con('copia sbagliata', {Z: [(0, S(10))]}, **reg(10))
    ferma_con('copia sbagliata', {Z: [(0, S(11, u=1))]}, **reg(10))
    ferma_con('copia sbagliata', {Z: [(0, S(11))]}, **usc(10))
    ferma_con('copia sbagliata', {Z: [(0, S(10))]}, voli=1, **reg(10))
    ferma_con('dispari', {Z: [(0, S(600))]}, **reg(11))
    ferma_con('scrive la costante', {Z: [(0, S(600))]}, core_extra={Z: dict(init=[[600, 4]])})
    ferma_con('costante (0, 0, 10) in una zona doppia', {Z: []}, core_extra={Z: dict(init=[[10, 4]])})
    ferma_con('valore iniziale fuori misura', {Z: []}, core_extra={Z: dict(init=[[600, 70000]])})
    ferma_con('valore iniziale fuori misura', {Z: []}, core_extra={Z: dict(init=[[5000, 0]])})
    ferma_con('la pipeline scrive nella parte della rete', {Z: [(0, S(1800))]})
    ferma_con('SEND fuori dalla parte', {Z: [(0, I('SEND', core=0, rd=5, a=K))]})
    ferma_con('core di arrivo', {Z: [(0, I('SEND', core=4, rd=2000, a=K))]})
    ferma_con('più lungo di VCPL', {Z: [(20, S(600))]})
    ferma_con('fuori dalla memoria', {Z: [(0, I('LLD', rd=600, a=K, base=32))]})
    ferma_con('LLD con una LST', {Z: [(1, I('LST', a=K, base=2, b=K, c=K)), (3, I('LLD', rd=600, a=K, base=2))]})
    # due messaggi sullo stesso collegamento, e due arrivi insieme, anche fra due periodi
    ferma_con("modulo VCPL, ('x', 1)", {Z: [(0, I('SEND', core=2, rd=2000, a=K))], (0, 1): [(1, I('SEND', core=2, rd=2001, a=K))],
                          (0, 2): []})
    ferma_con("modulo VCPL, ('arrivo', 1)", {Z: [(19, I('SEND', core=1, rd=2000, a=K))], (0, 1): [(0, I('SEND', core=1, rd=2001, a=K))]})
    # lotti
    C = {Z: [(0, I('XSEND', slot=7, a=K)), (12, I('XRCV', rd=601, posto=0))], (1, 0): [(0, I('XSEND', slot=7, a=K)),
                                                                                     (12, I('XRCV', rd=601, posto=0))]}
    voce = lambda posti=((0, 0),), cas=7, q=0: dict(casella=cas, stato=[f'q{q}', 0], posti=[list(x) for x in posti])
    L = [dict(tipo='stato', da=0, a=1, scadenza=12, voci=[voce()]), dict(tipo='stato', da=1, a=0, scadenza=12, voci=[voce(q=1)])]
    Q = {f'q{f}': dict(w=16, padrone=[[f, 0, 1000]], copie=[]) for f in (0, 1)}
    uno = {(f, 0): dict(init=[[K, 1], [1000, 1]], cassetta=[[0, 1]]) for f in (0, 1)}
    Macchina(Programma(*doc_a_mano(C, F=2, lotti=copy.deepcopy(L), registri=Q, core_extra=uno)), 3, (1, 90)).corsa(5)
    ferma_con('q0: stato del Vcycle 0, un lotto', C, F=2, lotti=copy.deepcopy(L), registri=Q)      # manda 1, ma q0 resta 0
    ferma_con('stato q1 parola 0 inesistente', C, F=2, lotti=copy.deepcopy(L), registri={'q0': Q['q0']})

    def lotti(**k):
        x = copy.deepcopy(L)
        x[0].update(k)
        return dict(F=2, lotti=x, registri=Q)
    ferma_con('scadenza dopo l\'XRCV', C, **lotti(scadenza=13))
    ferma_con('scadenza fuori dal periodo', C, **lotti(scadenza=-1))
    ferma_con('mai scritta', C, **lotti(voci=[voce(cas=9)]))
    ferma_con('nessun lotto', C, F=2, lotti=L[:1], registri=Q)
    ferma_con('stessa FPGA', C, **lotti(a=0, voci=[voce([(0, 1)])]))
    ferma_con('nessun lotto riempie', C, **lotti(voci=[voce([(0, 3)])]))
    ferma_con('capi sbagliati', C, **lotti(a='host'))
    ferma_con('casella scritta due volte', {**C, Z: C[Z][:1] + [(5, I('XSEND', slot=7, a=K))] + C[Z][1:]}, **lotti())
    tardi = {**C, Z: [(12, I('XRCV', rd=601, posto=0)), (14, I('XSEND', slot=7, a=K, u=1))]}
    ferma_con('scadenza prima dell\'arrivo', tardi, **lotti())
    invia = lambda t: {**C, Z: [(t, I('XSEND', slot=7, a=K, u=1)), (12, I('XRCV', rd=601, posto=0))]}
    Programma(*doc_a_mano(invia(8), **lotti()))                 # 28 + L + X = 32 = VCPL + scadenza
    ferma_con('scadenza prima dell\'arrivo', invia(9), **lotti())
    fer = lambda s, u: ({Z: [(s, I('XSEND', slot=1, a=K, u=u))]}, dict(lotti=fermate()))
    c, k = fer(17, 1)
    ferma_con('la fermata arriva dopo', c, **k)
    c, k = fer(3, 0)
    ferma_con('la fermata va a ogni FPGA', {**c, (1, 0): []}, F=2, **k)
    ferma_con('la fermata va a ogni FPGA e all\'host', c, lotti=fermate()[:1])
    due = dict(lotti=fermate(voci=[dict(casella=1), dict(casella=2)]))
    ferma_con('una parola sola', {Z: [(0, I('XSEND', slot=1, a=K)), (1, I('XSEND', slot=2, a=K))]}, **due)
    ferma_con('i posti li hanno solo', {Z: [(0, I('XSEND', slot=1, a=K)), (9, I('XRCV', rd=600, posto=0))]}, lotti=fermate(
        voci=[dict(casella=1, posti=[[0, 0]])]))
    sua = [dict(x, da=int(x['a'] == 1)) for x in fermate(F=2)]
    ferma_con('una casella sola', {(f, 0): [(0, I('XSEND', slot=1, a=K))] for f in (0, 1)}, F=2, lotti=sua)
    # un SEND con h = 1 emesso al ciclo 0 si legge dal ciclo L + h + 1 = 5, non prima
    manda = {Z: [(0, I('SEND', core=1, rd=2000, a=K))]}
    Macchina(Programma(*doc_a_mano({**manda, (0, 1): [(5, I('OR', rd=600, a=2000, b=2000))]}))).corsa(2)
    ferma_con('scrittura in volo', {**manda, (0, 1): [(4, I('OR', rd=600, a=2000, b=2000))]})
    ferma_con('fuori dalla memoria', {Z: [(0, I('LST', a=K, base=32, b=K, c=K))]})
    # documento
    for k, x, testo in (('isa', 2, 'isa'), ('voli', 3, 'voli'), ('X', 0, 'almeno 1'), ('Q', 0, 'almeno 1'),
                        ('L', 0, 'almeno 1'), ('Rnd', 3, 'Rnd'), ('Rnd', 512, 'Rnd'), ('P', 0, 'più di P'),
                        ('vcpl', '9', 'non intero'), ('R', 1024, 'registro fuori misura'), ('Cp', None, 'non intero')):
        ferma_con(testo, {Z: [(0, I('ADD', rd=9, a=1500, b=K))]}, core_extra={Z: dict(init=[])}, **{k: x})
    ferma_con('Rd dispari', {Z: []}, core_extra={Z: dict(Rd=5)})
    ferma_con('già di un altro nome', {Z: []}, registri={**reg(600)['registri'], 'z': reg(600)['registri']['q']})
    ferma_con('pezzo fuori', {Z: []}, **reg(600), pacchi={'p': dict(registro='q', bit=15, w=2)})
    ferma_con('derivato inesistente', {Z: []}, **reg(600), derivati=[dict(registro='q', memoria='m')])
    ferma_con('ingresso i parola 1 inesistente', {Z: []}, ingressi={'i': dict(w=16)}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 1], posti=[[0, 0]])])])
    ferma_con('malformato: KeyError', {Z: []}, registri={'q': dict(w=16)})
    ferma_con('1 parole per 20 bit', {Z: []}, registri={'q': dict(w=20, padrone=[[0, 0, 600]], copie=[])})
    ferma_con('core (0, 6)', {(0, 6): []})
    ferma_con('inesistente', {Z: []}, registri={'q': dict(w=16, padrone=[[0, 5, 3]], copie=[])})
    ferma_con('posto della cassetta', {Z: [(0, I('XRCV', rd=9, posto=8))]})
    ferma_con('malformato', C, **lotti(tipo='altro'))
    ferma_con('malformato', C, **lotti(voci=[]))
    ferma_con('casella ripetuta', C, **lotti(voci=[voce(), voce(())]))
    ferma_con('posto (1, 0, 0)', C, **lotti(voci=[voce([(0, 0), (0, 0)])]))
    ferma_con('in nessun lotto', {**C, (1, 0): C[(1, 0)][:1] + [(5, I('XSEND', slot=8, a=K))] + C[(1, 0)][1:]}, **lotti())
    ferma_con('0 Vcycle', {Z: []}, N=0)
    ferma_con('più largo di 32 bit', {Z: []}, N=1 << 32)
    ferma_con('L più lungo di VCPL', {Z: []}, vcpl=9, L=10)
    ferma_con('copia con 1 parole', {Z: []}, registri={'q': dict(w=20, padrone=[[0, 0, 600], [0, 0, 601]], copie=[[[0, 0, 602]]])})
    m = Macchina(Programma(*doc_a_mano({Z: []}, registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[[[0, 0, 602]]])})))
    m.fpga[0].V[0][602] = 1
    for testo, f in (('una copia non vale', lambda: m.leggi_registro('q')), ('più larga di 16', lambda: m.corsa(1, maschera=1 << 16))):
        try:
            f()
        except ErroreV4 as e:
            assert testo in str(e), e
        else:
            raise AssertionError(testo)
    ferma_con('più di 16', {Z: []}, condizioni=[str(x) for x in range(17)])
    # scontro su un collegamento in y
    ferma_con("modulo VCPL, ('y', 3)", {Z: [(0, I('SEND', core=6, rd=2000, a=K))], (0, 3): [(1, I('SEND', core=6, rd=2001, a=K))],
                          (0, 6): []}, NY=3)
    # memorie e lotti di uscita della mappa dei nomi
    mem = lambda **k: dict(memorie={'m': {**dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=8), **k}})
    ferma_con('forma sbagliata', {Z: []}, **mem(w=20))
    ferma_con('fuori dalla memoria locale', {Z: []}, **mem(base=30))
    due = mem()['memorie']
    ferma_con('sovrapposte', {Z: []}, memorie={**due, 'n': {**due['m'], 'base': 7}})
    for nome_u, q in (('boh', 0), ('o', 7)):
        ferma_con(f'uscita {nome_u} parola {q} inesistente', {Z: [(0, I('XSEND', slot=1, a=K))]}, **usc(600), core_extra={Z: dict(init=[[K, 1], [600, 0]])},
                  lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=[nome_u, q])])])
    # posti in comune (§8): due uscite sì, copia completata con il padrone sì, stato e uscita no
    largo = dict(w=32, padrone=[[0, 0, 600], [0, 0, 601]], copie=[[[0, 1, 1950], [0, 0, 601]]])
    Programma(*doc_a_mano({Z: [], (0, 1): []}, registri={'q': largo}, core_extra={Z: dict(init=[[620, 3]])},
                          uscite={n: dict(w=16, parole=[[0, 0, 620]]) for n in 'ab'}))
    ferma_con('già di un altro nome', {Z: []}, **reg(600), **usc(600))
    # §2.4: un posto doppio si riscrive a ogni Vcycle; un'uscita che nessuno scrive è una costante, con il suo valore
    for x, k in ((10, reg(10)), (10, usc(10)), (600, usc(600))):
        ferma_con(f'posto (0, 0, {x}) che nessuno scrive', {Z: []}, **k)
    m = Macchina(Programma(*doc_a_mano({Z: []}, core_extra={Z: dict(init=[[600, 0], [601, 9]])}, uscite={
        'o': dict(w=16, parole=[[0, 0, 600]]), 'z': dict(w=16, parole=[[0, 0, 601]])}, registri=reg(602)['registri'])))
    m.corsa(3)
    m.avvelena()
    assert (m.leggi_uscita('o'), m.leggi_uscita('z')) == (0, 9)
    # §8: copie e cassette partono dal valore del padrone
    ferma_con('una copia non vale', {Z: []}, core_extra={Z: dict(init=[[600, 5]])}, registri={
        'q': dict(w=16, padrone=[[0, 0, 600]], copie=[[[0, 0, 602]]])})
    ferma_con('una cassetta non vale', C, F=2, lotti=copy.deepcopy(L), registri=Q, core_extra={Z: dict(init=[[K, 1], [1000, 5]])})
    for k in (dict(R=4096), dict(Rn=384), dict(W=40000), dict(Cp=4096), dict(F=9)):
        ferma_con('fuori dai limiti', {Z: []}, **k)
    ferma_con('tabella fuori misura', {Z: []}, core_extra={Z: dict(tabella=[0])})
    d, ist = doc_a_mano({Z: []})
    try:
        Programma(d, {**ist, (0, 1): []})
    except ErroreV4 as e:
        assert 'un core che non' in str(e), e
    else:
        raise AssertionError('istruzioni per un core assente')
    ferma_con('capi sbagliati', C, **lotti(a=7))
    # v2 §2: la seconda scrittura parte quando la prima è arrivata, non un ciclo prima
    Macchina(Programma(*doc_a_mano({Z: [(0, S(600)), (3, S(600))]}))).corsa(2)
    ferma_con('due effetti', {Z: [(0, S(600)), (2, S(600))]})
    ferma_con('ha già letto questa parola', {Z: [(1, I('LLD', rd=700, a=K, base=2)), (6, I('LLD', rd=701, a=K, base=2, u=1)),
                                                 (12, I('LST', a=K, base=2, b=K, c=K))]})
    # la fermata con V = 1 deve arrivare entro VCPL: 16 + L + X = 20
    c, k = fer(16, 0)
    Programma(*doc_a_mano(c, voli=1, **k))
    c, k = fer(17, 0)
    ferma_con('la fermata arriva dopo', c, voli=1, **k)
    # §2.4: il Vcycle k legge S(k) dopo che k - 1 l'ha scritto; lo stesso per la memoria
    Macchina(Programma(*doc_a_mano({Z: [(12, I('OR', rd=600, a=K, b=K, u=1)), (15, I('OR', rd=700, a=600, b=600))]},
                                   **reg(600)))).corsa(4)
    ferma_con('legge lo stato r600 di un altro Vcycle', {Z: [(3, I('OR', rd=700, a=600, b=600)),
              (12, I('OR', rd=600, a=K, b=K, u=1))]}, **reg(600))
    ferma_con('legge lo stato r11 di un altro Vcycle', {Z: [(3, I('OR', rd=700, a=11, b=11)),
              (12, I('OR', rd=11, a=K, b=K))]}, **reg(10))
    ferma_con('ha già letto questa parola', {Z: [(1, I('LLD', rd=700, a=K, base=2)), (12, I('LST', a=K, base=2, b=K, c=K))]})
    ferma_con('già scritta dal suo Vcycle', {Z: [(1, I('LST', a=K, base=2, b=K, c=K)), (9, I('LLD', rd=700, a=K, base=2))]},
              voli=1)
    Macchina(Programma(*doc_a_mano({Z: [(5, I('LLD', rd=700, a=K, base=2)), (12, I('LST', a=K, base=2, b=K, c=K))]}, voli=1))).corsa(4)
    prova_regole_fini(S, reg, usc)
    # comandi a motore non fermo (§6.1): l'host li prova dentro una corsa
    m = Macchina(Programma(*doc_a_mano({Z: []}, ingressi={'i': dict(w=4)}, memorie={
        'm': dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=4)}, **reg(600))))
    foto = {**m.fotografia(), 'j': 9}
    for comando in (lambda: m.leggi_registro('q'), lambda: m.leggi_memoria('m'), lambda: m.deposita({'q': 1}),
                    lambda: m.deposita({}, {('m', 0): 1}), m.fotografia, lambda: m.corsa(1), lambda: m.scrivi_ingressi_fermi({}),
                    lambda: m.passa(1), lambda: m.ripristina(foto)):
        m.in_corsa = True
        try:
            comando()
        except ErroreV4 as e:
            assert 'non fermo' in str(e), e
        else:
            raise AssertionError('comando accettato a motore non fermo')
    assert m.fpga[0].j == 0, 'un comando rifiutato ha cambiato la macchina'


def prova_regole_fini(S, reg, usc):
    """i casi al limite delle regole, uno per uno: ognuno prende un guasto che i programmi a caso non vedono."""
    Z = (0, 0)
    manda = lambda rd, u=0, core=1: I('SEND', core=core, rd=rd, a=K, u=u)
    rete = lambda r: dict(registri={'q': dict(w=16, padrone=[[0, 1, r]], copie=[])})
    # §2.5 e §2.4 valgono anche per un SEND e per una LUT
    ferma_con('scrive la costante', {Z: [(0, manda(1990))], (0, 1): []}, core_extra={(0, 1): dict(init=[[1990, 4]])})
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, manda(1990))], (0, 1): []}, **rete(1990))
    ferma_con('copia sbagliata', {Z: [(0, manda(1800))], (0, 1): []}, **rete(1800))
    ferma_con('copia sbagliata', {Z: [(0, S(11))]}, voli=1, **usc(10))
    ferma_con('copia sbagliata', {Z: [(0, I('LUT', rd=10, a=K, b=K, c=K, d=K, f=0))]}, **reg(10))
    # §2.2: nella fine del periodo contano anche i salti in y
    ferma_con('ultimo stadio dopo la fine', {Z: [(16, manda(2000, 1, 3))], (0, 3): []})
    # v2 §2: una LST in volo ferma una LLD anche se il suo predicato è 0
    ferma_con('LLD con una LST', {Z: [(1, I('LST', a=K, base=2, b=K, c=1501)), (3, I('LLD', rd=600, a=K, base=2))]},
              core_extra={Z: dict(init=[[K, 1], [1501, 0]])})
    for x in ('ADDC', 'SUBB'):                                  # §2.5: il riporto di uno stato
        ferma_con('non scritto in questo Vcycle', {Z: [(1, I(x, rd=700, a=K, b=K, c=600)), (9, I('ADD', rd=600, a=K, b=K, u=1))]},
                  **reg(600))
    ferma_con('casella scritta due volte', {Z: [(0, I('XSEND', slot=1, a=K)), (9, I('XSEND', slot=1, a=K, u=1))]}, lotti=fermate())
    entra = lambda sc: dict(ingressi={'i': dict(w=16)}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=sc, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])])
    ferma_con('scadenza dopo l\'XRCV', {Z: [(2, I('XRCV', rd=600, posto=0)), (9, I('XRCV', rd=601, posto=0))]}, **entra(5))
    ferma_con('scadenza fuori dal periodo', {Z: [(5, I('XRCV', rd=600, posto=0))]}, **entra(2.5))
    # una LLD emessa L cicli dopo la LST legge il valore nuovo, anche a cavallo di due periodi
    m = Macchina(Programma(*doc_a_mano({Z: [
        (0, I('LLD', rd=701, a=K, base=2)), (4, I('OR', rd=601, a=701, b=701)), (12, I('ADD', rd=600, a=600, b=K)),
        (17, I('LST', a=K, base=2, b=600, c=K))]}, voli=1, registri={
            n: dict(w=16, padrone=[[0, 0, r]], copie=[]) for n, r in (('q', 600), ('d', 601))})))
    m.corsa(6)
    assert m.leggi_registro('d') == 5
    # §6.4: il ripristino di un'uscita larga
    p = Programma(*doc_a_mano({Z: [(0, S(600, 5)), (1, S(601, 9))]}, voli=1, uscite={'o': dict(w=20, parole=[[0, 0, 600], [0, 0, 601]])}))
    a, b = Macchina(p), Macchina(p)
    a.corsa(1)
    b.ripristina(a.fotografia())
    assert b.leggi_uscita('o') == 0x90005
    # §6.3: anche il deposito di un pezzo rifà i derivati; il loro ordine (§8) si controlla al caricamento
    der = lambda d, mem, da, nodi=(): dict(registro=d, memoria=mem, nodi=list(nodi), indirizzo=da)
    k = dict(registri={n: dict(w=16, padrone=[[0, 0, 600 + i]], copie=[]) for i, n in enumerate(('q', 'd', 'e'))},
             pacchi={'p': dict(registro='q', bit=0, w=2), 'z': dict(registro='e', bit=0, w=2)},
             memorie={'m': dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=4)})
    d, e = der('d', 'm', ('r', 'q')), der('e', 'm', ('r', 'd'))
    m = Macchina(Programma(*doc_a_mano({Z: []}, **k, derivati=[d, e])))
    m.deposita({}, {('m', i): (i + 1) % 4 for i in range(4)})
    m.deposita({'p': 1})
    assert (m.leggi_registro('d'), m.leggi_registro('e')) == (2, 3)
    for testo, x in (('viene dopo', [e, d]), ('viene dopo', [der('d', 'm', ('r', 'd'))]), ('ripetuto', [d, d]),
                     ('viene dopo', [der('d', 'm', ('r', 'z')), e]), ('viene dopo', [der('d', 'm', ('r', 'boh'))]),
                     ('argomento', [der('d', 'm', ('n', 0))]), ('argomento', [der('d', 'm', ('n', 0), [('OR', {}, [('n', 0)])])]),
                     ('malformato', [der('d', 'm', ('n', 0), [('BOH', {}, [])])]), ('malformato', [dict(registro='d', memoria='m')])):
        ferma_con(testo, {Z: []}, **k, derivati=x)
    # §2.4: padrone e copie si scrivono insieme
    q = dict(registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[[[0, 0, 602]]])})
    Macchina(Programma(*doc_a_mano({Z: [(9, S(600, u=1)), (10, S(602, u=1))]}, **q))).corsa(2)
    ferma_con('non scritti insieme', {Z: [(9, S(600, u=1))]}, **q)
    ferma_con('non scritti insieme', {Z: [(9, S(602, u=1))]}, **q)
    # macchina: R non è per forza una potenza di 2, ma la zona doppia della rete comincia da un registro pari
    Programma(*doc_a_mano({Z: []}, R=1536))
    ferma_con('registro dispari', {Z: []}, R=1535)
    ferma_con('fuori dai limiti', {Z: []}, NX=64, NY=64)
    # §5.5 e §2.6: ingressi fermi mai scritti, maschera senza fermata
    m = Macchina(Programma(*doc_a_mano({Z: [(0, I('XRCV', rd=600, posto=0))]}, **entra(0))))
    m.corsa(2, lambda k: {'i': 100 + k})
    for testo, f in (('ingressi fermi da scrivere', lambda: m.corsa(2)), ('maschera in un programma', lambda: m.corsa(2, lambda k: {'i': 0}, 1))):
        try:
            f()
        except ErroreV4 as x:
            assert testo in str(x), x
            CONTI['regole strette provate'] += 1
        else:
            raise AssertionError(testo)
    # §8: un'uscita va all'host tutta, una volta, o per niente; gli ingressi senza voci il caricatore li dice
    manda2 = {Z: [(0, I('XSEND', slot=1, a=K)), (1, I('XSEND', slot=2, a=K))]}
    fuori = lambda *v, w=16: dict(uscite={'o': dict(w=w, parole=[[0, 0, 600 + i] for i in range((w + 15) // 16)])},
                                  core_extra={Z: dict(init=[[K, 1], [600, 0], [601, 0]])}, lotti=[
        dict(tipo='uscita', da=0, a='host', voci=[dict(casella=c, uscita=['o', q])]) for c, q in v])
    Programma(*doc_a_mano(manda2, **fuori((1, 0), (2, 1), w=20)))
    ferma_con('parole mancanti o doppie', manda2, **fuori((1, 0), (2, 0)))
    ferma_con('parole mancanti o doppie', manda2, **fuori((1, 0), (2, 0), w=20))
    ferma_con('parole mancanti o doppie', {Z: manda2[Z][:1]}, **fuori((1, 0), w=20))
    prova_una_parola_sola(S, reg)
    x = entra(0)
    x['ingressi'] = {'i': dict(w=20), 'z': dict(w=1)}
    assert Programma(*doc_a_mano({Z: []}, **x)).senza_voci == [('i', 1), ('z', 0)]


def prova_una_parola_sola(S, reg):
    """regole su più parole, più copie, più lotti, più core: chi guarda solo il primo deve sbagliare."""
    Z = (0, 0)
    q20 = lambda *copie: dict(registri={'q': dict(w=20, padrone=[[0, 0, 600], [0, 0, 601]], copie=[
        [[0, 0, r], [0, 0, r + 1]] for r in copie])}, voli=1)
    ferma_con('non scritti insieme', {Z: [(i, S(r)) for i, r in enumerate((600, 601, 602))]}, **q20(602))
    ferma_con('non scritti insieme', {Z: [(i, S(r)) for i, r in enumerate((600, 601, 602, 603))]}, **q20(602, 604))
    m = Macchina(Programma(*doc_a_mano({Z: []}, **q20(602))))
    m.deposita({'q': 0xA1234})
    assert m.leggi_registro('q') == 0xA1234
    # §2.4: un posto di stato si scrive una volta sola per Vcycle
    for r, u in ((600, 1), (11, 0)):
        ferma_con('due volte nello stesso Vcycle', {Z: [(2, S(r, u=u)), (13, S(r, u=u))]}, **reg(r & ~1))
    due = lambda t: (t, I('SEND', core=1, rd=2000, a=K))
    ferma_con('due volte nello stesso Vcycle', {Z: [due(1), due(9)], (0, 1): []}, voli=1,
              registri={'q': dict(w=16, padrone=[[0, 1, 2000]], copie=[])})
    # il registro di un'uscita invece può fare prima da temporaneo: conta l'ultima scrittura
    usc = lambda r, core=0: dict(uscite={'o': dict(w=16, parole=[[0, core, r]])})
    for voli in (1, 2):
        u = voli - 1
        due_volte = [(1, S(620, 40, u)), (5, I('ADD', rd=620, a=620, b=K, u=u))]
        m = Macchina(Programma(*doc_a_mano({Z: due_volte}, voli=voli, **usc(620))))
        m.corsa(3)
        assert m.leggi_uscita('o') == 41
        # §5.1: all'host va il valore che resta, non quello provvisorio
        for t in (4, 8):
            k = dict(voli=voli, Q=2, **usc(620), lotti=[dict(tipo='uscita', da=0, a='host', voci=[
                dict(casella=1, uscita=['o', 0])])])
            core = {Z: sorted(due_volte + [(t, I('XSEND', slot=1, a=620, u=u))])}
            if t == 4:
                ferma_con('non vale come il registro', core, **k)
            else:
                assert Macchina(Programma(*doc_a_mano(core, **k))).corsa(3)[2] == {('o', 0): 41}
    m = Macchina(Programma(*doc_a_mano({Z: [(5, I('ADD', rd=11, a=11, b=K, u=1)), (12, S(10, 40))]}, **usc(10))))
    for n in (3, 2):                                            # in un posto doppio, fra i due stadi
        m.corsa(n)
        assert m.leggi_uscita('o') == 41
    m = Macchina(Programma(*doc_a_mano({Z: [(0, S(700, 40)), (3, I('SEND', core=1, rd=2000, a=700)), due(9)], (0, 1): []},
                                       voli=1, **usc(2000, 1))))
    m.corsa(2)                                                  # e con due SEND
    assert m.leggi_uscita('o') == 1
    # i valori più grandi (o più piccoli) ammessi: Rnd = 0 e Rn, Cp = 2.048, maschera 0xFFFF, pezzo fino all'ultimo bit
    for k in (dict(Rnd=0), dict(Rnd=256), dict(Cp=2048)):
        Programma(*doc_a_mano({Z: []}, **k))
    m = Macchina(Programma(*doc_a_mano({Z: [(0, I('XSEND', slot=1, a=K))]}, lotti=fermate())))
    m.corsa(5, maschera=0xFFFF)
    assert m.j == 1
    m = Macchina(Programma(*doc_a_mano({Z: []}, registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[])},
                                       pacchi={'alto': dict(registro='q', bit=15, w=1)})))
    m.deposita({'alto': 1})
    assert m.leggi_registro('q') == 0x8000
    # due memorie attaccate, scritte prima la più alta; la costante che una LUT non può scrivere; la seconda copia sbagliata
    Programma(*doc_a_mano({Z: []}, memorie={n: dict(fpga=0, core=0, base=b, w=16, parole_per_voce=1, profondita=4)
                                            for n, b in (('a', 4), ('b', 0))}))
    ferma_con('scrive la costante', {Z: [(0, I('LUT', rd=600, a=K, b=K, c=K, d=K, f=0))]}, core_extra={
        Z: dict(init=[[K, 1], [600, 4]])})
    m = Macchina(Programma(*doc_a_mano({Z: []}, registri={
        'q': dict(w=16, padrone=[[0, 0, 600]], copie=[[[0, 0, 602]], [[0, 0, 604]]])})))
    m.fpga[0].V[0][604] = 1                                     # l'host legge a motore fermo: guarda tutte le copie
    try:
        m.leggi_registro('q')
    except ErroreV4 as e:
        assert 'una copia non vale come il padrone' in str(e), e
    else:
        raise AssertionError('seconda copia sbagliata')
    prova_ogni_vcycle(S)
    prova_limiti(S, reg, usc)
    # §2.5: la memoria che conta è quella con un nome; la LLD di una parola qualunque va bene
    una = lambda b: dict(memorie={'m': dict(fpga=0, core=0, base=b, w=16, parole_per_voce=1, profondita=4)})
    scrive = {Z: [(1, I('LST', a=K, base=6, b=K, c=K))]}
    Macchina(Programma(*doc_a_mano(scrive, **una(4)))).corsa(2)
    ferma_con('non è di nessuna memoria', scrive, **una(8))
    ferma_con('non è di nessuna memoria', scrive, **una(3))
    ferma_con('non è di nessuna memoria', {Z: [], (0, 1): scrive[Z]}, **una(4))        # il nome vale solo nel suo core
    stesse = {n: dict(una(4)['memorie']['m'], core=c) for c, n in enumerate('ab')}      # stessa base, core diversi: va bene
    Programma(*doc_a_mano({Z: [], (0, 1): []}, memorie=stesse))
    ferma_con('in una zona doppia', {Z: []}, core_extra={Z: dict(init=[[1800, 4]])})
    Macchina(Programma(*doc_a_mano({Z: [(1, I('LLD', rd=700, a=K, base=6))]}, **una(8)))).corsa(2)
    ferma_con('già scritta dal suo Vcycle', {Z: [(1, I('LST', a=K, base=2, b=K, c=K)), (9, I('LLD', rd=700, a=K, base=2, u=1))]})
    ferma_con('non scritto in questo Vcycle', {Z: [(1, I('ADD', rd=700, a=600, b=K)), (9, I('ADD', rd=600, a=K, b=K))]},
              voli=1, uscite={'o': dict(w=16, parole=[[0, 0, 600]])})
    # ogni core ha la sua tabella delle funzioni
    lut = (1, I('LUT', rd=700, a=K, b=K, c=K, d=K, f=0))
    m = Macchina(Programma(*doc_a_mano({Z: [lut], (0, 1): [lut, (5, I('OR', rd=601, a=700, b=700))]}, voli=1, registri={
        'q': dict(w=16, padrone=[[0, 1, 601]], copie=[])}, core_extra={(0, 1): dict(tabella=[0xFFFF] * 32)})))
    m.corsa(1)
    assert m.leggi_registro('q') == 0xFFFF
    # §5.4: la fine di un lotto è quella della sua casella più tarda, in qualunque posizione
    ferma_con('scadenza prima dell\'arrivo', {
        Z: [(5, I('XSEND', slot=8, a=K)), (17, I('XSEND', slot=7, a=K, u=1))],
        (1, 0): [(12, I('XRCV', rd=601, posto=0)), (13, I('XRCV', rd=602, posto=1))]}, F=2, registri={
            'q': dict(w=20, padrone=[[0, 0, 1000], [0, 0, 1001]], copie=[])}, lotti=[dict(
                tipo='stato', da=0, a=1, scadenza=12, voci=[dict(casella=7 + q, stato=['q', q], posti=[[0, q]]) for q in (0, 1)])])
    # v2 §6: bit accesi sopra la larghezza nella parola 1 di un'uscita a flusso
    ferma_con('bit accesi', {Z: [(0, I('XSEND', slot=1, a=1501)), (1, I('XSEND', slot=2, a=1501))]}, core_extra={
        Z: dict(init=[[1501, 0x10], [600, 0], [601, 0]])}, uscite={'o': dict(w=20, parole=[[0, 0, 600], [0, 0, 601]])},
        lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1 + q, uscita=['o', q]) for q in (0, 1)])])
    Programma(*doc_a_mano({Z: []}, condizioni=[str(i) for i in range(16)]))
    # §5.1: la fermata due volte alla FPGA 0 e mai alla 1
    doppia = fermate(F=2)
    doppia[1]['a'] = 0
    ferma_con('la fermata va a ogni FPGA', {Z: [(0, I('XSEND', slot=1, a=K))], (1, 0): []}, F=2, lotti=doppia)
    # §6.3: un derivato con l'indirizzo in un pezzo; i pezzi non si sovrappongono
    k = dict(registri={n: dict(w=16, padrone=[[0, 0, 600 + i]], copie=[]) for i, n in enumerate('qd')}, **una(0))
    m = Macchina(Programma(*doc_a_mano({Z: []}, **k, pacchi={'p': dict(registro='q', bit=2, w=2)}, derivati=[
        dict(registro='d', memoria='m', nodi=[], indirizzo=('r', 'p'))])))
    m.deposita({'p': 3}, {('m', 3): 77})
    assert m.leggi_registro('d') == 77
    Programma(*doc_a_mano({Z: []}, **k, pacchi={x: dict(registro='q', bit=b, w=2) for x, b in (('p', 2), ('s', 4))}))
    ferma_con('sovrapposti', {Z: []}, **k, pacchi={x: dict(registro='q', bit=b, w=2) for x, b in (('p', 2), ('s', 3))})


def prova_ogni_vcycle(S):
    """§5.1: ogni lotto, in ogni Vcycle e non solo nell'ultimo, porta il valore che resta nel registro."""
    Z, q16 = (0, 0), lambda f, r: dict(w=16, padrone=[[f, 0, r]], copie=[])
    for voli in (1, 2):
        u = voli - 1
        # q cresce di 1; nel registro resta (q != 1), ma prima ci passa 1: mandare quello è sbagliato solo nel Vcycle 1
        conta = [(4, I('SEQ', rd=700, a=600, b=K, u=u)), (7, I('XOR', rd=620, a=700, b=K, u=u)), (10, I('ADD', rd=600, a=600, b=K, u=u))]
        manda = dict(voli=voli, Q=2, registri={'q': q16(0, 600)}, uscite={'o': dict(w=16, parole=[[0, 0, 620]])}, lotti=[
            dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['o', 0])])])
        for N in (2, 4):
            ferma_con('o: uscita del Vcycle 1, un lotto', {Z: [(0, S(620, u=u)), (3, I('XSEND', slot=1, a=620, u=u)), *conta]}, N, **manda)
        fatte = Macchina(Programma(*doc_a_mano({Z: conta + [(11, I('XSEND', slot=1, a=620, u=u))]}, **manda))).corsa(4)
        assert [fatte[k][('o', 0)] for k in range(4)] == [1, 0, 1, 1]
        # lo stesso con un lotto di stato: r vale (q != 1), la FPGA 1 riceve sempre 1
        ferma_con('r: stato del Vcycle 1, un lotto', {Z: [(0, I('XSEND', slot=7, a=K)), *conta], (1, 0): [(4, I('XRCV', rd=700, posto=0))]},
                  5, voli=voli, F=2, registri={'q': q16(0, 600), 'r': q16(0, 620)}, lotti=[
            dict(tipo='stato', da=0, a=1, scadenza=4, voci=[dict(casella=7, stato=['r', 0], posti=[[0, 0]])])])
    ferma_con('q: stato del Vcycle 0, un lotto o una copia', {Z: [(0, S(600, 1)), (1, S(602, 2))]}, voli=1,
              registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[[[0, 0, 602]]])})
    # ISA v2 §6: q da 1 bit va 0, 1, 2, 3, 0: in fondo alla corsa da 4 è a posto, ma prima ha un bit acceso sopra la larghezza
    ferma_con('q: stato del Vcycle 1, bit accesi', {Z: [(0, I('ADD', rd=700, a=600, b=K)), (3, I('AND', rd=600, a=700, b=1501))]}, 4,
              voli=1, core_extra={Z: dict(init=[[K, 1], [1501, 3]])}, registri={'q': dict(w=1, padrone=[[0, 0, 600]], copie=[])})
    # la seconda parola, la seconda uscita, un'uscita costante
    due = [(q, I('XSEND', slot=1 + q, a=K)) for q in (0, 1)]
    voci = lambda *u: dict(lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1 + i, uscita=x) for i, x in enumerate(u)])])
    zero = dict(core_extra={Z: dict(init=[[K, 1], [620, 1], [621, 0]])})
    ferma_con('o: uscita del Vcycle 0, un lotto', {Z: due}, **zero, uscite={'o': dict(w=20, parole=[[0, 0, 620], [0, 0, 621]])},
              **voci(['o', 0], ['o', 1]))
    ferma_con('z: uscita del Vcycle 0, un lotto', {Z: due}, **zero, uscite={
        n: dict(w=16, parole=[[0, 0, r]]) for n, r in (('o', 620), ('z', 621))}, **voci(['o', 0], ['z', 0]))

    # chi guarda solo la prima parola, copia, voce, corsa, FPGA o core, o solo i posti singoli, deve sbagliare. x vale (q != 1): 1, 0, 1, 1
    r = lambda w, *posti, f=0, c=0: dict(w=w, padrone=[[f, c, p] for p in posti[0]], copie=[[[f, c, p] for p in y] for y in posti[1:]])
    storto = lambda *x: [(4, I('SEQ', rd=700, a=600, b=K)), (10, I('ADD', rd=600, a=600, b=K))] + [
        (7 + i, I('XOR', rd=p, a=700, b=K)) for i, p in enumerate(x)]
    uni = lambda *x: [(i, S(p)) for i, p in enumerate(x)]
    testo = 'r: stato del Vcycle 1, un lotto o una copia'
    ferma_con(testo, {Z: uni(620, 621, 630, 631) + [(5, S(640))] + storto(641)}, 4, voli=1, registri={
        'q': r(16, [600]), 'r': r(32, [620, 621], [630, 631], [640, 641])})
    ferma_con(testo, {Z: [(i, I('XSEND', slot=7 + i, a=K)) for i in (0, 1)] + [(2, S(620))] + storto(621), (1, 0): []}, 4, voli=1, F=2,
              registri={'q': r(16, [600]), 'r': r(32, [620, 621])}, lotti=[dict(tipo='stato', da=0, a=1, scadenza=19, voci=[
                  dict(casella=7 + i, stato=['r', i], posti=[[0, i]]) for i in (0, 1)])])
    ferma_con(testo, {Z: uni(11) + storto(21)}, 4, voli=1, registri={'q': r(16, [600]), 'r': r(16, [10], [20])})
    ferma_con(testo, {Z: [], (1, 1): uni(620) + storto(630)}, 4, voli=1, F=2, registri={
        'q': r(16, [600], f=1, c=1), 'r': r(16, [620], [630], f=1, c=1)})
    for prima, maschera in ((1, 0), (0, 1)):                    # nella seconda corsa, e nel Vcycle della fermata
        m = Macchina(Programma(*doc_a_mano({Z: uni(620) + storto(630) + [(11, I('XSEND', slot=1, a=700))]}, voli=1, registri={
            'q': r(16, [600]), 'r': r(16, [620], [630])}, lotti=fermate())))
        try:
            if prima:
                m.corsa(1)
            m.corsa(3, maschera=maschera)
        except ErroreV4 as e:
            assert testo in str(e), e
        else:
            raise AssertionError(testo)
    # un'uscita senza lotto, larga 17 bit: nella parola 1 passa 0, 1, 2, 3
    ferma_con('o: uscita del Vcycle 2, bit accesi', {Z: [(0, S(620)), (1, I('AND', rd=621, a=600, b=1501)), (3, I('ADD', rd=600, a=600, b=K))]},
              5, voli=1, core_extra={Z: dict(init=[[K, 1], [1501, 3]])}, registri={'q': r(16, [600])},
              uscite={'o': dict(w=17, parole=[[0, 0, 620], [0, 0, 621]])})
    # §2.2: un SEND dello stadio 0 arriva entro la fine del suo Vcycle, 2 + 8 + 7 + 1 = 2 * 9
    lungo = lambda t: dict(core={Z: [(t, I('SEND', core=7, rd=1793, a=K))], (0, 7): []}, vcpl=9, L=8, NX=8, NY=1, registri={'q': r(16, [1792], c=7)})
    Macchina(Programma(*doc_a_mano(**lungo(2)))).corsa(3)
    ferma_con('dopo la fine del suo Vcycle', **lungo(3))
    # §8: due lotti di ingresso non riempiono lo stesso posto; §6.4: una fotografia vecchia, ripristinata nella stessa macchina
    ferma_con('posto (0, 0, 0)', {Z: []}, ingressi={'i': dict(w=16)}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])]) for _ in (0, 1)])
    m = Macchina(Programma(*doc_a_mano({Z: [(0, I('LLD', rd=700, a=K, base=2)), (3, I('ADD', rd=600, a=700, b=K)),
                                            (6, I('LST', a=K, base=2, b=600, c=K))]}, voli=1, registri={'q': r(16, [600])})))
    m.corsa(2)
    foto = m.fotografia()
    m.corsa(7)
    m.ripristina(foto)
    m.corsa(3)
    assert (m.j, m.leggi_registro('q')) == (5, 5)


def prova_limiti(S, reg, usc):
    """i valori al limite: l'ultimo ammesso passa, il primo vietato no."""
    Z = (0, 0)
    entra = dict(ingressi={'i': dict(w=16)}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])])
    # §2.5: chi scrive un posto singolo sta nell'ultimo stadio, anche se è una XRCV o una LLD
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, I('XRCV', rd=600, posto=0))]}, **reg(600), **entra)
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, I('LLD', rd=600, a=K, base=0))]}, **reg(600))
    ferma_con('non scritto in questo Vcycle', {Z: [(1, I('GETC', rd=700, a=620)), (9, I('ADD', rd=620, a=K, b=K))]}, voli=1, **usc(620))
    Macchina(Programma(*doc_a_mano({Z: [(1, I('OR', rd=700, a=600, b=600))]}, **reg(600)))).corsa(3)       # stato che nessuno scrive
    # §5.4 con V = 1: s + L + X <= VCPL + scadenza, 8 + 3 + 9 = 20
    porta = lambda s: ({Z: [(s, I('XSEND', slot=7, a=K))], (1, 0): [(0, I('XRCV', rd=700, posto=0))]}, dict(
        voli=1, F=2, X=9, registri={'q': dict(w=16, padrone=[[0, 0, 1000]], copie=[])}, core_extra={
            (0, 0): dict(init=[[K, 1], [1000, 1]]), (1, 0): dict(cassetta=[[0, 1]])}, lotti=[
            dict(tipo='stato', da=0, a=1, scadenza=0, voci=[dict(casella=7, stato=['q', 0], posti=[[0, 0]])])]))
    core, k = porta(8)
    Macchina(Programma(*doc_a_mano(core, **k))).corsa(3)
    core, k = porta(9)
    ferma_con('scadenza prima dell\'arrivo', core, **k)
    # §6.3: con l'indirizzo uguale alla profondità il derivato vale 0
    m = Macchina(Programma(*doc_a_mano({Z: []}, registri={n: dict(w=16, padrone=[[0, 0, 600 + i]], copie=[]) for i, n in enumerate('qd')},
                                       memorie={'m': dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=4)},
                                       derivati=[dict(registro='d', memoria='m', nodi=[], indirizzo=('r', 'q'))])))
    m.fpga[0].M[0][4] = 9
    m.deposita({'q': 4})
    assert m.leggi_registro('d') == 0
    Macchina(Programma(*doc_a_mano({Z: [(0, S(600))]}, voli=1, L=20, **reg(600)))).corsa(2)               # L = VCPL
    ferma_con('condizioni ripetute', {Z: []}, condizioni=['a', 'a'])
    for core, k in (({Z: []}, dict(Rn=1024)), ({Z: []}, dict(W=32768)), ({Z: []}, dict(F=8)), ({Z: []}, dict(NX=64, NY=32)),
                    ({Z: []}, dict(core_extra={Z: dict(Rd=1792, init=[])})), ({Z: [(0, S(600))]}, dict(P=1))):
        Programma(*doc_a_mano(core, **k))


def prova_esempio():
    """§8: l'esempio di file del contratto si carica e gira. q parte da 5 e somma l'ingresso, o è l'ingresso."""
    testo = open(os.path.join(os.path.dirname(MV.TABELLA), 'ISA-v4.md'), encoding='utf-8').read()
    doc = json.loads(testo.split('```json\n')[1].split('```')[0])
    doc['core'][0]['tabella'] *= 32                             # nel testo è accorciata
    prog = [I('XRCV', rd=700, posto=0), I('NOP', n=13), I('ADD', rd=10, a=10, b=700), I('OR', rd=11, a=700, b=700), I('NOP', n=13),
            I('XSEND', slot=0, a=11)]
    m = Macchina(Programma(doc, {(0, 0): prog}))
    fatte = m.corsa(3, lambda k: {'i': k + 1})
    assert [fatte[k][('o', 0)] for k in range(3)] == [1, 2, 3]
    assert (m.leggi_registro('q'), m.leggi_registro('q_basso'), m.leggi_uscita('o'), m.leggi_memoria('m')) == (11, 1, 3, [0] * 8)


def prova_fermi():
    """§5.5 e §6.4: gli ingressi fermi si riscrivono dopo una corsa a flusso e dopo un ripristino."""
    p = Programma(*doc_a_mano({(0, 0): [(0, I('XRCV', rd=700, posto=0)), (6, I('ADD', rd=600, a=600, b=700))]}, voli=1,
                              ingressi={'i': dict(w=16)}, registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[])}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])]))
    m, nuova, stessa = Macchina(p), Macchina(p), Macchina(p)
    m.scrivi_ingressi_fermi({'i': 7})
    m.corsa(3)
    nuova.ripristina(m.fotografia())
    stessa.scrivi_ingressi_fermi({'i': 7})
    stessa.ripristina(m.fotografia())
    m.corsa(3)                                                  # fermi due corse di fila: non serve riscriverli
    assert m.leggi_registro('q') == 42
    m.corsa(1, lambda k: {'i': 5})                              # basta un Vcycle a flusso
    for x in (m, nuova, stessa):
        try:
            x.corsa(3)
        except ErroreV4 as e:
            assert 'ingressi fermi' in str(e), e
        else:
            raise AssertionError('ingressi fermi mai riscritti')
    nuova.scrivi_ingressi_fermi({'i': 7})
    nuova.corsa(3)
    assert nuova.leggi_registro('q') == 42


class Lenta(Macchina):
    """la FPGA 0 manda con ritardo `piano`, gli altri con ritardo 1."""
    piano = 30

    def spedisci(self, i, k, valori):
        self.ritardo = (self.piano,) * 2 if self.p.lotti[i]['da'] == 0 else (1, 1)
        super().spedisci(i, k, valori)


def prova_parola_vecchia():
    """§5.5: il Vcycle buttato può avere già mandato all'host la sua parola della fermata; nella corsa dopo non vale più."""
    p = Programma(*doc_a_mano({(0, 0): [(0, I('XRCV', rd=600, posto=0)), (30, I('XSEND', slot=1, a=600))],
                               (1, 0): [(0, I('XSEND', slot=2, a=1501))]}, vcpl=40, F=2, X=30, Q=2, ingressi={'i': dict(w=1)},
                              core_extra={(1, 0): dict(init=[[K, 1], [1501, 0], [620, 0]])},
                              uscite={'o': dict(w=16, parole=[[1, 0, 620]])}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])]),
        dict(tipo='uscita', da=1, a='host', voci=[dict(casella=2, uscita=['o', 0])]), *fermate(F=2)]))
    for pausa in (0, 50):
        for s in range(20):
            m, visti = Lenta(p, s, (1, 1), code='mittente'), []

            def banco(k, _o):
                visti.append(k - 1)
                return {'i': int(k == 5)}                       # la condizione è un ingresso: vale 1 solo per k = 5
            m.corsa(5, reattivo=banco, maschera=1)
            m.passa(pausa)
            m.corsa(5, reattivo=banco, maschera=1)
            assert (m.j, max(visti)) == (6, 5), f'fermo a {m.j}, il banco ha visto O({max(visti)})'
    # lo stesso quando la corsa prima è finita per la fermata: q cresce di 1, si ferma quando vale 5, poi si deposita ancora 5
    p = Programma(*doc_a_mano({(0, 0): [(0, I('XRCV', rd=700, posto=0)), (2, I('OR', rd=600, a=21, b=21, u=1)),
                                        (10, I('SEQ', rd=30, a=600, b=1501)), (11, I('ADD', rd=20, a=600, b=K)),
                                        (14, I('XSEND', slot=1, a=30))],
                               (1, 0): [(0, I('XSEND', slot=2, a=1501))]}, vcpl=40, F=2, X=30, Q=2, ingressi={'i': dict(w=1)},
                              core_extra={(0, 0): dict(init=[[K, 1], [1501, 5]]), (1, 0): dict(init=[[1501, 0], [620, 0]])},
                              registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[])},
                              uscite={'o': dict(w=16, parole=[[1, 0, 620]])}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])]),
        dict(tipo='uscita', da=1, a='host', voci=[dict(casella=2, uscita=['o', 0])]), *fermate(F=2)]))
    for pausa in (0, 50):
        for s in range(20):
            m, visti = Lenta(p, s, (1, 1), code='mittente'), []

            def guarda(k, _o):
                visti.append(k - 1)
                return {'i': 0}
            m.corsa(20, reattivo=guarda, maschera=1)
            assert (m.j, m.leggi_registro('q'), max(visti)) == (6, 6, 5), (m.j, visti)
            m.passa(pausa)
            m.deposita({'q': 5})
            m.corsa(20, reattivo=guarda, maschera=1)
            assert (m.j, max(visti)) == (7, 6), f'fermo a {m.j}, il banco ha visto O({max(visti)})'


def prova_basta():
    """§2.6: il banco che vuole smettere prima di N alza un ingresso che il programma mette nella parola della fermata."""
    for voli in (1, 2):
        p = Programma(*doc_a_mano({(0, 0): [
            (0, I('XRCV', rd=600, posto=0)), (3, I('XSEND', slot=1, a=600)), (4, I('XSEND', slot=2, a=K))]}, vcpl=40, Q=2, voli=voli,
            ingressi={'basta': dict(w=1)}, core_extra={(0, 0): dict(init=[[K, 1], [620, 1]])},
            uscite={'o': dict(w=16, parole=[[0, 0, 620]])}, lotti=[
                dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['basta', 0], posti=[[0, 0]])]),
                dict(tipo='uscita', da=0, a='host', voci=[dict(casella=2, uscita=['o', 0])]), *fermate()]))
        for s in range(20):
            m = Macchina(p, s, (1, 60))
            fatte = m.corsa((1 << 32) - 1, reattivo=lambda k, _o: {'basta': int(k == 7)}, maschera=1)      # deciso guardando O(6)
            assert (m.j, m.parola, sorted(fatte)) == (8, 1, list(range(8))), (voli, s, m.j)


def prova_rallenta():
    """§5.5, 'per non rallentare': con V = 2 e la maschera conta anche quando parte la fermata. VCPL 120, L 3, scambio 30."""
    for s_f, piena in ((176, True), (177, False)):              # 176 + 3 + 2 * 30 = 239 < 2 * 120 + 0
        p = Programma(*doc_a_mano({(0, 0): [(0, I('XSEND', slot=1, a=K)), (s_f - 120, I('XSEND', slot=2, a=1501, u=1))]},
                                  vcpl=120, X=30, Q=4, core_extra={(0, 0): dict(init=[[K, 1], [1501, 0], [620, 1]])},
                                  ingressi={'i': dict(w=16)}, uscite={'o': dict(w=16, parole=[[0, 0, 620]])}, lotti=[
            dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])]),
            dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['o', 0])]), *fermate(casella=2)]))
        cicli = []
        for maschera in (0, 1):
            m = Macchina(p, 0, (30, 30))
            m.corsa(50, reattivo=lambda k, _o: {'i': k}, maschera=maschera)
            cicli.append(m.n)
        assert (cicli[1] == cicli[0]) == piena, (s_f, cicli)


def prova_stimoli(n=60):
    """§5.5: ingressi a flusso da un generatore con memoria. L'host tiene i gruppi già presi e dopo una fermata li rimanda uguali."""
    for s in range(n):
        for voli in (1, 2):
            cir = G.Circuito(s)
            try:
                p = Programma(*G.compila(cir, s, voli))
            except G.NonSta:
                continue
            r, gruppi = random.Random(s), []

            def host(k):
                while len(gruppi) <= k:                         # una coda di stimoli: si prende una volta sola
                    gruppi.append({f'i{i}': r.getrandbits(16) for i in range(cir.ninp)})
                return gruppi[k]
            m, it = Macchina(p, s, (1, 40)), G.Interprete(cir)
            for N, maschera in ((12, 1), (12, 1), (4, 0)):
                j0 = m.j
                m.corsa(N, host, maschera)
                CONTI['stimoli già presi oltre la fermata'] += len(gruppi) > m.j
                for k in range(j0, m.j):
                    out, _f = it.ciclo([gruppi[k][f'i{i}'] for i in range(cir.ninp)])
                confronta(m, it, cir, out, f'stimoli, seme {s} voli {voli}')
    assert CONTI['stimoli già presi oltre la fermata'] > n / 2


def prova_banco(n=200):
    """§5.5: un banco di prova con memoria (non si può richiamare due volte) non vede mai un Vcycle che poi si butta, e dopo una
    fermata e un deposito la corsa riprende giusta. §2.6: l'host legge la parola dell'ultimo Vcycle chiuso."""
    for s in range(n):
        for voli in (1, 2):
            cir = G.Circuito(s)
            try:
                p = Programma(*G.compila(cir, s, voli))
            except G.NonSta:
                continue
            if not p.reattivo:
                continue

            class Banco:
                def __init__(self):
                    self.gruppi, self.visti, self.somma = {}, [], s

                def __call__(self, k, o):
                    if k not in self.gruppi:                    # un gruppo già calcolato si rimanda uguale
                        assert k == len(self.gruppi)
                        self.visti.append(k - 1)
                        self.somma = (self.somma * 31 + sum((self.uscite[k - 1] if o is None and k else o or {}).values())) & 0xFFFF
                        self.gruppi[k] = {f'i{i}': self.somma ^ i for i in range(cir.ninp)}
                    return self.gruppi[k]
            m, it, vero, finto = Macchina(p, s, (1, 40), sfalsa=20), G.Interprete(cir), Banco(), Banco()
            vero.uscite, finto.uscite = {}, {}
            for giro, (N, maschera) in enumerate(((12, 1), (6, 0), (5, 1 + s % 2))):      # con 2 la fermata scatta ma non conta
                j0 = m.j
                vero.uscite.update(m.corsa(N, reattivo=vero, maschera=maschera))
                assert max(vero.visti) < m.j, f'seme {s} voli {voli}: il banco ha visto il Vcycle buttato'
                for k in range(j0, j0 + N):
                    out, ferma = it.ciclo([finto(k, finto.uscite.get(k - 1))[f'i{i}'] for i in range(cir.ninp)])
                    finto.uscite[k] = {(f'u{i}', 0): v for i, v in enumerate(out)}
                    if ferma & maschera:
                        break
                assert (m.j, m.parola, vero.uscite) == (k + 1, ferma, finto.uscite), f'seme {s} voli {voli} giro {giro}'
                confronta(m, it, cir, out, f'banco, seme {s} voli {voli} giro {giro}')
                CONTI['banco con memoria: fermate prima di N'] += k < j0 + N - 1
                it.R[0] = 0x1234 + giro
                m.deposita({'r0': 0x1234 + giro})
            CONTI['banco con memoria: programmi'] += 1


def prova_numero_di_corsa():
    """§5.6: il numero di corsa di una FPGA lo scrive l'host al caricamento e al ripristino, a qualunque numero sia."""
    p = Programma(*doc_a_mano({(0, 0): [(0, I('XRCV', rd=600, posto=0))]}, ingressi={'i': dict(w=16)}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])]))
    for n in (0, 32767, 32768, 65535, 1 << 20):
        m = Macchina(p, 0, (1, 20), corsa_n=n, sfalsa=300)
        m.corsa(3, lambda k: {'i': k})
        foto = m.fotografia()
        m.fpga[0].corsa_n = n + 20000                           # una FPGA riavviata, con un numero qualunque
        m.ripristina(foto)
        m.corsa(3, lambda k: {'i': k})
        assert m.j == 6 and m.corsa_n == n + 2


def prova_fra_corse():
    """§5.1 e §5.2, casi che i programmi a caso incontrano di rado."""
    Z = (0, 0)
    # un lotto di uscita con le caselle nei due stadi: due raccolte aperte insieme, e una a metà quando il motore si ferma
    p = Programma(*doc_a_mano({Z: [(0, I('XSEND', slot=1, a=K, u=0)), (9, I('XSEND', slot=2, a=1501, u=1))]},
                              core_extra={Z: dict(init=[[K, 1], [1501, 2], [610, 1], [611, 2]])}, Q=2,
                              uscite={'o': dict(w=32, parole=[[0, 0, 610], [0, 0, 611]])},
                              lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['o', 0]),
                                                                               dict(casella=2, uscita=['o', 1])])]))
    m = Macchina(p, 1, (1, 30))
    for n in (1, 4, 1):
        j = m.j
        assert m.corsa(n) == {k: {('o', 0): 1, ('o', 1): 2} for k in range(j, j + n)}
    # la maschera guarda tutti i 16 bit della parola
    m = Macchina(Programma(*doc_a_mano({Z: [(0, I('XSEND', slot=1, a=1501))]}, core_extra={Z: dict(init=[[1501, 0x8000]])},
                                       lotti=fermate())))
    m.corsa(5, maschera=0x7FFF)
    assert m.j == 5
    m.corsa(5, maschera=0x8000)
    assert m.j == 6
    # fermata al primo Vcycle con un ingresso ancora in viaggio, poi ingressi fermi: il ritardatario non deve entrare
    for voli in (1, 2):
        for s in range(20):
            m = Macchina(Programma(*doc_a_mano(
                {Z: [(0, I('XRCV', rd=600, posto=0)), (1, I('XSEND', slot=1, a=K)), (6, I('OR', rd=700, a=600, b=600))]},
                voli=voli, vcpl=40, Q=2, ingressi={'i': dict(w=16)},
                lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])]),
                       *fermate()])), s, (1, 200))
            m.corsa(9, lambda k: {'i': 100 + k}, maschera=1)
            assert m.j == 1
            m.scrivi_ingressi_fermi({'i': 7})
            m.passa(300)
            m.corsa(2)
            assert m.j == 3 and m.fpga[0].V[0][700] == 7 and m.fpga[0].K[0][0] == [7, 7], (voli, s)


def prova_larghezze():
    """valori che non sono di 16 bit (ISA v2 §6): ingresso, registro e uscita da 20 bit, pezzi impacchettati (§6.3)."""
    Z, nome = (0, 0), dict(w=20, copie=[])

    def macchina():
        core = {Z: [(0, I('XRCV', rd=600, posto=0)), (1, I('XRCV', rd=601, posto=1)),
                    (4, I('OR', rd=610, a=600, b=600, u=0)), (5, I('AND', rd=611, a=601, b=1501, u=0)),
                    (6, I('OR', rd=620, a=600, b=600, u=0)), (7, I('OR', rd=621, a=601, b=601, u=0))]}
        return Macchina(Programma(*doc_a_mano(
            core, voli=1, core_extra={Z: dict(init=[[1501, 0xF]])}, ingressi={'i': dict(w=20)},
            registri={'q': dict(nome, padrone=[[0, 0, 610], [0, 0, 611]])},
            uscite={'o': dict(w=20, parole=[[0, 0, 620], [0, 0, 621]])},
            pacchi={'basso': dict(registro='q', bit=0, w=1), 'mezzo': dict(registro='q', bit=14, w=4)},
            lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=0,
                        voci=[dict(ingresso=['i', q], posti=[[0, q]]) for q in (0, 1)])])))
    m, v = macchina(), 0xA5C3B
    m.corsa(1, lambda k: {'i': v})
    assert (m.leggi_registro('q'), m.leggi_uscita('o')) == (v, v)
    assert (m.leggi_registro('basso'), m.leggi_registro('mezzo')) == (1, v >> 14 & 15)
    m.deposita({'mezzo': 0b0110})
    assert m.leggi_registro('q') == v & ~(15 << 14) | 0b0110 << 14 and m.leggi_registro('basso') == 1

    def errore(testo, f):
        try:
            f()
        except ErroreV4 as e:
            assert testo in str(e), e
            CONTI['regole strette provate'] += 1
        else:
            raise AssertionError(testo)
    errore('ingresso più largo', lambda: m.corsa(1, lambda k: {'i': 1 << 20}))
    errore('ingresso più largo', lambda: macchina().scrivi_ingressi_fermi({'i': 1 << 20}))
    m = macchina()
    errore('deposito più largo', lambda: m.deposita({'q': 1 << 20}))
    errore('deposito più largo', lambda: m.deposita({'mezzo': 16}))
    mem = {'m': dict(fpga=0, core=0, base=0, w=4, parole_per_voce=1, profondita=4)}
    x = Macchina(Programma(*doc_a_mano({Z: []}, memorie=mem)))
    x.deposita({}, {('m', 3): 15})
    assert x.leggi_memoria('m') == [0, 0, 0, 15]
    errore('fuori misura', lambda: x.deposita({}, {('m', 4): 0}))
    errore('fuori misura', lambda: x.deposita({}, {('m', 0): 16}))
    x.fpga[0].M[0][2] = 16
    errore('bit accesi', lambda: x.leggi_memoria('m'))
    # memoria da 32 bit: lettura, deposito, fotografia, e un derivato con il riporto nell'indirizzo (§6.3)
    q, tab = ('r', 'q'), [0] * 32
    der = dict(registro='d', memoria='m', tabella=tab, indirizzo=('n', 1),
               nodi=[('ADD', {}, [q, ('k', 0xFFFF)]), ('ADDC', {}, [q, ('k', 0), ('n', 0)])])       # q, più 1 se q > 0
    x = Macchina(Programma(*doc_a_mano({Z: []}, memorie={'m': dict(fpga=0, core=0, base=1, w=32, parole_per_voce=2, profondita=4)},
                                       registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[]),
                                                 'd': dict(w=32, padrone=[[0, 0, 601], [0, 0, 602]], copie=[])}, derivati=[der])))
    x.deposita({'q': 2}, {('m', b): 0x11110000 * b + b for b in range(4)})
    assert x.fpga[0].M[0][1:9] == [0, 0, 1, 0x1111, 2, 0x2222, 3, 0x3333]
    assert x.leggi_memoria('m')[3] == 0x33330003 == x.leggi_registro('d')
    foto = x.fotografia()
    x.deposita({'q': 8}, {('m', 3): 0})
    assert x.leggi_registro('d') == 0                           # indirizzo 9, fuori dalla memoria
    x.ripristina(foto)
    assert x.fotografia() == foto and x.leggi_registro('d') == 0x33330003
    m.fpga[0].V[0][611] = 0x10                                  # come un compilatore che dimentica una maschera
    errore('bit accesi', lambda: m.leggi_registro('q'))
    m.fpga[0].V[0][621] = 0x10
    errore('bit accesi', lambda: m.leggi_uscita('o'))
    p = Programma(*doc_a_mano({Z: [(0, I('XSEND', slot=1, a=1501))]}, core_extra={Z: dict(init=[[1501, 0x10], [620, 0]])},
                              uscite={'o': dict(w=4, parole=[[0, 0, 620]])},
                              lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['o', 0])])]))
    errore('bit accesi', lambda: Macchina(p).corsa(1))
    # derivati in catena (d1 = a[q], d2 = b[d1]), rifatti anche se si depositano solo memorie
    tab = [0] * 32
    x = Macchina(Programma(*doc_a_mano(
        {Z: []}, registri={n: dict(w=16, padrone=[[0, 0, 600 + i]], copie=[]) for i, n in enumerate(('q', 'd1', 'd2'))},
        memorie={n: dict(fpga=0, core=0, base=b, w=16, parole_per_voce=1, profondita=4) for n, b in (('a', 0), ('b', 8))},
        derivati=[dict(registro=d, memoria=n, nodi=[], indirizzo=('r', y)) for d, n, y in (('d1', 'a', 'q'), ('d2', 'b', 'd1'))])))
    x.deposita({'q': 2}, {('a', 2): 3, ('b', 3): 77})
    assert x.leggi_registro('d2') == 77
    x.deposita({}, {('a', 2): 1, ('b', 1): 78})
    assert x.leggi_registro('d2') == 78
    # il deposito azzera C
    x = Macchina(Programma(*doc_a_mano({Z: [(1, I('ADD', rd=600, a=1501, b=K, u=1))]}, core_extra={
        Z: dict(init=[[K, 1], [1501, 0xFFFF]])}, registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[])})))
    x.corsa(2)
    prima = x.fpga[0].C[0][600]
    x.deposita({'q': 9})
    assert (prima, x.fpga[0].C[0][600]) == (1, 0)
    # un registro da 20 bit in una cassetta di un'altra FPGA: ogni parola al suo posto
    manda = [(q, I('XSEND', slot=7 + q, a=K)) for q in (0, 1)] + [(5 + q, I('OR', rd=600 + q, a=K, b=K, u=1)) for q in (0, 1)]
    m = Macchina(Programma(*doc_a_mano(
        {Z: manda, (1, 0): [(12 + q, I('XRCV', rd=601 + q, posto=q)) for q in (0, 1)]}, F=2,
        registri={'q': dict(nome, padrone=[[0, 0, 600], [0, 0, 601]])}, lotti=[dict(tipo='stato', da=0, a=1, scadenza=12, voci=[
            dict(casella=7 + q, stato=['q', q], posti=[[0, q]]) for q in (0, 1)])])))
    m.deposita({'q': 0xA1234})
    assert [m.fpga[1].K[0][q][0] for q in (0, 1)] == [0x1234, 0xA] and m.leggi_registro('q') == 0xA1234
    m.fpga[1].K[0][1][0] = 3
    errore('una cassetta non vale', lambda: m.leggi_registro('q'))
    # C = 0 dopo un SEND: il riporto non viaggia
    x = Macchina(Programma(*doc_a_mano(
        {Z: [(0, I('ADD', rd=600, a=1501, b=K)), (3, I('SEND', core=1, rd=2000, a=600))],
         (0, 1): [(1, I('OR', rd=620, a=610, b=610, u=1)), (8, I('GETC', rd=610, a=2000))]},
        core_extra={Z: dict(init=[[K, 1], [1501, 0xFFFF]])}, registri={'q': dict(w=16, padrone=[[0, 1, 620]], copie=[])})))
    x.corsa(2)
    assert x.leggi_registro('q') == 0


def prova_pausa_minima():
    """§5.3: una pausa più corta di hmax può far scontrare due messaggi che senza pausa non si toccano; con hmax no."""
    # il core 0 manda al core 5 (h = 3) al ciclo 0; il core 5 a sé stesso (h = 0) al ciclo 1
    core = {(0, 0): [(0, I('SEND', core=5, rd=2000, a=K))], (0, 5): [(1, I('SEND', core=5, rd=2001, a=K))]}
    for w in range(1, 7):
        m = Macchina(Programma(*doc_a_mano(core)))
        g = m.fpga[0]
        g._pausa()
        assert m.p.hmax == 3 and g.pausa == 2, 'toro 3 x 2: hmax 3, e il ciclo vero di adesso è il primo dei 3'
        m.p.hmax = w
        vecchio, volte = g._emetti, []

        def emetti(n):
            if g.t == 1 and not volte:
                volte.append(1)
                g.pausa = w - 1
                g.t -= 1                                        # questo ciclo vero è il primo della pausa
                return
            vecchio(n)
        g._emetti = emetti
        try:
            m.corsa(1)
            esito = 'ok'
        except ErroreV4 as e:
            assert "('arrivo', 5)" in str(e)
            esito = 'scontro'
        assert esito == ('scontro' if w == 2 else 'ok'), (w, esito)
        assert volte
    # la stessa cosa con le pause vere, su un toro dove hmax non è NX: 4 x 3, dal core 0 all'11 (h = 5), ingresso in ritardo
    core = {(0, 0): [(0, I('SEND', core=11, rd=2000, a=K))], (0, 11): [(1, I('SEND', core=11, rd=2001, a=K))]}
    p = Programma(*doc_a_mano(core, NX=4, NY=3, voli=1, ingressi={'i': dict(w=16)}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=1, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])]))
    for rit in range(1, 40):
        Macchina(p, 0, (rit, rit)).corsa(3, lambda k: {'i': k})
    # e in fondo al periodo, dove si aspetta la fermata
    core = {(0, 0): [(0, I('XSEND', slot=1, a=K)), (19, I('SEND', core=5, rd=2000, a=K))],
            (0, 5): [(0, I('SEND', core=5, rd=2001, a=K))]}
    p = Programma(*doc_a_mano(core, Q=4, lotti=fermate()))
    for rit in range(26, 55):
        Macchina(p, 0, (rit, rit)).corsa(5)
    # e quando manca il credito (§5.4)
    core = {(0, 0): [(0, I('SEND', core=11, rd=2000, a=K))], (0, 11): [(1, I('SEND', core=11, rd=2001, a=K))],
            (0, 5): [(1, I('XSEND', slot=1, a=K))]}
    p = Programma(*doc_a_mano(core, 21, NX=4, NY=3, voli=1, uscite={'o': dict(w=16, parole=[[0, 5, 600]])},
                              core_extra={(0, 5): dict(init=[[K, 1], [600, 1]])},
                              lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['o', 0])])]))
    for rit in range(1, 40):
        Macchina(p, 0, (rit, rit)).corsa(4)
    CONTI['pausa minima'] += 1


def a_clock_fermo(m):
    """§5.3, l'altra strada: chi aspetta ferma tutto il clock, anche gli effetti già partiti, un ciclo alla volta."""
    for g in m.fpga:
        def passo(_n, g=g, vero=g.passo, clock=[0]):
            if g.stato != MV.FERMO:
                prima = g.pause
                vero(clock[0])
                g.pausa = 0
                clock[0] += g.pause == prima
        g.passo = passo
    return m


def bloccata(m, *a, **k):
    try:
        m.corsa(*a, **k)
    except ErroreV4 as e:
        assert 'bloccata' in str(e), e
        return True
    return False


def prova_host_bloccato(n=60):
    """§5.5: un host che aspetta le uscite di k per dare gli ingressi di k + 1 non blocca mai un programma `reattivo`; gli
    altri la corsa li rifiuta, e senza quel controllo con il clock fermo si bloccano davvero (con la pausa quasi tutti)."""
    # il limite esatto: s + L = VCPL + scadenza va bene, un ciclo dopo no. VCPL 20, L 3, scadenza 5, XSEND nel secondo stadio
    for t in (2, 3):
        p = Programma(*doc_a_mano({(0, 0): [(t, I('XSEND', slot=1, a=K, u=1)), (8, I('XRCV', rd=600, posto=0))]},
                                  ingressi={'i': dict(w=16)}, uscite={'o': dict(w=16, parole=[[0, 0, 620]])}, Q=2,
                                  core_extra={(0, 0): dict(init=[[K, 1], [620, 1]])}, lotti=[
            dict(tipo='ingresso', da='host', a=0, scadenza=5, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])]),
            dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['o', 0])])]))
        assert p.reattivo == (t == 2)
        p.reattivo = True
        assert bloccata(a_clock_fermo(Macchina(p)), 4, reattivo=lambda k, o: {'i': 1}) == (t == 3)
    visti = collections.Counter()
    for s in range(n):
        for voli in (1, 2):
            cir = G.Circuito(s)
            try:
                p = Programma(*G.compila(cir, s, voli))
            except G.NonSta:
                continue
            ing = lambda k, o: {f'i{i}': 1 for i in range(cir.ninp)}
            visti[p.reattivo] += 1
            if p.reattivo:
                for m in (Macchina(p, s, (1, 60)), a_clock_fermo(Macchina(p, s, (1, 60)))):
                    assert not bloccata(m, 4, reattivo=ing, maschera=s % 2), f'seme {s} voli {voli}'
                continue
            try:
                Macchina(p, s).corsa(4, reattivo=ing)
            except ErroreV4 as e:
                assert 'reattivo' in str(e)
            else:
                raise AssertionError('accettata')
            p.reattivo = True
            visti['bloccati'] += bloccata(Macchina(p, s), 4, reattivo=ing)
            visti['bloccati a clock fermo'] += bloccata(a_clock_fermo(Macchina(p, s)), 4, reattivo=ing)
    assert visti[True] and visti['bloccati'], visti
    CONTI['host reattivo: programmi che lo reggono, nessuno si blocca'] += visti[True]
    CONTI['host reattivo: programmi che non lo reggono'] += visti[False]
    CONTI['host reattivo: di questi, si bloccano con la pausa'] += visti['bloccati']
    CONTI['host reattivo: di questi, si bloccano a clock fermo'] += visti['bloccati a clock fermo']


class HostSordo(Macchina):
    def host_legge(self, _i):                                   # prima manda tutto, poi legge
        return self.prossimo > self.ultimo or not self.in_corsa


class HostSenzaFermata(Macchina):
    def host_legge(self, i):                                    # le parole della fermata solo a fine corsa: con la maschera a 0
        return self.p.lotti[i]['tipo'] != 'fermata' or not self.in_corsa           # sembra che non servano


class UnaCoda(Macchina):
    """chi arriva alla stessa FPGA, da qualunque mittente, si mette in una coda sola nell'ordine di arrivo."""
    def coda_di(self, i):
        a = self.p.lotti[i]['a']
        return ('host', i) if a == 'host' else a

    def spedisci(self, i, k, valori):                           # senza il controllo su Q: qui può restare tutto fermo
        if not hasattr(self, 'ultimo_da'):
            self.ultimo_da = collections.Counter()
        x, coda = self.p.lotti[i], self.viaggio[self.coda_di(i)]
        capi = (x['da'], x['a'])
        quando = self.ultimo_da[capi] = max(self.n + self.rnd.randint(*self.ritardo), self.ultimo_da[capi])
        coda.append((quando, i, *self._numeri(k), valori))
        coda.sort(key=lambda z: z[0])                           # a pari arrivo resta l'ordine di partenza
        self.transito[i] += 1


def prova_code(n=60):
    """§5.1 e §5.5: servono code separate per mittente, e un host che svuota sempre uscite e parole della fermata. Con
    le due regole non si blocca niente; senza, sì."""
    visti = collections.Counter()
    for s in range(n):
        for voli in (1, 2):
            cir = G.Circuito(s)
            try:
                p = Programma(*G.compila(cir, s, voli))
            except G.NonSta:
                continue
            ing = lambda k: {f'i{i}': k for i in range(cir.ninp)}
            fermi = ing(5)
            for tipo in ('lotto', 'coppia', 'mittente'):
                assert not bloccata(Macchina(p, s, (1, 60), code=tipo), 12, ing), f'seme {s} voli {voli} {tipo}'
            if any(x['tipo'] == 'ingresso' for x in p.lotti):
                CONTI['host che non legge: programmi'] += 1
                CONTI['host che non legge: bloccati'] += bloccata(HostSordo(p, s, (1, 60)), 12, ing)
            if p.ferma:
                CONTI['host che non legge le parole della fermata: programmi'] += 1
                CONTI['host che non legge le parole della fermata: bloccati'] += bloccata(HostSenzaFermata(p, s, (1, 60)), 12, ing)
            if p.F > 1:
                m = UnaCoda(p, s, (1, 60))
                m.scrivi_ingressi_fermi(fermi)
                visti['una coda'] += 1
                visti['bloccati'] += bloccata(m, 12)
    CONTI['una coda sola per FPGA: programmi'] += visti['una coda']
    CONTI['una coda sola per FPGA: bloccati'] += visti['bloccati']
    assert visti['bloccati'], visti
    for chi in ('host che non legge', 'host che non legge le parole della fermata'):
        assert CONTI[f'{chi}: bloccati'] == CONTI[f'{chi}: programmi'] > n / 2, chi


def prova_immagini():
    """§6.3-6.5: il contenuto iniziale di una memoria (`isa` = 104), l'immagine data da fuori, e chi non la può ricevere."""
    def rifiuta(testo, f):
        try:
            f()
        except ErroreV4 as e:
            assert testo in str(e), f'atteso "{testo}", avuto "{e}"'
        else:
            raise AssertionError(f'accettato: {testo}')
    d, ist = doc_a_mano({(0, 0): [(0, I('LLD', rd=600, a=600, base=0))]}, voli=1, registri={'q': dict(w=16, padrone=[[0, 0, 600]], copie=[])})
    vuota = dict(format='hex', lsb=0, start=0, end=None, sha256='0' * 64, path='/a')
    con = dict(d, isa=104, derivati=[], immagini={'tutta': dict(vuota, words=[[0, '7'], [7, '1f']])})
    p = Programma(con, ist, images=True)
    m = Macchina(p)
    assert m.leggi_memoria('tutta') == [7, *[0] * 6, 31, *[0] * 24]
    foto = m.fotografia()
    m.corsa(2, lambda _k: {})
    assert m.leggi_registro('q') == 31                          # M[0] = 7, M[7] = 31
    m.ripristina(foto)
    m.corsa(1, lambda _k: {})
    assert m.leggi_registro('q') == 7
    with tempfile.TemporaryDirectory() as cartella:
        nome = os.path.join(cartella, 'b.hex')
        with open(nome, 'w') as h:
            h.write('5')
        m = Macchina(p.load_image('tutta', nome, warn=lambda _t: None))
        assert m.leggi_memoria('tutta') == [5, *[0] * 31]       # niente resta di quella di prima
        rifiuta('non dice che', lambda: Programma(d, ist).load_image('tutta', nome))
        rifiuta('does not say that', lambda: Programma(dict(con, loadable=[]), ist, images=True).load_image('tutta', nome))
    rifiuta('qui non gestito', lambda: Programma(con, ist))
    rifiuta('qui non gestito', lambda: p.memorie)
    rifiuta('non è una fotografia', lambda: m.ripristina(dict(foto, memorie={'tutta': [1] * 32})))
    rifiuta('inesistente', lambda: m.deposita({}, {('altra', 0): 1}))
    for ferma in d, con:                                        # senza `loadable` non si deposita, con e senza immagini
        rifiuta('non dice che', lambda: Macchina(Programma(dict(ferma, loadable=[]), ist, images=True)).deposita({}, {('tutta', 0): 1}))     # noqa: B023
    # una lettura anticipata il cui indirizzo è un pezzo (`pacchi`) di un'altra: anche lei si rifà
    d, ist = doc_a_mano({(0, 0): []}, voli=1, registri={n: dict(w=16, padrone=[[0, 0, 600 + i]], copie=[]) for i, n in enumerate(('pc', 'd1', 'd2'))},
                        memorie={n: dict(fpga=0, core=0, base=b, w=16, parole_per_voce=1, profondita=16) for n, b in (('m1', 0), ('m2', 16))},
                        pacchi={'basso': dict(registro='d1', bit=0, w=4)})
    con = dict(d, isa=104, loadable=['m1', 'm2'], immagini={'m1': dict(vuota, words=[[0, '13']]), 'm2': dict(vuota, words=[[3, '77'], [5, '99']])},
               derivati=[dict(registro=r, memoria=m, nodi=[], indirizzo=['r', a]) for r, m, a in (('d1', 'm1', 'pc'), ('d2', 'm2', 'basso'))])
    con['core'][0]['init'] = [[601, 0x13], [602, 0x77]]
    with tempfile.TemporaryDirectory() as cartella:
        nome = os.path.join(cartella, 'b.hex')
        with open(nome, 'w') as h:
            h.write('25')
        m = Macchina(Programma(con, ist, images=True).load_image('m1', nome, warn=lambda _t: None))
        assert (m.leggi_registro('d1'), m.leggi_registro('d2')) == (0x25, 0x99)
    m = Macchina(Programma(d, ist))
    rifiuta('registri che mancano', lambda: m.ripristina(dict(m.fotografia(), registri={})))


PROVE = [prova_codifica, prova_alu, prova_regole, prova_immagini, prova_esempio, prova_larghezze, prova_numero_di_corsa, prova_fra_corse, prova_banco,
         prova_fermi, prova_parola_vecchia, prova_basta, prova_rallenta, prova_stimoli, prova_pausa_minima, prova_host_bloccato, prova_code,
         prova_rete, prova_caso]


def main():
    a = sys.argv[1:]
    n = int(a[a.index('--programmi') + 1]) if '--programmi' in a else 400
    solo = a[a.index('--solo') + 1] if '--solo' in a else None
    for f in PROVE:
        if solo and f.__name__ != solo:
            continue
        f(n) if f is prova_caso else f()
        print('ok', f.__name__, flush=True)
    for k, v in sorted(CONTI.items()):
        print(f'  {k}: {v}')


if __name__ == '__main__':
    main()
