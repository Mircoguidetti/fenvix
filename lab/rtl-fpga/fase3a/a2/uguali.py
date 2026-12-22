"""A2, passo 3: prova che il FNX-IR impacchettato (NUOVO) fa la stessa cosa del FNX-IR di prima (VECCHIO)
(docs/rtl-fpga/fase3a/a2/PIANO-A2.md, sez. 4, passo 3). Due prove, tutte e due devono passare:

1. Controllo nodo per nodo (`struttura`). La corrispondenza contatore -> (registro nuovo, bit) si ricava qui dalla
   regola dei nomi della sez. 2, scritta da capo, non dall'uscita di impacchetta.py. Poi:
   - dichiarazioni: stessi ingressi; ogni `reg` che non è un contatore da 1 bit c'è nel nuovo con lo stesso nome,
     larghezza, valore iniziale e `interno`; ogni `mem` con lo stesso nome, larghezza, profondità e nome Verilog; nel
     nuovo non c'è nient'altro tranne i registri nuovi attesi, ognuno con la larghezza del suo gruppo, non `interno` e
     con al bit j il valore iniziale del contatore j;
   - radici: il next di ogni registro, per nome; per ogni contatore c (registro n, bit j) il next del registro n è un
     `concat` con tanti argomenti quanti contatori, e l'argomento del bit j corrisponde al next vecchio di c; le
     scritture di ogni memoria, nello stesso ordine; le uscite, per nome e nello stesso ordine;
   - da ogni radice si va all'indietro con una mappa unica vecchio -> nuovo (un nodo vecchio ha un solo nodo nuovo e
     viceversa): stessa operazione, larghezza, interi e numero di argomenti, argomenti corrispondenti. Un ingresso
     corrisponde all'ingresso con lo stesso nome, un registro al registro con lo stesso nome, una memoria (in `memr`)
     alla memoria con lo stesso nome, un contatore c a un `extract` da 1 bit del suo registro al suo bit. Una copia
     giusta ma morta non conta, perché si seguono solo i nodi usati.
2. Simulazione (`simula`): S semi x C cicli, reset a 0 (l'unico ingresso del 64 core; gli ingressi si tengono a 0).
   Stato iniziale a caso, uguale nei due: registri e memorie a caso per nome; i contatori impacchettati del gruppo
   valgono 1 al posto s mod 16 e 0 altrove (seme s). A ogni ciclo si confrontano le uscite, poi, dopo il fronte,
   tutti i registri (da Interprete.R, anche gli `interno`; i contatori letti dai bit del registro nuovo) e tutte le
   memorie.

Uso: python3 -I uguali.py VECCHIO.fnx NUOVO.fnx [--semi 20] [--cicli 20] [--modo tabella] [--solo-struttura]
Esce con 0 se tutto è uguale, con 1 alla prima differenza (stampata), con 2 se l'ingresso non si legge.
"""
import argparse
import os
import random
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
from interprete import Interprete  # noqa: E402


class Diverso(Exception):
    pass


