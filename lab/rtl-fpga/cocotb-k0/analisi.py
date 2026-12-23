"""K0: i conti dal file misure.csv di k0.py misura. Medie: sono i numeri ufficiali. analisi.awk li rifà con le mediane.

Uso: python3 -I analisi.py misure.csv
Si ferma se manca una variante o se il tempo preso da dentro il test non torna entro il 5% con quello del processo.
"""
import csv
import sys

CICLI = 621533
T_VER, T_NOI = 1e6 / 9270, 1e6 / 27800  # lab/rtl-fpga/testbench-clienti/velocita.py: lr10, RIPORTATO e STIMATO

tempi, interni = {}, {}
for r in csv.DictReader(open(sys.argv[1])):
    tempi.setdefault(r['variante'], []).append(float(r['secondi']))
    if r['interno']:
        interni.setdefault(r['variante'], []).append(float(r['interno']))


def media(x):
    return sum(x) / len(x)


def us(secondi):
    return secondi / CICLI * 1e6


def conti(t):
    """Secondi in più di ogni voce, dati i secondi di ogni variante."""
    avvio, base = t['rtl-vuoto'], t['rtl-base']
    c = {
        'cocotb, banco (modo 1)': t['rtl-banco'] - avvio - base,
        'cocotb, banco_discesa': t['rtl-discesa'] - avvio - base,
        'cocotb, banco, variabile a 0': t['rtl-banco_ts0'] - avvio - base,
        'cocotb, solo clock': t['rtl-solo_clock'] - avvio,
        'nostro Python da solo': t['puro'],
        'modo 1 meno nostro Python': t['rtl-banco'] - avvio - base - t['puro'],
        'cocotb davanti al guscio (modo 2)': t['gus-banco'] - avvio - t['gus-base'],
        'opzioni --vpi --public-flat-rw': base - t['rtl-senza'],
        'solo clock, di più col guscio': (t['gus-solo_clock'] - t['gus-base']) - (t['rtl-solo_clock'] - base),
    }
    c['modo 2 meno modo 1'] = c['cocotb davanti al guscio (modo 2)'] - c['cocotb, banco (modo 1)']
    return c


m = {v: media(t) for v, t in tempi.items()}
print('Corse (secondi): media, minimo, massimo, scarto')
for v, t in tempi.items():
    print(f'  {v:15s} {len(t)} corse  {m[v]:8.3f}  {min(t):8.3f}  {max(t):8.3f}  {max(t) / min(t) - 1:5.1%}')

avvio = m['rtl-vuoto']
medi = conti(m)
# le stesse voci dentro ogni ripetizione: dicono quanto balla il numero. Una voce che usa una variante da 3 corse ne ha 3
ogni = {}
for r in range(max(map(len, tempi.values()))):
    for n, s in conti({v: t[r] if r < len(t) else float('nan') for v, t in tempi.items()}).items():
        if s == s:
            ogni.setdefault(n, []).append(us(s))
print('Costo per ciclo (us): media, e da quanto a quanto nelle singole ripetizioni')
for n, s in medi.items():
    x = ogni[n]
    rumore = '' if min(x) > 0 or max(x) < 0 else ': il segno cambia, non si distingue dal rumore'
    print(f'  {n:35s} {us(s):7.2f}   da {min(x):.2f} a {max(x):.2f} ({len(x)}){rumore}')

print('Tempo da dentro il test contro tempo del processo meno avvio')
for v in ('rtl-banco', 'rtl-discesa', 'rtl-banco_ts0', 'rtl-solo_clock', 'gus-banco', 'gus-solo_clock'):
    scarto = media(interni[v]) / (m[v] - avvio) - 1
    print(f'  {v:15s} {scarto:+.1%}')
    if abs(scarto) > 0.05:
        sys.exit(f'{v}: i due orologi non tornano')

print('lr10 (STIMATO): velocità contro il miglior Verilator multithread, viaggio host-FPGA 0 / 2 / 10 us')
righe = [(n, us(medi[n])) for n in ('cocotb, solo clock', 'cocotb, banco_discesa', 'cocotb, banco (modo 1)',
                                     'cocotb, banco, variabile a 0')]
for n, b in righe:
    print(f'  {n:35s} ' + ' / '.join(f'{(T_VER + b) / (T_NOI + b + rt):.2f}' for rt in (0, 2, 10)))
