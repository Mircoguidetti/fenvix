"""Prova da capo a fondo (passo 4 del piano, `docs/rtl-fpga/corsia-calendario/registri/PIANO.md`): il calendario
vincolato del piano B 2 della corsia a gruppo (4 copie, Lf 2) di una corsa di `rifai.sh`, con i registri per banco
del compilatore (scansione di `porte.scansione`, copia di `calendario._alloca`), la maschera e l'OR degli indirizzi,
rigiocato in Verilator su `corsia.v`.

Riferimento scritto dal calendario, non dall'hardware: ogni valore ha un nome logico (il valore del grafo); i valori
che non nascono nella corsia (costanti, ingressi, stato, copie, arrivi dai core normali) hanno un numero a caso da 17
bit; ogni nodo della corsia diventa un'istruzione con gli stessi campi letti e la stessa scrittura (le operazioni vere
non servono: conta che ogni lettura trovi il valore giusto):
- `op` che scrive, con n letture nei campi a.. (come `letture` del calendario): n = 0 `SET` con una costante a caso,
  1 `SHL`/`SHR` di 1-3, 2 `ADD`/`XOR`/`SUB`, 3 `ADDC`/`SUBB`/`MUX`, 4 `LUT` con una funzione a caso;
- `scrivi`: `OR rd, n, n` (legge n nei campi a e b, `compila.py` r. 73) nel registro fisso della parola di stato;
- `invio` e `copia` dalla corsia: `SEND a`; `xinvio`: `XSEND a`;
- arrivi (`invio` e `copia` verso la corsia) scritti dalla porta scelta dal calendario al ciclo t + L + h (ISA §4);
- valori fissi scritti dall'host prima del ciclo 0, in tutte le copie del loro banco.
Il valore atteso di ogni lettura è quello del nome logico che il calendario dice di leggere; Verilator dà gli
operandi letti (registri `opnd` di `corsia.v`, letti dal banco di prova `tb_dacapo.sv`), le scritture dei posti e i
`SEND`. Si confrontano tutte e tre.

Uso: python prova_da_capo.py [NOME] [--seme 1]   (predefinito m1_k16_Lf2_s2; scrive risultati/da-capo-NOME.txt;
     esce 1 se una lettura, una scrittura o un SEND è diverso)
"""
import argparse
import collections
import json
import os
import random
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, QUI)
import calendario_corsia as CC  # noqa: E402
import calendario_vincolato as CV  # noqa: E402
from porte import corse, scansione  # noqa: E402
from prova_corsia import CODICI, REG, esegui  # noqa: E402

INF = float('inf')
S = A = 8


def cattura(nome):
    """rifà la corsa con il calendario vincolato e rende l'ultimo calendario del piano B 2 della corsia a gruppo"""
    chip, F, k, Lf, s, nf, opz = corse()[nome]
    opz = list(opz)
    opz[opz.index('--varianti') + 1] = 'gruppo:isa'
    assert '--affina' in opz, 'serve una corsa con il piano B 2'
    preso = []
    orig_affina = CC.affina

    def affina(*x, **kw):
        r = orig_affina(*x, **kw)
        P, R = r[3], r[4]
        err, regs, _m = CV.verifica_banchi(P, R)
        assert not err, err
        A_ = CV.ULTIMO[id(P)]
        preso.append(dict(P=P, R=R, vcpl=r[0], posto=dict(A_['posto']), porta=dict(A_['porta']),
                          banco=dict(A_['banco']), t={z.n: z.t for z in P.nodi}, regs=regs))
        return r
    CC.affina = affina
    CC.calendario_lista = CV.calendario_vincolato
    CC.main([chip, F, k, f'/tmp/da-capo-{nome}.json', '--Lf', Lf, '--salto', s, '--nf', nf, '--registri'] + opz)
    CC.affina = orig_affina
    return preso


GUASTO = {'presto': 0}                              # --guasto: riuso di un registro GUASTO cicli troppo presto


