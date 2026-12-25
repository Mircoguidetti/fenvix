"""Prove dell'interprete con la corsia (docs/rtl-fpga/corsia-v4/interprete/PIANO.md, "Prove").

Uso: python3 -B prove_v5.py [P1 P2 ...] [--processi 4] [--veloce]      Esce 1 se una prova non passa. Solo Python 3.
Usa da fuori, senza cambiarli, `isa-v4/prove_v4.py` (la vita intera di un programma) e `docs/.../corsia-v4/prova/prove.py` (i guasti di C1).
"""
import collections
import copy
import hashlib
import multiprocessing
import os
import random
import sys
import tempfile
import time
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import modello_v5 as V5  # noqa: E402
import genera_v5 as G  # noqa: E402

K, MV, ISA = V5.K, V5.MV, V5.ISA
PROCESSI, VELOCE = 4, False


def solo_un_volo(compila):
    def f(cir, seme, voli=1, **k):
        if voli != 1:                                           # le prove della v4 provano anche V = 2, che la corsia non ha
            raise G.NonSta('voli = 2')
        return compila(cir, seme, **k)
    return f


# le prove della v4 su una copia privata, con i circuiti, il caricamento e la macchina di qui
P4 = V5.copia_privata(os.path.join(V5.LAB, 'isa-v4', 'prove_v4.py'), 'prove_v4_per_corsia')
P4.G = types.SimpleNamespace(Circuito=G.Circuito, anticipa=G.anticipa, Interprete=G.Interprete, NonSta=G.NonSta, compila=solo_un_volo(G.compila))
P4.Programma, P4.Macchina, P4.ErroreV4, P4.MV = (lambda doc, ist: V5.Programma(doc, *ist)), V5.Macchina, V5.ErroreV4, MV
C1 = V5.copia_privata(os.path.join(V5.PROVA, 'prove.py'), 'prove_c1')


def in_parallelo(f, casi):
    if PROCESSI == 1:
        return [f(x) for x in casi]
    with multiprocessing.get_context('fork').Pool(PROCESSI) as p:
        return p.map(f, casi, chunksize=1)


# ------------------------------------------------------------------------------------------------ programmi fatti a mano
def parole(lista, veloce):
    """[(ciclo, nome, campi)] -> parole, con i NOP in mezzo"""
    out, t = [], 0
    cod = (lambda n, v: K.codifica(V5.TAB, n, **v)) if veloce else \
        (lambda n, v: ISA.codifica(V5.TAB4, n, **(v if n in MV.SENZA_U else {'u': 0, **v})))
    for q, nome, v in lista:
        if q > t:
            out.append(cod('NOP', {'n': q - t}))
        out.append(cod(nome, v))
        t = q + 1
    return out


def a_mano(core, posti, vcpl=100, NX=3, NY=2, init=(), core_init=None, **k):
    """core: {numero: [(ciclo, nome, campi)]}, posti: {posto: idem} (None: niente corsia); una FPGA. Rende gli argomenti di `Programma`."""
    d = dict(isa=5, voli=1, F=1, NX=NX, NY=NY, R=2048, Rn=256, Rnd=0, W=32, P=4096, L=14, Lf=4, Sc=4, Pc=4096, Cp=8, X=1, Q=1, vcpl=vcpl,
             lotti=[], registri={}, uscite={}, ingressi={}, memorie={}) | k
    d['core'] = [dict(fpga=0, core=c, Rd=0, init=(core_init or {}).get(c, []), tabella=[0] * 32, cassetta=[]) for c in core]
    voci, dati, d['corsia_sha256'] = K.scrivi_corsie([] if posti is None else [
        dict(fpga=0, init=[list(x) for x in init], tabella=[0] * 32, posti=[parole(posti.get(s, []), True) for s in range(8)])])
    d['corsie'] = voci
    return d, {(0, c): parole(x, False) for c, x in core.items()}, dati


def rifiuta(f, atteso, conto=None):
    """`atteso`: il numero del controllo, o un pezzo del testo di un errore della v4"""
    try:
        f()
    except V5.Errore as e:
        assert e.num == atteso, f'atteso {atteso}, avuto {e}'
    except V5.ErroreV4 as e:
        assert isinstance(atteso, str) and atteso in str(e), f'atteso {atteso}, avuto {e}'
    else:
        raise AssertionError(f'nessun errore, atteso {atteso}')
    if conto is not None:
        conto[atteso] += 1


# ------------------------------------------------------------------------------------------------ P1
def p1():
    """I programmi che C1 ha confrontato con corsia.v (prova/risultati.txt, P2: 0 differenze). Qui si guarda solo l'esecuzione della corsia.
    Tre cose sono adattate: K10 spento (leggono riporti a caso, apposta), riporti iniziali scritti nel modello (nel file valgono 0), un registro
    costante per ogni SEND dei core normali (`corsia.v` riceveva gli arrivi già fatti)."""
    conta, vera, base = collections.Counter(), V5.regola, C1.BASE
    for seme in range(5 if VELOCE else 20):
        stim, attese, corsia, core = C1.programma(seme, 200)
        T0 = next(i for i, q in enumerate(stim) if 'parole' in q)
        host, tab = dict(q['host'] for q in stim if 'host' in q), dict(q['lut'] for q in stim if 'lut' in q)
        dati_core, init_core, lotti, uscite = {}, {}, [], {}
        for c, x in core.items():
            ii, init_core[c] = K.srotola(x['istruzioni'])[0], [[0, 0]]
            dati_core[c] = []
            for t, nome, v in ii:                               # il valore è quello che C1 ha messo sulla porta in quel ciclo
                pos, val = stim[T0 + t]['arrivi'][v['rd'] >> 8]
                assert pos == v['rd'] & 255
                init_core[c].append([len(init_core[c]), val])
                dati_core[c].append((t, nome, dict(v, a=len(init_core[c]) - 1)))
        slot = [v['slot'] for p in corsia['posti'] for w in p for n, v in [K.decodifica(V5.TAB, w)] if n == 'XSEND']
        for i, x in enumerate(slot):
            uscite[f'u{i}'] = dict(w=16, parole=[[0, 0, 0]])
            lotti.append(dict(tipo='uscita', da=0, a='host', voci=[dict(casella=x, uscita=[f'u{i}', 0])]))
        doc, ist, _d = a_mano(dati_core, {}, 400, C1.NX, C1.NY, core_init=init_core, lotti=lotti, uscite=uscite)
        voci, dati, doc['corsia_sha256'] = K.scrivi_corsie([dict(fpga=0, init=[[r, v & 0xFFFF] for r, v in host.items()],
                                                                 tabella=[tab[i] for i in range(32)], posti=corsia['posti'])])
        doc['corsie'] = voci
        rifiuta(lambda: V5.Programma(doc, ist, dati), 10)       # con tutti i controlli accesi il contratto li vieta
        V5.regola = lambda cond, num, testo: num == 10 or vera(cond, num, testo)
        try:
            m = V5.Macchina(V5.Programma(doc, ist, dati, senza=(10,)))
            g, viste = m.fpga[0], collections.Counter()
            for r, v in host.items():
                g.C[base][r] = v >> 16
            m.vale = lambda *_: None                            # le uscite finte non dicono la verità su quella parola
            vero = g._veloce

            def veloce(n, c, s, nome, v):
                vero(n, c, s, nome, v)
                if s is not None:
                    dopo = 14 if nome == 'XSEND' else 4 + 4 + 1 if nome == 'SEND' else 4
                    e = g.effetti[n + dopo][-1]
                    tc = g.t + 4 + T0 - C1.RITARDO              # il ciclo in cui esce da corsia.v, contato come in C1
                    viste[('W', tc, s, v['rd'], e[3][0] | e[3][1] << 16) if e[0] == 'r' and nome != 'SEND' else
                          ('S', tc, s, v['core'], v['rd'], e[3][0]) if nome == 'SEND' else ('S', tc, s, v['slot'] >> 4, None, e[3][1])] += 1
            g._veloce = veloce
            m.corsa(1)
        finally:
            V5.regola = vera
        attese = collections.Counter(attese)
        assert viste == attese, (seme, list((viste - attese).items())[:4], list((attese - viste).items())[:4])
        conta.update(u[0] for u in attese.elements())
        conta['arrivi'] += sum(map(len, dati_core.values()))
    # ritardi del §5 a mano, con i valori di oggi: core -> corsia t + 19, corsia -> core t + 9
    P = lambda s, i: 2048 + 256 * s + i
    for scarto in (0, -1):
        core = {0: [(0, 'SEND', dict(core=6, rd=2047, a=1)), (28 + 2 * scarto, 'OR', dict(rd=9, a=1800, b=1800))]}
        posti = {7: [(19 + scarto, 'SEND', dict(core=0, rd=1800, a=2047))]}
        for senza in ((), None):                                # prima di partire, e mentre gira
            def fai():
                m = V5.Macchina(V5.Programma(*a_mano(core, posti, core_init={0: [[1, 0xBEEF]]}, uscite={'u': dict(w=16, parole=[[0, 0, 9]])}), senza=senza))
                m.corsa(1)
                return m.leggi_uscita('u')
            if scarto:
                rifiuta(fai, 9)
            else:
                assert fai() == 0xBEEF
    assert P(7, 255) == 4095
    return (f'{5 if VELOCE else 20} programmi già confrontati con corsia.v: {conta["W"]} scritture e {conta["S"]} SEND/XSEND con ciclo, posto, registro, valore e riporto, '
            f'{conta["arrivi"]} arrivi: 0 differenze; letture a t + 19 e t + 9 giuste, un ciclo prima K9 nei due modi')


