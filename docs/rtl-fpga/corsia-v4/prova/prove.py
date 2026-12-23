"""Prove delle regole della corsia (../PIANO.md, "Prove"). P1 codifica, P2 circuito, P3 pausa, P4 riporto, P5 guasti per ogni controllo,
P6 una regola tolta alla volta.
Usa da fuori, senza cambiarli: corsia.v e prova_corsia.py (`corsia-calendario/registri/`), modello_v4.py e isa-v4.csv.
Uso: . /home/claude/strumenti/ambiente.sh; python3 -B prove.py [P1 P2 ...]     Circa 25 secondi. Esce 1 se una prova non passa.
"""
import collections
import copy
import hashlib
import os
import random
import re
import subprocess
import sys
import tempfile
import types

QUI = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.join(QUI, '..', '..', '..', '..', 'lab', 'rtl-fpga')
REG = os.path.join(LAB, 'corsia-calendario', 'registri')
sys.path[:0] = [QUI, os.path.join(LAB, 'isa-v4'), REG]
import corsia_isa as K  # noqa: E402
import modello_v4  # noqa: E402  (mette `isa.py` nel percorso e gli insegna i campi della v4)
import prova_corsia as PC  # noqa: E402

TAB, V4 = K.leggi_tabella(), modello_v4.ISA.leggi_tabella(modello_v4.TABELLA)
NX, NY, L, LF, SC = 18, 18, 14, 4, 4                      # lr10: toro 18 x 18, la corsia è il core 324
BASE = NX * NY
NOMI = {c: n for n, c in PC.CODICI.items()}
RITARDO = L + SC                                          # un arrivo scritto al ciclo X è un SEND emesso a X - RITARDO


def misure(vcpl=4096, **k):
    return dict(isa=5, voli=1, NX=NX, NY=NY, L=L, Lf=LF, Sc=SC, vcpl=vcpl, R=2048, Rn=256, Rnd=0, Pc=4096) | k


def p1():
    rnd, n, rifiutati = random.Random(1), 0, 0
    for nome, (cod, campi, _o) in TAB.items():
        usati = 0x1F << 67
        for pezzi in campi.values():
            for a, b in pezzi:
                usati |= ((1 << a - b + 1) - 1) << b
        for _ in range(300):
            v = {f: rnd.randint(*K.INTERVALLI.get(f, (0, K.RC - 1))) for f in campi}
            if 'lo' in v:
                v['w'] = rnd.randint(1, 16 - v['lo'])
            w = K.codifica(TAB, nome, **v)
            assert K.decodifica(TAB, w) == (nome, v), (nome, v)
            n += 1
        for i in range(72):                               # ogni bit fuori dai campi, e u = 1, è un errore
            if not usati >> i & 1 or i == 0:
                try:
                    K.decodifica(TAB, w | 1 << i)
                    raise AssertionError(f'{nome}: bit {i} accettato')
                except K.Errore:
                    rifiutati += 1
    for c in set(range(32)) - {x[0] for x in TAB.values()}:   # LLD, LST, XRCV e i codici liberi
        try:
            K.decodifica(TAB, c << 67 | 1)
            raise AssertionError(f'codice {c} accettato')
        except K.Errore:
            rifiutati += 1
    # il riferimento è anche un'altra lettura: gli stessi nomi e codici dell'ISA v4, tranne LLD, LST e XRCV
    assert {n: x[0] for n, x in TAB.items()} == {n: (i.cod_val << 1 if n == 'LUT' else i.cod_val) for n, i in V4.items()
                                                 if n not in ('LLD', 'LST', 'XRCV')}
    return f'{len(TAB)} istruzioni, {n} parole andata e ritorno, {rifiutati} parole sbagliate rifiutate, codici uguali a isa-v4.csv'