def registri(P, R, c, banco, t):
    """{(banco, valore): registro} con la regola del compilatore, come verifica_banchi (vite e fissi per banco)"""
    nodi = P.nodi
    fine = collections.defaultdict(lambda: -1)
    for z in nodi:
        if z.core == c:
            for _f, x in CV.letture(z):
                fine[x] = max(fine[x], t[z.n])
    vite, fissi = collections.defaultdict(list), collections.defaultdict(list)
    for z in nodi:
        if z.core == c and z.tipo == 'op' and z.scrive is not None:
            f = INF if z.scrive in P.posto_uscita else max(fine[z.scrive], t[z.n])
            vite[banco[(c, z.scrive)]].append((t[z.n], f - GUASTO['presto'], z.scrive))
        elif z.tipo == 'invio' and z.dest == c:
            vite[banco[(c, z.x)]].append((t[z.n], fine[z.x] - GUASTO['presto'], z.x))
    for (cc, x), b in banco.items():
        if cc == c and CV._fisso(P, c, x):
            fissi[b].append(x)
    reg = {}
    for b in set(vite) | set(fissi):
        r, n = scansione(vite[b], sorted(fissi[b]))
        assert n <= 256, (b, n)
        for x, i in r.items():
            reg[(b, x)] = i
    return reg


