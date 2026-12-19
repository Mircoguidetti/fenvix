"""Luce giro 5: tabella dei risultati dai file di risultati/ (misura.sh e misura_parallelo.sh del giro 4).
Per ogni file: rapporto lotti / Verilator corsa per corsa (minimo, mediana, massimo) e il rapporto fra le mediane delle
due velocità (controllo del conto, non della misura). Il secondo modo di misura, indipendente dal cronometro dei banchi,
è nei file esterna-* (misura_esterna.sh: tempo del processo intero preso da fuori). Dimensioni del codice da risultati/compila-*.txt.
Uso: python3 -I tabelle.py   (scrive risultati/tabelle.txt)"""
import os
import re
import statistics as st

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'risultati')
righe = []
tutte = {}   # chip -> rapporti su un core (misura- ed esterna-, programma intero e rifatte)
for nome in sorted(os.listdir(R)):
    p = os.path.join(R, nome)
    if nome.startswith('misura-') or nome.startswith('esterna-'):
        vl, lo = [], []
        for r in open(p):
            m = re.search(r'verilator (\d+) lotti_b8 (\d+)', r)
            if m:
                vl.append(int(m.group(1)))
                lo.append(int(m.group(2)))
    elif nome.startswith('parallelo-'):
        vl, lo = [], []
        for r in open(p):
            m = re.search(r'verilator_totale (\d+) lotti_b8_totale (\d+)', r)
            if m:
                vl.append(int(m.group(1)))
                lo.append(int(m.group(2)))
    else:
        continue
    rap = [b / a for a, b in zip(vl, lo)]
    if 'gemmini32serie' in nome and not nome.startswith('parallelo-'):
        tutte.setdefault('gemmini32serie', []).extend(rap)
    righe.append(f'{nome:42s} corse {len(rap)}  rapporto min {min(rap):.2f} mediana {st.median(rap):.2f} '
                 f'max {max(rap):.2f}  | mediane: verilator {st.median(vl):.0f}, lotti {st.median(lo):.0f}, '
                 f'rapporto {st.median(lo) / st.median(vl):.2f}')
for c, rap in tutte.items():
    righe.append(f'{c}: tutte le corse su un core ({len(rap)}, mie e del revisore): rapporto min {min(rap):.2f} '
                 f'mediana {st.median(rap):.2f} max {max(rap):.2f}')
righe.append('')
righe.append('codice (byte di testo, size): chip  verilator  lotti_b8  lotti/verilator')
for c in ['g16', 'g32', 'g32s', '4g16', '8g16']:
    t = open(os.path.join(R, f'compila-{c}.txt')).read()
    v = int(re.search(r'^\s*(\d+).*vl/vl$', t, re.M).group(1))
    lo = int(re.search(r'^\s*(\d+).*lotti_b8$', t, re.M).group(1))
    righe.append(f'  {c:5s} {v / 1e6:6.2f} MB {lo / 1e6:6.2f} MB {lo / v:5.2f}')
open(os.path.join(R, 'tabelle.txt'), 'w').write('\n'.join(righe) + '\n')
print('\n'.join(righe))
