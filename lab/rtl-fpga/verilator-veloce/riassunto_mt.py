"""Rapporto noi/Verilator multithread (PIANO-MULTITHREAD.md). Cosa si conta: per chip, i cicli al secondo di Verilator a
1, 2 e 4 thread (con e senza assegnazione fissa ai core) MISURATI da multithread.py; il migliore; la velocità STIMATA del
nostro motore (NUMERI.md §2, come rapporto.py) divisa per il migliore. Rifatto in riassunto_mt.awk.
Uso: python3 -I riassunto_mt.py multithread.txt [altri file]"""
import re
import sys

NOI = {'grande': (171e3,), '64': (73.0e3, 46.1e3, 85.4e3)}
dati, chip = {}, None
for p in sys.argv[1:]:
    for x in open(p):
        m = re.match(r'# multithread (\w+):', x)
        if m:
            chip = m.group(1)
        m = re.match(r'thread (\d+(?: fisso)?): .* (\d+) cicli/s \(MISURATO\).*(uguale|DIVERSA)', x)
        if m and chip:
            dati.setdefault(chip, {})[m.group(1)] = (int(m.group(2)), m.group(3))
print('# Verilator multithread (MISURATO) e noi/Verilator migliore (noi STIMATO, NUMERI.md §2)')
for c, d in dati.items():
    uno = d.get('1', (None,))[0]
    voci = ', '.join(f'{k} thread {v[0]} cicli/s ({v[0] / uno:.3g} volte 1 thread{"" if v[1] == "uguale" else ", IMPRONTA DIVERSA"})'
                     for k, v in d.items())
    validi = {k: v[0] for k, v in d.items() if v[1] == 'uguale'}
    k = max(validi, key=validi.get)
    rap = ' '.join(f'{n / validi[k]:.3g}' for n in NOI.get(c, ()))
    print(f'{c}: {voci}; migliore {k} thread {validi[k]}; noi/Verilator migliore {rap}')