def attesi(g, dove=None, escludi=frozenset()):
    """Regola dei nomi della sez. 2, da capo: {id del contatore vecchio: (nome del registro nuovo, bit)} e
    {nome del registro nuovo: [id dei contatori, bit 0 per primo]}.
    Per l'opzione del compilatore (fase3a/pacchi/PIANO-PACCHI.md passo 2), di difetto come prima: escludi = nomi dei
    registri che restano come sono; dove = {nome del contatore: FPGA}: in ogni bus si va per FPGA dalla più bassa,
    in ordine di indice, 16 per registro nuovo, e i registri nuovi del bus si numerano di seguito."""
    per_bus = {}
    for i, d in g.regs.items():
        m = re.fullmatch(r'(.+)/tl2axi4/count(_[1-9][0-9]*|_0)?', d['nome'])
        if not m:
            continue
        k = 0 if m.group(2) is None else int(m.group(2)[1:])
        per_bus.setdefault(m.group(1), []).append((k, i))
    bit, gruppo = {}, {}
    for pref, xs in per_bus.items():
        xs.sort()
        uno = [i for _, i in xs if g.regs[i]['larghezza'] == 1 and g.regs[i]['nome'] not in escludi]
        fpga = sorted({0 if dove is None else dove[g.regs[i]['nome']] for i in uno})
        n = 0
        for q in fpga:
            qui = [i for i in uno if (0 if dove is None else dove[g.regs[i]['nome']]) == q]
            for pos, c in enumerate(qui):
                nome = f'{pref}/tl2axi4/count_pacco_{n + pos // 16}'
                bit[c] = (nome, pos % 16)
                gruppo.setdefault(nome, []).append(c)
            n += -(-len(qui) // 16)
    return bit, gruppo


def struttura(g, h, dove=None, escludi=frozenset()):
    bit, gruppo = attesi(g, dove, escludi)
    # dichiarazioni
    if (g.nome, g.clock) != (h.nome, h.clock):
        raise Diverso(f'modulo o clock diversi: {(g.nome, g.clock)} -> {(h.nome, h.clock)}')
    if [(n, w) for _, n, w in g.ingressi] != [(n, w) for _, n, w in h.ingressi]:
        raise Diverso('ingressi diversi')
    rn = {d['nome']: i for i, d in h.regs.items()}
    mn = {d['nome']: i for i, d in h.mems.items()}
    if len(rn) != len(h.regs) or len(mn) != len(h.mems):
        raise Diverso('nomi doppi nel nuovo')
    for i, d in g.regs.items():
        if i in bit:
            continue
        n = rn.get(d['nome'])
        if n is None:
            raise Diverso(f"registro {d['nome']} sparito")
        e = h.regs[n]
        for campo in ('larghezza', 'init', 'interno'):
            if d[campo] != e[campo]:
                raise Diverso(f"registro {d['nome']}: {campo} {d[campo]} -> {e[campo]}")
    for nome, cs in gruppo.items():
        n = rn.get(nome)
        if n is None:
            raise Diverso(f'registro nuovo {nome} mancante')
        e = h.regs[n]
        if e['larghezza'] != len(cs) or e['interno']:
            raise Diverso(f"registro nuovo {nome}: larghezza {e['larghezza']} (attesa {len(cs)}) o interno")
        init = sum(g.regs[c]['init'] << j for j, c in enumerate(cs))
        if e['init'] != init:
            raise Diverso(f"registro nuovo {nome}: valore iniziale {e['init']}, atteso {init}")
    altri = set(rn) - {d['nome'] for i, d in g.regs.items() if i not in bit} - set(gruppo)
    if altri:
        raise Diverso(f'registri in più nel nuovo: {sorted(altri)[:3]}')
    if set(mn) != {d['nome'] for d in g.mems.values()}:
        raise Diverso('memorie diverse')
    for i, d in g.mems.items():
        e = h.mems[mn[d['nome']]]
        for campo in ('larghezza', 'profondita', 'vnome'):
            if d[campo] != e[campo]:
                raise Diverso(f"memoria {d['nome']}: {campo} {d[campo]} -> {e[campo]}")
    # mappa dalle radici, all'indietro
    ing_n = {nome: i for i, nome, _ in h.ingressi}
    ing_v = {i: nome for i, nome, _ in g.ingressi}
    M, Minv = {}, {}
    coda = []
    for i, d in g.regs.items():
        if i not in bit:
            coda.append((d['next'], h.regs[rn[d['nome']]]['next'], f"next di {d['nome']}"))
    for nome, cs in gruppo.items():
        v = h.regs[rn[nome]]['next']
        nodo = h.nodi.get(v)
        if nodo is None or nodo[0] != 'concat' or len(nodo[2]) != len(cs) or nodo[3]:
            raise Diverso(f'next di {nome}: non è un concat di {len(cs)} argomenti')
        for j, c in enumerate(cs):
            a = nodo[2][len(cs) - 1 - j]
            if h.larghezze[a] != 1:
                raise Diverso(f'next di {nome}: argomento del bit {j} largo {h.larghezze[a]}')
            coda.append((g.regs[c]['next'], a, f"next di {g.regs[c]['nome']} (bit {j} di {nome})"))
    for i, d in g.mems.items():
        sv, sn = d['scritture'], h.mems[mn[d['nome']]]['scritture']
        if len(sv) != len(sn):
            raise Diverso(f"memoria {d['nome']}: {len(sv)} scritture -> {len(sn)}")
        for k, (wv, wn) in enumerate(zip(sv, sn)):
            for x, y in zip(wv, wn):
                coda.append((x, y, f"scrittura {k} di {d['nome']}"))
    if [n for n, _ in g.uscite] != [n for n, _ in h.uscite]:
        raise Diverso('uscite diverse')
    for (nome, v), (_, w) in zip(g.uscite, h.uscite):
        coda.append((v, w, f'uscita {nome}'))
    while coda:
        o, n, dove = coda.pop()
        if o in M:
            if M[o] != n:
                raise Diverso(f'{dove}: %{o} corrisponde a due nodi nuovi (%{M[o]} e %{n})')
            continue
        if n in Minv:
            raise Diverso(f'{dove}: %{n} nuovo corrisponde a due nodi vecchi (%{Minv[n]} e %{o})')
        M[o], Minv[n] = n, o
        if o in ing_v:
            if ing_n.get(ing_v[o]) != n:
                raise Diverso(f'{dove}: ingresso {ing_v[o]} -> %{n}')
        elif o in bit:
            nome, j = bit[o]
            nodo = h.nodi.get(n)
            if nodo != ('extract', 1, [rn[nome]], [j]):
                raise Diverso(f"{dove}: il contatore {g.regs[o]['nome']} doveva diventare extract del bit {j} di "
                              f"{nome}, è {nodo}")
        elif o in g.regs:
            if rn.get(g.regs[o]['nome']) != n:
                raise Diverso(f"{dove}: registro {g.regs[o]['nome']} -> %{n}")
        elif o in g.nodi:
            op, w, args, interi = g.nodi[o]
            nodo = h.nodi.get(n)
            if nodo is None:
                raise Diverso(f'{dove}: %{o} ({op}) -> %{n}, che non è un\'operazione')
            op2, w2, args2, interi2 = nodo
            if (op, w, interi, len(args)) != (op2, w2, interi2, len(args2)):
                raise Diverso(f'{dove}: %{o} {op} {w} {interi} -> %{n} {op2} {w2} {interi2}')
            if op == 'memr':
                if mn.get(g.mems[args[0]]['nome']) != args2[0]:
                    raise Diverso(f"{dove}: memr di {g.mems[args[0]]['nome']} -> un'altra memoria")
                coda.append((args[1], args2[1], dove))
            else:
                for x, y in zip(args, args2):
                    coda.append((x, y, dove))
        else:
            raise Diverso(f'{dove}: %{o} sconosciuto')
    return len(M), len(bit), len(gruppo)


def simula(g, h, semi, cicli, modo, scrivi=print, dove=None, escludi=frozenset()):
    bit, gruppo = attesi(g, dove, escludi)
    rn = {d['nome']: i for i, d in h.regs.items()}
    mn = {d['nome']: i for i, d in h.mems.items()}
    posto = {c: j for cs in gruppo.values() for j, c in enumerate(cs)}
    for s in range(semi):
        r = random.Random(1000 + s)
        a, b = Interprete(g, modo), Interprete(h, modo)
        for i, d in g.regs.items():
            if i in bit:
                v = 1 if posto[i] == s % 16 else 0
                n = rn[bit[i][0]]
                b.R[n] = (b.R[n] & ~(1 << bit[i][1])) | (v << bit[i][1])
            else:
                v = r.getrandbits(d['larghezza'])
                b.R[rn[d['nome']]] = v
            a.R[i] = v
        for i, d in g.mems.items():
            cont = [r.getrandbits(d['larghezza']) for _ in range(d['profondita'])]
            a.M[i] = list(cont)
            b.M[mn[d['nome']]] = list(cont)
        for k in range(cicli):
            zero = {nome: 0 for _, nome, _ in g.ingressi}
            a.imposta(zero)
            b.imposta(zero)
            ua, ub = a.valuta(), b.valuta()
            if ua != ub:
                raise Diverso(f'seme {s}, ciclo {k}: uscite {ua} -> {ub}')
            a.fronte()
            b.fronte()
            for i, d in g.regs.items():
                if i in bit:
                    nome, j = bit[i]
                    vb = (b.R[rn[nome]] >> j) & 1
                else:
                    vb = b.R[rn[d['nome']]]
                if a.R[i] != vb:
                    raise Diverso(f"seme {s}, ciclo {k}: registro {d['nome']} {a.R[i]} -> {vb}")
            for i, d in g.mems.items():
                if a.M[i] != b.M[mn[d['nome']]]:
                    raise Diverso(f"seme {s}, ciclo {k}: memoria {d['nome']} diversa")
        cambiati = sum(1 for i in bit if a.R[i] != (1 if posto[i] == s % 16 else 0))
        scrivi(f'seme {s}: {cicli} cicli uguali; contatori impacchettati cambiati: {cambiati} su {len(bit)}')


def main():
    p = argparse.ArgumentParser()
    p.add_argument('vecchio')
    p.add_argument('nuovo')
    p.add_argument('--semi', type=int, default=20)
    p.add_argument('--cicli', type=int, default=20)
    p.add_argument('--modo', default='tabella', choices=['tabella', 'generato'])
    p.add_argument('--solo-struttura', action='store_true')
    x = p.parse_args()
    try:
        g = fnx.leggi_testo(open(x.vecchio).read())
        h = fnx.leggi_testo(open(x.nuovo).read())
    except (OSError, fnx.ErroreFnx) as e:
        print(f'INGRESSO SBAGLIATO: {e}')
        sys.exit(2)
    try:
        nodi, cont, reg = struttura(g, h)
        print(f'STRUTTURA UGUALE: {nodi} nodi vecchi abbinati, {cont} contatori in {reg} registri nuovi')
        if not x.solo_struttura:
            simula(g, h, x.semi, x.cicli, x.modo, lambda t: print(t, flush=True))
            print(f'SIMULAZIONE UGUALE: {x.semi} semi x {x.cicli} cicli')
    except Diverso as e:
        print(f'DIVERSO: {e}')
        sys.exit(1)
    print('UGUALI: OK')


if __name__ == '__main__':
    main()
