"""Compila un chip con le memorie dove le mette il compilatore di oggi o solo in 1 core su N, e scrive i numeri.

Il compilatore della fase 2 è usato da fuori (`o8.py`). La parte comune (catene, letture anticipate, divisione fra FPGA,
legalizzazione) si fa una volta sola e si salva in --fronte; poi ogni configurazione gira in un processo suo, che legge
una FPGA alla volta (memoria), dalla divisione in core fino al documento unito, con `compila_fpga.sposta_piu_lente` e
`compila_fpga.unisci` di oggi, non copiati.

Configurazione = K:N:SEME: 256:0:1 (compilatore di oggi, posti veloci), 256:4:1 (memorie in 1 core su 4),
256:oggi:1 (compilatore di oggi com'è). Uscite in --o: k256-N4-s1.json (numeri), .memorie.tsv (dove sta ogni memoria) e, con
--programmi, il programma per il modello. Una configurazione che non sta scrive il suo errore; una che si perde (processo
ucciso) fa uscire con errore.
Uso: venv-o8/python -I misura.py CHIP.fnx --F 8 --fronte CARTELLA --o CARTELLA [--proc 2] [--programmi CARTELLA] CONF ...
"""
import argparse
import collections
import concurrent.futures as cf
import copy
import gc
import hashlib
import json
import multiprocessing as mp
import os
import pickle
import sys
import time
import traceback
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import o8  # noqa: E402
import calendario as CAL  # noqa: E402
import compila  # noqa: E402
import compila_fpga as CF  # noqa: E402
import fnx  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402
sys.path.append(os.path.join(QUI, '..', 'fase3', 'programmi'))
import compila_v2 as V2  # noqa: E402

L = 14
TAB = ISA.leggi_tabella()
_divisione_vera = compila._compila_divisione


def _con_parti(W, div, L_, tab, esporta, con_piano=False):
    """`compila._compila_divisione` di oggi, più i registri che servirebbero nelle due parti dell'ISA v2 (pipeline e
    rete) con l'allocatore di `compila_v2.py`, contati su una copia del piano senza tetto."""
    doc, prog, info = _divisione_vera(W, div, L_, tab, esporta, con_piano=True)
    P = copy.copy(info['piano'])
    P.reg, P.registri_usati, P.parti = {}, {}, {}
    r_vero, V2.R = V2.R, 1 << 21                 # senza tetto: si conta quanti ne servirebbero
    try:
        V2.alloca_v2(P, W, 1 << 20, True)
    finally:
        V2.R = r_vero
    info['parti'] = P.parti
    if not con_piano:
        info.pop('piano')
    return doc, prog, info


def leggi_conf(t):
    k, N, seme = t.split(':')
    N = N if N == 'oggi' else int(N)
    return {'nome': f'k{k}-N{N}-s{seme}', 'N': N, 'k': int(k), 'seme': int(seme)}


