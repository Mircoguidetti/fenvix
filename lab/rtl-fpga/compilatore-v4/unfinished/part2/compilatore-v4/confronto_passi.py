"""La regola di P8 (PIANO §4): i due passi della divisione fra i core costano? Dal rapporto di una compilazione con --anche-un-passo.

Per ogni numero di passi: VCPL di ogni FPGA col seme migliore, e della macchina (la FPGA più lenta). "Non costano" se i due passi stanno al più
il 5 % sopra. Uso: python confronto_passi.py NOME.rapporto.json
"""
import json
import sys

with open(sys.argv[1], encoding='utf-8') as h:
    r = json.load(h)
macchina = {}
for passi in (1, 2):
    v = {}
    for c in r['candidati']:
        if c['passi'] == passi:
            v.setdefault(c['p'], {})[c['seme']] = c.get('vcpl')
    if not v:
        sys.exit(f'nel rapporto non ci sono candidati con {passi} passi: serve --anche-un-passo')
    print(f'divisione in {passi} pass{"o" if passi == 1 else "i"}')
    for p, s in sorted(v.items()):
        sta = [x for x in s.values() if x is not None]
        print(f'  FPGA {p}: ' + ', '.join(f'seme {k} {x if x is not None else "non sta"}' for k, x in sorted(s.items())) + f'; migliore {min(sta) if sta else "nessuno"}')
    buoni = [min((x for x in s.values() if x is not None), default=None) for s in v.values()]
    macchina[passi] = None if None in buoni else max(buoni)
    per_seme = {k: [s.get(k) for s in v.values()] for k in sorted({k for s in v.values() for k in s})}
    print(f'  macchina: {macchina[passi]}; con un seme solo ' + ', '.join(f'{k}: {"non sta" if None in x else max(x)}' for k, x in per_seme.items()))
if None not in macchina.values():
    d = 100 * (macchina[2] / macchina[1] - 1)
    print(f'due passi contro uno: {macchina[2]} contro {macchina[1]}, {d:+.1f} %: ' + ('NON COSTANO' if d <= 5 else 'COSTANO') + ' (soglia +5 %)')
