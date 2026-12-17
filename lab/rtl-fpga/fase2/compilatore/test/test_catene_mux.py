"""Prova di `catene_mux.py` (CATENE-MUX.md §3 prova 1): il FNX-IR trasformato, nell'interprete della fase 1, dà le
stesse uscite e lo stesso stato dell'originale a ogni ciclo. Circuiti a caso con catene di priorità: condizioni
qualunque (più condizioni vere insieme, così l'ordine delle foglie conta), catene lunghe 1-300, mux intermedi letti
anche fuori (da un'operazione, dal next di un registro, da un'uscita, da una scrittura), casi `mux(c, m, m)` e `mux(m, d, m)`,
larghezze diverse lungo la catena, catene annidate nei dati e nella fine `r`. In più: profondità del solo albero
al più ceil(log2 n) + 1 (vincolo del piano 2·log2(n) + 3) per n = 1..300; nessuna catena -> lo stesso oggetto;
stesso ingresso -> stesso testo (deterministico); il numero di catene trovate in circuiti costruiti apposta.

Uso (da compilatore/): python3 test/test_catene_mux.py [N] [--fnx FILE --cicli C]. Esce con 1 se qualcosa non torna.
"""
import argparse
import math
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, os.path.join(QUI, '..', '..', '..', 'fase1', 'fnxir'))
import catene_mux  # noqa: E402
import fnx  # noqa: E402
from interprete import Interprete  # noqa: E402

MOD = catene_mux           # test_guasti_fpga.py lo sostituisce con una copia guasta


def circuito(rnd, n_min):
    """circuito con 1-4 catene; dà (f, mux attesi in catene trasformate: almeno quelli delle catene senza rotture
    lunghe almeno n_min; una catena che finisce nella `r` di un'altra si unisce a lei e conta lo stesso)."""
    f = fnx.Fnx()
    f.nome, f.clock = 'c', 'clk'
    ingressi = [f.ingresso(f'i{j}', rnd.choice([1, 2, 4, 8])) for j in range(rnd.randint(1, 3))]
    registri = [f.registro(f'r{j}', rnd.choice([1, 3, 4, 8, 16]), rnd.choice([0, 1, 5])) for j in range(rnd.randint(2, 5))]
    mem = f.memoria('m', 8, 4, 'm')
    valori = ingressi + registri

    def adatta(x, w):
        wx = f.larghezze[x]
        if wx == w:
            return x
        if wx > w:
            return f.op('extract', w, [x], [rnd.randint(0, wx - w)])
        return f.op('concat', w, [f.op('const', w - wx, [], [0]), x])

    def bit():
        a = rnd.choice(valori)
        k = rnd.random()
        if k < 0.4:
            return adatta(a, 1)                                  # un bit qualunque: spesso più condizioni vere
        if k < 0.7:
            return f.op('eq', 1, [a, f.op('const', f.larghezze[a], [], [rnd.randint(0, 3)])])
        b = rnd.choice(valori)
        return f.op('ult', 1, [a, adatta(b, f.larghezze[a])])

    attese = 0
    usi_fuori = []
    for _c in range(rnd.randint(1, 4)):
        n = rnd.choice([1, 2, 5, 7, 8, 9, 16, 31, 64, 100, rnd.randint(1, 300)])
        w = rnd.choice([1, 4, 8, 16])
        r = adatta(rnd.choice(valori), w)
        cat = [r]
        rotture = 0
        for j in range(n):
            d = adatta(rnd.choice(valori), w)
            sotto = cat[-1]
            k = rnd.random()
            if j > 0 and k < 0.03:
                m = f.op('mux', w, [bit(), sotto, sotto])               # mux(c, m, m): due letture, chiude
                rotture += 1
            elif j > 0 and k < 0.05 and w == 1:
                m = f.op('mux', w, [sotto, d, sotto])                  # mux(m, d, m): due letture, chiude
                rotture += 1
            elif j > 0 and k < 0.07:
                m = f.op('mux', w, [bit(), d, sotto])
                usi_fuori.append(sotto)                               # intermedio letto anche fuori: chiude
                rotture += 1
            elif j > 0 and k < 0.09:
                lw = rnd.choice([x for x in (1, 4, 8, 16) if x != w])  # larghezza diversa: chiude
                sotto2 = adatta(sotto, lw)
                w = lw
                d = adatta(rnd.choice(valori), w)
                m = f.op('mux', w, [bit(), d, sotto2])
                rotture += 1
            else:
                m = f.op('mux', w, [bit(), d, sotto])
            cat.append(m)
        valori.append(cat[-1])
        if rotture == 0 and n >= n_min:
            attese += n
    for x in usi_fuori:
        k = rnd.random()
        if k < 0.3:
            valori.append(f.op('xor', f.larghezze[x], [x, x]))
        elif k < 0.5:
            rx = f.registro(f'x{len(f.regs)}', f.larghezze[x], 0)     # letto dal next di un registro
            f.prossimo(rx, x)
            valori.append(rx)
        elif k < 0.7:
            f.uscita(f'u{len(f.uscite)}', x)
        else:
            f.scrivi(mem, adatta(rnd.choice(valori), 1), adatta(rnd.choice(valori), 2), adatta(x, 8))
    valori.append(f.op('memr', 8, [mem, adatta(rnd.choice(valori), 2)]))
    for r in registri:
        f.prossimo(r, adatta(rnd.choice(valori[-6:] + valori), f.larghezze[r]))
    for j in range(rnd.randint(1, 3)):
        f.uscita(f'o{j}', rnd.choice(valori[-5:]))
    return fnx.leggi_testo(f.testo()), attese


