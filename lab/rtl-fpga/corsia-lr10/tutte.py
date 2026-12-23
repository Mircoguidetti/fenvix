"""Tutte le corse: per ogni configurazione P:K:N:SEME prepara la divisione (`prepara.py`), cerca il calendario con `corsia.cpp` e lo
ricontrolla con `ricontrolla.py`. Un file JSON per corsa in risultati/, scritto solo se il ricontrollo dà zero errori; una corsa già fatta non si
rifà. Con P:K:N:SEME:senza niente corsia, solo la priorità corretta (30 giri).

La ricerca è la stessa per tutte: si parte da una corsia vuota, a ogni passo ci vanno le catene critiche dei C nodi che finiscono più tardi, 3 giri di
priorità per passo, fine dopo 40 passi senza migliorare; C 16. Scelta provando le FPGA 5 e 6 a 315 core:
C 4 chiede 1,7-2,8 volte il tempo e dà quasi lo stesso (1.566 contro 1.578 e 2.202 contro 2.194).
Dove la forma senza corsia è già in o8-memorie, il VCPL di partenza deve essere uguale.
Uso: venv-o8/python -I tutte.py CORSIA PEZZI CARTELLA [--divisioni 1] [--ricerche 3] CONF ...
"""
import argparse
import concurrent.futures as cf
import json
import os
import subprocess
import sys
import traceback

QUI = os.path.dirname(os.path.abspath(__file__))
RIS = os.path.join(QUI, 'risultati')
CATENE = (16,)
PY = [sys.executable, '-I', '-B']


def corri(*c):
    r = subprocess.run(list(map(str, c)), capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'{c[0]} esce con {r.returncode}: {r.stdout[-300:]} {r.stderr[-300:]}')
    return r.stdout


def leggi(t):
    p, k, N, s, *resto = t.split(':')
    if resto not in ([], ['senza']):
        raise SystemExit(f'configurazione {t}')
    return {'fpga': int(p), 'k': int(k), 'N': int(N), 'seme': int(s)}, bool(resto), f'p{p}-k{k}-N{N}-s{s}', '-senza' if resto else ''


def cerca(t, o):
    conf, senza, base, coda = leggi(t)
    b, cal = os.path.join(o.cartella, base), os.path.join(o.cartella, base + coda + '.cal')
    if senza:
        prove = [json.loads(corri(o.corsia, b + '.bin', cal, '--giri', 30))]
        m = prove[0]
    else:
        prove = [json.loads(corri(o.corsia, b + '.bin', f'{b}-c{c}.cal', '--giri', 5, '--passi', 400, '--giri-passo', 3, '--pazienza', 40, '--catene', c))
                 for c in CATENE]
        m = min(prove, key=lambda x: x['vcpl'])
        for x in prove:
            nome = f"{b}-c{x['catene']}.cal"
            os.replace(nome, cal) if x is m else os.remove(nome)
    if (m['Lf'], m['salto'], m['nf']) != (4, 4, 8):
        raise RuntimeError(f'{t}: forma della corsia {m}')
    oggi = prove[0]['giri'][0]
    o8 = os.path.join(QUI, '..', 'o8-memorie', 'risultati', 'lr10sm', base + '.json')
    gia = json.load(open(o8))['vcpl'] if os.path.exists(o8) else None
    if gia is not None and gia != oggi:
        raise RuntimeError(f'{t}: VCPL di partenza {oggi}, in o8-memorie {gia}')
    testa, riga = corri(*PY, os.path.join(QUI, 'ricontrolla.py'), o.pezzi, cal).strip().split('\n')[-2:]
    num = dict(zip(testa.split('\t')[2:], map(int, riga.split('\t')[2:])))
    if num['vcpl'] != m['vcpl']:
        raise RuntimeError(f'{t}: ricontrollo {num}')
    out = dict(conf, nome=base + coda, corsia=not senza, vcpl_oggi=oggi, uguale_a_o8=gia is not None, vcpl=m['vcpl'], limite=m['limite'],
               istruzioni_corsia=m['istruzioni_corsia'], ricontrollo=num, ricerche=prove)
    with open(os.path.join(RIS, out['nome'] + '.json.parte'), 'w') as f:
        json.dump(out, f)
    os.replace(os.path.join(RIS, out['nome'] + '.json.parte'), os.path.join(RIS, out['nome'] + '.json'))
    return f"{out['nome']}: {oggi} -> {m['vcpl']}, limite {m['limite']}"


def main():
    a = argparse.ArgumentParser()
    a.add_argument('corsia')
    a.add_argument('pezzi')
    a.add_argument('cartella')
    a.add_argument('conf', nargs='+')
    a.add_argument('--divisioni', type=int, default=1)    # a 420 core una divisione chiede 6,4 GB
    a.add_argument('--ricerche', type=int, default=3)
    o = a.parse_args()
    fare = [t for t in o.conf if not os.path.exists(os.path.join(RIS, leggi(t)[2] + leggi(t)[3] + '.json'))]
    chiavi, persi = {}, []
    with cf.ThreadPoolExecutor(o.divisioni) as div, cf.ThreadPoolExecutor(o.ricerche) as ric:
        def prepara(d):
            return corri(*PY, os.path.join(QUI, 'prepara.py'), o.pezzi, '--o', o.cartella, '--proc', 1, d)

        def dopo(t, d):
            d.result()
            return cerca(t, o)
        attese = {}
        for t in fare:
            d = ':'.join(t.split(':')[:4])
            if d not in chiavi:
                chiavi[d] = div.submit(prepara, d)
        for t in fare:                           # nell'ordine dato: chi cerca aspetta la sua divisione
            attese[ric.submit(dopo, t, chiavi[':'.join(t.split(':')[:4])])] = t
        for x in cf.as_completed(attese):
            try:
                print(x.result(), flush=True)
            except Exception:
                traceback.print_exc()
                persi.append(attese[x])
    if persi:
        raise SystemExit(f'senza numeri: {persi}')


if __name__ == '__main__':
    main()