def costruisci(cap, seme):
    P, R, posto, porta, banco, t = cap['P'], cap['R'], cap['posto'], cap['porta'], cap['banco'], cap['t']
    rnd = random.Random(seme)
    lf = R.Lf
    ritardo = 1 if lf >= 4 else 0                     # con Lf 4 gli operandi sono in registro un ciclo dopo
    nodi = P.nodi
    corsie = sorted({z.core for z in nodi if R.veloce(z.core)})
    assert len(corsie) == 1, corsie
    c = corsie[0]
    reg = registri(P, R, c, banco, t)

    def ind(x):
        b = banco[(c, x)]
        return (b << 8) | reg[(b, x)]
    val = {}                                          # nome logico -> valore atteso (17 bit)

    def valore(x, bit=17):
        if x not in val:
            val[x] = rnd.getrandbits(bit)
        return val[x]
    tab = [rnd.getrandbits(16) for _ in range(32)]
    pre = [{'lut': (i, f)} for i, f in enumerate(tab)]
    for (cc, x), b in sorted(banco.items(), key=lambda kv: (kv[1], str(kv[0][1]))):
        if cc == c and CV._fisso(P, c, x):
            pre.append({'host': (ind(x), valore(x))})
    T0 = len(pre)
    righe = collections.defaultdict(lambda: {'posti': [None] * S, 'arrivi': [None] * A})
    attese = collections.defaultdict(list)            # posto -> [('W', indirizzo, valore) / ('S', dest, valore)]
    letture_attese = {}                               # (ciclo assoluto, porta) -> (valore, nome, tipo di lettura)
    conta = collections.Counter()
    # chi scrive ogni indirizzo e quando (per contare le letture di registri riusati e a distanza Lf)
    scritto = {}                                      # nome -> ('posto', t) / ('arrivo', t) / ('host',)
    for z in nodi:
        if z.core == c and (z.tipo == 'scrivi' or (z.tipo == 'op' and z.scrive is not None)):
            if z.tipo != 'scrivi':
                scritto[z.scrive] = ('posto', t[z.n])
        if z.tipo in CC.INVII and z.dest == c and z.tipo == 'invio':
            scritto[z.x] = ('arrivo', t[z.n] + R.pipe(z.core) + z.h)
    usi = collections.defaultdict(set)                # indirizzo -> nomi che lo usano
    for (b, x), i in reg.items():
        usi[(b << 8) | i].add(x)
    ordine = sorted((z for z in nodi if z.core == c or (z.tipo in CC.INVII and z.dest == c)),
                    key=lambda z: (t[z.n], z.n))
    # i valori della corsia si calcolano in ordine di tempo: chi li legge viene dopo (archi del calendario)
    for z in ordine:
        if z.core != c:                               # arrivo da un core normale
            ta = t[z.n] + R.pipe(z.core) + z.h
            j = porta[z.n]
            b = banco[(c, z.x)]
            assert b == j
            # un arrivo ha C = 0 (ISA §4): 16 bit; la copia porta lo stato nuovo
            v = valore(z.x, 16) if z.tipo == 'invio' else rnd.getrandbits(16)
            righe[ta]['arrivi'][j] = (reg[(b, z.x)], v)
            conta['arrivi'] += 1
            continue
        s = posto[z.n]
        tt = t[z.n]
        lett = CV.letture(z)
        campi = {f: 0 for f in 'abcd'}
        for f, x in lett:
            campi[f] = ind(x)
        if z.tipo == 'op':
            assert z.scrive is not None, 'op senza scrittura nella corsia'
            n = len(lett)
            o = {0: ['SET'], 1: ['SHL', 'SHR'], 2: ['ADD', 'XOR', 'SUB'], 3: ['ADDC', 'SUBB', 'MUX'],
                 4: ['LUT']}[n][z.n % (1 if n in (0, 4) else 2 if n == 1 else 3)]
            if o == 'SET':
                campi['a'], campi['b'] = rnd.getrandbits(8), rnd.getrandbits(8)
            if o in ('SHL', 'SHR'):
                campi['b'] = 1 + z.n % 3
            rd = ind(z.scrive)
        elif z.tipo == 'scrivi':
            o, rd = 'OR', ind(z.x)
        elif z.tipo in CC.INVII:
            o, rd = 'SEND', 0
            campi['b'] = z.dest & 0xFFF
        elif z.tipo == 'xinvio':
            o, rd = 'XSEND', 0
            campi['b'] = 0
        else:
            raise ValueError(z.tipo)
        assert set(REG[o]) == {f for f, _x in lett}, (o, lett)
        ff = rnd.randrange(32)
        assert righe[tt]['posti'][s] is None
        righe[tt]['posti'][s] = (CODICI[o], rd, campi['a'], campi['b'], campi['c'], campi['d'], ff)
        ops = {}
        for f, x in lett:
            ops[f] = valore(x)
            p = s * 4 + 'abcd'.index(f)
            a = ind(x)
            og = scritto.get(x, ('host',))
            tipo = ('posto a distanza Lf' if og[0] == 'posto' and tt - og[1] == R.Lf else
                    'posto più lontano' if og[0] == 'posto' else
                    'arrivo al primo ciclo utile' if og[0] == 'arrivo' and tt == og[1] + 1 else
                    'arrivo più lontano' if og[0] == 'arrivo' else 'fisso (host)')
            conta['letture: ' + tipo] += 1
            if len(usi[a]) > 1:
                conta['letture di registri usati da più valori'] += 1
            letture_attese[(T0 + tt + ritardo, p)] = (ops[f], x, tipo)
        k = {'a': campi['a'], 'b': campi['b'], 'c': campi['c'], 'f': ff}
        x_, y_, c_, d_ = (ops.get(f, 0) for f in 'abcd')
        r = esegui(o, x_, y_, c_, d_, k, tab) & 0x1FFFF
        if o in ('SEND', 'XSEND'):
            attese[s].append(('S', T0 + tt + lf, campi['b'], r))   # esce alla fine del ciclo t + Lf
        else:
            attese[s].append(('W', T0 + tt + lf, rd, r))           # scritta alla fine del ciclo t + Lf
            nome = z.scrive if z.tipo == 'op' else ('stato nuovo', z.x)
            val[nome] = r
        conta['istruzioni ' + o] += 1
    n_cicli = max(righe) + 1
    tutte = pre + [righe[i] if i in righe else {} for i in range(n_cicli)]
    conta['registri riusati (indirizzi con più valori)'] = sum(1 for u in usi.values() if len(u) > 1)
    conta['valori fissi scritti dall\'host'] = T0 - 32
    return tutte, T0, attese, letture_attese, conta


