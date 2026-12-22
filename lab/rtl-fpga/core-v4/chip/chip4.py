"""Un chip vero sul core v4, con una FPGA e senza compilatore v4 (PROGETTO-core-v4.md §4): conversione di prova di un programma v2.

`converti` prende un programma di `fase3/programmi/compila_v2.py` (F = 1) e lo rende un programma ISA v4 con V = 1:
- in testa a ogni core un `XRCV` per ogni parola di ingresso che il core legge (scadenza 0), poi tutto il programma v2
  spostato di tanti cicli quanti ne servono perché l'ultimo valore sia visibile;
- in coda un `XSEND` per ogni parola di uscita, quando tutti gli effetti del programma v2 sono visibili;
- tutti i registri singoli (Rd = Rnd = 0), come nella v2; un registro letto che nessuno scrive è uno zero costante.
Serve a provare il core con programmi veri. Non misura la velocità: un compilatore v4 mette XRCV e XSEND dentro il programma.

Uso (prima `source` di ambiente.sh; NOME da `fase3/programmi/prova_v2.py FNX --uscita NOME`):
  python3 chip4.py NOME FNX --pico FIRMWARE            PicoRV32: il firmware intero, col banco reattivo della fase 1
  python3 chip4.py NOME FNX --cicli 24000              Rocket: reset alto nei primi 20 cicli
A ogni ciclo il core RTL è confrontato col modello C++ (`banco4.cpp`); a ogni Vcycle le uscite, e ogni `--ogni` Vcycle
tutti i registri e le memorie per nome, con l'interprete della fase 1.
"""
import argparse
import collections
import json
import os
import struct
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'modello'), os.path.join(QUI, '..', 'banco')]
import carica4  # noqa: E402
import motore4  # noqa: E402
import rtl4  # noqa: E402
from carica4 import MV  # noqa: E402

ISA = MV.ISA
FASE1 = os.path.join(QUI, '..', '..', 'fase1')
ATTESO = {'testo': 'ok\n', 'fine': 3331305460, 'cicli': 621533}     # fase 1 (RIPORTATO da fase3/programmi/prova_v2.py)


def leggi_v2(nome):
    """(doc, istruzioni) dai file .fnxp.json e .fnxp.bin (ISA.md §8)."""
    with open(nome + '.fnxp.json', encoding='utf-8') as f:
        doc = json.load(f)
    with open(nome + '.fnxp.bin', 'rb') as f:
        dati = f.read()
    w = struct.unpack(f'<{len(dati) // 8}Q', dati)
    return doc, {(k['fpga'], k['core']): list(w[k['inizio']:k['inizio'] + k['lunghezza']]) for k in doc['core']}


