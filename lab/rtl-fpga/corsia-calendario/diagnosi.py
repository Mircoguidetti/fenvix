"""Dove va il tempo sulla catena critica del calendario a lista (corsia `gruppo`, ISA di oggi, insieme del giro 4):
cicli di latenza e cicli di attesa dopo che il nodo era pronto (un posto del core o la rete), per tipo di nodo.
Uso: venv/python diagnosi.py CHIP.fnx K   (scrive su stdout; risultati/diagnosi-*.txt)"""
import collections
import sys

import calendario_corsia as CC

CC.main([sys.argv[1], '1', sys.argv[2], '/tmp/diagnosi.json', '--varianti', 'gruppo:isa'])
P, R, v = CC.ULTIMO
conta = collections.Counter()
cat = CC.catena_critica(P, R)
for (z, att), (p, _a) in zip(cat, cat[1:]):
    dove = 'corsia' if R.veloce(z.core) else 'normale'
    if att > 0:
        conta[f'attesa {dove} {z.tipo}'] += att
    conta[f'latenza da {"corsia" if R.veloce(p.core) else "normale"} {p.tipo}'] += z.t - att - p.t
z0, t0 = cat[-1]
conta['inizio'] += t0
fine = max(z.t + R.durata(z) for z in P.nodi)
ultimo = cat[0][0]
conta['durata dell\'ultimo nodo'] += fine - ultimo.t
print(f'{sys.argv[1]} k {sys.argv[2]}: VCPL {v}, nodi sulla catena critica {len(cat)}')
for k, n in sorted(conta.items(), key=lambda x: -x[1]):
    print(f'  {k:32} {n:6}')
print(f'  {"totale":32} {sum(conta.values()):6}')
assert sum(conta.values()) == v, (sum(conta.values()), v)