# ------------------------------------------------------------------------------------------------ P2
def _vita(seme):
    P4.CONTI.clear()
    c, visti = P4.CONTI, []
    vero = P4.G.compila
    P4.G.compila = lambda *a, **k: visti.append(vero(*a, **k)) or visti[-1]
    try:
        p = P4.un_programma(seme, 1)
    except Exception as e:
        raise AssertionError(f'seme {seme}: {type(e).__name__} {e}') from e
    finally:
        P4.G.compila = vero
    st = visti[0][0]['statistiche']
    for n in ('corsia', 'verso', 'dalla', 'riporti_corsia', 'riporti_core', 'xsend_corsia', 'stato_corsia', 'riusati'):
        c[f'{n}: istruzioni o parole'] += st[n]
        c[f'{n}: programmi'] += st[n] > 0
    c['programmi con una FPGA senza corsia'] += 0 < len(p.corsie) < p.F
    c['programmi senza corsia'] += not p.corsie
    c['derivati'] += bool(p.derivati)
    for x in p.doc['registri'].values():
        for posti in (x['padrone'], *x['copie']):
            c.update(f'banco {r // 256}' for _f, n, r in posti if n == p.base)
    return dict(c)


def _riporti(seme):
    """riporti che valgono 1: letti davvero da ADDC, SUBB e GETC, nella corsia e nei core normali"""
    cir, c = G.Circuito(seme), collections.Counter()
    p = V5.Programma(*(lambda d, i: (d, *i))(*G.compila(cir, seme)))
    m, r = V5.Macchina(p, seme), random.Random(seme)
    for g in m.fpga:
        def alu(nome, v, a, b, x, d, cc, ca, tab, vero=MV.alu):
            if nome in MV.RIPORTO:
                c[nome] += ca if nome == 'GETC' else cc
            return vero(nome, v, a, b, x, d, cc, ca, tab)
        vero_veloce, g.conta = g._veloce, c

        def veloce(n, chi, s, nome, v, g=g, vero_veloce=vero_veloce):
            if s is not None and nome in MV.RIPORTO:
                c['corsia'] += g.C[chi][v[MV.RIPORTO[nome]]]
            vero_veloce(n, chi, s, nome, v)
        g._veloce = veloce
    vera, MV.alu = MV.alu, alu
    try:
        m.corsa(6, lambda k: {n: r.getrandbits(16) for n in p.ingressi})
    finally:
        MV.alu = vera
    return bool(c['corsia']), bool(sum(c[n] for n in MV.RIPORTO) - c['corsia'])


def _altre(quale):
    P4.CONTI.clear()
    nome, n = quale
    getattr(P4, nome)(n)
    return dict(P4.CONTI)


def _veleno(_):
    """il veleno arriva a tutti e 16 i banchi, e non tocca stato e costanti"""
    toccati = set()
    for seme in range(12):
        p = V5.Programma(*(lambda d, i: (d, *i))(*G.compila(G.Circuito(seme), seme, F=1, corsie=[0])))
        m = V5.Macchina(p, seme)
        prima, normali, stato = list(m.fpga[0].V[p.base]), copy.deepcopy({c: m.fpga[0].V[c] for c in m.fpga[0].nuclei}), {r for _f, c, r in p.posti_stato | p.costanti if c == p.base}
        m.avvelena()
        diversi = {r for r, v in enumerate(m.fpga[0].V[p.base]) if v != prima[r]}
        assert not diversi & stato and len(diversi) > 3900 and 1700 < sum(m.fpga[0].C[p.base]) < 2300
        toccati |= {r // 256 for r in diversi}
        assert max(m.fpga[0].V[p.base]) <= 0xFFFF
        assert all(sum(x != y for x, y in zip(v, m.fpga[0].V[c])) > 1700 for c, v in normali.items())
    assert len(toccati) == 16
    return {}


def p2():
    n = 60 if VELOCE else 400
    tot = collections.Counter()
    for c in in_parallelo(_vita, range(n)):
        tot.update(c)
    rip = in_parallelo(_riporti, range(n // 2))
    tot['riporto 1 nella corsia: programmi'], tot['riporto 1 in un core normale: programmi'] = (sum(x[i] for x in rip) for i in (0, 1))
    altre = [('prova_stimoli', 15 if VELOCE else 60), ('prova_banco', 20 if VELOCE else 100)]
    for c in in_parallelo(_altre, altre):
        tot.update({k: v for k, v in c.items() if k not in ('Vcycle',)})
    _veleno(0)
    minimi = {'programmi': 0.99 * n, 'corsia: programmi': 0.7 * n, 'verso: programmi': 0.6 * n, 'dalla: programmi': 0.6 * n, 'riporti_corsia: programmi': 0.35 * n,
              'riporto 1 nella corsia: programmi': 0.125 * n, 'riusati: programmi': 0.4 * n, 'riporto 1 in un core normale: programmi': 0.1 * n, 'xsend_corsia: programmi': 0.4 * n, 'stato_corsia: programmi': 0.4 * n,
              'programmi con una FPGA senza corsia': 0.05 * n, 'programmi senza corsia': 1, 'fermate su un segnale prima di N': n / 8, 'depositi': n / 2, 'fotografie': n / 2,
              'veleno': n, 'programmi a clock fermo': n / 6, 'depositi con letture anticipate': n / 8} | {f'banco {b}': 1 for b in range(16)}
    for k, v in minimi.items():
        assert tot[k] >= v, f'{k}: {tot[k]}, ne servono {v}'
    return f'{tot["programmi"]} programmi, {tot["Vcycle"]} Vcycle: stato, memorie e uscite uguali all\'interprete RTL\n' + \
        '\n'.join(f'     {k}: {tot[k]}' for k in sorted(tot))


# ------------------------------------------------------------------------------------------------ P3
DAI_FILE = collections.Counter()


def carica(doc, ist, dati):
    """scrive i tre file senza guardarli e li rilegge: il caricamento vero"""
    with tempfile.TemporaryDirectory() as tmp:
        V5.scrivi_file(tmp + '/p', doc, ist, dati, controlla=False)
        return V5.Programma.da_file(tmp + '/p')


def giudica_dai_file(m, corsia, core):
    """come `giudica` di C1 (il numero del controllo che rifiuta, 0 se passa), ma dal documento e dai tre file"""
    doc = {'F': 1, 'W': 32, 'P': 4096, 'Cp': 8, 'X': 1, 'Q': 1, 'lotti': [], 'registri': {}, 'uscite': {}, 'ingressi': {}, 'memorie': {}, 'core': []} | m
    ist, slot = {}, []
    try:
        posti = [] if corsia is None else [[w if isinstance(w, int) else K.codifica(V5.TAB, w[0], **w[1]) for w in p] for p in corsia['posti']]
        for c, x in core.items():
            doc['core'].append(dict(fpga=0, core=c, Rd=x['Rd'], init=[[r, 1] for r in x['costanti']], tabella=[0] * 32, cassetta=[]))
            ist[(0, c)] = [ISA.codifica(V5.TAB4, n, **(v if n in MV.SENZA_U else {'u': 0, **v})) for n, v in x['istruzioni']]
    except (ISA.ErroreISA, V5.Errore):                          # non si può nemmeno scrivere in una parola
        DAI_FILE['non scrivibili: solo i controlli di C1'] += 1
        return VERO_GIUDICA(m, corsia, core)
    for n, v in [y for x in core.values() for y in x['istruzioni']]:
        if n == 'XRCV':
            doc['ingressi']['i'] = {'w': 16}
            doc['lotti'].append(dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, v['posto']]])]))
        slot += [v['slot']] if n == 'XSEND' else []
    for p in posti:
        for w in p:
            try:
                n, v = K.decodifica(V5.TAB, w)
                slot += [v['slot']] if n == 'XSEND' else []
            except V5.Errore:
                pass
    doc['uscite'] = {f'u{x}': dict(w=16, parole=[[0, 0, 1]]) for x in slot}
    doc['lotti'] += [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=x, uscita=[f'u{x}', 0])]) for x in sorted(set(slot))]
    voci, dati, doc['corsia_sha256'] = K.scrivi_corsie([] if corsia is None else [
        dict(fpga=0, init=[[r, 1] for r in corsia['costanti']], tabella=[0] * 32, posti=posti)])
    doc['corsie'] = voci
    DAI_FILE['programmi scritti e riletti'] += 1
    try:
        carica(doc, ist, dati)
    except V5.Errore as e:
        if len(posti) == 7 and e.num == 13:                     # sette posti: dal file se ne accorge prima il K13
            DAI_FILE['sette posti: K13'] += 1
            return 1
        return e.num
    return 0


