"""Prova delle letture anticipate (FRA-FPGA.md X1, prova 1): il FNX-IR trasformato da `anticipa.py`, nell'interprete
della fase 1, dà le stesse uscite, registri e memorie dell'originale a ogni ciclo, e ogni registro D vale la lettura
originale. Circuiti a caso con memorie (catene di letture, più scritture nell'ordine del testo, profondità anche
2^w e non potenze di 2, indirizzi fuori misura, larghezze diverse fra lettura e scrittura, letture con un ingresso
nell'indirizzo che non si anticipano, valori iniziali diversi da 0), i casi della fase 1 di `test_casi_fase1`
(se `--fase1`; servono CIRCT e Verilator nel PATH) e un FNX dato (es. Rocket piccolo).

Uso (da compilatore/): python3 test/test_anticipa.py [N] [--fase1] [--fnx FILE --cicli C]. Esce con 1 se c'è una differenza.
"""
import argparse
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, os.path.join(QUI, '..', '..', '..', 'fase1', 'fnxir'))
import anticipa  # noqa: E402
import fnx  # noqa: E402
from interprete import Interprete  # noqa: E402
from ops import OPS  # noqa: E402

MOD = anticipa             # test_guasti_fpga.py lo sostituisce con una copia guasta


def circuito(rnd):
    f = fnx.Fnx()
    f.nome, f.clock = 'c', 'clk'
    ingressi = [f.ingresso(f'i{j}', rnd.choice([1, 3, 4, 8])) for j in range(rnd.randint(1, 3))]
    registri = [f.registro(f'r{j}', rnd.choice([1, 2, 3, 4, 5, 8, 17]), rnd.choice([0, 0, 1, 2, 3, 5]))
                for j in range(rnd.randint(2, 6))]
    memorie = [f.memoria(f'm{j}', rnd.choice([1, 4, 8, 20]), rnd.choice([1, 2, 3, 4, 5, 7, 8, 16]), f'm{j}')
               for j in range(rnd.randint(1, 3))]
    valori = ingressi + registri
    con_ingressi = rnd.random() < 0.3              # a volte un indirizzo dipende da un ingresso: non si anticipa

    def prendi(senza_ingressi=False):
        scelta = [v for v in valori if not (senza_ingressi and v in ingressi)]
        return rnd.choice(scelta) if scelta else f.op('const', 3, [], [rnd.randint(0, 7)])

    def adatta(x, w):
        wx = f.larghezze[x]
        if wx == w:
            return x
        if wx > w:
            return f.op('extract', w, [x], [rnd.randint(0, wx - w)])
        return f.op('concat', w, [f.op('const', w - wx, [], [0]), x])

    for _ in range(rnd.randint(5, 25)):
        if rnd.random() < 0.25:
            m = rnd.choice(memorie)
            a = adatta(prendi(senza_ingressi=not con_ingressi), rnd.choice([1, 2, 3, 4, 5]))
            valori.append(f.op('memr', f.mems[m]['larghezza'], [m, a]))     # anche in catena: a può essere un dato
        else:
            op = rnd.choice(['add', 'xor', 'and', 'or', 'sub', 'mux', 'eq', 'ult', 'concat', 'extract'])
            a = prendi()
            w = f.larghezze[a]
            if op in ('add', 'xor', 'and', 'or', 'sub'):
                valori.append(f.op(op, w, [a, adatta(prendi(), w)]))
            elif op == 'mux':
                valori.append(f.op('mux', w, [adatta(prendi(), 1), a, adatta(prendi(), w)]))
            elif op in ('eq', 'ult'):
                valori.append(f.op(op, 1, [a, adatta(prendi(), w)]))
            elif op == 'concat':
                b = prendi()
                valori.append(f.op('concat', w + f.larghezze[b], [a, b]))
            elif w > 1:
                lo = rnd.randint(0, w - 1)
                valori.append(f.op('extract', rnd.randint(1, w - lo), [a], [lo]))
    for r in registri:
        f.prossimo(r, adatta(prendi(), f.larghezze[r]))
    for m in memorie:
        for _ in range(rnd.randint(0, 3)):           # indirizzi di scrittura di larghezza anche diversa dalle letture
            f.scrivi(m, adatta(prendi(), 1), adatta(prendi(), rnd.choice([1, 2, 3, 4, 5])),
                     adatta(prendi(), f.mems[m]['larghezza']))
    for j in range(rnd.randint(1, 3)):
        f.uscita(f'o{j}', prendi())
    return fnx.leggi_testo(f.testo())