def programma(seme, cicli):
    """Un programma a caso di prova_corsia, riscritto nelle regole del contratto: parole da 72 bit per gli 8 posti, SEND dei core normali per gli
    arrivi. Rende le righe per il banco, le uscite attese e il programma per `controlla`."""
    pre, righe, attese0, _c = PC.genera(seme, cicli, 4, LF)
    rnd, T0 = random.Random(seme), len(pre)
    att, attese = {s: iter(attese0[s]) for s in range(8)}, []
    posti, core = [[] for _ in range(8)], {j: {'Rd': 0, 'costanti': (), 'istruzioni': []} for j in range(BASE)}
    ultimo, mandano, stim, casella = [0] * 8, [0] * 8, [], 0

    def aspetta(lista, da, a, nop):
        if a > da:
            lista.append(nop(a - da))
    for r in pre:
        stim.append({k: r[k] for k in r})
    for i, r in enumerate(righe):
        t, tt = i + RITARDO, T0 + i                       # il primo arrivo parte al ciclo 0
        q, x_fatto, liberi = {'parole': [None] * 8, 'arrivi': [None] * 8}, False, rnd.sample(range(BASE), 8)
        for s, p in enumerate(r['posti']):
            if not p:
                continue
            o, rd, a, b, c, d, ff = p
            nome, v = NOMI[o], {}
            if nome == 'XSEND' and x_fatto:               # al più uno per ciclo: gli altri diventano SEND
                nome = 'SEND'
            for f in TAB[nome][1]:
                v[f] = {'rd': rd, 'a': a, 'b': b, 'c': c, 'd': d, 'f': ff, 'u': 0, 'v': (a & 255) << 8 | b & 255, 'n': 1,
                        'k': (c if nome == 'FSHR' else b) & 15, 'lo': b, 'w': c, 'slot': casella, 'core': liberi[s]}[f]
            tipo, tc, x, val = next(att[s])
            if nome == 'SEND':
                v['rd'] = rnd.randrange(1792, 2048)
                attese.append(('S', tc, s, v['core'], v['rd'], val))
            elif nome == 'XSEND':
                x_fatto, casella = True, casella + 1
                attese.append(('S', tc, s, v['slot'] >> 4, None, val))
            else:
                attese.append((tipo, tc, s, x, val))
            w = K.codifica(TAB, nome, **v)
            aspetta(posti[s], ultimo[s], t, lambda n: K.codifica(TAB, 'NOP', n=n))
            posti[s].append(w)
            ultimo[s], q['parole'][s] = t + 1, w
        for j, y in enumerate(r['arrivi']):               # il core j manda alla porta j: la parola è quella dell'ISA v4
            if y:
                w = modello_v4.ISA.codifica(V4, 'SEND', core=BASE, rd=j << 8 | y[0], a=rnd.randrange(2048), u=0)
                nome, v = modello_v4.ISA.decodifica(V4, w)
                aspetta(core[j]['istruzioni'], mandano[j], i, lambda n: ('NOP', {'n': n}))
                core[j]['istruzioni'].append((nome, v))
                mandano[j] = i + 1
                q['arrivi'][v['rd'] >> 8] = (v['rd'] & 255, y[1])
        stim.append(q)
    return stim, attese, {'costanti': (), 'posti': posti}, core


def riga_hex(q):
    x = 0
    for s, w in enumerate(q.get('parole', [None] * 8)):
        x |= (0 if w is None else 1 | w << 1) << 73 * s
    for j, y in enumerate(q.get('arrivi', [None] * 8)):
        x |= (0 if y is None else 1 | y[0] << 1 | y[1] << 9) << 584 + 26 * j
    if 'host' in q:
        x |= (1 | q['host'][0] << 1 | q['host'][1] << 13) << 792
    if 'lut' in q:
        x |= (1 | q['lut'][0] << 1 | q['lut'][1] << 6) << 822
    return '%x' % x