VERO_GIUDICA = C1.giudica


def leggi_dai_file(voci, dati, impronta, fpga):
    """come `leggi_corsie` (K13), ma dal documento e dai tre file"""
    doc, ist, _d = a_mano({}, None, F=fpga)
    try:
        carica(dict(doc, corsie=voci, corsia_sha256=impronta), ist, dati)
    except V5.Errore as e:
        if e.num == 13:
            DAI_FILE['K13'] += 1
            raise C1.K.Errore(13, str(e)) from None
        assert e.num == 2                                       # il K13 è passato: le parole finte di C1 non si decodificano
    return VERO_LEGGI(voci, dati, impronta, fpga)


VERO_LEGGI = C1.K.leggi_corsie


def p3():
    DAI_FILE.clear()
    vera_corsia = C1.K
    C1.K = types.SimpleNamespace(**{**vars(vera_corsia), 'leggi_corsie': leggi_dai_file})
    C1.giudica = giudica_dai_file
    try:
        detto = C1.p5(), C1.p4()
    finally:
        C1.K, C1.giudica = vera_corsia, VERO_GIUDICA
    assert DAI_FILE['K13'] == 18 and DAI_FILE['non scrivibili: solo i controlli di C1'] <= 2, DAI_FILE
    # registro 21, sul programma caricato
    conto, giusto = collections.Counter(), 4 | 4 << 8 | 4096 << 16
    p = V5.Programma(*a_mano({0: []}, {}))
    p.controlla_circuito([giusto])
    for reg in (0, giusto + 1, giusto + 256, giusto - (2048 << 16)):
        rifiuta(lambda: p.controlla_circuito([reg]), 1, conto)
    V5.Programma(*a_mano({0: []}, None)).controlla_circuito([0])       # senza corsia non serve
    # --- quello che si vede solo sul documento
    P = lambda s, i: 2048 + 256 * s + i
    reg = lambda *posti, copie=(): dict(w=16 * len(posti), padrone=[list(x) for x in posti], copie=[[list(y) for y in x] for x in copie])
    base = dict(core={0: [(0, 'OR', dict(rd=20, a=1, b=1)), (1, 'SEND', dict(core=6, rd=300, a=1))]},
                posti={0: [(0, 'OR', dict(rd=P(0, 5), a=P(7, 9), b=P(7, 9))), (5, 'SEND', dict(core=0, rd=1800, a=P(7, 9)))]},
                init=[[P(7, 9), 3]], core_init={0: [[1, 7]]})

    def prova(atteso, cambia=None, **k):
        a = copy.deepcopy(base)
        if cambia:
            cambia(a)
        doc, ist, dati = a_mano(**{**a, **k})
        if atteso is None:
            return carica(doc, ist, dati)
        rifiuta(lambda: carica(doc, ist, dati), atteso, conto)
    prova(None)
    prova(None, registri={'q': reg((0, 6, P(0, 5)), copie=[[(0, 0, 1800)]])})
    prova(None, registri={'q': reg((0, 0, 20), copie=[[(0, 6, 300)]])}, uscite={'u': dict(w=16, parole=[[0, 6, P(0, 5)]])})
    prova(None, registri={'q': reg((0, 6, 4095))})              # l'ultimo registro
    prova('inesistente', registri={'q': reg((0, 6, 4096))})
    prova('inesistente', registri={'q': reg((0, 6, -1))})
    prova(13, registri={'q': reg((0, 6, 1.5))})
    prova('inesistente', registri={'q': reg((0, 7, 5))})        # un core dopo la corsia
    prova('inesistente', registri={'q': reg((0, 0, 2048))})     # nei core normali il limite resta 2.047
    prova('inesistente', posti=None, core={0: []}, registri={'q': reg((0, 6, 5))})
    prova('già di un altro nome', registri={'q': reg((0, 6, 7)), 'z': reg((0, 6, 7))})
    prova('parole per', registri={'q': dict(reg((0, 6, 7)), w=17)})
    prova('due volte', lambda a: a['posti'][0].append((40, 'OR', dict(rd=P(0, 5), a=P(7, 9), b=P(7, 9)))), registri={'q': reg((0, 6, P(0, 5)))})
    prova('due volte', lambda a: a['core'][0].append((40, 'SEND', dict(core=6, rd=300, a=1))), registri={'q': reg((0, 6, 300))})
    prova('due volte', lambda a: a['core'][0].append((40, 'SEND', dict(core=0, rd=1800, a=1))), registri={'q': reg((0, 0, 1800))})      # una dalla corsia, una dal toro
    prova('non scritti insieme', registri={'q': reg((0, 6, P(0, 5)), copie=[[(0, 6, 301)]])})
    prova('non scritti insieme', registri={'q': reg((0, 0, 21), copie=[[(0, 6, 300)]])})
    prova('nessuno scrive', uscite={'u': dict(w=16, parole=[[0, 6, P(0, 6)]])})
    prova(None, uscite={'u': dict(w=16, parole=[[0, 6, P(7, 9)]])})     # un'uscita che non cambia mai: è una costante
    ing = lambda c: [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[c, 0]])])]
    prova(None, ingressi={'i': {'w': 16}}, lotti=ing(0))
    prova('cassetta nella corsia', ingressi={'i': {'w': 16}}, lotti=ing(6))
    prova('memoria', memorie={'m': dict(fpga=0, core=6, base=0, w=16, parole_per_voce=1, profondita=4)})
    prova('in nessun lotto', lambda a: a['posti'][0].append((40, 'XSEND', dict(slot=9, a=P(7, 9)))))
    usc = lambda s: [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=s, uscita=['u', 0])])]
    ux = {'u': dict(w=16, parole=[[0, 0, 1]])}
    prova(None, lambda a: a['posti'][0].append((40, 'XSEND', dict(slot=9, a=P(7, 9)))), lotti=usc(9), uscite=ux)
    prova('mai scritta', lotti=usc(9), uscite=ux)
    prova(1, NX=2048, NY=1)
    prova(1, Lf='4')
    prova(1, Sc=4.0)
    prova(1, Pc=4096.0)
    prova(None, F=8)
    prova('F fuori', F=9)
    prova('F fuori', F=10 ** 9)                                 # rifiutato subito, senza girare su tutte
    prova('registro fuori misura', R=1024, posti={}, core={0: [(1, 'SEND', dict(core=6, rd=300, a=1500))]})
    prova('registro fuori misura', R=1024, posti={}, core={0: [(1, 'SEND', dict(core=6, rd=300, a=1024))]})
    prova('registro derivato inesistente', derivati=[dict(registro='q', memoria='m', nodi=[], indirizzo=['k', 0])])
    prova(1, isa=4)
    prova(1, isa=5.0)                                           # uguale a 5, ma non intero
    prova(None, lambda a: a['posti'][0].append((40, 'OR', dict(rd=P(0, 5), a=P(7, 9), b=P(7, 9)))), uscite={'u': dict(w=16, parole=[[0, 6, P(0, 5)]])})      # un'uscita sì
    for campo, v in (('init', [[1, 7.5]]), ('tabella', [0] * 31 + [0.5]), ('cassetta', [[0, 1.0]]), ('Rd', 0.0), ('Rd', False), ('core', 0.0)):
        doc, ist, dati = a_mano(**copy.deepcopy(base))
        doc['core'][0][campo] = v
        rifiuta(lambda: carica(doc, ist, dati), 13, conto)
    # e in ogni altra parte del documento: nomi, larghezze, memorie, ingressi, posti dei lotti
    for k in (dict(registri={'q': reg((0, 0, 20.0))}), dict(registri={'q': dict(reg((0, 0, 20)), w=16.0)}), dict(uscite={'u': dict(w=16, parole=[[0, 0.0, 20]])}),
              dict(memorie={'m': dict(fpga=0, core=0, base=0.5, w=16, parole_per_voce=1, profondita=4)}), dict(ingressi={'i': {'w': 16.0}}),
              dict(ingressi={'i': {'w': 16}}, lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0.0]])])])):
        prova(13, **k)
    # un SEND verso la corsia dove la corsia non c'è: prima di partire e mentre gira
    prova(7, posti=None)
    rifiuta(lambda: V5.Macchina(V5.Programma(*a_mano(**{**copy.deepcopy(base), 'posti': None}), senza=None)).corsa(1), 7, conto)
    prova(10, posti=None, core={0: [(0, 'OR', dict(rd=20, a=1, b=1)), (20, 'GETC', dict(rd=21, a=20))]})      # il K10 vale anche senza corsia
    # scadenza di un lotto di stato: un XSEND della corsia conta s + L, non s + Lf (§5)
    for s, esito in ((50, None), (51, 'scadenza prima')):
        d = dict(F=2, vcpl=65, X=1, registri={'q': reg((0, 6, P(0, 5)))}, lotti=[
            dict(tipo='stato', da=0, a=1, scadenza=0, voci=[dict(casella=9, stato=['q', 0], posti=[[0, 0]])])])
        doc, ist, dati = a_mano(**{**copy.deepcopy(base), 'posti': {0: base['posti'][0], 1: [(s, 'XSEND', dict(slot=9, a=P(7, 9)))]}, **d})
        doc['core'].append(dict(doc['core'][0], fpga=1, init=[], cassetta=[[0, 0]]))
        if esito:
            rifiuta(lambda: carica(doc, ist, dati), esito, conto)
        else:
            carica(doc, ist, dati)
    # lo stesso programma, con i file o il documento rotti
    doc, ist, dati = a_mano(**base)
    rifiuta(lambda: V5.Programma(doc, {**ist, (0, 6): []}, dati), 'core che non c', conto)
    for manca in ('corsie', 'corsia_sha256', 'registri'):
        rifiuta(lambda: V5.Programma({k: v for k, v in doc.items() if k != manca}, ist, dati), 'malformato', conto)
    u1 = ISA.codifica(V5.TAB4, 'SEND', core=6, rd=400, a=1, u=1)
    rifiuta(lambda: V5.Programma(doc, {(0, 0): [u1]}, dati), 'u = 1', conto)
    rifiuta(lambda: V5.Programma(doc, {(0, 0): [29 << 59]}, dati), 'codice operativo', conto)
    with tempfile.TemporaryDirectory() as tmp:
        rifiuta(lambda: V5.scrivi_file(tmp + '/p', dict(doc, vcpl=10), ist, dati), 6, conto)
        assert not os.listdir(tmp)                              # un programma sbagliato non si scrive
        V5.scrivi_file(tmp + '/p', doc, ist, dati)
        V5.Programma.da_file(tmp + '/p')
        for coda in ('.fnxp.bin', '.fnxc.bin'):
            vero = open(tmp + '/p' + coda, 'rb').read()
            with open(tmp + '/p' + coda, 'wb') as f:
                f.write(b'\1' + vero[1:])
            rifiuta(lambda: V5.Programma.da_file(tmp + '/p'), 'sha256' if 'fnxp' in coda else 13, conto)
            os.remove(tmp + '/p' + coda)
            rifiuta(lambda: V5.Programma.da_file(tmp + '/p'), 'file del programma', conto)
            with open(tmp + '/p' + coda, 'wb') as f:
                f.write(vero)
    return f'{detto[0]}; {detto[1]}\n     {dict(DAI_FILE)}\n     altri guasti, solo sul documento o sul registro 21: {sum(conto.values())}'


