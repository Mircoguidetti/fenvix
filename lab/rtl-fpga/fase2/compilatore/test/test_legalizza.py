"""Prove della legalizzazione (LEGALIZZAZIONE.md §3): FNX-IR legalizzato, messo in fila in un core, eseguito nel
modello di riferimento e confrontato a ogni ciclo con l'interprete della fase 1 (uscite, registri e memorie).

Uso: python3 test/test_legalizza.py   (dalla cartella compilatore/).
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'motore'))
sys.path.insert(0, os.path.join(QUI, '..', '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
import in_fila  # noqa: E402
import interprete  # noqa: E402
import isa as ISA  # noqa: E402
import legalizza  # noqa: E402
import modello_rif  # noqa: E402

LEG = legalizza            # test_guasti_legalizza.py lo sostituisce con una legalizzazione guasta
TAB = ISA.leggi_tabella()
LARGHEZZE = [1, 2, 7, 15, 16, 17, 31, 32, 33, 48, 63, 64, 65, 100, 128, 200]
rnd = random.Random(7)


def bordi(w):
    m = (1 << w) - 1
    return sorted({0, 1 & m, m, 1 << (w - 1), (1 << (w - 1)) - 1, ((1 << (w - 1)) + 1) & m})


def valore(w):
    return rnd.choice(bordi(w)) if rnd.random() < 0.4 else rnd.getrandbits(w)


def nuovo():
    f = fnx.Fnx()
    f.nome, f.clock = 'prova', 'clk'
    return f


def confronta(f, cicli=24, ingressi=None, L=3, guasto=None):
    """esegue f nell'interprete e, legalizzato, nel modello; si ferma alla prima differenza."""
    W = LEG.legalizza(f)
    doc, istr = in_fila.in_fila(W, L=L, tab=TAB, guasto=guasto)
    m = modello_rif.Macchina(modello_rif.Programma(doc, istr, TAB))
    rif = interprete.Interprete(f)
    for k in range(cicli):
        val = ingressi(k) if ingressi else {n: valore(w) for _i, n, w in f.ingressi}
        rif.imposta(val)
        atteso = rif.valuta()
        rif.fronte()
        if val:
            m.scrivi_ingressi(val)
        s = m.vcycle()
        assert s['uscite'] == atteso, f'ciclo {k}, ingressi {val}: uscite {s["uscite"]} invece di {atteso}'
        for n, v in rif.stato().items():
            got = s['registri'].get(n, s['memorie'].get(n))
            assert got == v, f'ciclo {k}: {n} = {got} invece di {v}'
    return W


def binaria(nome, w, wb=None):
    f = nuovo()
    a = f.ingresso('a', w)
    b = f.ingresso('b', wb or w)
    f.uscita('y', f.op(nome, 1 if nome in CONFRONTI else w, [a, b]))
    return f


CONFRONTI = ['eq', 'ne', 'ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge']


def prova_operazioni_a_due():
    for nome in ['and', 'or', 'xor', 'add', 'sub', 'mul'] + CONFRONTI:
        for w in LARGHEZZE:
            confronta(binaria(nome, w))
    # argomenti uguali (a op a): le piegature di L13 devono restare esatte
    for nome in ['and', 'or', 'xor', 'sub', 'eq', 'ult', 'sge']:
        for w in (1, 16, 33):
            f = nuovo()
            a = f.ingresso('a', w)
            f.uscita('y', f.op(nome, 1 if nome in CONFRONTI else w, [a, a]))
            confronta(f, cicli=8)


def prova_spostamenti():
    for nome in ('shl', 'shru', 'shrs'):
        for w in LARGHEZZE:
            for ws in sorted({max(1, (w - 1).bit_length()), 3, 8, 20, 40}):
                f = binaria(nome, w, ws)

                def ing(k, w=w, ws=ws):
                    s = rnd.choice([0, 1, w - 1, w, w + 1, (1 << ws) - 1, rnd.getrandbits(ws),
                                    rnd.randrange(0, min(w + 2, 1 << ws))]) & ((1 << ws) - 1)
                    return {'a': valore(w), 'b': s}
                confronta(f, cicli=16, ingressi=ing)


