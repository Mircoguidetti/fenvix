"""Luce giro 4: la prova del giro 3 (`luce-giro3/lotti/prova_lotti.py`, 1-130 bit, tutte le operazioni accettate)
rifatta con il generatore del giro 4 (GeneratorePezzi): controlla che le aggiunte non cambino niente del giro 3.
Uso: python3 -I prova_giro3_con_pezzi.py SEME_DA SEME_A
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..', '..', 'luce-giro3', 'lotti'), os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import genera_lotti as GL  # noqa: E402
import genera_lotti_pezzi as GP  # noqa: E402
import prova_lotti as PL  # noqa: E402

GL.Generatore = GP.GeneratorePezzi
GL.genera_file = GP.genera_file
a, b = int(sys.argv[1]), int(sys.argv[2])
t = {'ok': 0, 'BAD': 0, 'skip': 0}
for s in range(a, b):
    st, info = PL.run(s)
    t[st] += 1
    print(s, st, str(info)[:200] if st != 'ok' else '')
print('TOTALE', t)