def numeri(conf, doc, prog, infos, secondi):
    """I numeri di una configurazione, letti dal programma finito (istruzioni decodificate), non dalla divisione."""
    per_core = {}
    for (p, c), parole in prog.items():
        n = collections.Counter(ISA.decodifica(TAB, x)[0] for x in parole)
        per_core[(p, c)] = n
    con_mem = sorted({(m['fpga'], m['core']) for m in doc['memorie'].values()})
    usa_mem = sorted(pc for pc, n in per_core.items() if n['LLD'] + n['LST'])
    if set(usa_mem) - set(con_mem):
        raise RuntimeError('LLD o LST in un core senza memorie')
    parole = collections.Counter()
    for m in doc['memorie'].values():
        parole[(m['fpga'], m['core'])] += m['profondita'] * m['parole_per_voce']
    out = dict(conf, F=doc['F'], NX=doc['NX'], NY=doc['NY'], W=doc['W'], vcpl=doc['vcpl'],
               vcpl_fpga=[i['vcpl'] if i else 0 for i in infos], secondi=round(secondi, 1),
               memorie=len(doc['memorie']),
               core_con_memoria_fpga=[sum(1 for p, _c in con_mem if p == q) for q in range(doc['F'])],
               parole_memoria_max=max(parole.values(), default=0),
               istruzioni=sum(sum(n.values()) for n in per_core.values()),
               parole_programma_max=max(len(x) for x in prog.values()),
               lld_lst=sum(n['LLD'] + n['LST'] for n in per_core.values()),
               lld_lst_max=max((n['LLD'] + n['LST'] for n in per_core.values()), default=0),
               send=sum(n['SEND'] for n in per_core.values()),
               xsend_max=max(n['XSEND'] for n in per_core.values()), core_usati=len(per_core),
               parole_programma_max_mem=max((len(prog[pc]) for pc in usa_mem), default=0),
               registri_max=max(max(i['registri'].values()) for i in infos if i),
               pipeline_max=max(a for i in infos if i for a, _b in i['parti'].values()),
               rete_max=max(b for i in infos if i for _a, b in i['parti'].values()),
               core_oltre_v2=sum(1 for i in infos if i for a, b in i['parti'].values() if a > 1792 or b > 256),
               riparto=[p for p, i in enumerate(infos) if i and 'riparto_registri' in i],
               km1_kahypar=[i['km1'] if i else 0 for i in infos])   # prima di muovere le memorie: per il traffico c'è `send`
    if conf['N'] not in (0, 'oggi'):             # la regola: niente memorie, `LLD` o `LST` fuori dai core con memoria
        ammessi = set(o8.posti_memoria(conf['k'], doc['NX'], doc['NY'], conf['N']))
        fuori = {pc for pc in con_mem + usa_mem if pc[1] not in ammessi}
        if fuori or len(ammessi) != conf['k'] // conf['N'] or out['parole_memoria_max'] > o8.W_MEM:
            raise RuntimeError(f'memorie fuori dai core con memoria: {sorted(fuori)[:5]}')
    return out


class Pigri:
    """I programmi legalizzati (W, esporta) delle FPGA, letti dal disco uno alla volta."""

    def __init__(self, cartella, F):
        self.cartella, self.F = cartella, F

    def __len__(self):
        return self.F

    def __getitem__(self, p):
        if not 0 <= p < self.F:
            raise IndexError(p)
        with open(os.path.join(self.cartella, f'w{p}.pkl'), 'rb') as f:
            return pickle.load(f)


def una(t, o):
    conf = leggi_conf(t)
    nome = os.path.join(o.o, conf['nome'])
    t0 = time.time()
    with open(os.path.join(o.fronte, 'unione.pkl'), 'rb') as f:
        u = pickle.load(f)
    try:
        o8.usa(conf['N'], conf['seme'])
        compila._compila_divisione = _con_parti
        Ws, k = Pigri(o.fronte, u['F']), conf['k']
        if u['F'] == 1:
            doc, prog, info = compila.compila(Ws[0][0], k=k, L=L, tab=TAB)
            infos, spostate, prima = [info], [], [info['sposta']['vcpl_prima']]
        else:
            ris = []
            for p in range(u['F']):
                x = Ws[p]
                ris.append(compila.compila(x[0], k=k, L=L, tab=TAB, esporta=x[1], sposta=False) if x else None)
                del x
                gc.collect()
            prima = [r[2]['vcpl'] if r else 0 for r in ris]
            spostate = CF.sposta_piu_lente(Ws, ris, k, L, TAB, True)
            doc, prog, _s = CF.unisci(u['g'], u['d'], [None] * u['F'], ris, u['caselle'])
            infos = [r[2] if r else None for r in ris]
        out = numeri(conf, doc, prog, infos, time.time() - t0)
        out['vcpl_fpga_prima_dello_spostamento'] = prima
        out['spostate'] = [(p, i['vcpl_prima'], i['vcpl_dopo'], ten) for p, i, ten in spostate]
        with open(nome + '.memorie.tsv', 'w') as f:
            f.write('fpga\tcore\tparole\tnome\n')
            for n, m in sorted(doc['memorie'].items()):
                f.write(f"{m['fpga']}\t{m['core']}\t{m['profondita'] * m['parole_per_voce']}\t{n}\n")
        if o.programmi:
            modello_rif.scrivi_file(os.path.join(o.programmi, conf['nome']), doc, prog, TAB)
    except (compila.ErroreCompila, CAL.ErroreCalendario, compila.ErroreDividi) as e:   # una forma che non sta è un risultato
        out = dict(conf, errore=f'{type(e).__name__}: {str(e)[:300]}', secondi=round(time.time() - t0, 1))
    out['sha_fnx'] = u['sha']
    with open(nome + '.json', 'w') as f:
        json.dump(out, f, indent=1)
    return json.dumps({x: out[x] for x in ('nome', 'vcpl', 'vcpl_fpga', 'errore', 'secondi') if x in out})


