"""Rapporto noi/Verilator con Verilator misurato su una macchina GitHub (PIANO.md, passo 5).

Cosa si conta: per ogni chip, la velocità STIMATA del nostro motore (NUMERI.md §2, presa così com'è) divisa per i cicli al
secondo di Verilator MISURATI da istruzioni_verilator.py (riga "tempo ... cicli/s"). Accanto, lo stesso rapporto con
Verilator della macchina vecchia (fase2/risultati/istruzioni-verilator.txt). Rifatto in rapporto.awk.
Uso: python3 -I rapporto.py istruzioni-verilator.txt
"""
import re
import sys

# NUMERI.md §2 (17/12/2026), velocità a 250 MHz in cicli al secondo, STIMATO; il 64 core con t_x 2 µs, (10 µs, 0 µs)
NOI = {'pico': (394e3,), 'piccolo': (203e3,), 'grande': (171e3,), '64': (73.0e3, 46.1e3, 85.4e3)}
# fase2/risultati/istruzioni-verilator.txt, Xeon 2,3 GHz in macchina virtuale, MISURATO
VECCHIA = {'pico': 6490000, 'piccolo': 470000, 'grande': 170000, '64': 703}
ORDINE = ['pico', 'piccolo', 'grande', '64']


def leggi(percorso):
    """{chip: (cicli/s, istruzioni per ciclo, esito)}"""
    out, chip, cs, ipc = {}, None, None, None
    with open(percorso) as f:
        for x in f:
            m = re.match(r'# T9 (\w+):', x)
            if m:
                chip, cs, ipc = m.group(1), None, None
            m = re.search(r'mediana [\d.]+ s, (\d+) cicli/s', x)
            if m and chip:
                cs = int(m.group(1))
            m = re.search(r'^RISULTATO \w+ .* istruzioni/ciclo (\d+)', x)
            if m and chip:
                ipc = int(m.group(1))
            if x.startswith('ESITO') and chip:
                out[chip] = (cs, ipc, x.strip())
    return out


def main():
    d = leggi(sys.argv[1])
    print('# rapporto noi/Verilator (rapporto.py): noi STIMATO (NUMERI.md §2), Verilator MISURATO')
    print('chip | Verilator vecchia (cicli/s) | Verilator GitHub (cicli/s) | GitHub / vecchia | '
          'noi/Verilator vecchia | noi/Verilator GitHub | esito controlli')
    for c in ORDINE:
        if c not in d or d[c][0] is None:
            print(f'{c} | {VECCHIA[c]} | MANCA | - | - | - | {d.get(c, (0, 0, "nessuna corsa"))[2]}')
            continue
        cs = d[c][0]
        vecchio = ' '.join(f'{n / VECCHIA[c]:.2f}' for n in NOI[c])
        nuovo = ' '.join(f'{n / cs:.2f}' for n in NOI[c])
        print(f'{c} | {VECCHIA[c]} | {cs} | {cs / VECCHIA[c]:.2f} | {vecchio} | {nuovo} | {d[c][2]}')
    print('# per il 64 core i tre rapporti sono con t_x 2 µs, 10 µs e 0 µs')


if __name__ == '__main__':
    main()
