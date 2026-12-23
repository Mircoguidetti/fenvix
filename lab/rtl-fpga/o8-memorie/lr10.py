"""O8 su lr10 vero (N4-MEMORIA.md §5, A3): le memorie solo in 1 core su N, una FPGA alla volta.

I pezzi (FNX-IR e caselle di ogni FPGA) sono quelli di `lr10-fnxir/pezzi_lr10.py prepara`; la compilazione è la stessa
di `pezzi_lr10.py compila` fino a prima dello spostamento degli alberi (`sposta=False`, metà del tempo), con la divisione
in core di `o8.py`. Il numero da confrontare è quindi il loro `vcpl_prima`.
Configurazione = P:K:N:SEME (P = FPGA). Uscita: --o/pP-kK-NN-sS.json con gli stessi numeri di `misura.py`.
Uso: venv-o8/python -I lr10.py PEZZI --o CARTELLA [--proc 3] CONF ...
"""
import argparse
import concurrent.futures as cf
import json
import multiprocessing as mp
import os
import pickle
import resource
import sys
import time
import traceback

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import misura  # noqa: E402  (mette nel percorso i moduli della fase 2)
import o8  # noqa: E402
import bilancia  # noqa: E402
import calendario as CAL  # noqa: E402
import compila  # noqa: E402
import fnx  # noqa: E402
import legalizza  # noqa: E402


def programma(cartella, p):
    """(W, esporta) della FPGA p, come `pezzi_lr10.compila_uno`; tenuto sul disco per le corse dopo."""
    nome = os.path.join(cartella, f'w{p}.pkl')
    if not os.path.exists(nome):
        with open(os.path.join(cartella, f'p{p}.fnx')) as f:
            W, _b = bilancia.bilancia(legalizza.legalizza(fnx.leggi_testo(f.read())))
        with open(os.path.join(cartella, f'p{p}.caselle.pkl'), 'rb') as f:
            caselle = pickle.load(f)
        esporta = {x: caselle[(s['nome'], j)] for s in W.stato.values() for j, x in enumerate(s['parole'])
                   if (s['nome'], j) in caselle}
        with open(f'{nome}.{os.getpid()}', 'wb') as f:
            pickle.dump((W, esporta), f, protocol=pickle.HIGHEST_PROTOCOL)
        os.replace(f'{nome}.{os.getpid()}', nome)
    with open(nome, 'rb') as f:
        return pickle.load(f)


def una(t, pezzi, uscita):
    p, conf = t.split(':', 1)
    conf = misura.leggi_conf(conf)
    conf = dict(conf, fpga=int(p), nome=f'p{p}-{conf["nome"]}')
    t0 = time.time()
    W, esporta = programma(pezzi, p)
    o8.usa(conf['N'], conf['seme'])
    compila._compila_divisione = misura._con_parti
    try:
        doc, prog, info = compila.compila(W, k=conf['k'], L=misura.L, tab=misura.TAB, lut=True, esporta=esporta, sposta=False)
        out = misura.numeri(conf, doc, prog, [info], time.time() - t0)
    except (compila.ErroreCompila, CAL.ErroreCalendario, compila.ErroreDividi) as e:   # una forma che non sta è un risultato
        out = dict(conf, errore=f'{type(e).__name__}: {str(e)[:300]}', secondi=round(time.time() - t0, 1))
    out['picco_mib'] = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024
    with open(os.path.join(uscita, conf['nome'] + '.json'), 'w') as f:
        json.dump(out, f, indent=1)
    return json.dumps({x: out[x] for x in ('nome', 'vcpl', 'errore', 'send', 'secondi', 'picco_mib') if x in out})


def main():
    a = argparse.ArgumentParser()
    a.add_argument('pezzi')
    a.add_argument('conf', nargs='+')
    a.add_argument('--o', required=True)
    a.add_argument('--proc', type=int, default=3)
    o = a.parse_args()
    os.makedirs(o.o, exist_ok=True)
    persi = []
    with cf.ProcessPoolExecutor(o.proc, mp_context=mp.get_context('spawn'), max_tasks_per_child=1) as p:
        attese = {p.submit(una, t, o.pezzi, o.o): t for t in o.conf}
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