def converti(d2, p2):
    """(doc, istruzioni) ISA v4."""
    assert d2['isa'] == 2 and d2['F'] == 1, 'solo programmi v2 con una FPGA'
    t1, t4, L = ISA.leggi_tabella(), ISA.leggi_tabella(MV.TABELLA), d2['L']
    # ingressi: [(nome, parola, registro)] per core, in ordine: il posto della cassetta è l'indice
    ing = collections.defaultdict(list)
    for n, x in d2['ingressi'].items():
        for q, posti in enumerate(x['parole']):
            for _f, c, r in posti:
                ing[c].append((n, q, r))
    testa = max((len(x) for x in ing.values()), default=0) + L if ing else 0
    # uscite: una casella per parola; due uscite nello stesso registro hanno due XSEND
    usc = collections.defaultdict(list)
    caselle = {}
    for n, x in d2['uscite'].items():
        for q, (_f, c, r) in enumerate(x['parole']):
            caselle[(n, q)] = len(caselle)
            usc[c].append((caselle[(n, q)], r))
    coda = testa + d2['vcpl']
    vcpl = coda + max((len(x) for x in usc.values()), default=0) + L
    istr, core = {}, []
    cod = lambda nome, **v: ISA.codifica(t4, nome, **dict(v, **({} if nome in MV.SENZA_U else {'u': 0})))
    for k in d2['core']:
        c = k['core']
        w = [cod('XRCV', rd=r, posto=i) for i, (_n, _q, r) in enumerate(ing[c])]
        letti, scritti, t = {r for _s, r in usc[c]}, {r for _n, _q, r in ing[c]}, len(w)
        fino = testa
        for x in p2[(0, c)]:
            nome, v = ISA.decodifica(t1, x)
            if nome == 'NOP':
                fino += v['n']
                continue
            if fino > t:
                w.append(cod('NOP', n=fino - t))
            w.append(cod(nome, **v))
            t = fino = fino + 1
            letti |= {v[a] for a in 'abcd' if a in v}
            if nome not in MV.SENZA_RD:
                scritti.add(v['rd'])
        if usc[c]:
            w.append(cod('NOP', n=coda - t))
            w += [cod('XSEND', slot=s, a=r) for s, r in usc[c]]
        core.append(dict(fpga=0, core=c, Rd=0, init=dict(map(tuple, k['init'])), tabella=k['tabella'], letti=letti, scritti=scritti))
        istr[(0, c)] = w
    for (_f, c), w in p2.items():                               # registri scritti dalla rete
        for x in w:
            nome, v = ISA.decodifica(t1, x)
            if nome == 'SEND':
                next(k for k in core if k['core'] == v['core'])['scritti'].add(v['rd'])
    for k in core:                                              # zeri costanti: la v2 non li scrive in `init`
        for r in k.pop('letti') - k.pop('scritti'):
            k['init'].setdefault(r, 0)
        k['init'] = sorted(map(list, k['init'].items()))
    lotti = []
    if ing:
        voci = collections.defaultdict(list)
        for c, x in ing.items():
            for i, (n, q, _r) in enumerate(x):
                voci[(n, q)].append([c, i])
        lotti.append(dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=list(z), posti=v) for z, v in voci.items()]))
    if caselle:
        lotti.append(dict(tipo='uscita', da=0, a='host', voci=[dict(casella=s, uscita=list(z)) for z, s in caselle.items()]))
    fine = max((x['base'] + x['parole_per_voce'] * x['profondita'] for x in d2['memorie'].values()), default=1)
    doc = dict(isa=4, voli=1, F=1, NX=d2['NX'], NY=d2['NY'], R=d2['R'], Rn=d2['Rn'], Rnd=0, W=max(16, 1 << (fine - 1).bit_length()), P=d2['P'],
               L=L, Cp=256, X=1, Q=2, vcpl=vcpl, core=core, lotti=lotti, registri=d2['registri'], uscite=d2['uscite'],
               memorie=d2['memorie'], ingressi={n: dict(w=x['w']) for n, x in d2['ingressi'].items()})
    return doc, istr


