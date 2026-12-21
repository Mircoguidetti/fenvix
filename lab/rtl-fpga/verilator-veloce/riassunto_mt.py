"""Rapporto noi/Verilator multithread (PIANO-MULTITHREAD.md). Cosa si conta: per chip, i cicli al secondo di Verilator a
1, 2 e 4 thread (con e senza assegnazione fissa ai core) MISURATI da multithread.py; il migliore; la velocità STIMATA del
nostro motore (NUMERI.md §2, come rapporto.py) divisa per il migliore. Rifatto in riassunto_mt.awk.
Uso: python3 -I riassunto_mt.py multithread.txt [altri file]"""
import re
import sys

NOI = {'grande': (171e3,), '64': (73.0e3, 46.1e3, 85.4e3)}
dati = {}   # {(file, chip): {variante: (cicli/s, uguale|DIVERSA)}}: un file = una macchina, mai mescolate
for p in sys.argv[1:]:
    chip = None
    for x in open(p):
        m = re.match(r'# multithread (\w+):', x)
        if m:
            chip = m.group(1)
        m = re.match(r'thread (\d+(?: fisso)?): .* (\d+) cicli/s \(MISURATO\).*(uguale|DIVERSA)', x)
        if m and chip:
            dati.setdefault((p, chip), {})[m.group(1)] = (int(m.group(2)), m.group(3))
print('# Verilator multithread (MISURATO) e noi (STIMATO, NUMERI.md §2) / Verilator migliore, per macchina')
for (p, c), d in dati.items():
    uno = d.get('1', (None,))[0]
    validi = {k: v[0] for k, v in d.items() if v[1] == 'uguale'}
    if not uno or not validi:
        print(f'{p} {c}: MANCA la corsa a 1 thread o nessuna corsa con impronta uguale')
        continue
    voci = ', '.join(f'{k} thread {v[0]} cicli/s ({v[0] / uno:.3g} volte 1 thread{"" if v[1] == "uguale" else ", IMPRONTA DIVERSA"})'
                     for k, v in d.items())
    k = max(validi, key=validi.get)
    rap = ' '.join(f'{n / validi[k]:.3g}' for n in NOI.get(c, ()))
    print(f'{p} {c}: {voci}; migliore {k} thread {validi[k]}; noi/Verilator migliore {rap}')
