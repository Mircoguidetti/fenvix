"""Come `esegui.py --a-caso`, per i chip troppo grandi per farlo insieme (lr10 intero): prima corre il modello, da solo in un
processo, poi l'interprete, da solo in un altro; tutti e due scrivono su disco ogni ciclo, e alla fine si confrontano i due file.

Uso: python esegui_grande.py CHIP.fnx NOME --tolti NOME.tolti.txt --cicli N --a-caso SEME [--ogni K]
CHIP.fnx è il chip dato al compilatore, non quello riscritto (NOME.lavoro/chip.fnx): così si provano anche stato morto e catene. Il programma non
deve avere letture anticipate: sarebbero registri che nel chip non ci sono, e a caso non si possono mettere uguali. Ingressi a caso a ogni ciclo e
registri a caso ogni K cicli (0: solo all'inizio): il valore dipende solo da seme, ciclo e nome, quindi è lo stesso nelle due corse. Dello stato tolto
si guardano solo i nomi. L'interprete è nel modo `tabella`, più lento ma senza codice Python generato: con quello lr10 è stato fermato a 12,94 GB.
Se non cambia niente la prova non vale.
"""
import argparse
import os
import pickle
import random
import sys
import time

import percorsi  # noqa: F401
import esegui
import fnx
import interprete
import modello_rif
import processi as PR
import veloce


def a_caso(seme, c, nome, w):
    return random.Random(f'{seme} {c} {nome}').getrandbits(w)


def _corri(ingressi, registri, metti, passo, cicli, seme, ogni, uscita):
    """ingressi, registri: {nome: larghezza}. passo(valori) -> (uscite, stato). Una riga per ciclo nel file."""
    with open(uscita, 'wb') as h:
        pickle.dump((ingressi, registri), h)
        for c in range(cicli):
            messi = {n: a_caso(seme, c, n, w) for n, w in registri.items()} if c == 0 or (ogni and c % ogni == 0) else {}
            for n, v in messi.items():
                metti(n, v)
            uscite, stato = passo({n: a_caso(seme, c, n, w) for n, w in ingressi.items()})
            pickle.dump((messi, uscite, stato), h, protocol=4)


def modello(a):
    nome, uscita, *resto = a
    p = modello_rif.Programma.da_file(nome)
    m = veloce.Macchina(p)

    def passo(val):
        m.scrivi_ingressi(val)
        s = m.vcycle()
        return s['uscite'], {**s['registri'], **s['memorie']}
    _corri({n: d['w'] for n, d in p.ingressi.items()}, {n: d['w'] for n, d in p.registri.items()},
           lambda n, v: esegui.scrivi_registro(m, p, n, v), passo, *resto, uscita)
    return f'VCPL {p.vcpl}, F {p.F}, core {len(p.core)}'


def verita(a):
    nome, uscita, *resto = a
    with open(nome, encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read())
    rif, di = interprete.Interprete(f, 'tabella'), {d['nome']: i for i, d in f.regs.items()}

    def passo(val):
        rif.imposta(val)
        uscite = rif.valuta()
        rif.fronte()
        return uscite, {**rif.stato(), **{n: rif.R[i] for n, i in di.items()}}
    _corri({n: w for _i, n, w in f.ingressi}, {d['nome']: d['larghezza'] for d in f.regs.values()},
           lambda n, v: rif.R.__setitem__(di[n], v), passo, *resto, uscita)
    return f'{len(f.nodi)} operazioni, {len(f.regs)} registri, {len(f.mems)} memorie'


def confronta(file_m, file_v, cicli, tolti=()):
    with open(file_m, 'rb') as a, open(file_v, 'rb') as b:
        (ing_m, reg_m), (ing_v, reg_v) = pickle.load(a), pickle.load(b)
        # un ingresso che non legge nessuno può mancare nel programma; un registro solo se è stato tolto
        reg_v = {n: w for n, w in reg_v.items() if n not in tolti}
        if reg_m != reg_v or any(ing_v.get(n) != w for n, w in ing_m.items()):
            raise esegui.Diverso(f'nomi o larghezze diversi fra programma e chip: {sorted(set(reg_m.items()) ^ set(reg_v.items()))[:5]}')
        prima, cambiati, valori = {}, set(), {}
        for c in range(cicli):
            (messi, uscite, stato), (messi_v, uscite_v, stato_v) = pickle.load(a), pickle.load(b)
            messi_v, stato_v = ({n: v for n, v in x.items() if n not in tolti} for x in (messi_v, stato_v))
            if messi != messi_v or stato.keys() != stato_v.keys():
                raise esegui.Diverso(f'ciclo {c}: le due corse non hanno lo stesso stato: {sorted(stato.keys() ^ stato_v.keys())[:5]}')
            diversi = [n for n, v in stato_v.items() if stato[n] != v] + [n for n, v in uscite_v.items() if uscite.get(n) != v]
            if diversi:
                raise esegui.Diverso(f'ciclo {c}: {len(diversi)} valori diversi, per esempio {diversi[:5]}')
            for n, v in uscite_v.items():
                valori.setdefault(n, set()).add(v)
            prima.update(messi)                               # messo dalla prova: non conta come cambiato
            cambiati |= {n for n, v in stato.items() if n in prima and prima[n] != v}
            prima = stato
    if not cambiati:
        raise esegui.Diverso('in tutta la corsa non cambia niente: la prova non vale')
    return {'cicli': cicli, 'registri': len(reg_m), 'registri_cambiati': len(cambiati & reg_m.keys()), 'memorie': len(stato) - len(reg_m),
            'memorie_cambiate': len(cambiati - reg_m.keys()), 'uscite': len(valori), 'uscite_cambiate': sum(len(v) > 1 for v in valori.values())}


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('fnx')
    a.add_argument('nome')
    a.add_argument('--tolti')
    a.add_argument('--cicli', type=int, default=60)
    a.add_argument('--a-caso', type=int, required=True)
    a.add_argument('--ogni', type=int, default=0)
    x = a.parse_args()
    tolti = set(open(x.tolti, encoding='utf-8').read().split('\n')) if x.tolti else set()
    file_ = {fun: f'{x.nome}.lavoro/corsa-{fun.__name__}.pkl' for fun in (modello, verita)}
    try:
        for fun, uscita in file_.items():
            t = time.time()
            (_a, r), = PR.in_processi(fun, [(x.nome if fun is modello else x.fnx, uscita, x.cicli, x.a_caso, x.ogni)], 1, lambda _a: fun.__name__)
            print(f'{fun.__name__}: {r}; {time.time() - t:.0f} s', flush=True)
        print('UGUALE all\'interprete a ogni ciclo:', confronta(*file_.values(), x.cicli, tolti))
    except (esegui.Diverso, PR.ErroreProcesso) as e:
        sys.exit(f'DIVERSO: {e}')
    finally:
        for n in file_.values():
            if os.path.exists(n):
                os.remove(n)


if __name__ == '__main__':
    main()
