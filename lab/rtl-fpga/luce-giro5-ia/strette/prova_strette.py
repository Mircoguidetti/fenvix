"""Prova di equivalenza dei lotti a parole strette (`genera_strette.py`) contro l'interprete della fase 1, su chip finti
fatti di N tile uguali più una parte fuori, con la stessa forma dei chip Rocket + Gemmini:
- ingressi e registri fuori; nodi fuori prima dei tile (letti dai tile attraverso le porte);
- N copie uguali di un tile (stesse operazioni, larghezze, valori iniziali): registri (anche con valore futuro uguale a
  un altro registro, un valore di fuori o un ingresso), memorie del tile con letture e scritture, nodi che leggono
  porte e una costante di fuori diversa per ogni tile (come il numero dell'hart); una seconda parte del tile legge
  nodi di fuori calcolati dopo la prima (secondo turno dei tile, come i 38 nodi per tile del chip vero); nodi di fuori
  dopo il secondo turno dei tile (turno 4) letti dai tile come valore futuro o operando di scrittura;
- nodi fuori dopo i tile che leggono valori dei tile (archi tile -> fuori), registri fuori con valore futuro preso da un
  registro di un tile;
- larghezze da 1 a 200 bit (tutte e quattro le larghezze strette e i valori larghi), tutte le operazioni del giro 3 e 4;
  mul/div/mod, shrs e i confronti con segno con operandi fino a 64 bit; con --larghe anche le loro forme larghe del
  giro 4: in ogni tile e nella parte fuori un nodo per ogni operazione larga a 65, 100 e 127 bit (shrs a 65, 127, 128,
  165 e 200 bit, con quantità larga o stretta), più quelle casuali, e ogni nodo largo reso visibile (uscita se di fuori,
  registro del tile se di un tile), così un errore in una forma larga arriva ai valori confrontati (mutanti_larghe.py).
Stimoli DIVERSI in ogni corsia, metà valori limite. Si confrontano a ogni ciclo tutte le uscite (dopo eval) e TUTTI i
registri (dopo il fronte), corsia per corsia, con l'interprete (`fase1/fnxir/interprete.py`, usato da fuori).
Uso: python3 -I prova_strette.py SEME_DA SEME_A [--tile N ...] [--pezzo P ...] [--cicli C] [--corsie NC] [--b B]
     [--generico] [--larghe]   (con B = 8 e AVX-512 le conversioni usano le istruzioni AVX-512; --generico prova l'altra strada)
Scrive in /tmp/prova_strette/sSEME. Esce con 1 se un seme è DIVERSO.
"""
import argparse
import json
import os
import random
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
R0 = os.path.join(QUI, '..', '..')
sys.path[:0] = [QUI, os.path.join(R0, 'fase1', 'fnxir')]
import fnx as FNX  # noqa: E402
from interprete import Interprete  # noqa: E402
import genera_strette as GS  # noqa: E402
import tile_comuni as TC  # noqa: E402

LARGHEZZE = [1, 2, 3, 7, 8, 9, 15, 16, 17, 31, 32, 33, 63, 64, 65, 70, 100, 128, 130, 200]
# larghezza massima degli operandi di mul/div/mod e dei confronti con segno (giro 4: forme larghe fino a 127 bit) e di
# shrs (giro 4: anche oltre 127 bit); con --larghe si provano le forme larghe
LIMITE = {'aritmetica': 64, 'shrs': 64}
# con --larghe: in ogni tile e nella parte fuori un nodo per ogni operazione larga e larghezza qui sotto, e ogni nodo
# largo reso visibile (registro del tile o uscita), perché un suo errore arrivi ai valori confrontati
LARGHE = {'attive': False}
OPS_LARGHE = ('mul', 'divu', 'divs', 'modu', 'mods', 'shrs', 'slt', 'sle', 'sgt', 'sge')
FORME_LARGHE = [(o, w) for o in OPS_LARGHE if o != 'shrs' for w in (65, 100, 127)] + \
    [('shrs', w) for w in (65, 127, 128, 165, 200)]


def attiva_larghe():
    LIMITE.update(aritmetica=127, shrs=260)
    LARGHE['attive'] = True


def largo(f, i):
    """il nodo i è una forma larga (risultato o operando oltre 64 bit) di mul/div/mod, shrs o confronto con segno"""
    n, w, a, _ = f.nodi[i]
    return n in OPS_LARGHE and max([w] + [f.larghezze[x] for x in a]) > 64