# ------------------------------------------------------------------------------------------------ P4
class Segna:
    """al posto di fermarsi alla prima violazione le segna tutte e va avanti: i controlli dell'interprete, e quelli della v4 mentre gira"""
    TESTI = (('scrittura in volo', 9), ('due effetti in volo', 9), ("('arrivo'", 8))

    def __enter__(self):
        self.viste, self.v4, self.vere = collections.Counter(), collections.Counter(), (V5.regola, MV.esige)
        V5.regola, MV.esige = self.regola, self.esige
        return self

    def __exit__(self, *_):
        V5.regola, MV.esige = self.vere

    def regola(self, cond, num, testo):
        self.viste[num] += not cond

    def esige(self, cond, testo):
        if cond:
            return
        if 'bloccata' in testo:
            raise V5.ErroreV4(testo)
        num = next((n for x, n in self.TESTI if x in testo), None)
        if num:
            self.viste[num] += 1
        else:
            self.v4[testo.split(': ')[-1][:40]] += 1


class SenzaControlli(V5.Programma):
    """un programma rotto caricato lo stesso: dove la v4 si sarebbe già fermata qui si va avanti, senza inciampare su quello che non c'è"""

    def __init__(self, *a):
        super().__init__(*a, senza=None)

    def _statico(self, fc, k, t, nome, v, invii):
        if nome != 'SEND' or (fc[0], v['core']) in self.core and v['rd'] < self.R:
            super()._statico(fc, k, t, nome, v, invii)

    def _lotti(self, lotti, invii):
        for x in lotti:
            for z in x['voci']:
                if 'casella' in z and (x['da'], z['casella']) not in self.invii_corsia:
                    invii.setdefault((x['da'], z['casella']), 0)
        super()._lotti(lotti, invii)


def srotolate(doc, ist, dati):
    """{(f, core o 'V', posto): {ciclo: (nome, campi)}}"""
    out = {(f, c, None): {t: (n, v) for t, n, v in K.srotola([ISA.decodifica(V5.TAB4, w) for w in ww])[0]} for (f, c), ww in ist.items()}
    for x in K.leggi_corsie(doc['corsie'], dati, doc['corsia_sha256'], doc['F']):
        for s, ww in enumerate(x['posti']):
            out[(x['fpga'], 'V', s)] = {t: (n, v) for t, n, v in K.srotola([K.decodifica(V5.TAB, w) for w in ww])[0]}
    return out


def ricomponi(doc, prog):
    doc = copy.deepcopy(doc)
    fila = lambda d, veloce: parole([(t, *d[t]) for t in sorted(d)], veloce)
    voci, dati, doc['corsia_sha256'] = K.scrivi_corsie([dict(x, posti=[fila(prog[(x['fpga'], 'V', s)], True) for s in range(8)]) for x in doc['corsie']])
    doc['corsie'] = voci
    return doc, {(f, c): fila(d, False) for (f, c, _s), d in prog.items() if c != 'V'}, dati


