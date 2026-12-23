"""La corsia (`corsia-calendario/`, forma scelta: un gruppo da 8 posti, 4 copie, Lf 4, salto 4, banchi da 256) su lr10 vero
senza stato morto, con le memorie in 1 core su N (`o8-memorie/`). Una FPGA alla volta, un processo per configurazione.

Tutto è usato da fuori, nessun file di altri cambia: i pezzi e la divisione in core sono quelli di `o8-memorie/lr10.py`
(stesso W, stesso seme, `sposta=False`), la misura è `calendario_corsia.misura_fpga` con il calendario vincolato dai banchi
(`registri/calendario_vincolato.py`), come fa `registri/vincolo.py`. Una differenza sola: una catena di riporto va nella corsia intera
(`con_catene`), perché un SEND azzera il riporto; `divisione_con_corsia` la poteva spezzare.

Configurazione = P:K:N:SEME (P = FPGA). Uscita: --o/pP-kK-NN-sS.json. Con --senza si misura solo il motore senza corsia, con e senza
la priorità corretta (`migliora`): è il confronto giusto per il piano B 1 della corsia.
Con --disegno si salva anche il calendario finale, per `ricontrolla.py`.
Uso: venv-o8/python -I corsia_lr10.py PEZZI --o CARTELLA [--proc 1] [--senza] [--disegno CARTELLA] CONF ...
"""
import argparse
import collections
import concurrent.futures as cf
import gc
import json
import multiprocessing as mp
import os
import pickle
import resource
import sys
import time
import traceback
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'o8-memorie'), os.path.join(QUI, '..', 'corsia-calendario'),
                os.path.join(QUI, '..', 'corsia-calendario', 'registri')]
import lr10  # noqa: E402  (mette nel percorso i moduli della fase 2)
import o8  # noqa: E402
import calendario as CAL  # noqa: E402
import calendario_corsia as CC  # noqa: E402
import calendario_vincolato as CV  # noqa: E402
import compila  # noqa: E402
from lr10 import misura  # noqa: E402

VAR = 'gruppo:isa'
SERIE = {'Lf': 4, 'salto': 4, 'nf': 8, 'migliora': 10, 'affina': 30, 'pazienza': 8, 'migliora_affina': 2}   # la corsa Lf 4 di vincolo.py


class _Fatto(Exception):
    pass


class _Niente(list):
    """`calendario_corsia.ULTIMO` terrebbe in memoria un grafo in più: qui non tiene niente."""

    def __setitem__(self, *_a):
        pass


def con_catene(originale):
    """`divisione_con_corsia` sposta le istruzioni una a una; il SEND azzera il riporto (ISA §4, legame L14): se
    un'istruzione va nella corsia ci va tutta la sua catena di riporto."""
    def divisione(W, div, nodi, veloce, modo, nf):
        I, par = W.istr, {}
        prod = {d['rd']: k for k, d in enumerate(I) if d['rd'] is not None}

        def trova(k):
            while par.setdefault(k, k) != k:
                k = par[k]
            return k
        for k, d in enumerate(I):
            r = d['c'] if d['nome'] in ('ADDC', 'SUBB') else d['a'] if d['nome'] == 'GETC' else None
            if r in prod:
                par[trova(k)] = trova(prod[r])
        dentro = {trova(nodi[n].k) for n in veloce if nodi[n].tipo == 'op' and nodi[n].k in par}
        tutti = set(veloce) | {z.n for z in nodi if z.tipo == 'op' and z.k in par and trova(z.k) in dentro}
        return originale(W, div, nodi, tutti, modo, nf)
    return divisione


def _a_tempo(f, nome, tempi):
    def g(*x, **kw):
        t = time.time()
        try:
            return f(*x, **kw)
        finally:
            tempi[nome] = tempi.get(nome, 0) + time.time() - t
    return g


def disegno(P, R, div, esporta):
    """Il calendario finale in forma semplice, senza gli archi: `ricontrolla.py` li rifà da W."""
    A = CV.ULTIMO[id(P)] if any(z.core >= R.base for z in P.nodi) else {'posto': {}, 'porta': {}, 'banco': {}}
    return {'nodi': [(z.tipo, z.core, z.dest, z.k, z.x, z.t) for z in P.nodi], 'NX': div.NX, 'NY': div.NY,
            'mem_core': dict(div.mem_core), 'esporta': esporta, 'L': R.L, 'Lf': R.Lf, 'nf': R.nf, 'salto': R.salto,
            'posto': A['posto'], 'porta': A['porta'], 'banco': A['banco'], 'posti': CV.OPZ.posti, 'prof': CV.OPZ.prof}