def forme_larghe(f, R, vals):
    """un nodo per ogni forma di FORME_LARGHE; operandi di larghezza w fatti con concat ed extract di valori che
    cambiano (porte, ingressi, registri), scelti per posizione"""
    W = f.larghezze
    base = [v for v in vals if W[v] <= 64]

    def operando(w):
        parti = []
        while sum(W[z] for z in parti) < w:
            parti.append(base[R.randrange(len(base))])
        x = f.op('concat', sum(W[z] for z in parti), parti) if len(parti) > 1 else parti[0]
        return f.op('extract', w, [x], [0]) if W[x] > w else x
    nuovi = []
    for o, w in FORME_LARGHE:
        a = operando(w)
        b = operando(w) if o != 'shrs' or R.random() < 0.5 else operando(R.choice([3, 8, 64]))
        nuovi += [n for n in (a, b) if n not in vals and n not in nuovi]
        nuovi.append(f.op(o, 1 if o in ('slt', 'sle', 'sgt', 'sge') else w, [a, b]))
    return nuovi
OPS = ['const', 'and', 'or', 'xor', 'add', 'sub', 'mul', 'divu', 'divs', 'modu', 'mods', 'shl', 'shru', 'shrs',
       'eq', 'ne', 'ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge', 'mux', 'extract', 'concat', 'repl', 'memr']


def nodi_casuali(f, R, vals, n, mems):
    """n nodi casuali che leggono `vals` (lista che cresce); scelte solo per posizione, così due chiamate con lo
    stesso seme e liste della stessa forma fanno la stessa struttura"""
    W = f.larghezze
    nuovi = []

    def pick(pred=lambda w: True):
        c = [v for v in vals if pred(W[v])]
        return R.choice(c) if c else None
    prove = 0
    while len(nuovi) < n and prove < 20 * n + 100:
        prove += 1
        o = R.choice(OPS)
        try:
            if o == 'const':
                w = R.choice(LARGHEZZE)
                x = f.op(o, w, [], [R.getrandbits(w)])
            elif o in ('and', 'or', 'xor', 'add', 'sub'):
                a = pick()
                b = pick(lambda w: w == W[a])
                x = f.op(o, W[a], [a, b])
            elif o in ('mul', 'divu', 'divs', 'modu', 'mods'):
                a = pick(lambda w: w <= LIMITE['aritmetica'])
                b = pick(lambda w: w == W[a])
                x = f.op(o, W[a], [a, b])
            elif o in ('shl', 'shru'):
                a = pick()
                b = pick(lambda w: w <= 64) if W[a] <= 64 else pick()
                x = f.op(o, W[a], [a, b])
            elif o == 'shrs':
                a = pick(lambda w: w <= LIMITE['shrs'])
                b = pick(lambda w: w <= LIMITE['shrs'])
                x = f.op(o, W[a], [a, b])
            elif o in ('eq', 'ne', 'ult', 'ule', 'ugt', 'uge'):
                a = pick()
                b = pick(lambda w: w == W[a])
                x = f.op(o, 1, [a, b])
            elif o in ('slt', 'sle', 'sgt', 'sge'):
                a = pick(lambda w: w <= LIMITE['aritmetica'])
                b = pick(lambda w: w == W[a])
                x = f.op(o, 1, [a, b])
            elif o == 'mux':
                c = pick(lambda w: w == 1)
                a = pick()
                b = pick(lambda w: w == W[a])
                x = f.op(o, W[a], [c, a, b])
            elif o == 'extract':
                a = pick()
                w = R.randint(1, W[a])
                x = f.op(o, w, [a], [R.randint(0, W[a] - w)])
            elif o == 'concat':
                args = [pick() for _ in range(R.randint(1, 3))]
                if sum(W[z] for z in args) > 260:
                    continue
                x = f.op(o, sum(W[z] for z in args), args)
            elif o == 'repl':
                a = pick(lambda w: w <= 70)
                x = f.op(o, W[a] * R.randint(1, 3), [a])
            elif o == 'memr':
                if not mems:
                    continue
                m = R.choice(mems)
                a = pick(lambda w: w <= 70)
                x = f.op(o, f.mems[m]['larghezza'], [m, a])
        except (TypeError, KeyError, IndexError, FNX.ErroreFnx):
            continue
        nuovi.append(x)
        vals.append(x)
    return nuovi


