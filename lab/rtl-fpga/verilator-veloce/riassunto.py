"""Riassunto delle macchine GitHub (risultati/macchina-*.txt): per chip, cicli/s di Verilator minimo, mediana e massimo
fra le macchine (MISURATO), e rapporto noi/Verilator con la mediana (noi STIMATO, NUMERI.md §2). Rifatto in riassunto.awk.
Uso: python3 -I riassunto.py risultati/macchina-*.txt"""
import re
import statistics
import sys

NOI = {'pico': (394e3,), 'piccolo': (203e3,), 'grande': (171e3,), '64': (73.0e3, 46.1e3, 85.4e3)}
VECCHIA = {'pico': 6490000, 'piccolo': 470000, 'grande': 170000, '64': 703}
cs, cpu = {c: [] for c in NOI}, set()
for p in sys.argv[1:]:
    for x in open(p):
        m = re.match(r'(pico|piccolo|grande|64) \| \d+ \| (\d+) \|', x)
        if m:
            cs[m.group(1)].append(int(m.group(2)))
        m = re.match(r'model name\s*: (.*)', x)
        if m:
            cpu.add(m.group(1).strip())
print(f'# {len(sys.argv) - 1} macchine, CPU: {sorted(cpu)}')
for c in NOI:
    v = sorted(cs[c])
    med = statistics.median(v)
    print(f'{c}: cicli/s {v} min {v[0]} mediana {med:.0f} max {v[-1]}; GitHub/vecchia (mediana) {med / VECCHIA[c]:.3g}; '
          f'noi/Verilator con la mediana {" ".join(f"{n / med:.3g}" for n in NOI[c])}; '
          f'con la macchina più veloce {" ".join(f"{n / v[-1]:.3g}" for n in NOI[c])}')