def p2(semi=20, cicli=200):
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(['verilator', '--binary', '-Wno-fatal', '-Wno-WIDTH', '--top-module', 'tb_parole', os.path.join(REG, 'corsia.v'),
                        os.path.join(QUI, 'tb_parole.sv'), '-o', 'tb', '--Mdir', tmp + '/obj', '-j', '4'], check=True, capture_output=True, cwd=tmp)

        def gira(stim, guasto=None):
            with open(tmp + '/stimoli.hex', 'w') as f:
                f.write('\n'.join([riga_hex(q) for q in stim] + ['0'] * (600 - len(stim))) + '\n')
            subprocess.run([tmp + '/obj/tb'] + ([f'+guasto={guasto}'] if guasto is not None else []), check=True, capture_output=True, cwd=tmp)
            with open(tmp + '/uscite.txt') as f:
                return collections.Counter((r.split()[0], *map(int, r.split()[1:])) for r in f)
        conta, porte, trovati = collections.Counter(), set(), collections.Counter()
        for seme in range(semi):
            stim, attese, corsia, core = programma(seme, cicli)
            K.controlla(TAB, misure(), corsia, core, senza=(10,))      # le letture del riporto a caso sono apposta: K10 è di P4
            viste = gira(stim)
            if None in {x for u in attese for x in u}:    # XSEND: il registro di arrivo non c'è
                sl = {(u[1], u[2]) for u in attese if None in u}
                viste = collections.Counter({(u[:4] + (None, u[5]) if u[0] == 'S' and (u[1], u[2]) in sl else u): n for u, n in viste.items()})
            assert viste == collections.Counter(attese), (seme, (viste - collections.Counter(attese)), collections.Counter(attese) - viste)
            conta.update(u[0] for u in attese)
            porte |= {j for q in stim for j, y in enumerate(q.get('arrivi', ())) if y}
            conta['arrivi'] += sum(y is not None for q in stim for y in q.get('arrivi', ()))
            if seme < 3:
                giuste = gira(stim)
                for g in range(7):
                    trovati[g] += gira(stim, g) != giuste
        assert porte == set(range(8)) and all(trovati[g] for g in range(7)), (porte, trovati)
    return (f'{semi} programmi da {cicli} cicli: {conta["W"]} scritture e {conta["S"]} SEND/XSEND con ciclo, core e registro, '
            f'{conta["arrivi"]} arrivi su 8 porte: 0 differenze; un campo spostato di un bit: trovati {sum(1 for g in range(7) if trovati[g])} su 7')


def strada(a, b, nx, ny, sc):
    """[(filo o arrivo, cicli dopo l'emissione)] di un messaggio; la corsia è il core nx * ny (contratto §4 e §5)"""
    base = nx * ny
    if a == base or b == base:
        return [(('arrivo', b), (LF if a == base else L) + sc)]
    x, y, q, out = a % nx, a // nx, L, []
    while x != b % nx:
        out.append((('x', x, y), q))
        x, q = (x + 1) % nx, q + 1
    while y != b // nx:
        out.append((('y', x, y), q))
        y, q = (y + 1) % ny, q + 1
    return out + [(('arrivo', b), q)]


def p3():
    out = []
    for nx, ny in ((1, 1), (2, 2), (3, 4), (4, 4), (6, 5)):
        for sc in (4, 5):
            base, pmin = nx * ny, K.pausa_minima(nx, ny, L, LF, sc)
            tutte = [strada(a, b, nx, ny, sc) for a in range(base + 1) for b in range(base + 1) if not a == b == base]
            # primo modo, tutte le coppie: due messaggi con lo stesso filo a o1 e o2 cicli dall'emissione, il secondo partito g >= 1 cicli dopo, si
            # scontrano con una pausa di o1 - o2 - g cicli: la pausa più lunga che ne fa scontrare due è max(o1) - min(o2) - 1
            alto, basso = {}, {}
            for m in tutte:
                for z, o in m:
                    alto[z], basso[z] = max(o, alto.get(z, o)), min(o, basso.get(z, o))
            esatta = max(1, max(alto[z] - basso[z] for z in alto))
            assert esatta == pmin, (nx, ny, sc, esatta, pmin)

            # secondo modo, a caso: un calendario senza scontri sul tempo logico, poi una pausa in mezzo, contando i cicli veri
            def scontri(pausa, semi=60):
                n = 0
                for seme in range(semi):
                    rnd, logici, messi = random.Random(seme), set(), []
                    taglio = 30
                    for _ in range(40 * base):
                        t, m = rnd.randrange(taglio - 3, taglio + 3), rnd.choice(tutte)
                        usa = {(z, t + o) for z, o in m}
                        if not usa & logici:
                            logici |= usa
                            messi.append((t, m))
                    veri = collections.Counter((z, t + (pausa if t >= taglio else 0) + o) for t, m in messi for z, o in m)
                    n += sum(v > 1 for v in veri.values())
                return n
            giusta, corta = scontri(pmin), scontri(pmin - 1)
            assert giusta == 0 and corta > 0, (nx, ny, sc, giusta, corta)
            vecchia = scontri(max(1, nx + ny - 2))
            assert vecchia > 0
            out.append(f'{nx}x{ny} Sc {sc}: {pmin} cicli (hmax {nx + ny - 2}), scontri 0; con {pmin - 1}: {corta}; con hmax: {vecchia}')
    return '; '.join(out)


