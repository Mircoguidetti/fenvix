"""Prove del contratto ISA v4 sul modello di riferimento: `python3 prove_v4.py [--programmi N] [--solo nome]`.

Ogni circuito a caso gira nel modello v4 e nell'interprete RTL: registri, memorie e uscite devono essere uguali a ogni
fermata, e le uscite a flusso uguali a ogni Vcycle. Ritardi dello scambio e pause sono a caso.
"""
import collections
import copy
import random
import sys

import genera_v4 as G
import modello_v4 as MV
from modello_v4 import ISA, ErroreV4, Macchina, Programma

CONTI = collections.Counter()


def confronta(m, it, cir, out, dove):
    """stato per nome a motore fermo; ogni copia e ogni cassetta uguale al padrone."""
    for i in range(cir.nreg):
        v = m.leggi_registro(f'r{i}')
        assert v == it.R[i], f'{dove}: r{i} = {v}, atteso {it.R[i]}'
        x = m.p.registri[f'r{i}']
        for q in range(len(x['copie'])):
            assert m.leggi_registro(f'r{i}', q) == v, f'{dove}: copia {q} di r{i}'
        for _w, f, c, posto in x['cassette']:
            assert m.fpga[f].K[c][posto][m.j & 1] == v, f'{dove}: cassetta di r{i}'
    for i in range(cir.nmem):
        assert m.leggi_memoria(f'm{i}') == it.M[i], f'{dove}: memoria {i}'
    if out is not None:
        for i, v in enumerate(out):
            assert m.leggi_uscita(f'u{i}') == v, f'{dove}: uscita {i}'


def un_programma(seme, voli, corse=6, **kw):
    """una vita intera: corse a flusso, ferme, reattive, con fermata, da 1 Vcycle; veleno, deposito, fotografia."""
    cir = G.Circuito(seme)
    try:
        doc, ist = G.compila(cir, seme, voli, **kw)
    except G.NonSta:
        CONTI['non entra'] += 1
        return
    p, r = Programma(doc, ist), random.Random(seme * 7 + voli)
    st, dur = doc['statistiche'], r.choice([1, 5, 60, 400])
    nuova = lambda: Macchina(p, r.random(), (1, dur), r.choice([0, 0, 0.02, 0.2]))
    m, it = nuova(), G.Interprete(cir)
    CONTI['programmi'] += 1
    CONTI['istruzioni'] += st['istruzioni']
    CONTI['programmi con istruzioni in tutti e due gli stadi'] += st['due_lati'] == 2
    CONTI['temporanei in doppia copia'] += st['doppi']
    CONTI['programmi con F > 1'] += p.F > 1
    lista = lambda x: [x[f'i{i}'] for i in range(cir.ninp)]
    caso = lambda: {f'i{i}': r.getrandbits(16) for i in range(cir.ninp)}
    for q in range(corse):
        dove = f'seme {seme} voli {voli} corsa {q}'
        j0, n = m.j, r.choice([1, 1, 2, 3, 7, 12])
        modo = r.choice(['flusso', 'fermi', 'reattivo'] if p.reattivo else ['flusso', 'flusso', 'fermi', 'uno'])
        maschera = r.choice([0, 0, 1])
        attesi, usati = {}, {}
        if modo == 'fermi':
            v = caso()
            m.scrivi_ingressi_fermi(v)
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
            i, v = r.randrange(cir.nreg), r.getrandbits(16)
            m.scrivi_registro(f'r{i}', v)
            it.R[i] = v
            CONTI['depositi'] += 1
        elif x < 0.8:                                           # fotografia in una macchina nuova e piena di veleno
            foto, m = m.fotografia(), nuova()
            m.ripristina(copy.deepcopy(foto))
            assert m.j == foto['j'], f'{dove}: numero del Vcycle dopo il ripristino'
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
    for x in ('veleno', 'depositi', 'fotografie', 'corse reattivo', 'corse fermi', 'temporanei in doppia copia', 'pause'):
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


def I(nome, **v):
    if nome not in MV.SENZA_U:
        v.setdefault('u', 0)
    return ISA.codifica(TAB, nome, **v)