def main():
    a = argparse.ArgumentParser()
    a.add_argument('nome')
    a.add_argument('fnx')
    a.add_argument('--pico', help='firmware.bin')
    a.add_argument('--cicli', type=int, default=1000000)
    a.add_argument('--corsa', type=int, default=5000, help='Vcycle per corsa: a ogni fine corsa si rilegge tutto lo stato del core RTL')
    a.add_argument('--ogni', type=int, default=1, help='confronto dello stato intero per nome con l\'interprete ogni N Vcycle')
    a.add_argument('--solo-modello', action='store_true')
    a = a.parse_args()
    sys.path[:0] = [os.path.join(FASE1, 'fnxir'), os.path.join(FASE1, 'banco')]
    import fnx
    import interprete
    d2, p2 = leggi_v2(a.nome)
    doc, istr = converti(d2, p2)
    car = carica4.Caricatore(doc, istr)
    p = car.p
    print(f'{a.nome}: toro {p.NX} x {p.NY}, {sum(len(x) for x in p.prog.values())} istruzioni, VCPL {d2["vcpl"]} in v2, {p.vcpl} dopo la '
          f'conversione di prova, memoria {p.W} parole per core', flush=True)
    v = MV.Macchina(p)                                          # le regole che si vedono solo eseguendo: 20 Vcycle nel modello del contratto
    v.corsa(20, lambda k: {n: {'reset': int(k < 4), 'resetn': int(k >= 4)}.get(n, 0) for n in p.ingressi})      # 4 di reset, 16 senza
    t0 = time.time()
    m = motore4.Macchina(car) if a.solo_modello else rtl4.Macchina(car)
    print(f'costruito e caricato in {time.time() - t0:.0f} s', flush=True)
    with open(a.fnx) as f:
        rif_fnx = fnx.leggi_testo(f.read())
    rif = interprete.Interprete(rif_fnx)
    if a.pico:
        from banco_pico import BancoPico
        with open(a.pico, 'rb') as f:
            banco = BancoPico(f.read())
    else:
        banco = None
    regs = [(i, d['nome']) for i, d in rif_fnx.regs.items()]
    mems = [(i, d['nome']) for i, d in rif_fnx.mems.items()]
    assert {n for _i, n in regs} == set(p.registri) and {n for _i, n in mems} == set(p.memorie), 'nomi diversi fra programma e interprete'
    attese, fine, letture = {}, [None], [0]

    def stato(k):
        for i, n in regs:
            v = m.leggi_registro(n)
            assert v == rif.R[i], f'Vcycle {k}: {n} vale {v:#x}, nell\'interprete {rif.R[i]:#x}'
        for i, n in mems:
            assert m.leggi_memoria(n) == list(rif.M[i]), f'Vcycle {k}: memoria {n} diversa dall\'interprete'
        letture[0] += 1

    def uscite(k, u):
        """le uscite del Vcycle k del modello, contro quelle dell'interprete; e il banco le vede."""
        o = {}
        for (n, q), v in u.items():
            o[n] = o.get(n, 0) | v << 16 * q
        assert o == attese.pop(k), f'Vcycle {k}: uscite diverse dall\'interprete'
        if banco and not banco.finito:
            banco.osserva(k, o)
            if banco.finito:
                fine[0] = k + 1

    def ingressi(k, u):
        if u is not None:
            uscite(k - 1, u)
        if k % a.ogni == 0:
            stato(k)
        v = banco.ingressi(k) if banco else {n: int(n == 'reset' and k < 20) for n in p.ingressi}
        rif.imposta(v)
        attese[k] = {n: x for n, x in rif.valuta().items()}
        rif.fronte()
        return v
    t0 = time.time()
    k = 0
    while k < a.cicli and fine[0] is None:
        n = min(a.corsa, a.cicli - k)
        u = m.corsa(n, reattivo=ingressi)
        k += n
        uscite(k - 1, u[k - 1])
        stato(k)
        if not a.solo_modello:
            m.svuota()
            m.confronta_n1()
        if k % (10 * a.corsa) == 0:
            print(f'  {k} Vcycle, {time.time() - t0:.0f} s', flush=True)
    t = time.time() - t0
    print(f'{k} Vcycle: uscite uguali all\'interprete a ogni Vcycle, {letture[0]} confronti dello stato intero, {t:.0f} s ({k / t:.0f} Vcycle/s)')
    if not a.solo_modello:
        print(f'core RTL: ogni effetto uguale al modello; {m.conti}')
    if banco:
        esito = {'testo': banco.testo, 'fine': banco.fine, 'cicli': fine[0]}
        print(f'firmware: {esito}; fase 1: {ATTESO}: {"uguale" if esito == ATTESO else "DIVERSO"}')
        if esito != ATTESO and a.cicli >= ATTESO['cicli']:
            raise SystemExit(1)


if __name__ == '__main__':
    main()