def arrivi(doc, prog):
    """{(FPGA, core, porta, ciclo): [da dove]}: serve solo a contare che scontri si sono provati"""
    out, base = collections.defaultdict(list), doc['NX'] * doc['NY']
    for (f, c, _s), d in prog.items():
        for t, (n, v) in d.items():
            if n == 'SEND':
                a, b = c, v['core']
                h = doc['Sc'] if 'V' == a or b == base else (b % doc['NX'] - a % doc['NX']) % doc['NX'] + (b // doc['NX'] - a // doc['NX']) % doc['NY']
                out[(f, b, v['rd'] // 256 if b == base else 0, t + (doc['Lf'] if c == 'V' else doc['L']) + h)].append('corsia' if c == 'V' else 'core')
    return out


def rompi(r, doc, prog):
    """un guasto in un punto; rende il suo nome, o None se lì non si può"""
    base, vcpl = doc['NX'] * doc['NY'], doc['vcpl']
    tutte = [(k, t) for k, d in prog.items() for t in d]
    if r.random() < 0.7:
        tutte = [(k, t) for k, t in tutte if k[1] == 'V' or prog[k][t][0] == 'SEND'] or tutte
    tipo = r.choice(['sposta', 'sposta', 'scontro', 'scontro', 'scontro', 'legge', 'legge', 'scrive', 'posto', 'arrivo', 'codice', 'codice', 'casella', 'costante', 'fondo'])
    if tipo == 'casella':
        tutte = [(k, t) for k, d in prog.items() for t in d if d[t][0] == 'XSEND']
    k, t = r.choice(tutte)
    f, c, s = k
    nome, v = prog[k][t]
    regs = [x[q] for (g, e, _s), d in prog.items() if (g, e) == (f, c) for _n, x in d.values() for q in 'abcd' if q in x] + \
        [x['rd'] for (g, e, _s), d in prog.items() if (g, e) == (f, c) for _n, x in d.values() if 'rd' in x and _n != 'SEND']

    def muovi(q):
        if q in prog[k] or not 0 <= q < vcpl:
            return None
        prog[k][q] = prog[k].pop(t)
        return tipo
    if tipo == 'sposta':
        return muovi(t + r.choice([-3, -2, -1, 1, 2, 3]))
    if tipo == 'fondo':
        return muovi(vcpl - r.randint(1, doc['L'] + doc['Sc'] + 1))
    if tipo == 'scontro':                                       # due arrivi insieme: si sposta uno perché arrivi con un altro
        invii = [(q, u) for q, d in prog.items() if q[0] == f for u in d if d[u][0] == 'SEND']
        ar = {x[1:]: y for x, y in arrivi(doc, prog).items() if x[0] == f}
        r.shuffle(invii)
        for q, u in invii[:12]:
            w = prog[q][u][1]
            mio = next(z for z in ar if z[:2] == (w['core'], w['rd'] // 256 if w['core'] == base else 0) and
                       z[2] == u + next(iter(arrivi(doc, {q: {0: prog[q][u]}})))[3])
            for z in ar:
                if z != mio and z[:2] == mio[:2] and u + z[2] - mio[2] not in prog[q] and 0 <= u + z[2] - mio[2] < vcpl:
                    prog[q][u + z[2] - mio[2]] = prog[q].pop(u)
                    return tipo
        return None
    if tipo == 'legge':
        campi = [q for q in 'abcd' if q in v]
        if not campi:
            return None
        q = r.choice(campi)
        v[q] = r.choice([x for x in regs if x // 256 == v[q] // 256] if r.random() < 0.5 else regs)
        return tipo
    if tipo == 'scrive' and 'rd' in v:
        if nome == 'SEND':
            v['rd'] = r.choice([x['rd'] for d in prog.values() for n, x in d.values() if n == 'SEND'] + [r.randrange(2048)])
        else:
            v['rd'] = r.choice([x for x in regs if c == 'V' or x < 1792] + ([r.randrange(4096)] if c == 'V' else []))
        return tipo
    if tipo == 'posto' and c == 'V':
        altro = (f, 'V', r.randrange(8))
        if altro == k or t in prog[altro]:
            return None
        prog[altro][t] = prog[k].pop(t)
        return tipo
    if tipo == 'arrivo' and nome == 'SEND':
        v['core'] = r.choice([base, base + 1, 2047] + list(range(base)))
        return tipo
    if tipo == 'codice' and nome in ('ADD', 'SUB', 'AND', 'OR', 'XOR', 'MUL', 'ADDC', 'SUBB'):
        prog[k][t] = (r.choice(['ADD', 'XOR', 'OR']), {q: x for q, x in v.items() if q != 'c'}) if nome in ('ADD', 'SUB', 'ADDC', 'SUBB') or r.random() < 0.3 else \
            (r.choice(['ADDC', 'SUBB']), dict(v, c=r.choice(regs)))
        return tipo
    if tipo == 'casella' and nome == 'XSEND':
        if r.random() < 0.5:
            v['slot'] = r.choice([x['slot'] for d in prog.values() for n, x in d.values() if n == 'XSEND'])
            return tipo
        q = [u for d in (prog[(f, 'V', z)] for z in range(8) if (f, 'V', z) in prog) for u in d if d[u][0] == 'XSEND']
        return muovi(r.choice(q)) if c == 'V' and q else None
    if tipo == 'costante' and 'rd' in v and nome != 'SEND':
        init = next((x['init'] for x in doc['corsie'] if x['fpga'] == f), []) if c == 'V' else \
            next(x['init'] for x in doc['core'] if (x['fpga'], x['core']) == (f, c))
        buoni = [x[0] for x in init if c != 'V' or x[0] // 256 == 8 + s]
        if buoni:
            v['rd'] = r.choice(buoni)
            return tipo
    return None


def _due_modi(seme):
    """un programma giusto, rotto in 25 modi: che cosa dice il controllo prima di partire, che cosa vede l'interprete mentre gira"""
    r, conta, storte = random.Random(seme), collections.Counter(), []
    cir = G.Circuito(seme, memorie=False)
    doc, (ist, dati) = G.compila(cir, seme, F=r.choice([1, 1, 2]), NX=r.randint(1, 3), NY=r.randint(1, 2), quota=0.6, corsie=[0, 1][:r.randint(1, 2)] if seme % 3 else None)
    prog = srotolate(doc, ist, dati)
    for q in range(26):
        p2, rotto = copy.deepcopy(prog), 'niente'
        if q:
            rotto = None
            while rotto is None:
                p2 = copy.deepcopy(prog)
                rotto = rompi(r, doc, p2)
        try:
            args = ricomponi(doc, p2)
        except (ISA.ErroreISA, K.Errore, AssertionError):
            conta['non scrivibili'] += 1
            continue
        fermo = None
        try:
            V5.Programma(*args)
        except V5.Errore as e:
            fermo = e.num
        except V5.ErroreV4:
            conta['fermati prima di partire dalla v4'] += 1
        with Segna() as x:
            p = SenzaControlli(*args)
            x.viste.clear(), x.v4.clear()
            m = V5.Macchina(p, seme)
            m.scrivi_ingressi_fermi({n: r.getrandbits(16) for n in p.ingressi})
            try:
                m.corsa(1)
            except V5.ErroreV4:
                pass                                            # un lotto che non si completa: i core il loro Vcycle l'hanno fatto
            assert all(g.t == p.vcpl for g in m.fpga), 'il Vcycle non è finito'
        visti = {n for n, y in x.viste.items() if y}
        if (fermo is None) != (not visti) or fermo and fermo not in visti:
            storte.append((seme, q, rotto, fermo, sorted(visti)))
        conta[f'guasto {rotto}'] += 1
        conta[f'K{fermo}' if fermo else 'accettati da tutti e due'] += 1
        conta['solo regole della v4'] += not visti and bool(x.v4)
        if 8 in visti:
            for z, y in arrivi(doc, p2).items():
                if len(y) > 1:
                    conta['K8 ' + ('porta della corsia' if z[1] == p.base else ' contro '.join(sorted(set(y)) if len(set(y)) > 1 else y[:2]))] += 1
    return conta, storte


def p4():
    n = 60 if VELOCE else 500
    conta, storte = collections.Counter(), []
    for c, s in in_parallelo(_due_modi, range(n)):
        conta.update(c)
        storte += s
    assert not storte, f'{len(storte)} risposte diverse, le prime: {storte[:6]}'
    if not VELOCE:
        for k in range(4, 13):
            assert conta[f'K{k}'] >= 20, f'K{k} scattato solo {conta[f"K{k}"]} volte'
        for k in ('porta della corsia', 'core contro corsia', 'corsia contro corsia'):
            assert conta[f'K8 {k}'] >= 100, (k, conta)
    prove = sum(v for k, v in conta.items() if k.startswith('guasto '))
    return f'{prove} programmi, i due modi danno sempre la stessa risposta\n' + '\n'.join(f'     {k}: {conta[k]}' for k in sorted(conta))


# ------------------------------------------------------------------------------------------------ P5
def p5():
    """la pausa del §6 con le pause vere: un ingresso in ritardo e il credito che manca; con un ciclo in meno due messaggi si scontrano"""
    P, out, scontri = lambda s, i: 2048 + 256 * s + i, [], collections.Counter()
    for NX, NY, L, Lf, Sc in ((1, 1, 14, 4, 4), (2, 2, 14, 4, 4), (4, 3, 14, 4, 4), (6, 5, 14, 4, 4), (4, 3, 14, 4, 5), (2, 1, 3, 2, 6), (3, 2, 5, 4, 6), (3, 3, 8, 4, 4)):
        base, lontano, hmax = NX * NY, NX * NY - 1, NX + NY - 2
        attesa = max(1, hmax, L + hmax - Lf - Sc, Lf + Sc - L)
        # il lento parte al ciclo 0, il veloce al ciclo 1: in mezzo la pausa
        if L + hmax - Lf - Sc >= max(hmax, Lf + Sc - L):
            core, posti = {0: [(0, 'SEND', dict(core=lontano, rd=2000, a=1))]}, {0: [(1, 'SEND', dict(core=lontano, rd=2001, a=P(7, 0)))]}
        else:                                                   # Sc lungo: il lento è quello della corsia
            core, posti = {0: [(1, 'SEND', dict(core=0, rd=2000, a=1))]}, {0: [(0, 'SEND', dict(core=0, rd=2001, a=P(7, 0)))]}
        core.setdefault(lontano, [])
        init = {c: [[1, 5]] for c in core}
        ingresso = dict(ingressi={'i': dict(w=16)}, lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=1, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])])])
        credito = dict(uscite={'u': dict(w=16, parole=[[0, 0, 1]])}, lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=3, uscita=['u', 0])])])
        con_invio = {**posti, 1: [(1, 'XSEND', dict(slot=3, a=P(7, 0)))]}
        for causa, pp, k in (('ingresso', posti, ingresso), ('credito', con_invio, credito)):
            for meno in (0, 1):
                p = V5.Programma(*a_mano(core, pp, 60, NX, NY, init=[[P(7, 0), 5]], core_init=init, L=L, Lf=Lf, Sc=Sc, **k))
                assert p.pausa_minima == {0: attesa}
                p.pausa_minima = {0: attesa - meno}
                trovati = 0
                for rit in range(1, 110):
                    try:
                        V5.Macchina(p, 0, (rit, rit)).corsa(3, (lambda k: {'i': k}) if causa == 'ingresso' else None)
                    except (V5.Errore, V5.ErroreV4) as e:
                        assert getattr(e, 'num', 8) == 8 and "('arrivo'" in str(e), e
                        trovati += 1
                assert (trovati > 0) == bool(meno), (NX, NY, L, Lf, Sc, causa, meno, trovati)
                scontri[meno] += trovati
        out.append(f'{NX}x{NY} L {L} Lf {Lf} Sc {Sc}: {attesa}')
    # una FPGA senza corsia tiene la pausa della v4; in fondo al periodo (fermata) non c'è più niente in volo
    assert V5.Programma(*a_mano({0: []}, None, NX=4, NY=3)).pausa_minima == {0: 5} and V5.Programma(*a_mano({0: []}, None, NX=1, NY=1)).pausa_minima == {0: 1}
    fermata = [dict(tipo='fermata', da=0, a=a, voci=[dict(casella=3)]) for a in (0, 'host')]
    p = V5.Programma(*a_mano({0: [(85, 'SEND', dict(core=0, rd=2000, a=1))]}, {0: [(0, 'XSEND', dict(slot=3, a=P(7, 0))), (90, 'SEND', dict(core=0, rd=2001, a=P(7, 0)))]},
                             100, 1, 1, init=[[P(7, 0), 0]], core_init={0: [[1, 5]]}, lotti=fermata, Q=4))
    pause = 0
    for rit in range(60, 200):
        m = V5.Macchina(p, 0, (rit, rit))
        m.corsa(4)
        pause += m.fpga[0].pause
    assert pause
    return f'cicli di pausa: {"; ".join(out)}: 0 scontri; con un ciclo in meno {scontri[1]}, almeno uno per ogni caso; {pause} pause della fermata, 0 scontri'