def doc_a_mano(core, vcpl=20, voli=2, **k):
    """core: {(f, c): [(ciclo, parola)]}; registri ecc. in k."""
    d = dict(isa=4, voli=voli, F=1, NX=3, NY=2, R=2048, Rn=256, Rnd=128, W=32, P=4096, L=3, Cp=8, X=1, Q=1, vcpl=vcpl,
             lotti=[], registri={}, uscite={}, memorie={}, ingressi={})
    extra = k.pop('core_extra', {})
    d.update(k)
    ist, d['core'] = {}, []
    for (f, c), prog in core.items():
        w, t = [], 0
        for q, x in prog:
            if q > t:
                w.append(I('NOP', n=q - t))
            w.append(x)
            t = q + 1
        ist[(f, c)] = w
        d['core'].append(dict(dict(fpga=f, core=c, Rd=512, init=[], tabella=[0] * 32, cassetta=[]), **extra.get((f, c), {})))
    return d, ist


def ferma_con(testo, core, N=3, **k):
    try:
        m = Macchina(Programma(*doc_a_mano(core, **k)))
        m.corsa(N)
    except ErroreV4 as e:
        assert testo in str(e), f'atteso "{testo}", avuto "{e}"'
        CONTI['regole strette provate'] += 1
        return
    raise AssertionError(f'nessun errore: atteso "{testo}"')