def esempio():
    """Un programma piccolo che rispetta tutto: una catena di riporto nella corsia, una nel core 0, valori nei due versi. `posti` in chiaro."""
    P = lambda s, i: 2048 + 256 * s + i                   # registro i del banco del posto s
    core = {0: {'Rd': 0, 'costanti': (1, 2), 'istruzioni': [
        ('ADD', dict(rd=10, a=1, b=2)), ('SEND', dict(core=BASE, rd=0, a=1)), ('SEND', dict(core=BASE, rd=257, a=2)), ('NOP', dict(n=30)),
        ('ADDC', dict(rd=11, a=1, b=2, c=10)), ('XRCV', dict(rd=12, posto=0)), ('OR', dict(rd=13, a=1, b=2))]},
        1: {'Rd': 0, 'costanti': (1,), 'istruzioni': [('NOP', dict(n=60)), ('OR', dict(rd=20, a=1800, b=1801))]}}
    posti = [[('NOP', dict(n=21)), ('SUB', dict(rd=P(0, 0), a=0, b=257)), ('NOP', dict(n=3)), ('SEND', dict(core=1, rd=1800, a=P(0, 0)))],
             [('NOP', dict(n=25)), ('SUBB', dict(rd=P(1, 0), a=0, b=257, c=P(0, 0))), ('NOP', dict(n=3)), ('SEND', dict(core=1, rd=1801, a=P(1, 0)))],
             [('NOP', dict(n=29)), ('GETC', dict(rd=P(2, 0), a=P(1, 0))), ('NOP', dict(n=3)), ('XSEND', dict(slot=40000, a=P(2, 0)))]]
    return misure(100), {'costanti': (P(7, 9),), 'posti': posti + [[]] * 5}, core


def giudica(m, corsia, core):
    """numero del controllo che lo rifiuta, 0 se passa"""
    try:
        K.controlla(TAB, m, corsia and {'costanti': corsia['costanti'], 'posti': [[w if isinstance(w, int) else K.codifica(TAB, w[0], **w[1]) for w in p]
                                                                       for p in corsia['posti']]}, core)
    except K.Errore as e:
        return e.num
    return 0


def p4():
    """legami di riporto spezzati nei due versi, diretti e attraverso un'altra istruzione"""
    casi = {}
    m, c, k = esempio()
    K.controlla(TAB, m, dict(c, posti=[[K.codifica(TAB, n, **v) for n, v in p] for p in c['posti']]), k)
    m, c, k = esempio()                                   # chi fa il riporto sta nel core 0, chi lo usa nella corsia: arriva con un SEND
    c['posti'][1][1][1]['c'] = 0
    casi['core -> corsia, diretto'] = giudica(m, c, k)
    m, c, k = esempio()                                   # al contrario
    k[1]['istruzioni'][1] = ('ADDC', dict(rd=20, a=1, b=1, c=1800))
    casi['corsia -> core, diretto'] = giudica(m, c, k)
    m, c, k = esempio()
    k[1]['istruzioni'] += [('NOP', dict(n=13)), ('SUBB', dict(rd=21, a=1, b=1, c=20))]
    casi['corsia -> core, attraverso una OR'] = giudica(m, c, k)
    m, c, k = esempio()
    c['posti'][3] = [('NOP', dict(n=21)), ('OR', dict(rd=2048 + 768, a=0, b=257))]
    c['posti'][1][1][1]['c'] = 2048 + 768
    casi['core -> corsia, attraverso una OR'] = giudica(m, c, k)
    m, c, k = esempio()
    k[0]['istruzioni'] += [('NOP', dict(n=14)), ('ADDC', dict(rd=14, a=1, b=2, c=12))]
    casi['attraverso una XRCV'] = giudica(m, c, k)
    assert set(casi.values()) == {10}, casi
    return f'catene intere accettate; legami spezzati rifiutati {len(casi)} su {len(casi)}, diretti e attraverso un\'altra istruzione'


def scatta(num, f):
    """1 se `f` si ferma con il controllo `num`"""
    try:
        f()
    except K.Errore as e:
        assert e.num == num, f'atteso K{num}, ha risposto {e}'
        return 1
    raise AssertionError(f'un guasto di K{num} non è stato visto')