# ------------------------------------------------------------------------------------------------ P6
def p6():
    """uno stato da 48 bit fatto di pezzi in tutti e tre i posti possibili, con copie, pacchi e uscite; registri 4.095, 2.047, 2.048 e 0 della corsia"""
    P = lambda s, i: 2048 + 256 * s + i
    posti = {7: [(0, 'ADD', dict(rd=4095, a=4095, b=P(3, 1))),        # parola 0: +1, nel registro 4.095
                 (4, 'SEND', dict(core=0, rd=1900, a=4095))],         # la sua copia nel core 0
             0: [(4, 'OR', dict(rd=2048, a=4095, b=4095))]}           # uscita nel registro 2.048
    core = {0: [(0, 'ADD', dict(rd=30, a=2, b=3)), (14, 'SEND', dict(core=6, rd=2047, a=30))],        # parola 1: arriva nel registro 2.047
            1: [(0, 'ADD', dict(rd=40, a=40, b=3)), (14, 'SEND', dict(core=6, rd=0, a=40))]}          # parola 2: core 1, copia nel registro 0
    doc = dict(registri={'q': dict(w=48, padrone=[[0, 6, 4095], [0, 6, 2047], [0, 1, 40]], copie=[[[0, 0, 1900], [0, 6, 2047], [0, 6, 0]]])},
               uscite={'u': dict(w=16, parole=[[0, 6, 2048]])}, pacchi={'basso': dict(registro='q', bit=4, w=20)})
    q0 = 0x0007_0100_FFFE
    p = carica(*a_mano(core, posti, 60, init=[[4095, 0xFFFE], [2047, 0x0100], [0, 7], [P(3, 1), 1]],
                       core_init={0: [[1900, 0xFFFE], [2, 0x1230], [3, 4]], 1: [[40, 7], [3, 4]]}, **doc))
    m = V5.Macchina(p)
    passo = lambda q: (q & 0xFFFF) + 1 & 0xFFFF | 0x1234 << 16 | ((q >> 32) + 4 & 0xFFFF) << 32
    assert m.leggi_registro('q') == q0
    m.corsa(2)                                                  # 0xFFFF + 1: riporto 1 nel padrone, 0 dove il valore arriva con un SEND
    assert (m.fpga[0].C[6][4095], m.fpga[0].C[0][1900], m.fpga[0].V[0][1900]) == (1, 0, 0)
    m.corsa(1)
    q = passo(passo(passo(q0)))
    assert m.leggi_registro('q') == q and m.leggi_registro('basso') == q >> 4 & 0xFFFFF and m.leggi_uscita('u') == q & 0xFFFF
    g = m.fpga[0]
    m.deposita({'q': 0xAAAA_BBBB_CCCC})
    assert (g.V[6][4095], g.V[6][2047], g.V[6][0], g.V[0][1900], g.V[1][40]) == (0xCCCC, 0xBBBB, 0xAAAA, 0xCCCC, 0xAAAA)
    g.C[6][4095] = 1
    m.deposita({'basso': 0x12345})
    assert m.leggi_registro('q') == 0xAAAA_BB12_345C and g.C[6][4095] == 0
    foto = m.fotografia()
    n = V5.Macchina(p, 3)
    n.avvelena()
    n.ripristina(copy.deepcopy(foto))
    n.avvelena()
    m.corsa(2), n.corsa(2)
    assert m.leggi_registro('q') == n.leggi_registro('q') == passo(passo(0xAAAA_BB12_345C)) and m.leggi_uscita('u') == n.leggi_uscita('u')
    g.V[6][0] ^= 1                                              # una copia sbagliata nella corsia si vede
    rifiuta(lambda: m.leggi_registro('q'), 'copia non vale')
    storto = V5.Programma(*a_mano({}, {0: [(5, 'OR', dict(rd=P(0, 0), a=5, b=5)), (9, 'OR', dict(rd=P(0, 1), a=P(0, 2), b=P(0, 2)))]}, init=[[5, 1]]))
    rifiuta(lambda: V5.Macchina(storto).corsa(1), 'non scritto in questo Vcycle')      # un temporaneo mai scritto
    # uno scritto dopo: la seconda corsa non deve credere alla prima
    storto = V5.Programma(*a_mano({}, {0: [(5, 'OR', dict(rd=P(0, 0), a=P(0, 1), b=P(0, 1))), (9, 'OR', dict(rd=P(0, 1), a=5, b=5))]}, init=[[5, 1]]))
    n = V5.Macchina(storto)
    vera, MV.esige = MV.esige, lambda cond, testo: None if 'non scritto' in testo else vera(cond, testo)
    try:
        n.corsa(1)
    finally:
        MV.esige = vera
    rifiuta(lambda: n.corsa(1), 'non scritto in questo Vcycle')
    _casi_a_mano(P)
    _nello_stesso_ciclo(P)
    # le note di un Vcycle si buttano: dopo 20 Vcycle sono quante dopo 2
    quante = lambda: [len(x) for x in (g.colleg, g.letti, g.xsend, g.caselle)]
    prima = m.corsa(2) or quante()
    m.corsa(20)
    assert prima == quante() and prima[0] and prima[1], (prima, quante())
    # si può tornare indietro nella stessa macchina: le caselle dei Vcycle già fatti si riscrivono
    x = V5.Macchina(V5.Programma(*a_mano({}, {0: [(0, 'XSEND', dict(slot=1, a=5))]}, init=[[5, 77]], uscite={'u': dict(w=16, parole=[[0, 6, 5]])},
                                         lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['u', 0])])])))
    x.corsa(1)
    foto = x.fotografia()
    x.corsa(3)
    x.ripristina(foto)
    x.corsa(3)
    assert x.j == 4 and x.leggi_uscita('u') == 77
    assert len(g.V[6]) == 4096 and 6 not in g.M and 6 not in g.K
    return 'padrone, copie, uscita e pacco nei registri 0, 2.047, 2.048 e 4.095 della corsia: letti, eseguiti, depositati, fotografati e ripristinati'