class _Fatto(Exception):
    pass


def fronte(testo, F, cartella):
    """Fa girare `compila_fpga` fino ai programmi legalizzati di ogni FPGA e li salva (F > 1), senza copiarne il codice:
    la compilazione dei pezzi non fa niente e ci si ferma all'unione. `unisci` legge solo i registri del chip, la FPGA
    di ogni registro e le caselle."""
    os.makedirs(cartella, exist_ok=True)
    f = fnx.leggi_testo(testo)
    u = {'F': F, 'sha': hashlib.sha256(testo.encode()).hexdigest()[:16], 'g': None, 'd': None, 'caselle': None}

    def segna(Ws, _ris, *_a, **_k):
        for p, x in enumerate(Ws):
            with open(os.path.join(cartella, f'w{p}.pkl'), 'wb') as h:
                pickle.dump(x, h, protocol=pickle.HIGHEST_PROTOCOL)
        return []

    def ferma(g, d, _pezzi, _ris, caselle):
        u.update(g=types.SimpleNamespace(regs=g.regs), d=types.SimpleNamespace(fpga_reg=d.fpga_reg), caselle=caselle)
        with open(os.path.join(cartella, 'anticipato.fnx'), 'w') as h:
            h.write(g.testo())
        raise _Fatto
    if F == 1:
        segna([(CF.prepara(f), None)], None)
    else:
        vere = compila.compila, CF.sposta_piu_lente, CF.unisci
        compila.compila, CF.sposta_piu_lente, CF.unisci = (lambda *a, **k: None), segna, ferma
        try:
            CF.compila_fpga(f, F, k=1, L=L)
        except _Fatto:
            pass
        finally:
            compila.compila, CF.sposta_piu_lente, CF.unisci = vere
    with open(os.path.join(cartella, 'unione.pkl'), 'wb') as h:
        pickle.dump(u, h, protocol=pickle.HIGHEST_PROTOCOL)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('conf', nargs='+')
    a.add_argument('--F', type=int, default=1)
    a.add_argument('--fronte', required=True)
    a.add_argument('--o', required=True)
    a.add_argument('--proc', type=int, default=2)
    a.add_argument('--programmi')
    o = a.parse_args()
    for c in (o.o, o.programmi):
        if c:
            os.makedirs(c, exist_ok=True)
    t0 = time.time()
    contesto = mp.get_context('spawn')           # processi puliti: niente memoria in comune con la parte comune
    testo = open(o.fnx).read()
    if not os.path.exists(os.path.join(o.fronte, 'unione.pkl')):
        with cf.ProcessPoolExecutor(1, mp_context=contesto) as p:
            p.submit(fronte, testo, o.F, o.fronte).result()
        print(f'parte comune: {time.time() - t0:.0f} s', flush=True)
    with open(os.path.join(o.fronte, 'unione.pkl'), 'rb') as f:
        u = pickle.load(f)
    if (u['F'], u['sha']) != (o.F, hashlib.sha256(testo.encode()).hexdigest()[:16]):
        raise SystemExit(f'{o.fronte} è di un altro chip o di un altro F')
    del testo, u
    persi = []
    with cf.ProcessPoolExecutor(o.proc, mp_context=contesto, max_tasks_per_child=1) as p:
        attese = {p.submit(una, t, o): t for t in o.conf}
        for x in cf.as_completed(attese):
            try:
                print(x.result(), flush=True)
            except Exception:                    # un guasto o un processo ucciso: si dice quale configurazione manca
                traceback.print_exc()
                persi.append(attese[x])
    print(f'in tutto {time.time() - t0:.0f} s', flush=True)
    if persi:
        raise SystemExit(f'configurazioni senza numeri: {persi}')


if __name__ == '__main__':
    main()
