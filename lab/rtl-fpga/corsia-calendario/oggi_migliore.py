"""Il compilatore di oggi al suo meglio (rilievo MEDIO del revisore esterno, giro 1): VCPL con lo spostamento di alberi
(`sposta=True`, come il compilatore fa di serie) per più k, accanto a quello senza spostamento (la base delle corse
della corsia, come nel giro 4). Compilatore usato da fuori, non modificato. Rocket a 64 core: non fatto qui (8 FPGA).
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
import compila_fpga  # noqa: E402
import fnx  # noqa: E402

p = argparse.ArgumentParser()
p.add_argument('fnx')
p.add_argument('uscita')
p.add_argument('--k', required=True)
a = p.parse_args()
testo = open(a.fnx).read()
f = fnx.leggi_testo(testo)
out = {'chip': a.fnx, 'sha': hashlib.sha256(testo.encode()).hexdigest()[:16], 'righe': []}
for k in [int(x) for x in a.k.split(',')]:
    for sposta in (False, True):
        t0 = time.time()
        try:
            _d, _p, info = compila_fpga.compila_fpga(f, 1, k=k, catene=True, sposta=sposta)
            r = {'k': k, 'sposta': sposta, 'vcpl': info['vcpl'], 'secondi': round(time.time() - t0, 1)}
        except Exception as e:                        # un k che non sta (registri, memoria): si scrive
            r = {'k': k, 'sposta': sposta, 'errore': f'{type(e).__name__}: {str(e)[:120]}'}
        out['righe'].append(r)
        print(json.dumps(r), flush=True)
json.dump(out, open(a.uscita, 'w'), indent=1)