def _casi_a_mano(P):
    """quello che i programmi a caso non fanno: i cambi automatici su ogni riga del modello che sfuggivano alle altre prove (giro 2)"""
    # il core 0 legge un registro mentre la corsia lo riscrive: vale il primo valore, che è di questo Vcycle
    m = V5.Macchina(V5.Programma(*a_mano({0: [(30, 'OR', dict(rd=20, a=1800, b=1800))]},
                                         {0: [(0, 'SEND', dict(core=0, rd=1800, a=5)), (30, 'SEND', dict(core=0, rd=1800, a=6))]}, init=[[5, 11], [6, 22]])))
    g = m.fpga[0]
    # all'accensione tutto a 0, poi `init` (CORSIA §8)
    assert {r: v for r, v in enumerate(g.V[6]) if v} == {5: 11, 6: 22} and not any(g.C[6]) and m.p.isa == m.p.doc['isa'] == 5
    m.corsa(1)
    assert (g.V[0][20], g.V[0][1800]) == (11, 22)
    # `isa` 105: una memoria con un contenuto iniziale; chi non dice di conoscerlo si ferma
    doc, ist, dati = a_mano({0: []}, {0: []}, memorie={'m': dict(fpga=0, core=0, base=8, w=16, parole_per_voce=1, profondita=4)})
    piena = dict(doc, isa=105, derivati=[], loadable=[], immagini={'m': dict(format=None, lsb=0, start=None, end=None, sha256=None, path=None, words=[[1, '1f'], [3, '7']])})
    assert V5.Macchina(V5.Programma(piena, ist, dati, images=True)).leggi_memoria('m') == [0, 31, 0, 7]
    for d, images, testo in (piena, False, 'immagine'), (dict(piena, isa=104), True, 1), (dict(doc, isa=105), True, 'missing'):
        rifiuta(lambda: V5.Programma(d, ist, dati, images=images), testo)     # noqa: B023
    # la parte della rete comincia a R - Rn, dovunque sia
    for R, Rn, rd in ((1024, 256, 800), (1024, 512, 512), (512, 64, 511)):
        m = V5.Macchina(V5.Programma(*a_mano({0: [(0, 'SEND', dict(core=1, rd=rd, a=1))], 1: []}, {0: [(0, 'SEND', dict(core=0, rd=rd, a=5))]},
                                             R=R, Rn=Rn, core_init={0: [[1, 7]]}, init=[[5, 6]])))
        m.corsa(1)
        assert (m.fpga[0].V[0][rd], m.fpga[0].V[1][rd]) == (6, 7)
    # K7 mentre gira: un core che non c'è, e un registro oltre R
    for core, posti in (({0: [(0, 'SEND', dict(core=1, rd=900, a=1))]}, {}), ({0: [(0, 'SEND', dict(core=0, rd=1024, a=1))]}, {}),
                        ({0: []}, {0: [(0, 'SEND', dict(core=1, rd=900, a=5))]}), ({0: []}, {0: [(0, 'SEND', dict(core=0, rd=1024, a=5))]})):
        p = SenzaControlli(*a_mano(core, posti, R=1024, core_init={0: [[1, 7]]}, init=[[5, 1]]))
        rifiuta(lambda: V5.Macchina(p).corsa(1), 7)


def _nello_stesso_ciclo(P):
    """un registro letto nel ciclo in cui un altro lo riscrive (`P`: registro i del posto s): vale ancora il valore di prima, con il suo riporto"""
    def gira(core, posti, **k):
        m = V5.Macchina(V5.Programma(*a_mano(core, posti, **k)))
        m.corsa(1)
        return m.fpga[0].V[6]
    v = gira({0: [(0, 'SEND', dict(core=6, rd=256, a=1)), (30, 'SEND', dict(core=6, rd=256, a=2))]}, {0: [(30, 'OR', dict(rd=P(0, 0), a=256, b=256))]},
             core_init={0: [[1, 11], [2, 22]]})
    assert (v[P(0, 0)], v[256]) == (11, 22)
    v = gira({}, {0: [(0, 'ADD', dict(rd=P(0, 0), a=5, b=5)), (10, 'SET', dict(rd=P(0, 0), v=0))], 7: [(10, 'GETC', dict(rd=P(7, 0), a=P(0, 0)))]}, init=[[5, 0xFFFF]])
    assert (v[P(7, 0)], v[P(0, 0)]) == (1, 0)
    rifiuta(lambda: gira({}, {0: [(10, 'OR', dict(rd=P(0, 0), a=5, b=5))], 7: [(10, 'OR', dict(rd=P(7, 0), a=P(0, 0), b=P(0, 0)))]}, init=[[5, 1]]),
            'non scritto in questo Vcycle')                     # letto nel ciclo in cui nasce


# ------------------------------------------------------------------------------------------------ P7
def memoria():
    """MB occupati adesso da questo processo"""
    return next(int(x.split()[1]) for x in open('/proc/self/status') if x.startswith('VmRSS')) / 1024


def p7():
    """tempo per Vcycle con un circuito finto grande come il Rocket piccolo (14.252 operazioni, contratti/ISA.md)"""
    cir = G.Circuito(1, memorie=False)
    r, quante, lato = random.Random(7), 1500 if VELOCE else 14252, 8 if VELOCE else 18      # 18 x 18 come lr10
    cir.nreg = 1200
    cir.iniziali = [r.getrandbits(16) for _ in range(cir.nreg)]
    cir.nodi, cir.scritture = [], []
    for i in range(quante):
        arg = lambda: ('n', r.randrange(max(0, i - 3000), i)) if i and r.random() < 0.6 else ('r', r.randrange(cir.nreg))
        cir.nodi.append((r.choice(['ADD', 'XOR', 'AND', 'OR', 'SLTU']), {}, [arg(), arg()]) if r.random() < 0.6 else ('LUT', {'f': r.randrange(32)}, [arg() for _ in range(4)]))
    cir.next = [('n', r.randrange(quante)) for _ in range(cir.nreg)]
    cir.usc, cir.ferma = [('n', quante - 1)], ('n', 0)
    doc, (ist, dati) = G.compila(cir, 1, F=1, NX=lato, NY=lato, L=14, Lf=4, Sc=4, X=30, quota=0.03, corsie=[0])
    t0 = time.time()
    p = V5.Programma(doc, ist, dati)
    t1 = time.time()
    m, it, n = V5.Macchina(p), G.Interprete(cir), 5 if VELOCE else 20
    m.scrivi_ingressi_fermi({x: 0 for x in p.ingressi})
    m.corsa(n)                                                  # in una corsa sola: la memoria non deve crescere con i Vcycle
    t2, mb = time.time(), memoria()
    for _ in range(n):
        it.ciclo([0] * cir.ninp)
    P4.confronta(m, it, cir, None, 'P7')
    st, un = doc['statistiche'], (t2 - t1) / n
    assert VELOCE or 200 * un < 1800 and mb < 1000, (un, mb)
    cpu = next((x.split(':')[1].strip() for x in open('/proc/cpuinfo') if x.startswith('model name')), '?')
    return (f'{quante} operazioni, {st["istruzioni"]} istruzioni di cui {st["corsia"]} nella corsia, {lato * lato} core, VCPL {p.vcpl}: caricamento {t1 - t0:.1f} s, '
            f'{un:.2f} s per Vcycle, {n} Vcycle in una corsa, {mb:.0f} MB; 200 Vcycle in {200 * un / 60:.1f} minuti, calcolati da questi (un core di {cpu})')