def costruisci(seme, ntile, nfuori=40, ntilen=60):
    R = random.Random(seme)
    f = FNX.Fnx()
    f.nome = 't'
    f.clock = 'clk'
    W = f.larghezze
    ist = {'nodi': {}, 'registri': {}, 'memorie': {}}
    fuori = [f.ingresso('reset', 1)]
    for j, w in enumerate(R.sample(LARGHEZZE, 8)):
        fuori.append(f.ingresso(f'i{j}', w))
    fregs = []
    for j, w in enumerate([R.choice([1, 8, 9, 33, 64, 100]) for _ in range(6)]):   # larghezze ripetute: next = registro
        r = f.registro(f'fr{j}', w, R.getrandbits(w))
        fregs.append(r)
        fuori.append(r)
    fmem = f.memoria('fm', R.choice([5, 16, 70]), 6, 'fm')
    nodi_f1 = nodi_casuali(f, R, fuori, nfuori, [fmem])        # turno 0 di fuori
    if LARGHE['attive']:
        nodi_f1 += forme_larghe(f, R, fuori)
    # tile, prima parte: struttura con un seme suo, uguale per tutti i tile (turno 1)
    seme_tile, seme_tile2 = R.getrandbits(32), R.getrandbits(32)
    T = []           # per tile: dict con percorso, porte, registri, memorie, nodi, vals
    for t in range(ntile):
        RT = random.Random(seme_tile)
        percorso = 'ldut/tile_prci_domain' + (f'_{t}' if t else '') + '/x'
        hart = f.op('const', 4, [], [t % 16])            # costante di fuori diversa per tile (fuori dalla mappa)
        porte = [fuori[RT.randrange(len(fuori))] for _ in range(6)] + [hart]
        regs, mems = [], []
        for j, w in enumerate([RT.choice([1, 2, 8, 9, 17, 33, 64, 100]) for _ in range(8)]):
            r = f.registro(f't{t}_r{j}', w, RT.getrandbits(w))
            ist['registri'][f.regs[r]['nome']] = percorso
            regs.append(r)
        rz = f.registro(f't{t}_rz', 1, 0)                 # valore futuro: un nodo di fuori del turno 4 (sotto)
        ist['registri'][f.regs[rz]['nome']] = percorso
        for j, (w, p) in enumerate([(RT.choice([3, 8, 33, 64, 100]), RT.choice([4, 8])) for _ in range(2)]):
            m = f.memoria(f't{t}_m{j}', w, p, f't{t}_m{j}')
            ist['memorie'][f.mems[m]['nome']] = percorso
            mems.append(m)
        vals = list(porte) + list(regs)
        nodi = nodi_casuali(f, RT, vals, ntilen, mems)
        if LARGHE['attive']:
            nodi += forme_larghe(f, RT, list(porte) + list(regs))
        for x in nodi:
            ist['nodi'][str(x)] = percorso
        T.append(dict(percorso=percorso, porte=porte, regs=regs, mems=mems, nodi=nodi, vals=vals, rz=rz))
    # fuori dopo i tile (turno 2): legge valori dei tile (registri e nodi del tile t, scelti per posizione)
    vista = list(fuori) + nodi_f1
    for t in range(ntile):
        vista += [T[t]['regs'][R.randrange(len(T[t]['regs']))]]
        if T[t]['nodi']:
            vista += [T[t]['nodi'][R.randrange(len(T[t]['nodi']))]]
    nodi_f2 = nodi_casuali(f, R, vista, nfuori, [fmem])
    # catena forzata: nodo di fuori (turno 2) che legge un nodo del tile 0 -> nodo del tile (turno 3) che lo legge ->
    # nodo di fuori (turno 4) che legge quello del tile 0 -> valore futuro del registro rz di ogni tile
    ancora2 = f.op('extract', 1, [T[0]['nodi'][0]], [0]) if T[0]['nodi'] else None
    if ancora2 is not None:
        nodi_f2.append(ancora2)
    nodi_fuori = nodi_f1 + nodi_f2
    # tile, seconda parte (turno 3, come i 38 nodi per tile del chip vero): legge valori di fuori del turno 2
    for t in range(ntile):
        RT = random.Random(seme_tile2)
        x = T[t]
        porte2 = [nodi_f2[RT.randrange(len(nodi_f2))] for _ in range(3)] if nodi_f2 else []
        x['porte'] += porte2
        x['vals'] += porte2
        nodi2 = []
        if ancora2 is not None:
            nodi2.append(f.op('xor', 1, [ancora2, ancora2]))
            x['porte'].append(ancora2)
        nodi2 += nodi_casuali(f, RT, x['vals'], max(3, ntilen // 6), x['mems'])
        for y in nodi2:
            ist['nodi'][str(y)] = x['percorso']
        x['nodi'] += nodi2
    # fuori dopo la seconda parte dei tile (turno 4): legge anche i nodi del secondo turno dei tile; i tile lo usano
    # solo come valore futuro dei registri e come operando delle scritture (porte lette solo nel fronte: serve la
    # copia delle porte alla fine di eval)
    vista2 = vista + nodi_f2
    for t in range(ntile):
        n2 = T[t]['nodi'][-max(3, ntilen // 6):]
        vista2 += [n2[R.randrange(len(n2))]] if n2 else []
    nodi_f3 = nodi_casuali(f, R, vista2, max(5, nfuori // 2), [fmem])
    ancora4 = None
    if ancora2 is not None:
        primo2 = T[0]['nodi'][len(T[0]['nodi']) - len(nodi2)]        # primo nodo della seconda parte del tile 0
        ancora4 = f.op('xor', 1, [primo2, fuori[0]])
        nodi_f3.append(ancora4)
    nodi_fuori += nodi_f3
    for t in range(ntile):
        RT = random.Random(seme_tile2 + 2)
        porte3 = [nodi_f3[RT.randrange(len(nodi_f3))] for _ in range(4)] if nodi_f3 else []
        T[t]['porte'] = T[t]['porte'] + porte3
    # valori futuri e scritture dei tile: un nodo del tile, un altro registro del tile, o un valore di fuori (porta)
    for t in range(ntile):
        RT = random.Random(seme_tile2 + 1)
        x = T[t]
        regs, nodi, porte, mems, percorso = x['regs'], x['nodi'], x['porte'], x['mems'], x['percorso']
        f.prossimo(x['rz'], ancora4 if ancora4 is not None else f.op('const', 1, [], [0]))
        if ancora4 is None:
            ist['nodi'][str(f.regs[x['rz']]['next'])] = percorso
        for r in regs:
            k = RT.random()
            cand = [v for v in nodi if W[v] == W[r]]
            altri = [v for v in regs if v != r and W[v] == W[r]]
            fuo = [v for v in porte if W[v] == W[r]]
            if k < 0.35 and altri:
                nx = RT.choice(altri)
            elif k < 0.5 and fuo:
                nx = RT.choice(fuo)
            elif cand:
                nx = RT.choice(cand)
            else:
                nx = f.op('const', W[r], [], [RT.getrandbits(W[r])])
                ist['nodi'][str(nx)] = percorso
            f.prossimo(r, nx)
        for m in mems:
            wm = f.mems[m]['larghezza']
            for _ in range(2):
                en = [v for v in nodi + regs if W[v] == 1]
                if en:
                    en = RT.choice(en)
                else:
                    en = f.op('const', 1, [], [1])
                    ist['nodi'][str(en)] = percorso
                ind = [v for v in nodi + regs if W[v] <= 8]
                ind = RT.choice(ind) if ind else porte[0]
                dd = [v for v in nodi + regs + porte if W[v] == wm]
                if dd:
                    dato = RT.choice(dd)
                else:
                    dato = f.op('const', wm, [], [RT.getrandbits(wm)])
                    ist['nodi'][str(dato)] = percorso
                f.scrivi(m, en, ind, dato)
    tile_regs = [x['regs'] for x in T]
    for r in fregs:
        k = R.random()
        tr = [v for t in range(ntile) for v in tile_regs[t] if W[v] == W[r]]
        fr = [v for v in fregs if W[v] == W[r] and v != r]
        cand = [v for v in nodi_fuori if W[v] == W[r]]
        if k < 0.25 and tr:
            nx = R.choice(tr)
        elif k < 0.6 and fr:
            nx = R.choice(fr)
        elif cand:
            nx = R.choice(cand)
        else:
            nx = f.op('const', W[r], [], [R.getrandbits(W[r])])
        f.prossimo(r, nx)
    wm = f.mems[fmem]['larghezza']
    for _ in range(2):
        en = R.choice([v for v in nodi_fuori + fuori if W[v] == 1])
        ind = R.choice([v for v in nodi_fuori + fuori if W[v] <= 8] or [fuori[0]])
        dd = [v for v in nodi_fuori if W[v] == wm]
        dato = R.choice(dd) if dd else f.op('const', wm, [], [R.getrandbits(wm)])
        f.scrivi(fmem, en, ind, dato)
    for v in R.sample(nodi_fuori, min(10, len(nodi_fuori))):
        f.uscita(f'o{v}', v)
    if LARGHE['attive']:          # ogni nodo largo visibile: uscita se di fuori, registro dello stesso tile se di un tile
        usciti = {v for _n, v in f.uscite}
        for v in nodi_fuori:
            if largo(f, v) and v not in usciti:
                f.uscita(f'ol{v}', v)
        for t, x in enumerate(T):
            for j, v in enumerate([v for v in x['nodi'] if largo(f, v)]):
                r = f.registro(f't{t}_l{j}', W[v], 0)
                f.prossimo(r, v)
                ist['registri'][f.regs[r]['nome']] = x['percorso']
    return f, ist


def prova(seme, ntile, pezzo, cicli=10, nc=16, b=8, cartella=None, opzioni=()):
    f, ist = costruisci(seme, ntile)
    testo = f.testo()
    f = FNX.leggi_testo(testo)
    d = cartella or f'/tmp/prova_strette/s{seme}_t{ntile}_p{pezzo}_b{b}' + ('g' if opzioni else '')
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(d)
    open(f'{d}/t.fnx', 'w').write(testo)
    json.dump(ist, open(f'{d}/t.ist.json', 'w'))
    dv = TC.Divisione(f, ist)
    for z in dv.controlla():
        if z[1] != 'nodo':
            raise SystemExit(f'tile non uguali nel chip finto: {z}')
    info = GS.genera(f, dv, d, pezzo)
    mappa = {}
    for riga in open(f'{d}/modello.mappa'):
        p = riga.split()
        mappa[(p[0], p[1])] = int(p[2])
    R = random.Random(seme * 7 + 1)

    def sv(w):
        if R.random() < 0.5:
            return R.choice([0, 1, 2, 1 << (w - 1), (1 << w) - 1, (1 << w) - 2, w, w - 1, 63, 64, 65, 31, 32,
                             (1 << (w - 1)) - 1, R.randint(0, 7)]) & ((1 << w) - 1)
        return R.getrandbits(w)
    stim = [[{n: sv(w) for _i, n, w in f.ingressi} for _c in range(nc)] for _k in range(cicli)]
    for k in range(cicli):
        for c in range(nc):
            stim[k][c]['reset'] = 1 if k < 1 + c % 2 else stim[k][c]['reset']
    atteso = []
    for c in range(nc):
        it = Interprete(f)
        riga = []
        for k in range(cicli):
            it.imposta(stim[k][c])
            u = it.valuta()
            it.fronte()
            riga.append((u, {i: it.R[i] for i in f.regs}))
        atteso.append(riga)
    # programma C++ guidato da tabelle (posti dalla mappa) e dagli stimoli in un file: si compila in fretta anche a 64 tile
    def tabella(nome, voci):
        return (f'static const long {nome}[][2] = {{' + ','.join(f'{{{o}L,{nw}}}' for o, nw in voci) + '};'
                if voci else f'static const long {nome}[1][2] = {{{{0,0}}}};')
    ins = [(mappa[('in', n)], GS.npar(w)) for _i, n, w in f.ingressi]
    outs = [(mappa[('out', n)], GS.npar(f.larghezze[v])) for n, v in f.uscite]
    regs = [(mappa[('reg', r['nome'])], GS.npar(r['larghezza'])) for r in f.regs.values()]
    with open(f'{d}/stimoli.txt', 'w') as o:
        for k in range(cicli):
            for c in range(nc):
                for _i, n, w in f.ingressi:
                    v = stim[k][c][n]
                    o.write(' '.join(f'{(v >> (64 * q)) & (2 ** 64 - 1):x}' for q in range(GS.npar(w))) + '\n')
    L = ['#include "lotti.h"', '#include <cstdio>', tabella('IN', ins), tabella('OUT', outs), tabella('REG', regs),
         'int main(int, char** argv){', f'Lotti m({nc}/Lotti::B); FILE* s = std::fopen(argv[1], "r");',
         f'for (int k = 0; k < {cicli}; ++k) {{',
         f'  for (int c = 0; c < {nc}; ++c) for (int i = 0; i < {len(ins)}; ++i) for (int q = 0; q < IN[i][1]; ++q) {{',
         '    unsigned long long v; if (std::fscanf(s, "%llx", &v) != 1) return 3; m.scrivi(IN[i][0], c, v, q); }',
         '  for (int b = 0; b < m.NB; ++b) m.eval(b);',
         f'  for (int c = 0; c < {nc}; ++c) for (int i = 0; i < {len(outs)}; ++i) for (int q = 0; q < OUT[i][1]; ++q)',
         '    std::printf("%llx\\n", (unsigned long long)m.leggi(OUT[i][0], c, q));',
         '  for (int b = 0; b < m.NB; ++b) m.fronte(b);',
         f'  for (int c = 0; c < {nc}; ++c) for (int i = 0; i < {len(regs)}; ++i) for (int q = 0; q < REG[i][1]; ++q)',
         '    std::printf("%llx\\n", (unsigned long long)m.leggi(REG[i][0], c, q));',
         '}', 'return 0;}']
    open(f'{d}/main.cpp', 'w').write('\n'.join(L) + '\n')
    cpp = sorted(x for x in os.listdir(d) if x.endswith('.cpp') and x not in ('main.cpp', 'banco.cpp'))
    subprocess.run(['g++', '-O1', '-march=native', '-std=c++17', f'-DBL={b}', f'-I{d}', '-o', f'{d}/a', f'{d}/main.cpp'] + list(opzioni)
                   + [f'{d}/{x}' for x in cpp] + ['-Wno-psabi'], check=True)
    out = subprocess.run([f'{d}/a', f'{d}/stimoli.txt'], capture_output=True, text=True, check=True).stdout.split()
    pos, diversi, controllati = 0, [], 0

    def prendi(w):
        nonlocal pos
        v = 0
        for q in range(GS.npar(w)):
            v |= int(out[pos], 16) << (64 * q)
            pos += 1
        return v
    for k in range(cicli):
        for c in range(nc):
            for n, v in f.uscite:
                got = prendi(f.larghezze[v])
                controllati += 1
                if got != atteso[c][k][0][n]:
                    diversi.append(('uscita', k, c, n, hex(atteso[c][k][0][n]), hex(got)))
        for c in range(nc):
            for i, r in f.regs.items():
                got = prendi(r['larghezza'])
                controllati += 1
                if got != atteso[c][k][1][i]:
                    diversi.append(('reg', k, c, r['nome'], hex(atteso[c][k][1][i]), hex(got)))
    assert pos == len(out)
    return diversi, controllati, info


def main():
    a = argparse.ArgumentParser()
    a.add_argument('da', type=int)
    a.add_argument('a', type=int)
    a.add_argument('--tile', type=int, nargs='+', default=[1, 2, 3, 16])
    a.add_argument('--pezzo', type=int, nargs='+', default=[1, 7, 1000])
    a.add_argument('--cicli', type=int, default=10)
    a.add_argument('--corsie', type=int, default=16)
    a.add_argument('--b', type=int, default=8)
    a.add_argument('--generico', action='store_true', help='conversioni con __builtin_convertvector anche con B = 8')
    a.add_argument('--larghe', action='store_true', help='anche le forme larghe di mul/div/mod, shrs e confronti con segno')
    x = a.parse_args()
    if x.larghe:
        attiva_larghe()
    male = 0
    for s in range(x.da, x.a):
        for t in x.tile:
            for p in x.pezzo:
                diversi, n, info = prova(s, t, p, x.cicli, x.corsie, x.b,
                                         opzioni=['-DSTRETTE_GENERICO'] if x.generico else [])
                esito = 'UGUALI' if not diversi else 'DIVERSI'
                male += bool(diversi)
                print(f'seme {s} tile {t} pezzo {p}: {n} valori controllati, {len(diversi)} diversi -> {esito}'
                      f' (byte per corsia {info["byte_per_corsia"]}, registri con R {info["registri_con_R"]})'
                      + (f' primo {diversi[0]}' if diversi else ''), flush=True)
    print('ESITO', 'TUTTI UGUALI' if not male else f'{male} DIVERSI')
    sys.exit(1 if male else 0)


if __name__ == '__main__':
    main()