def prova_regole():
    S = lambda r, v=1, u=0: I('SET', rd=r, v=v, u=u)
    Z = (0, 0)
    reg = lambda r: dict(registri={'q': dict(w=16, padrone=[[0, 0, r]], copie=[], cassette=[])})
    usc = lambda r: dict(uscite={'o': dict(w=16, parole=[[0, 0, r]])})
    # programma giusto: nessun errore
    Macchina(Programma(*doc_a_mano({Z: [(0, S(600)), (3, I('ADD', rd=700, a=600, b=600))]}))).corsa(3)
    ferma_con('scrittura in volo', {Z: [(0, S(600)), (2, I('ADD', rd=700, a=600, b=600))]})
    ferma_con('scrittura in volo', {Z: [(1, I('ADD', rd=700, a=600, b=600)), (19, S(600))]})      # dal periodo prima
    ferma_con('due effetti', {Z: [(0, S(600)), (1, S(600))]})
    ferma_con('ultimo stadio dopo la fine', {Z: [(18, S(600, u=1))]})
    ferma_con('ultimo stadio dopo la fine', {Z: [(18, S(600))]}, voli=1)
    ferma_con('ultimo stadio dopo la fine', {Z: [(18, I('LST', a=5, base=0, b=5, c=5))]})
    ferma_con('u = 1 con voli = 1', {Z: [(0, S(600, u=1))]}, voli=1)
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, S(600))]}, **reg(600))
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, I('LUT', rd=600, a=0, b=0, c=0, d=0, f=0))]}, **reg(600))
    ferma_con('fuori dall\'ultimo stadio', {Z: [(0, S(600))]}, **usc(600))
    ferma_con('copia sbagliata', {Z: [(0, S(10))]}, **reg(10))
    ferma_con('copia sbagliata', {Z: [(0, S(11, u=1))]}, **reg(10))
    ferma_con('copia sbagliata', {Z: [(0, S(11))]}, **usc(10))
    ferma_con('copia sbagliata', {Z: [(0, S(10))]}, voli=1, **reg(10))
    ferma_con('dispari', {Z: [(0, S(600))]}, **reg(11))
    ferma_con('scrive la costante', {Z: [(0, S(600))]}, core_extra={Z: dict(init=[[600, 4]])})
    ferma_con('la pipeline scrive nella parte della rete', {Z: [(0, S(1800))]})
    ferma_con('SEND fuori dalla parte', {Z: [(0, I('SEND', core=0, rd=5, a=0))]})
    ferma_con('core di arrivo', {Z: [(0, I('SEND', core=4, rd=2000, a=0))]})
    ferma_con('più lungo di VCPL', {Z: [(20, S(600))]})
    ferma_con('fuori dalla memoria', {Z: [(0, I('LLD', rd=600, a=5, base=32))]})
    ferma_con('LLD con una LST', {Z: [(1, I('LST', a=5, base=2, b=5, c=5)), (3, I('LLD', rd=600, a=5, base=2))]})
    # due messaggi sullo stesso collegamento, e due arrivi insieme, anche fra due periodi
    ferma_con('scontro', {Z: [(0, I('SEND', core=2, rd=2000, a=0))], (0, 1): [(1, I('SEND', core=2, rd=2001, a=0))],
                          (0, 2): []})
    ferma_con('due arrivi', {Z: [(19, I('SEND', core=1, rd=2000, a=0))], (0, 1): [(0, I('SEND', core=1, rd=2001, a=0))]})
    # lotti
    C = {Z: [(0, I('XSEND', slot=7, a=0)), (12, I('XRCV', rd=601, posto=0))], (1, 0): [(0, I('XSEND', slot=7, a=0)),
                                                                                     (12, I('XRCV', rd=601, posto=0))]}
    L = [dict(tipo='stato', da=0, a=1, scadenza=12, voci=[dict(casella=7, posti=[[0, 0]])]),
         dict(tipo='stato', da=1, a=0, scadenza=12, voci=[dict(casella=7, posti=[[0, 0]])])]
    Macchina(Programma(*doc_a_mano(C, F=2, lotti=copy.deepcopy(L))), 3, (1, 90)).corsa(5)

    def lotti(**k):
        x = copy.deepcopy(L)
        x[0].update(k)
        return dict(F=2, lotti=x)
    ferma_con('scadenza dopo l\'XRCV', C, **lotti(scadenza=13))
    ferma_con('scadenza fuori dal periodo', C, **lotti(scadenza=-1))
    ferma_con('mai scritta', C, **lotti(voci=[dict(casella=9, posti=[[0, 0]])]))
    ferma_con('nessun lotto', C, F=2, lotti=L[:1])
    ferma_con('stessa FPGA', C, **lotti(a=0, voci=[dict(casella=7, posti=[[0, 1]])]))
    ferma_con('nessun lotto riempie', C, **lotti(voci=[dict(casella=7, posti=[[0, 3]])]))
    ferma_con('capi sbagliati', C, **lotti(a='host'))
    ferma_con('casella scritta due volte', {**C, Z: C[Z][:1] + [(5, I('XSEND', slot=7, a=0))] + C[Z][1:]}, **lotti())
    tardi = {**C, Z: [(12, I('XRCV', rd=601, posto=0)), (14, I('XSEND', slot=7, a=0, u=1))]}
    ferma_con('scadenza prima dell\'arrivo', tardi, **lotti())
    fer = lambda s, u: ({Z: [(s, I('XSEND', slot=1, a=0, u=u))]}, dict(lotti=[dict(tipo='fermata', da=0, a=0,
                                                                                 voci=[dict(casella=1)])]))
    c, k = fer(17, 1)
    ferma_con('la fermata arriva dopo', c, **k)
    c, k = fer(3, 0)
    ferma_con('la fermata va a ogni FPGA', {**c, (1, 0): []}, F=2, **k)
    due = dict(lotti=[dict(tipo='fermata', da=0, a=0, voci=[dict(casella=1), dict(casella=2)])])
    ferma_con('una parola sola', {Z: [(0, I('XSEND', slot=1, a=0)), (1, I('XSEND', slot=2, a=0))]}, **due)
    # un SEND con h = 1 emesso al ciclo 0 si legge dal ciclo L + h + 1 = 5, non prima
    manda = {Z: [(0, I('SEND', core=1, rd=2000, a=0))]}
    Macchina(Programma(*doc_a_mano({**manda, (0, 1): [(5, I('OR', rd=600, a=2000, b=2000))]}))).corsa(2)
    ferma_con('scrittura in volo', {**manda, (0, 1): [(4, I('OR', rd=600, a=2000, b=2000))]})
    ferma_con('fuori dalla memoria', {Z: [(0, I('LST', a=5, base=32, b=5, c=5))]})
    # documento
    for k, x, testo in (('isa', 2, 'isa'), ('voli', 3, 'voli'), ('X', 0, 'almeno 1'), ('Q', 0, 'almeno 1'),
                        ('L', 0, 'almeno 1'), ('Rnd', 3, 'Rnd'), ('Rnd', 512, 'Rnd'), ('P', 0, 'più di P'),
                        ('vcpl', '9', 'non intero'), ('R', 1024, 'registro fuori misura'), ('Cp', None, 'non intero')):
        ferma_con(testo, {Z: [(0, I('ADD', rd=9, a=1500, b=0))]}, **{k: x})
    ferma_con('Rd dispari', {Z: []}, core_extra={Z: dict(Rd=5)})
    ferma_con('core (0, 6)', {(0, 6): []})
    ferma_con('inesistente', {Z: []}, registri={'q': dict(w=16, padrone=[[0, 5, 3]], copie=[], cassette=[])})
    ferma_con('posto della cassetta', {Z: [(0, I('XRCV', rd=9, posto=8))]})
    ferma_con('malformato', C, **lotti(tipo='altro'))
    ferma_con('malformato', C, **lotti(voci=[]))
    ferma_con('casella ripetuta', C, **lotti(voci=[dict(casella=7, posti=[[0, 0]]), dict(casella=7, posti=[])]))
    ferma_con('posto (1, 0, 0)', C, **lotti(voci=[dict(casella=7, posti=[[0, 0], [0, 0]])]))
    ferma_con('in nessun lotto', {**C, (1, 0): C[(1, 0)][:1] + [(5, I('XSEND', slot=8, a=0))] + C[(1, 0)][1:]}, **lotti())
    ferma_con('0 Vcycle', {Z: []}, N=0)


