"""Prepara una FPGA di lr10 per `corsia.cpp`: stesso programma W e stessa divisione in core di `o8-memorie/lr10.py` (KaHyPar e memorie in 1
core su N, usati da fuori), scritti in un file di interi. Accanto, in .div.pkl, quello che serve a `ricontrolla.py`.
Configurazione = P:K:N:SEME. Uscite: --o/pP-kK-NN-sS.bin e .div.pkl. Una già fatta non si rifà.
Uso: venv-o8/python -I prepara.py PEZZI --o CARTELLA [--proc 2] CONF ...
"""
import argparse
import array
import concurrent.futures as cf
import multiprocessing as mp
import os
import pickle
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'o8-memorie'))
import lr10  # noqa: E402  (mette nel percorso i moduli della fase 2)
import lut  # noqa: E402

CAMPI = ('a', 'b', 'c', 'd')


def intero(W, esporta, div):
    """W e la divisione come numeri a 32 bit, nell'ordine che `corsia.cpp` legge."""
    I = W.istr
    stato = [(x, n) for s in W.stato.values() for x, n in zip(s['parole'], s['next'])]   # l'ordine di `calendario.pianifica`
    nv = len(W.origine)
    genere = [0] * nv
    for d in I:
        if d['nome'] == 'SET':
            genere[d['rd']] = 1
    for d in W.ingressi.values():
        for x in d['parole']:
            genere[x] = 2
    for x, _n in stato:
        genere[x] = 3
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    mem = {m: i for i, m in enumerate(W.memorie)}
    a = array.array('i', [div.NX, div.NY, nv] + genere + [int(x in uscite) for x in range(nv)])
    ops = [(k, d) for k, d in enumerate(I) if d['nome'] != 'SET']
    a.extend([len(mem), len(ops)])
    for k, d in ops:
        legge = [d[f] for f in CAMPI if f in d]
        riporto = d['c'] if d['nome'] in ('ADDC', 'SUBB') else d['a'] if d['nome'] == 'GETC' else -1
        a.extend([div.core[k], -1 if d['rd'] is None else d['rd'], {'LLD': 1, 'LST': 2}.get(d['nome'], 0),
                  mem[d['mem']] if 'mem' in d else -1, riporto, len(legge)] + legge + [-1] * (4 - len(legge)))
    a.append(len(stato))
    for x, n in stato:
        a.extend([x, n, int(x in (esporta or {}))])
    assert a.itemsize == 4
    return a


def una(t, pezzi, uscita):
    p, conf = t.split(':', 1)
    conf = lr10.misura.leggi_conf(conf)
    nome = os.path.join(uscita, f'p{p}-{conf["nome"]}')
    if os.path.exists(nome + '.bin'):
        return f'{nome}: già fatto'
    W, esporta = lr10.programma(pezzi, p)
    W = lut.fondi(W)[0]
    div = lr10.o8.fa_dividi(conf['N'], conf['seme'])(W, conf['k'])
    assert max(div.core.values()) < 1 << 16
    with open(nome + '.div.pkl', 'wb') as f:
        pickle.dump({'NX': div.NX, 'NY': div.NY, 'mem_core': dict(div.mem_core)}, f)
    with open(nome + '.bin.parte', 'wb') as f:
        intero(W, esporta, div).tofile(f)
    os.replace(nome + '.bin.parte', nome + '.bin')
    return f'{nome}: fatto'


def main():
    a = argparse.ArgumentParser()
    a.add_argument('pezzi')
    a.add_argument('conf', nargs='+')
    a.add_argument('--o', required=True)
    a.add_argument('--proc', type=int, default=2)
    o = a.parse_args()
    os.makedirs(o.o, exist_ok=True)
    with cf.ProcessPoolExecutor(o.proc, mp_context=mp.get_context('spawn'), max_tasks_per_child=1) as p:
        for x in cf.as_completed([p.submit(una, t, o.pezzi, o.o) for t in o.conf]):
            print(x.result(), flush=True)


if __name__ == '__main__':
    main()