def impacca(righe, lf):
    WS, WA = 71, 26
    out = []
    for r in righe + [{} for _ in range(lf + 3)]:
        x = 0
        for s, p in enumerate(r.get('posti', [None] * S)):
            if p:
                o, rd, a, b, c, d, ff = p
                x |= (1 | (o << 1) | (rd << 6) | (a << 18) | (b << 30) | (c << 42) | (d << 54) | (ff << 66)) << (s * WS)
        for j, q in enumerate(r.get('arrivi', [None] * A)):
            if q:
                x |= (1 | (q[0] << 1) | (q[1] << 9)) << (S * WS + j * WA)
        o = S * WS + A * WA
        if 'host' in r:
            a, val = r['host']
            x |= (1 | (a << 1) | (val << 13)) << o
        if 'lut' in r:
            i, f = r['lut']
            x |= (1 | (i << 1) | (f << 6)) << (o + 30)
        out.append('%x' % x)
    return out


def main():
    p = argparse.ArgumentParser()
    p.add_argument('nome', nargs='?', default='m1_k16_Lf2_s2')
    p.add_argument('--seme', type=int, default=1)
    p.add_argument('--guasto', type=int, default=0, help='prova del banco di prova: registri riusati N cicli prima')
    a = p.parse_args()
    GUASTO['presto'] = a.guasto
    cap = cattura(a.nome)[-1]                     # l'ultima FPGA (la sola, per m1)
    righe, T0, attese, letture_attese, conta = costruisci(cap, a.seme)
    lf = cap['R'].Lf
    cart = f'/tmp/da_capo_{a.nome}'
    os.makedirs(cart, exist_ok=True)
    hx = impacca(righe, lf)
    N = len(hx)
    open(os.path.join(cart, 'stimoli.hex'), 'w').write('\n'.join(hx) + '\n')
    shutil.copy(os.path.join(QUI, 'corsia.v'), cart)
    shutil.copy(os.path.join(QUI, 'tb_dacapo.sv'), cart)
    amb = '. /home/claude/strumenti/ambiente.sh && '
    subprocess.run(f'{amb}verilator --binary -Wno-fatal -Wno-WIDTH --top-module tb_dacapo -GNCOP=4 -GLF={lf} -GN={N} '
                   'corsia.v tb_dacapo.sv -o tb > comp.log 2>&1 && ./obj_dir/tb > run.log 2>&1',
                   shell=True, cwd=cart, check=True, executable='/bin/bash')
    visti, lv = collections.defaultdict(list), {}
    for riga in open(os.path.join(cart, 'uscite.txt')):
        tipo, tc, s, x, v = riga.split()
        if tipo == 'R':
            lv[(int(tc), int(s))] = int(v)
        else:
            visti[int(s)].append((tipo, int(tc), int(x), int(v)))
    err_l = [(k, v, lv.get(k)) for k, v in sorted(letture_attese.items()) if lv.get(k) != v[0]]
    # scritture e SEND escono a ritardi diversi: si confrontano separate, ognuna nell'ordine di emissione
    err_u = [s for s in range(S) if any([u for u in attese[s] if u[0] == k] != [w for w in visti[s] if w[0] == k]
                                        for k in 'WS')]
    righe_txt = [f'corsa {a.nome}, seme {a.seme}{", guasto: registri riusati %d cicli prima" % a.guasto if a.guasto else ""}: VCPL {cap["vcpl"]}, {sum(len(v) for v in attese.values())} '
                 f'istruzioni della corsia, {T0} cicli dell\'host prima del Vcycle',
                 f'letture confrontate {len(letture_attese)}: diverse {len(err_l)}',
                 f'uscite (scritture e SEND) confrontate {sum(len(v) for v in attese.values())}: posti con uscite '
                 f'diverse {len(err_u)}']
    for (tc, pp), (v, x, tipo), w in err_l[:10]:
        righe_txt.append(f'  ciclo {tc - T0} porta {pp} ({tipo}, valore {x}): atteso {v}, letto {w}')
    for kx, vx in sorted(conta.items()):
        righe_txt.append(f'  {kx}: {vx}')
    testo = '\n'.join(righe_txt)
    print(testo)
    os.makedirs(os.path.join(QUI, 'risultati'), exist_ok=True)
    suff = f'-guasto{a.guasto}' if a.guasto else ''
    open(os.path.join(QUI, 'risultati', f'da-capo-{a.nome}{suff}.txt'), 'w').write(testo + '\n')
    sys.exit(1 if err_l or err_u else 0)


if __name__ == '__main__':
    main()