def salva(dove, x):
    with open(dove + '.parte', 'wb') as f:       # un file a metà non deve sembrare un calendario
        pickle.dump(x, f, protocol=pickle.HIGHEST_PROTOCOL)
    os.replace(dove + '.parte', dove)


def numeri_corsia(P, R):
    """quanto lavora la corsia nel calendario finale"""
    base = R.base
    n = collections.Counter(z.tipo for z in P.nodi if z.core >= base)
    carico = collections.Counter(z.core for z in P.nodi if z.core < base)
    return {'corsia_nodi': sum(n.values()), 'corsia_tipi': dict(n),
            'core_che_mandano': len({z.core for z in P.nodi if z.tipo in CC.INVII and z.core < base <= z.dest}),
            'core_che_ricevono': len({z.dest for z in P.nodi if z.tipo in CC.INVII and z.dest < base <= z.core}),
            'carico_max_normale': max(carico.values()), 'send': sum(1 for z in P.nodi if z.tipo in CC.INVII)}


def misura_una(W, div, L, esporta, P0, a, senza, dove):
    out = {'nodi_oggi': len(P0.nodi), 'vcpl_oggi': P0.vcpl}
    if senza:
        P = CC.piano_senza_calendario(W, div, L, esporta)
        R = CC.Regole(P, div.NX, div.NY, L, a.Lf, a.nf, a.salto, 'isa', a.salto_ff)
        v, storia = CC.migliora(P, R, 'gruppo', a.migliora)
        assert storia[0] == P0.vcpl, (storia[0], P0.vcpl)
        assert not CC.verifica(P, R, 'gruppo', v)
        if dove:
            salva(dove, dict(disegno(P, R, div, esporta), vcpl=v))
        return dict(out, vcpl=v, giri=storia)
    finali, tempi = [], {}
    affina, CC.calendario_lista = CC.affina, CV.calendario_vincolato
    CC.ULTIMO = _Niente()
    CC.divisione_con_corsia = con_catene(CC.divisione_con_corsia)

    def con_controllo(*x, **kw):
        r = affina(*x, **kw)
        v, _nk, _st, P, R = r
        err, regs, mancanti = CV.verifica_banchi(P, R)
        assert not err and not mancanti, (err, mancanti)
        finali.append(dict(numeri_corsia(P, R), vcpl=v, registri_max_banco=max(regs.values()), registri_somma=sum(regs.values())))
        if dove:
            salva(dove, dict(disegno(P, R, div, esporta), vcpl=v))
        return r
    CC.affina = con_controllo
    for nome in ('insieme_veloce', 'affina', 'migliora', 'piano_senza_calendario'):    # dove va il tempo
        setattr(CC, nome, _a_tempo(getattr(CC, nome), nome, tempi))
    m = CC.misura_fpga(W, div, L, esporta, P0, a)
    v = m['varianti'][VAR]
    for x in (v['verifica'], v['migliorato']['verifica'], v['affinato']['verifica'], m['oggi_migliorato']['verifica']):
        assert not x, x
    assert len(finali) == 1 and finali[0]['vcpl'] == v['affinato']['vcpl']
    return dict(out, **finali[0], tempi={x: round(y) for x, y in tempi.items()}, vcpl_oggi_migliorato=m['oggi_migliorato']['vcpl'], vcpl_lista=v['vcpl_corsia'],
                vcpl_b1=v['migliorato']['vcpl'], limite=v['affinato']['limite'], limite_primo=v['limite'],
                passi=v['affinato']['passi'], giri=v['migliorato']['giri'],
                modello=m['modello_riga'], modello_passi=m['modello_passi'], tolti=v['tolti'])