def p5():
    """un guasto per ogni controllo: deve scattare proprio quel numero"""
    def g(num, f):
        m, c, k = copy.deepcopy(esempio())
        f(m, c, k)
        n = giudica(m, c, k)
        assert n == num, f'guasto di K{num}: ha risposto K{n}'
        prove[num] += 1
    prove, P = collections.Counter(), lambda s, i: 2048 + 256 * s + i
    g(1, lambda m, c, k: m.update(isa=4))
    g(1, lambda m, c, k: m.update(voli=2))
    g(1, lambda m, c, k: m.update(Rnd=32))
    g(1, lambda m, c, k: k[0].update(Rd=32))
    g(1, lambda m, c, k: c['posti'].pop())
    g(1, lambda m, c, k: m.update(NX=64, NY=32))
    for guasto in ({'Lf': 1}, {'Lf': 14}, {'Sc': 0}, {'Sc': 256}, {'Pc': 4097}):
        g(1, lambda m, c, k: m.update(guasto))
    g(1, lambda m, c, k: k.update({BASE: dict(k[1], istruzioni=[])}))
    g(1, lambda m, c, k: k.update({BASE + 1: dict(k[1], istruzioni=[])}))
    for w in (21 << 67, 22 << 67, 25 << 67, 0, K.codifica(TAB, 'SET', rd=P(4, 0), v=1) | 1, K.codifica(TAB, 'SET', rd=P(4, 0), v=1) | 2):
        g(2, lambda m, c, k: c['posti'].__setitem__(4, [w]))
    g(3, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=101))]))
    g(2, lambda m, c, k: c['posti'].__setitem__(4, [('SLICE', dict(rd=P(4, 0), a=P(7, 9), lo=8, w=9))]))
    for nome, v, falso in (('SHL', dict(rd=P(4, 0), a=P(7, 9), k=0), 16 << 31), ('SLICE', dict(rd=P(4, 0), a=P(7, 9), lo=0, w=1), 1 << 19)):
        g(2, lambda m, c, k: c['posti'].__setitem__(4, [K.codifica(TAB, nome, **v) ^ falso]))              # k = 16; w = 0
    g(3, lambda m, c, k: m.update(Pc=3))
    g(3, lambda m, c, k: k[1]['istruzioni'].append(('NOP', dict(n=101))))
    g(4, lambda m, c, k: c['posti'][0][1][1].update(rd=P(1, 5)))
    g(5, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=21)), ('GETC', dict(rd=P(4, 0), a=1))]))
    g(6, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=97)), ('SET', dict(rd=P(4, 0), v=1))]))
    g(6, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=92)), ('SEND', dict(core=0, rd=1900, a=P(7, 9)))]))
    g(7, lambda m, c, k: k[0]['istruzioni'][1][1].update(rd=2048))
    g(7, lambda m, c, k: c['posti'][0][3][1].update(rd=1791))
    g(7, lambda m, c, k: c['posti'][0][3][1].update(rd=2048))
    g(7, lambda m, c, k: c['posti'][0][3][1].update(core=2))
    m, _c, k = esempio()                                  # una FPGA senza corsia: nessuno può mandarle niente
    k[1]['istruzioni'] = []
    assert giudica(m, None, k) == 7
    k[0]['istruzioni'][1:3] = [('NOP', dict(n=2))]
    assert giudica(m, None, k) == 0
    m, c, k = esempio()                                   # tutto al limite: programmi lunghi VCPL, ultimo effetto a VCPL, parole = Pc
    m['Pc'] = 4
    c['posti'][4] = [('NOP', dict(n=95)), ('SET', dict(rd=P(4, 0), v=1)), ('NOP', dict(n=4))]
    c['posti'][5] = [('NOP', dict(n=91)), ('SEND', dict(core=1, rd=1792, a=P(7, 9)))]
    k[1]['istruzioni'].append(('NOP', dict(n=39)))
    assert giudica(m, c, k) == 0
    g(7, lambda m, c, k: c['posti'][0][3][1].update(core=BASE, rd=5))
    g(8, lambda m, c, k: k[1]['istruzioni'].__setitem__(slice(0, 1), [('NOP', dict(n=1)), ('SEND', dict(core=BASE, rd=7, a=1)), ('NOP', dict(n=58))]))
    g(8, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=25)), ('SEND', dict(core=1, rd=1802, a=P(7, 9)))]))
    # toro e corsia nello stesso ciclo sul core 1: 22 + 14 + 1 salto = 29 + 4 + 4 = 37
    g(8, lambda m, c, k: k[0]['istruzioni'].__setitem__(3, ('NOP', dict(n=19))) or k[0]['istruzioni'].insert(4, ('SEND', dict(core=1, rd=1900, a=1))))
    # lo stesso scontro con un salto in y: dal core NX al core 1 ce ne sono NX - 1 in y e 1 in x
    g(8, lambda m, c, k: k.update({NX: {'Rd': 0, 'costanti': (1,), 'istruzioni': [('NOP', dict(n=37 - L - NY)), ('SEND', dict(core=1, rd=1900, a=1))]}}))
    g(9, lambda m, c, k: c['posti'][1].__setitem__(0, ('NOP', dict(n=24))))                    # legge un ciclo prima
    g(9, lambda m, c, k: c['posti'].__setitem__(5, [('SET', dict(rd=P(5, 0), v=1)), ('NOP', dict(n=2)), ('SET', dict(rd=P(5, 0), v=2))]))
    g(9, lambda m, c, k: c['posti'][0].__setitem__(2, ('SET', dict(rd=P(0, 0), v=1))))         # riscrive mentre un altro legge
    g(10, lambda m, c, k: c['posti'][2][1][1].update(a=P(7, 9)))
    g(10, lambda m, c, k: k[0]['istruzioni'].__setitem__(slice(3, 5), [                          # il 10 era di una ADD, ma l'ultima è una OR
        ('NOP', dict(n=11)), ('OR', dict(rd=10, a=1, b=2)), ('NOP', dict(n=18)), ('ADDC', dict(rd=11, a=1, b=2, c=10))]))
    for nome, (_c, campi, _o) in TAB.items():             # ogni istruzione che scrive un registro, poi una GETC che ne legge il riporto
        if 'rd' in campi and nome not in ('SEND', 'ADDC', 'SUBB'):
            v = {f: P(4, 0) if f == 'rd' else P(7, 9) if f in K.REGISTRI else K.INTERVALLI[f][0] for f in campi}
            posto = [('NOP', dict(n=40)), (nome, v), ('NOP', dict(n=3)), ('GETC', dict(rd=P(4, 1), a=P(4, 0)))]
            if nome in ('ADD', 'SUB'):
                m, c, k = esempio()
                c['posti'][4] = posto
                assert giudica(m, c, k) == 0, nome
            elif nome != 'GETC':                          # la GETC in mezzo legge già lei un riporto che non c'è: provata sotto
                g(10, lambda m, c, k: c['posti'].__setitem__(4, posto))
    g(10, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=40)), ('GETC', dict(rd=P(4, 0), a=P(1, 0))), ('NOP', dict(n=3)),
                                                     ('GETC', dict(rd=P(4, 1), a=P(4, 0)))]))
    g(11, lambda m, c, k: c.update(costanti=(P(0, 0),)))
    g(11, lambda m, c, k: k[0].update(costanti=(1, 2, 13)))
    g(12, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=33)), ('XSEND', dict(slot=1, a=P(7, 9)))]))
    g(12, lambda m, c, k: c['posti'].__setitem__(4, [('NOP', dict(n=40)), ('XSEND', dict(slot=40000, a=P(7, 9)))]))
    g(12, lambda m, c, k: k[1]['istruzioni'].append(('XSEND', dict(slot=40000, a=1))))
    m, c, _k = esempio()                                  # le misure del circuito costruito
    K.controlla_circuito(m, 4 | 4 << 8 | 4096 << 16)
    for reg in (0, 5 | 4 << 8 | 4096 << 16, 4 | 5 << 8 | 4096 << 16, 4 | 4 << 8 | 2048 << 16):
        prove[1] += scatta(1, lambda: K.controlla_circuito(m, reg))
    una = {'fpga': 0, 'init': [[P(7, 9), 5], [3, 1]], 'tabella': [0] * 32, 'posti': [[1 << 71, 7], [], [9], [], [], [], [], [3, 4]]}
    due = [una, dict(una, fpga=2)]
    voci, dati, imp = K.scrivi_corsie(due)
    assert K.leggi_corsie(voci, dati, imp, 3) == due and len(dati) == 160

    def file(f, dati=dati, imp=None, fpga=3):
        v = copy.deepcopy(voci)
        f(v)
        prove[13] += scatta(13, lambda: K.leggi_corsie(v, dati, imp or hashlib.sha256(dati).hexdigest(), fpga))
    file(lambda v: None, dati=b'\1' + dati[1:], imp=imp)   # impronta
    file(lambda v: None, dati=dati[:-1])                  # l'ultima parola tagliata
    file(lambda v: None, dati=dati + bytes(16))            # una parola di nessuno
    file(lambda v: None, dati=dati[:9] + b'\1' + dati[10:])  # bit 72
    file(lambda v: None, fpga=2)
    file(lambda v: v[1].update(fpga=0))
    file(lambda v: v[0]['init'].append([3, 2]))
    file(lambda v: v[0]['init'].append([4096, 2]))
    file(lambda v: v[0]['init'].append([4, 65536]))
    file(lambda v: v[0]['init'].append([4, -1]))
    file(lambda v: v[0]['init'].append([4, 1.5]))
    file(lambda v: v[0]['tabella'].__setitem__(0, -1))
    file(lambda v: v[0]['tabella'].pop())
    file(lambda v: v[0]['tabella'].__setitem__(0, 65536))
    file(lambda v: v[1]['posti'].pop(6))                   # sette posti, senza buchi
    file(lambda v: v[0]['posti'].__setitem__(slice(1, 3), [[2, -1], [1, 2]]))
    file(lambda v: v[0]['posti'].__setitem__(1, [0, 0]))
    file(lambda v: v[1]['posti'].__setitem__(7, [8, 3]))
    with open(os.path.join(QUI, '..', 'CORSIA-v4.md')) as f:
        scritti = {int(x) for x in re.findall(r'^\| K(\d+) \|', f.read(), re.M)}
    assert scritti == set(prove), f'controlli nel contratto {sorted(scritti)}, provati {sorted(prove)}'
    return f'{sum(prove.values())} guasti su {len(prove)} controlli, ognuno preso dal suo; il contratto elenca gli stessi numeri'


