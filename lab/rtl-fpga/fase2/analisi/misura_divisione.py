"""Misura per il piano COMPILATORE.md: vertici e iperarchi della divisione sul FNX-W, KaHyPar non modificato a vari k,
e cammino critico in istruzioni.

Uso (KaHyPar è nel venv della fase 1): /home/claude/strumenti/venv/bin/python -I analisi/misura_divisione.py FILE.fnx k1 k2 ...
"""
import collections
import os
import sys
import time
QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'compilatore'))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx, legalizza as LEG, kahypar
f = fnx.leggi_testo(open(sys.argv[1]).read())
W = LEG.legalizza(f)
I = W.istr
prod = {d['rd']: k for k, d in enumerate(I) if d['rd'] is not None}
# union-find: carry chains, memories
par = list(range(len(I)))
def find(x):
    while par[x] != x:
        par[x] = par[par[x]]; x = par[x]
    return x
def uni(a, b): par[find(a)] = find(b)
memprimo = {}
for k, d in enumerate(I):
    if d['nome'] in ('ADDC', 'SUBB'): uni(k, prod[d['c']])
    if d['nome'] == 'GETC': uni(k, prod[d['a']])
    if 'mem' in d:
        m = d['mem']
        if m in memprimo: uni(k, memprimo[m])
        else: memprimo[m] = k
isset = [d['nome'] == 'SET' for d in I]
gruppi = {}
for k in range(len(I)):
    if not isset[k]: gruppi.setdefault(find(k), []).append(k)
gid = {r: n for n, r in enumerate(gruppi)}
vert = {k: gid[find(k)] for k in range(len(I)) if not isset[k]}
pesi = [len(v) for v in gruppi.values()]
usi = collections.defaultdict(set)
# state words: producer = next producer
statoprod = {}
for s in W.stato.values():
    for x, n in zip(s['parole'], s['next']):
        statoprod[x] = n
for k, d in enumerate(I):
    if isset[k]: continue
    for c in LEG.CAMPI_REG:
        if c in d: usi[d[c]].add(vert[k])
archi = []
for v, chi in usi.items():
    src = v
    if v in statoprod: src = statoprod[v]
    if src in prod and not isset[prod[src]]:
        pins = sorted(chi | {vert[prod[src]]})
    else:
        continue   # SET, ingresso, stato con next costante
    if len(pins) >= 2: archi.append((v, pins))
print('istruzioni', len(I), 'SET', sum(isset), 'vertici', len(pesi), 'gruppo max', max(pesi), 'archi', len(archi))
INI = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'dl', 'km1_kKaHyPar_sea20.ini')
for k in map(int, sys.argv[2:]):
    idx, pin = [0], []
    for _v, p in archi:
        pin += p; idx.append(len(pin))
    h = kahypar.Hypergraph(len(pesi), len(archi), idx, pin, k, [1]*len(archi), pesi)
    ctx = kahypar.Context(); ctx.loadINIconfiguration(INI); ctx.setK(k); ctx.setEpsilon(0.03); ctx.setSeed(1); ctx.suppressOutput(True)
    t = time.time(); kahypar.partition(h, ctx); t = time.time() - t
    b = [h.blockID(i) for i in range(len(pesi))]
    carico = collections.Counter()
    for i, p in enumerate(pesi): carico[b[i]] += p
    invii = sum(len({b[x] for x in p}) - 1 for _v, p in archi)
    print(f'k={k}: km1 {kahypar.connectivityMinusOne(h)} invii {invii} istruzioni per core max {max(carico.values())} min {min(carico.values())} kahypar {t:.1f}s')
# profondità (cammino critico in istruzioni, senza invii)
dep = {}
prof = [0]*len(I)
for k, d in enumerate(I):
    p = 0
    for c in LEG.CAMPI_REG:
        if c in d and d[c] in prod: p = max(p, prof[prod[d[c]]])
    prof[k] = p + 1
print('cammino critico (istruzioni)', max(prof), '-> con L=14 almeno', max(prof)*14, 'cicli del core')
