"""Il compilatore di oggi al suo meglio (rilievo MEDIO del revisore esterno, giro 1): VCPL con lo spostamento di alberi
(`sposta=True`, come il compilatore fa di serie) per più k, accanto a quello senza spostamento (la base delle corse
della corsia, come nel giro 4). Per ogni compilazione anche (rilievo ALTO del giro 2): lo stesso grafo con il piano B 1
(`migliora`, 30 giri), con l'invio fuso e con l'invio fuso + piano B 1, senza corsia (calendario_corsia.py), così ogni
variante della corsia si confronta con oggi sullo stesso hardware e con lo stesso trattamento.
Compilatore usato da fuori, non modificato. Rocket a 64 core: non fatto qui (8 FPGA).
Uso: venv/python oggi_migliore.py CHIP.fnx USCITA.json --k 32,64,128"""
import argparse
import hashlib
import json
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(QUI, '..', 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
sys.path.insert(0, QUI)
import calendario_corsia as CC  # noqa: E402

GIRI = 30


def senza_corsia(W, div, invio):
    """stesso grafo del compilatore (pianifica vero), calendario a lista con le regole di calendario_corsia: rende
    (VCPL a lista, VCPL con il piano B 1), ognuno ricontrollato da `verifica`"""
    P = CC.piano_senza_calendario(W, div, 14, None)
    R = CC.Regole(P, div.NX, div.NY, 14, 2, 8, 2, invio, 1)
    v = CC.calendario_lista(P, R, 'gruppo')
    assert CC.verifica(P, R, 'gruppo', v) == {}
    vm, _s = CC.migliora(P, R, 'gruppo', GIRI)
    assert CC.verifica(P, R, 'gruppo', vm) == {}
    return v, vm

p = argparse.ArgumentParser()
p.add_argument('fnx')
p.add_argument('uscita')
p.add_argument('--k', required=True)
a = p.parse_args()
testo = open(a.fnx).read()
f = fnx.leggi_testo(testo)
visti = {}                                        # id(divisione) -> W, da ogni chiamata di pianifica
originale = compila.pianifica


def segna(W, div, L, esporta=None, solo_conto=False):
    visti[id(div)] = W
    return originale(W, div, L, esporta, solo_conto)


compila.pianifica = segna
out = {'chip': a.fnx, 'sha': hashlib.sha256(testo.encode()).hexdigest()[:16], 'righe': []}
for k in [int(x) for x in a.k.split(',')]:
    for sposta in (False, True):
        t0 = time.time()
        try:
            visti.clear()
            _d, _p, info = compila_fpga.compila_fpga(f, 1, k=k, catene=True, sposta=sposta)
            r = {'k': k, 'sposta': sposta, 'vcpl': info['vcpl']}
            W = visti[id(info['div'])]                # il W che il compilatore ha usato con la divisione tenuta
            v, r['vcpl_migliorato'] = senza_corsia(W, info['div'], 'isa')
            assert v == info['vcpl'], (v, info['vcpl'])     # stesso grafo e stesso calendario del compilatore
            r['vcpl_fuso'], r['vcpl_fuso_migliorato'] = senza_corsia(W, info['div'], 'fuso')
            r['secondi'] = round(time.time() - t0, 1)
        except (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi) as e:   # k che non sta: si scrive
            r = {'k': k, 'sposta': sposta, 'errore': f'{type(e).__name__}: {str(e)[:120]}'}
        out['righe'].append(r)
        print(json.dumps(r), flush=True)
json.dump(out, open(a.uscita, 'w'), indent=1)