def prova_pausa_minima():
    """§5.3: una pausa più corta di hmax può far scontrare due messaggi che senza pausa non si toccano; con hmax no."""
    # il core 0 manda al core 5 (h = 3) al ciclo 0; il core 5 a sé stesso (h = 0) al ciclo 1
    core = {(0, 0): [(0, I('SEND', core=5, rd=2000, a=0))], (0, 5): [(1, I('SEND', core=5, rd=2001, a=0))]}
    for w in range(1, 7):
        m = Macchina(Programma(*doc_a_mano(core)))
        m.p.hmax, g = w, m.fpga[0]                              # hmax vero del toro 3 x 2: 3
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
            assert 'due arrivi' in str(e)
            esito = 'scontro'
        assert esito == ('scontro' if w == 2 else 'ok'), (w, esito)
        assert volte
    CONTI['pausa minima'] += 1


def prova_host_bloccato():
    """§5.5: perché serve `reattivo`: un host che aspetta le uscite di k per dare gli ingressi di k + 1 blocca un
    programma che non lo regge. Il programma lo dice da solo e la corsa si rifiuta."""
    visti = collections.Counter()
    for s in range(60):
        cir = G.Circuito(s)
        try:
            p = Programma(*G.compila(cir, s, 2))
        except G.NonSta:
            continue
        visti[p.reattivo] += 1
        if p.reattivo:
            continue
        ing = lambda k, o: {f'i{i}': 1 for i in range(cir.ninp)}
        try:
            Macchina(p, s).corsa(4, reattivo=ing)
        except ErroreV4 as e:
            assert 'reattivo' in str(e)
        else:
            raise AssertionError('accettata')
        p.reattivo = True                                       # tolto il controllo, la macchina si blocca davvero
        try:
            Macchina(p, s).corsa(4, reattivo=ing)
        except ErroreV4 as e:
            visti['bloccati'] += 'bloccata' in str(e)
    assert visti[True] and visti['bloccati'], visti
    CONTI['programmi che un host reattivo blocca'] += visti['bloccati']


PROVE = [prova_codifica, prova_alu, prova_regole, prova_pausa_minima, prova_host_bloccato, prova_rete, prova_caso]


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