def confronta(f, g, cicli, rnd):
    a, b = Interprete(f), Interprete(g)
    for k in range(cicli):
        ing = {n: rnd.randint(0, (1 << w) - 1) for _i, n, w in f.ingressi}
        a.imposta(ing)
        b.imposta(ing)
        if a.valuta() != b.valuta():
            return f'uscite diverse al ciclo {k}'
        a.fronte()
        b.fronte()
        if a.stato() != b.stato():
            return f'stato diverso dopo il ciclo {k}'
    return None


def profondita(f):
    liv = {}
    for i, (_op, _w, args, _x) in f.nodi.items():
        liv[i] = 1 + max((liv.get(a, 0) for a in args), default=0)
    return max(liv.values(), default=0)


def solo_catena(n, rnd):
    """una catena di n mux con condizioni, dati e r ingressi: la profondità è quella dell'albero."""
    f = fnx.Fnx()
    f.nome, f.clock = 'c', 'clk'
    m = f.ingresso('r', 4)
    for j in range(n):
        m = f.op('mux', 4, [f.ingresso(f'c{j}', 1), f.ingresso(f'd{j}', 4), m])
    f.uscita('o', m)
    return fnx.leggi_testo(f.testo())


def prove_fisse():
    errori = []
    rnd = random.Random(7)
    for n in range(1, 301):
        f = solo_catena(n, rnd)
        g, info = MOD.catene_mux(f, n_min=1)
        p = profondita(g)
        tetto = math.ceil(math.log2(n)) + 1 if n > 1 else 1
        if p > tetto or p > 2 * math.log2(n) + 3:
            errori.append(f'catena da {n}: profondità {p} > {tetto}')
        if info['catene'] != 1 or info['piu_lunga'] != n:
            errori.append(f'catena da {n}: trovate {info}')
        if n in (1, 2, 3, 8, 9, 100, 259, 300):
            e = confronta(f, g, 200, random.Random(n))
            if e:
                errori.append(f'catena da {n}: {e}')
    f = solo_catena(7, rnd)
    g, _i = MOD.catene_mux(f)                              # 7 < N_MIN: stesso oggetto
    if g is not f:
        errori.append('nessuna catena da N_MIN: non restituisce lo stesso oggetto')
    f = solo_catena(259, rnd)
    t1 = MOD.catene_mux(f)[0].testo()
    t2 = MOD.catene_mux(fnx.leggi_testo(f.testo()))[0].testo()
    if t1 != t2:
        errori.append('non deterministica: due testi diversi dallo stesso ingresso')
    return errori


def casuali(n, cicli=40, seme=0):
    diversi, trasformate, mux, conte = [], 0, 0, []
    for s in range(seme, seme + n):
        rnd = random.Random(s)
        n_min = rnd.choice([1, 2, 8])
        f, attese = circuito(rnd, n_min)
        g, info = MOD.catene_mux(f, n_min=n_min)
        trasformate += info['catene']
        mux += info['mux']
        if info['mux'] < attese:
            conte.append((s, attese, info['catene']))
        e = confronta(f, g, cicli, random.Random(1000 + s))
        if e:
            diversi.append((s, e))
    return diversi, trasformate, mux, conte


def main(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument('n', nargs='?', type=int, default=600)
    p.add_argument('--seme', type=int, default=0)
    p.add_argument('--fnx')
    p.add_argument('--cicli', type=int, default=2000)
    a = p.parse_args(argv)
    esito = 0
    if a.n:
        err = prove_fisse()
        print(f'test_catene_mux: prove fisse (catene da 1 a 300, stesso oggetto, deterministica): '
              f'{"OK" if not err else err[:3]}')
        diversi, tr, mux, conte = casuali(a.n, seme=a.seme)
        print(f'test_catene_mux: {a.n} circuiti a caso, {tr} catene trasformate ({mux} mux); diversi '
              f'dall\'originale: {len(diversi)} {diversi[:3]}; mux trasformati meno degli attesi: {conte[:3]}')
        if err or diversi or conte:
            esito = 1
    if a.fnx:
        f = fnx.leggi_testo(open(a.fnx).read())
        g, info = MOD.catene_mux(f)
        e = confronta(f, g, a.cicli, random.Random(1))
        print(f'test_catene_mux: {a.fnx}: {info}, profondità {profondita(f)} -> {profondita(g)}, {a.cicli} cicli: '
              f'{e or "uguale"}')
        if e:
            esito = 1
    return esito


if __name__ == '__main__':
    sys.exit(main())