def prova_scelta_e_pezzi():
    for w in LARGHEZZE:
        f = nuovo()
        c, a, b = f.ingresso('c', 1), f.ingresso('a', w), f.ingresso('b', w)
        f.uscita('y', f.op('mux', w, [c, a, b]))
        confronta(f, cicli=12)
        # estrazioni di ogni posizione e larghezza (a campione)
        f = nuovo()
        x = f.ingresso('x', w)
        for lo in sorted(x for x in {0, 1, w // 3, w // 2, w - 1} | ({15, 16, 17} if w > 17 else set()) if x < w):
            for we in sorted({1, w - lo, min(16, w - lo), max(1, (w - lo) // 2)} - {0}):
                f.uscita(f'e{lo}_{we}', f.op('extract', we, [x], [lo]))
        confronta(f, cicli=12)
        # ripetizioni
        f = nuovo()
        x = f.ingresso('x', w)
        for volte in (1, 2, 3, 5):
            f.uscita(f'r{volte}', f.op('repl', w * volte, [x]))
        confronta(f, cicli=12)
    # concatenazioni di larghezze diverse
    for ws in ([1, 1], [7, 9], [16, 16], [3, 30, 5], [17, 1, 40, 16], [64, 65], [1] * 20, [200, 3]):
        f = nuovo()
        xs = [f.ingresso(f'x{i}', w) for i, w in enumerate(ws)]
        f.uscita('y', f.op('concat', sum(ws), xs))
        confronta(f, cicli=12)


def prova_costanti():
    # costanti, anche più larghe della larghezza (v mod 2^w), e operazioni piegate con ops.py
    for w in LARGHEZZE:
        f = nuovo()
        a = f.ingresso('a', w)
        k1 = f.op('const', w, [], [rnd.getrandbits(w + 20)])
        k2 = f.op('const', w, [], [(1 << w) - 1])
        f.uscita('k', k1)
        f.uscita('p', f.op('add', w, [k1, k2]))                 # piegata
        f.uscita('q', f.op('and', w, [a, k2]))                  # a & 1...1 = a
        f.uscita('r', f.op('xor', w, [a, k2]))                  # NOT a: maschera sulla parola alta
        f.uscita('s', f.op('mul', w, [a, k1]))
        f.uscita('t', f.op('shl', w, [a, f.op('const', 5, [], [3])]))
        f.uscita('u', f.op('eq', 1, [a, k1]))
        f.uscita('v', f.op('and', w, [k2, a]))                 # costante per prima (piegature di L13)
        f.uscita('o1', f.op('or', w, [k2, a]))
        f.uscita('o2', f.op('or', w, [a, k2]))
        confronta(f, cicli=10)
    # L11-bis: memorie al confine della memoria locale (32.768 parole)
    for w, P, ok in ((16, 32768, True), (16, 32769, False), (17, 16385, False), (200, 2520, True), (200, 2521, False)):
        f = nuovo()
        m = f.memoria('m', w, P, 'm')
        f.uscita('q', f.op('memr', w, [m, f.ingresso('a', 16)]))
        try:
            LEG.legalizza(f)
        except LEG.ErroreLegalizza as e:
            assert not ok and 'più di 32.768' in str(e), (w, P, e)
        else:
            assert ok, f'memoria {P} × {w} bit accettata'
    f = binaria('divu', 8)
    try:
        LEG.legalizza(f)
    except LEG.ErroreLegalizza as e:
        assert 'non supportati' in str(e)
    else:
        raise AssertionError('divisione accettata')


def prova_registri():
    # catena r1 <- r0 <- a, scambio A <-> B, uscite uguali a registri, next uguale a sé stesso, contatore largo
    for w in (1, 16, 17, 40):
        f = nuovo()
        a = f.ingresso('a', w)
        r0 = f.registro('r0', w, 3 & ((1 << w) - 1))
        r1 = f.registro('r1', w, 0)
        ra = f.registro('A', w, 1)
        rb = f.registro('B', w, 0)
        rs = f.registro('S', w, (1 << w) - 1)
        c = f.registro('C', w, 0)
        f.prossimo(r0, a)
        f.prossimo(r1, r0)
        f.prossimo(ra, rb)
        f.prossimo(rb, ra)
        f.prossimo(rs, rs)
        f.prossimo(c, f.op('add', w, [c, f.op('const', w, [], [1])]))
        for n, r in (('o0', r0), ('o1', r1), ('oa', ra), ('ob', rb), ('os', rs), ('oc', c)):
            f.uscita(n, r)
        confronta(f, cicli=10)


def memoria(w, P, wA, porte_w=2, porte_r=2):
    f = nuovo()
    m = f.memoria('m', w, P, 'm')
    letture = []
    for k in range(porte_r):
        A = f.ingresso(f'ra{k}', wA)
        letture.append(f.op('memr', w, [m, A]))
    for k in range(porte_w):
        en = f.ingresso(f'we{k}', 1)
        A = f.ingresso(f'wa{k}', wA)
        D = f.ingresso(f'wd{k}', w)
        f.scrivi(m, en, A, D)
    for k, x in enumerate(letture):
        f.uscita(f'q{k}', x)
    return f


def prova_memorie():
    for w, P, wA in ((1, 4, 2), (16, 8, 3), (16, 8, 5), (17, 5, 3), (40, 6, 16), (64, 16, 4), (8, 3, 20),
                     (33, 4, 15), (128, 2, 1), (16, 0x40, 16), (16, 7, 3), (1, 1, 1)):
        f = memoria(w, P, wA)

        def ing(k, w=w, P=P, wA=wA):
            v = {}
            for j in range(2):
                v[f'ra{j}'] = rnd.choice([rnd.randrange(P), rnd.getrandbits(wA), P % (1 << wA)])
                v[f'we{j}'] = rnd.getrandbits(1)
                # stesso indirizzo nelle due porte spesso (vince l'ultima), e indirizzi fuori misura
                v[f'wa{j}'] = rnd.choice([rnd.randrange(P), 1 % P, rnd.getrandbits(wA)]) & ((1 << wA) - 1)
                v[f'wd{j}'] = valore(w)
            if k % 3 == 0:
                v['wa1'] = v['wa0']
            return v
        confronta(f, cicli=30, ingressi=ing)
    # A × n che ricade su un indirizzo valido: 0x4000 × 4 = 0 (mod 2^16), con una scrittura fuori misura
    f = memoria(64, 4, 16, porte_w=1, porte_r=1)
    seq = [{'ra0': 0, 'we0': 1, 'wa0': 0, 'wd0': 5}, {'ra0': 0, 'we0': 1, 'wa0': 0x4000, 'wd0': 9},
           {'ra0': 0, 'we0': 0, 'wa0': 0, 'wd0': 0}, {'ra0': 0x4000, 'we0': 0, 'wa0': 0, 'wd0': 0}]
    confronta(f, cicli=4, ingressi=lambda k: seq[k])


def prova_next_dopo_le_letture():
    # l'ordinatore che scrive i next appena può (guasto) deve essere preso
    f = nuovo()
    a = f.ingresso('a', 16)
    r = f.registro('r', 16, 7)
    f.prossimo(r, f.op('add', 16, [r, a]))
    f.uscita('y', f.op('xor', 16, [r, a]))
    confronta(f, cicli=6)
    try:
        confronta(f, cicli=6, guasto='next prima della lettura')
    except (AssertionError, modello_rif.ErroreModello):
        pass
    else:
        raise AssertionError('next scritto prima della lettura non preso')


if __name__ == '__main__':
    n = 0
    for nome, fn in list(globals().items()):
        if nome.startswith('prova_'):
            fn()
            n += 1
    print(f'test_legalizza: {n} prove passate')