# Una regola tolta o sbagliata in corsia_isa.py: (testo, testo guasto). P4 o P5 devono accorgersene.
CAMBI = (
    ("m['isa'] == 5 and ", ''), ("m['voli'] == 1 and ", ''), ("m['Rnd'] == 0 and ", ''), ("and all(x['Rd'] == 0 for x in core.values())", ''),
    ('base <= 2047 and ', ''), ('2 <= Lf < L', 'Lf < L'), ('2 <= Lf < L', '2 <= Lf'), ('1 <= Sc <= 255', 'Sc <= 255'), ('1 <= Sc <= 255', '1 <= Sc'), ("m['Pc'] <= 4096 and ", ''), ("len(corsia['posti']) == POSTI and ", ''), ('0 <= c < base for', 'True for'), ('0 <= c < base for', '0 <= c <= base for'),
    ("== (m['Lf'], m['Sc'], m['Pc'])", "== (reg21 & 0xFF, m['Sc'], m['Pc'])"), ("== (m['Lf'], m['Sc'], m['Pc'])", "== (m['Lf'], reg21 >> 8 & 0xFF, m['Pc'])"),
    ("== (m['Lf'], m['Sc'], m['Pc'])", "== (m['Lf'], m['Sc'], reg21 >> 16)"), ("'k': (0, 15)", "'k': (0, 4095)"), ("'w': (1, 16)", "'w': (0, 16)"),
    ("v['lo'] + v['w'] <= 16", 'True'), ('codifica(tab, nome, **v) == parola', 'True'),
    ("'u': (0, 0)", "'u': (0, 1)"),
    ("len(parole) <= m['Pc']", 'True'), ("len(parole) <= m['Pc']", "len(parole) < m['Pc']"), ("durata <= vcpl, 3, f'posto", "True, 3, f'posto"), ("durata <= vcpl, 3, f'core", "True, 3, f'core"),
    ("durata <= vcpl, 3, f'posto", "durata < vcpl, 3, f'posto"), ("durata <= vcpl, 3, f'core", "durata < vcpl, 3, f'core"), ('visibile <= vcpl', 'visibile < vcpl'),
    ('nome in SENZA_RD or v', 'True or v'), ('visto == v[f]', 'True'), ('visibile <= vcpl', 'True'), ('visibile = arriva + 1', 'visibile = arriva - 4'),
    ('ha_corsia and chi', 'chi'), ('chi != base and v', 'v'), ("<= v['rd'] < m['R'], 7", "<= v['rd'], 7"), ("+ (b // m['NX'] - a // m['NX']) % m['NY']", ''), ("and v['rd'] < PORTE * BANCO, 7", ', 7'), ("dest in core and m['R'] - m['Rn'] <=", "m['R'] - m['Rn'] <="),
    ("m['R'] - m['Rn'] <= v['rd'] <", "v['rd'] <"),
    ('porta not in arrivi', 'True'), ('arrivi.add(porta)', 'arrivi.add(porta if not veloce or dest == base else 0)'), ('else salti(chi, dest)', 'else 0'),
    ('una(c, t, nome, v, L)', 'una(c, t, nome, v, Lf)'), ('// BANCO if dest == base else 0', "if dest == base else 0"),
    ('all(b[0] >= a[1] for', 'all(True for'), ('b[0] >= a[1]', 'b[0] >= a[1] - 1'), ('prima[-1][1] <= t', 'True'), ('prima[-1][1] <= t', 'prima[-1][1] <= t + 1'),
    ('prima[-1][2] in SOMME', 'True'), ("'SUB', 'SUBB')", "'SUB', 'SUBB', 'GETC', 'MUX')"), ("'SUB', 'SUBB')", "'SUB', 'SUBB', 'OR')"), ('prima and prima[-1][2] in SOMME', 'any(w[2] in SOMME for w in prima)'),
    ("r not in (corsia['costanti'] if chi == base else core[chi]['costanti'])", "chi != base or r not in corsia['costanti']"),
    ("r not in (corsia['costanti'] if chi == base else core[chi]['costanti'])", "chi == base or r not in core[chi]['costanti']"),
    ("v['slot'] not in caselle", 'True'), ('t not in xsend', 'True'),
    ('.hexdigest() == impronta', ''), ('len(dati) % 16 == 0', 'True'), ('all(w < 1 << BIT for w in parole)', 'True'), ("0 <= c['fpga'] < fpga", 'True'),
    ("len({c['fpga'] for c in voci}) == len(voci)", 'True'), ('len(set(reg)) == len(reg)', 'True'), ('0 <= r < RC and ', ''), ('and 0 <= v <= 0xFFFF for r', 'for r'), ('0 <= v <= 0xFFFF for r', 'v <= 0xFFFF for r'), ('type(x) is int', 'True'), ('all(0 <= x <= 0xFFFF', 'all(x <= 0xFFFF'),
    ("len(c['tabella']) == 32 and ", ''), ("and all(0 <= x <= 0xFFFF for x in c['tabella'])", ''), ("len(c['posti']) == POSTI, 13", 'True, 13'),
    ('inizio == pos and', ''), ('and n >= 0', ''), ('pos == len(parole)', 'True'))