def una(t, o):
    p, conf = t.split(':', 1)
    conf = misura.leggi_conf(conf)
    conf = dict(conf, fpga=int(p), nome=f'p{p}-{conf["nome"]}', Lf=o.Lf, salto=o.salto, nf=o.nf)
    if o.senza:
        conf['nome'] += '-senza'
    opzioni = {x: getattr(o, x) for x in SERIE}
    conf['nome'] += ''.join(f'-{x}{y}' for x, y in opzioni.items() if y != SERIE[x])    # un piano B non copre la corsa buona
    CV.OPZ.posti = CV.OPZ.porte = CV.PB = o.nf   # banchi: uno per porta d'arrivo e uno per posto
    a = types.SimpleNamespace(L=misura.L, Lf=o.Lf, nf=o.nf, salto=o.salto, salto_ff=1, varianti=[VAR], migliora=o.migliora,
                              affina=o.affina, migliora_affina=o.migliora_affina, pazienza=o.pazienza, da_gruppo=False, registri=False)
    t0 = time.time()
    gc.disable()                                 # grafi senza cerchi: li libera il conto dei riferimenti
    W, esporta = lr10.programma(o.pezzi, p)
    o8.usa(conf['N'], conf['seme'])
    fatte, originale = [], compila.pianifica
    gia = os.path.join(QUI, '..', 'o8-memorie', 'risultati', 'lr10sm', f"p{p}-k{conf['k']}-N{conf['N']}-s{conf['seme']}.json")
    gia = json.load(open(gia))['vcpl'] if os.path.exists(gia) else None
    dove = os.path.join(o.disegno, conf['nome'] + '.pkl') if o.disegno else None

    def avvolta(W, div, L, esporta=None, solo_conto=False):
        P0 = originale(W, div, L, esporta, solo_conto)
        if solo_conto:
            return P0
        if gia is not None and gia != P0.vcpl:   # stesso programma e stessa divisione delle corse di O8
            raise RuntimeError(f'VCPL senza corsia {P0.vcpl}, in o8-memorie {gia}')
        fatte.append(misura_una(W, div, L, esporta, P0, a, o.senza, dove))
        raise _Fatto                             # il programma del motore di oggi non serve
    compila.pianifica = avvolta
    try:
        compila.compila(W, k=conf['k'], L=misura.L, tab=misura.TAB, lut=True, esporta=esporta, sposta=False)
        raise RuntimeError('nessuna misura')
    except _Fatto:
        out = dict(conf, **fatte[0])
    except (compila.ErroreCompila, CAL.ErroreCalendario, compila.ErroreDividi, CV.ErroreTetto) as e:   # non sta: è un risultato
        out = dict(conf, errore=f'{type(e).__name__}: {str(e)[:300]}')
    out['secondi'] = round(time.time() - t0, 1)
    out['picco_mib'] = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024
    out['opzioni'], out['controllo_o8'] = opzioni, 'uguale' if gia is not None else 'non misurato in o8-memorie'
    with open(os.path.join(o.o, conf['nome'] + '.json'), 'w') as f:
        json.dump(out, f, indent=1)
    return json.dumps({x: out[x] for x in ('nome', 'vcpl_oggi', 'vcpl_oggi_migliorato', 'vcpl_lista', 'vcpl_b1', 'vcpl', 'limite',
                                           'errore', 'secondi', 'picco_mib') if x in out})


def main():
    a = argparse.ArgumentParser()
    a.add_argument('pezzi')
    a.add_argument('conf', nargs='+')
    a.add_argument('--o', required=True)
    a.add_argument('--proc', type=int, default=1)
    a.add_argument('--senza', action='store_true')
    a.add_argument('--disegno')
    for x, y in SERIE.items():
        a.add_argument('--' + x.replace('_', '-'), type=int, default=y)
    o = a.parse_args()
    for c in (o.o, o.disegno):
        if c:
            os.makedirs(c, exist_ok=True)
    persi = []
    with cf.ProcessPoolExecutor(o.proc, mp_context=mp.get_context('spawn'), max_tasks_per_child=1) as p:
        attese = {p.submit(una, t, o): t for t in o.conf}
        for x in cf.as_completed(attese):
            try:
                print(x.result(), flush=True)
            except Exception:                    # un guasto o un processo ucciso: si dice quale manca
                traceback.print_exc()
                persi.append(attese[x])
    if persi:
        raise SystemExit(f'configurazioni senza numeri: {persi}')


if __name__ == '__main__':
    main()
