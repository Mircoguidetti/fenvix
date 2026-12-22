"""Il modello C++ v4 (V = 1) contro il modello Python dell'ISA (`isa-v4/modello_v4.py`), su programmi a caso di
`isa-v4/genera_v4.py` e di `denso4.py`: a ogni fermata stesso j, stessa parola, stesse uscite, e lo stato intero uguale (tutti i registri
{C, V}, le memorie, i posti di cassetta di S(j)). In mezzo depositi, fotografie e ripristini, corse ferme, a flusso e reattive.

Uso: python3 prove_modello.py [semi]
"""
import collections
import multiprocessing
import os
import random
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, 'modello'), os.path.join(QUI, 'banco')]
import carica4  # noqa: E402
import denso4  # noqa: E402
import genera_v4 as G  # noqa: E402
import motore4  # noqa: E402
from carica4 import MV  # noqa: E402


def programma(s, **par):
    """programma a caso con V = 1 che questo core regge, o None."""
    r = random.Random(s * 7 + 1)
    par = dict(dict(L=r.randint(3, 9)), **par)
    try:
        doc, istr = G.compila(G.Circuito(s), s, voli=1, **par)
        return carica4.Caricatore(doc, istr)
    except (G.NonSta, carica4.NonAdatto):
        return None


def stato(m):
    """tutto lo stato fisico che conta a motore fermo (con V = 1 anche i temporanei sono uguali: niente si butta)."""
    p, j = m.p, m.j
    return ([(g.f, c, list(g.V[c]), list(g.C[c]), list(g.M[c])) for g in m.fpga for c in g.nuclei],
            {(f, c, q): m.fpga[f].K[c][q][j & 1] for x in p.cassette.values() for _i, f, c, q in x}, j, m.parola)


def denso(s):
    r = random.Random(f'modello denso {s}')
    doc, istr, _ = denso4.genera(s, F=r.choice([1, 2, 3]), NX=r.choice([1, 2, 3]), NY=r.choice([1, 2]), L=r.choice([3, 4, 7]), fermata=r.random() < .8)
    return carica4.Caricatore(doc, istr)


def prova(s, fonte=programma):
    car = fonte(s)
    if car is None:
        return None
    p, r = car.p, random.Random(s)
    a = MV.Macchina(p, seme=s, ritardo=(1, 1 + s % 40), sfalsa=s % 30)
    b = motore4.Macchina(car)
    inp = lambda k: {n: random.Random(f'{s} {k} {n}').getrandbits(x['w']) for n, x in p.ingressi.items()}
    rea = lambda k, u: {n: (v + 3 * sum((u or {}).values())) & 0xFFFF for n, v in inp(k).items()}
    foto, fatti = None, 0
    for giro in range(5):
        modo = r.choice(['fermi', 'flusso', 'reattivo'] if p.reattivo else ['fermi', 'flusso'])
        N, mas = r.choice([1, 2, 5, 9]), r.choice([0, 0, 1, 0xFFFF]) if p.ferma else 0
        for m in (a, b):
            if modo == 'fermi':
                m.scrivi_ingressi_fermi(inp(giro))
        arg = dict(ingressi=inp) if modo == 'flusso' else dict(reattivo=rea) if modo == 'reattivo' else {}
        ua, ub = (m.corsa(N, maschera=mas, **arg) for m in (a, b))
        assert ua == ub, f'seme {s} giro {giro}: uscite {ua} {ub}'
        assert stato(a) == stato(b), f'seme {s} giro {giro} {modo}: stato diverso'
        fatti += len(ua)
        if giro == 1:
            foto = a.fotografia()
            assert foto == b.fotografia()
        if giro == 2:                                           # deposito uguale nei due
            n = r.choice(sorted(p.registri))
            dep = {n: r.getrandbits(p.registri[n]['w'])}
            mem = {(q, r.randrange(x['profondita'])): r.getrandbits(x['w']) for q, x in p.memorie.items()}
            for m in (a, b):
                m.deposita(dep, mem)
            assert stato(a) == stato(b), f'seme {s}: stato diverso dopo un deposito'
        if giro == 3:
            for m in (a, b):
                m.ripristina(foto)
            assert a.fotografia() == b.fotografia() == foto
    return fatti


def prova_densa(s):
    return prova(s, denso)


if __name__ == '__main__':
    n, t0, c = int(sys.argv[1]) if len(sys.argv) > 1 else 300, time.time(), collections.Counter()
    with multiprocessing.get_context('fork').Pool(4) as pool:
        for x in pool.imap(prova, range(n)):
            c['saltati' if x is None else 'programmi'] += 1
            c['vcycle'] += x or 0
        for x in pool.imap(prova_densa, range(0, n, 4)):
            c['densi'] += 1
            c['vcycle densi'] += x
    print(f'modello C++ uguale al Python: {c["programmi"]} programmi, {c["vcycle"]} Vcycle, {c["saltati"]} semi saltati '
          f'(Rn = 512 o schedule che non sta); {c["densi"]} programmi densi, {c["vcycle densi"]} Vcycle; {time.time() - t0:.0f} s')