def p6():
    """le prove vedono ogni regola tolta: 1 cambio alla volta in una copia in memoria dei controlli"""
    global K
    vero = K
    with open(vero.__file__) as f:
        testo = f.read()
    sfuggiti = []
    try:
        for a, b in CAMBI:
            assert testo.count(a) == 1, f'cambio da aggiornare: {a}'
            K = types.ModuleType('guasto')
            K.__file__ = vero.__file__
            exec(testo.replace(a, b), K.__dict__)
            try:
                p4(), p5()
                sfuggiti.append((a, b))
            except Exception:                             # una prova si è fermata: il cambio è stato visto
                pass
    finally:
        K = vero
    assert not sfuggiti, f'{len(sfuggiti)} cambi non visti: {sfuggiti}'
    return f'{len(CAMBI)} regole tolte o sbagliate una alla volta nei controlli, tutte viste da P4 o P5'


if __name__ == '__main__':
    male = 0
    for nome in sys.argv[1:] or ['P1', 'P2', 'P3', 'P4', 'P5', 'P6']:
        try:
            print(f'{nome} passa: {globals()[nome.lower()]()}', flush=True)
        except AssertionError as e:
            male = 1
            print(f'{nome} NON PASSA: {str(e)[:600]}', flush=True)
    sys.exit(male)