# ------------------------------------------------------------------------------------------------ P9
def p9():
    """i limiti di `carica4.py` (scelta 6): giusti al limite esatto, rifiutati uno sotto; la coda della corsia conta dal ciclo s + Lf"""
    P, provati = lambda s, i: 2048 + 256 * s + i, collections.Counter()
    # 60 XSEND di fila dal core 0, dalla corsia, da tutti e due (ognuno in un lotto suo: la raccolta resta indietro)
    n, code = 60, {}
    for chi in ((0,), (1,), (0, 1)):
        usc = {f'u{c}_{i}': dict(w=16, parole=[[0, 0, 1]]) for c in chi for i in range(n)}
        lotti = [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1 + i + n * c, uscita=[f'u{c}_{i}', 0]) for i in range(n)]) for c in chi]
        args = a_mano({0: [(i, 'XSEND', dict(slot=1 + i, a=1)) for i in range(n)] if 0 in chi else []},
                      {2: [(i, 'XSEND', dict(slot=1 + n + i, a=P(7, 0))) for i in range(n)]} if 1 in chi else {},
                      200, init=[[P(7, 0), 5]], core_init={0: [[1, 5]]}, uscite=usc, lotti=lotti)
        p = V5.Programma(*args)
        car = V5.Limiti(p)
        assert {c for x in car.raccolta[0] for c, *_ in x[4]} == {[0, p.base][c] for c in chi}
        # secondo modo: si contano i valori dentro la coda, ciclo per ciclo, dai passi in cui escono
        esce, dentro = collections.defaultdict(list), {}
        for t, x in zip(car._in_fila(car.raccolta[0])[0][1], car.raccolta[0]):
            for c, *_ in x[4]:
                esce[c].append(t + CODA)
        for c, uscite in esce.items():
            entra = p.L - p.Lf if c == p.base else 0            # la corsia mette il valore in coda prima
            dentro[c] = max(sum(i - entra <= t < uscite[i] for i in range(n)) for t in range(-20, 200))
        giusto = code[chi] = car.picco[0]
        assert giusto == max(dentro.values()), (chi, giusto, dentro)
        su = 2
        while su < giusto:
            su *= 2
        V5.Limiti(p, {'XF': su})
        adatto(p, {'XF': su // 2}, 'coda degli XSEND', provati)
    assert code[(1,)] == code[(0,)] + p.L - p.Lf                # contando s + L il programma sembrerebbe entrare in una coda più corta
    # la corsia della FPGA 1 si conta come quella della 0
    u = {f'u{i}': dict(w=16, parole=[[1, 6, 5]]) for i in range(n)}
    doc, ist, _ = a_mano({0: []}, None, 200, F=2, uscite=u, lotti=[dict(tipo='uscita', da=1, a='host', voci=[dict(casella=1 + i, uscita=[f'u{i}', 0]) for i in range(n)])])
    doc['corsie'], dati, doc['corsia_sha256'] = K.scrivi_corsie([dict(fpga=1, init=[[5, 1]], tabella=[0] * 32, posti=[
        parole([(i, 'XSEND', dict(slot=1 + i, a=5)) for i in range(n)], True)] + [[]] * 7)])
    assert V5.Limiti(V5.Programma(doc, ist, dati)).picco == {0: 0, 1: code[(1,)]}
    # ogni altro limite: al numero esatto entra, con uno in meno no. Programmi a caso con la corsia
    visti = 0
    for seme in range(40):
        doc, (ist, dati) = G.compila(G.Circuito(seme), seme, F=2, corsie=[0, 1])
        q = V5.Programma(doc, ist, dati)
        try:
            car = V5.Limiti(q)
        except V5.NonAdatto as e:                               # troppi passi in un periodo corto: è un limite anche questo
            provati[str(e).split(' in un periodo')[0].split(' ')[-1] + ' di raccolta in un periodo'] += 1
            continue
        visti += 1
        misure = {'NRAC': max(map(len, car.raccolta.values())), 'NAG': max(map(len, car.agenda.values())), 'NCON': max(map(len, car.consegna.values())),
                  'NLOT': max(len(x) for d in (car.arrivi, car.partenze) for x in d.values()),
                  'NRIGHE': max(sum(y.righe for y in x) * q.Q for d in (car.arrivi, car.partenze) for x in d.values())}
        for nome, quanto in misure.items():
            if quanto:
                V5.Limiti(q, {nome: quanto})
                adatto(q, {nome: quanto - 1}, '', provati)
    assert visti >= 20
    # parole di programma di un core normale: 4.096 sì, 4.097 no (il documento potrebbe dire di più)
    for quante in (4096, 4097):
        a = a_mano({0: [(i, 'SET', dict(rd=i % 1792, v=1)) for i in range(quante)]}, {}, 4200, P=5000)
        if quante == 4096:
            V5.Limiti(V5.Programma(*a))
        else:
            adatto(V5.Programma(*a), {}, 'parole di programma', provati)
    return f'valori in coda con 60 XSEND di fila: core {code[(0,)]}, corsia {code[(1,)]}, tutti e due {code[(0, 1)]}; limiti provati al numero esatto e uno sotto: {dict(provati)}'


CODA = V5.CARICA.MARGINE_CODA + V5.CARICA.LIMITI['DT']          # cicli fra l'uscita di un valore e il posto libero (carica4.py)


def adatto(p, limiti, testo, provati):
    try:
        V5.Limiti(p, limiti)
    except V5.NonAdatto as e:
        assert testo in str(e), e
        provati[next(iter(limiti), 'P')] += 1
        return
    raise AssertionError(f'accettato con {limiti}')


PROVE = [p1, p2, p3, p4, p5, p6, p7, p9]


def fonti():
    """impronta dei file letti da fuori: se cambiano, le prove vanno rifatte"""
    f = [os.path.join(V5.LAB, *x.split('/')) for x in ('isa-v4/modello_v4.py', 'isa-v4/genera_v4.py', 'isa-v4/prove_v4.py', 'core-v4/modello/carica4.py', 'fase2/motore/isa.py',
                                                       'fase3/modello/modello_rif.py', 'corsia-calendario/registri/prova_corsia.py')]
    f += [os.path.join(V5.PROVA, x) for x in ('corsia_isa.py', 'prove.py', '../corsia-v4.csv', '../../isa-v4/isa-v4.csv')]
    return ' '.join(f'{os.path.basename(x)} {hashlib.sha256(open(x, "rb").read()).hexdigest()[:10]}' for x in f)


def main():
    global PROCESSI, VELOCE
    a = sys.argv[1:]
    VELOCE = '--veloce' in a
    PROCESSI = int(a[a.index('--processi') + 1]) if '--processi' in a else 4
    scelte, male = [x.lower() for x in a if x.upper().startswith('P') and x[1:].isdigit()], 0
    if [x for x in a if x.upper().startswith('P') and x.lower() not in [f.__name__ for f in PROVE]]:
        sys.exit(f'prove che ci sono: {" ".join(f.__name__.upper() for f in PROVE)} (P8 è guasti_v5.py)')
    print('file di fuori:', fonti())
    for f in PROVE:
        if scelte and f.__name__ not in scelte:
            continue
        t = time.time()
        try:
            print(f'{f.__name__.upper()} passa ({time.time() - t:.0f} s): {f()}'.replace('(0 s)', f'({time.time() - t:.0f} s)', 1), flush=True)
        except AssertionError as e:
            male = 1
            print(f'{f.__name__.upper()} NON PASSA: {str(e)[:900]}', flush=True)
    sys.exit(male)


if __name__ == '__main__':
    main()