def letture_originali(interp, f):
    """valore di ogni lettura `memr` di f al ciclo corrente dell'interprete (dopo `imposta`)."""
    v = dict(interp.I)
    v.update(interp.R)
    out = {}
    for i, (nome, w, args, interi) in f.nodi.items():
        if nome == 'memr':
            mem, ind = interp.M[args[0]], v[args[1]]
            v[i] = out[i] = mem[ind] if ind < len(mem) else 0
        else:
            v[i] = OPS[nome][2](w, [f.larghezze[x] for x in args], [v[x] for x in args], interi)
    return out


def confronta(f, cicli, rnd):
    """None se uguali, altrimenti il primo motivo."""
    g, nomi = MOD.anticipa(f)
    id_d = {d['nome']: i for i, d in g.regs.items()}
    a, b = Interprete(f), Interprete(g)
    for k in range(cicli):
        ing = {n: rnd.randint(0, (1 << w) - 1) for _i, n, w in f.ingressi}
        if f.ingressi and any(n == 'reset' for _i, n, _w in f.ingressi):
            ing['reset'] = 1 if k < 20 or cicli // 2 <= k < cicli // 2 + 20 else 0
        a.imposta(ing)
        b.imposta(ing)
        if a.valuta() != b.valuta():
            return f'uscite diverse al ciclo {k}'
        lett = letture_originali(a, f)
        for i, nome in nomi.items():
            if b.R[id_d[nome]] != lett[i]:
                return f'{nome} diverso dalla lettura originale al ciclo {k}'
        a.fronte()
        b.fronte()
        sa, sb = a.stato(), b.stato()
        if any(sb.get(n) != v for n, v in sa.items()):
            return f'stato diverso dopo il ciclo {k}'
    return None


def casuali(n, cicli=30, seme=0):
    diversi, letture, catene, non_ant = [], 0, 0, 0
    for s in range(seme, seme + n):
        f = circuito(random.Random(s))
        ant = set(MOD.anticipabili(f))
        letture += len(ant)
        non_ant += sum(1 for o in f.nodi.values() if o[0] == 'memr') - len(ant)
        catene += sum(1 for i in ant if any(f.nodi.get(x, ('',))[0] == 'memr' for x in cono_indirizzo(f, i)))
        e = confronta(f, cicli, random.Random(1000 + s))
        if e:
            diversi.append((s, e))
    return diversi, letture, catene, non_ant


def cono_indirizzo(f, i):
    vis, pila = set(), [f.nodi[i][2][1]]
    while pila:
        x = pila.pop()
        if x in vis or x not in f.nodi:
            continue
        vis.add(x)
        if f.nodi[x][0] != 'memr':
            pila.extend(f.nodi[x][2])
    return vis


def main(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument('n', nargs='?', type=int, default=1500)
    p.add_argument('--seme', type=int, default=0)
    p.add_argument('--fnx')
    p.add_argument('--fase1', action='store_true')
    p.add_argument('--cicli', type=int, default=2000)
    a = p.parse_args(argv)
    if a.n:
        diversi, letture, catene, non_ant = casuali(a.n, seme=a.seme)
        print(f'test_anticipa: {a.n} circuiti a caso, {letture} letture anticipate ({catene} in catena), {non_ant} non '
              f'anticipabili; circuiti diversi dall\'originale: {len(diversi)} {diversi[:3]}')
        if diversi:
            return 1
    if a.fase1:
        import tempfile
        import test_casi_fase1 as TCF
        with tempfile.TemporaryDirectory() as d:
            casi = TCF.casi_fase1(d)
        diversi, letture = [], 0
        for j, (nome, f) in enumerate(casi):
            letture += len(MOD.anticipabili(f))
            e = confronta(f, 300, random.Random(j))
            if e:
                diversi.append((nome, e))
        print(f'test_anticipa: {len(casi)} casi della fase 1, {letture} letture anticipate; diversi: {diversi}')
        if diversi:
            return 1
    if a.fnx:
        f = fnx.leggi_testo(open(a.fnx).read())
        e = confronta(f, a.cicli, random.Random(1))
        print(f'test_anticipa: {a.fnx}: {len(MOD.anticipabili(f))} letture anticipate su '
              f'{sum(1 for o in f.nodi.values() if o[0] == "memr")}, {a.cicli} cicli: {e or "uguale"}')
        if e:
            return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
