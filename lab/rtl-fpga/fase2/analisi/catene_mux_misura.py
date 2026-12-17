# T6: catene di mux più lunghe nel FNX-IR, per argomento che continua (1 = "allora", 2 = "altrimenti"). Uso: catene_mux_misura.py FILE.fnx
import sys, collections
sys.path[:0] = ['/home/claude/fenvix/lab/rtl-fpga/fase1/fnxir']
import fnx
f = fnx.leggi_testo(open(sys.argv[1]).read())
usi = collections.Counter()
for i, (op, w, args, _x) in f.nodi.items():
    for a in args: usi[a] += 1
for d in f.regs.values():                          # letture fuori dai nodi: next dei registri, uscite, scritture
    if d['next'] is not None: usi[d['next']] += 1
for _n, x in f.uscite: usi[x] += 1
for d in f.mems.values():
    for s in d['scritture']:
        for x in (s if isinstance(s, (tuple, list)) else s.values()): usi[x] += 1
lung = {}   # (nodo, pos) -> lunghezza catena che parte da nodo seguendo arg pos
for pos in (1, 2):
    L = {}
    for i, (op, w, args, _x) in f.nodi.items():     # ordine topologico
        if op != 'mux': continue
        a = args[pos]
        if a in f.nodi and f.nodi[a][0] == 'mux' and usi[a] == 1 and f.nodi[a][1] == w:
            L[i] = L.get(a, 1) + 1
        else:
            L[i] = 1
    lung[pos] = L
    top = sorted(L.values(), reverse=True)[:8]
    print('arg', pos, 'catene più lunghe', top, 'catene >= 8:', sum(1 for v in L.values() if v >= 8))
# forma mista: catena che segue arg 1 o 2 (uno solo dei due è mux interno)
L = {}
for i, (op, w, args, _x) in f.nodi.items():
    if op != 'mux': continue
    best = 1
    for pos in (1, 2):
        a = args[pos]
        if a in f.nodi and f.nodi[a][0] == 'mux' and usi[a] == 1 and f.nodi[a][1] == w:
            best = max(best, L[a] + 1)
    L[i] = best
x = max(L, key=L.get)
print('mista: più lunga', L[x], 'top', sorted(L.values(), reverse=True)[:8])
pc = collections.Counter(); cond = collections.Counter()
y = x
while True:
    op, w, args, _ = f.nodi[y]
    nxt = None
    for pos in (1, 2):
        a = args[pos]
        if a in f.nodi and f.nodi[a][0] == 'mux' and usi[a] == 1 and f.nodi[a][1] == w and L[a] == L[y] - 1:
            nxt = a; pc[pos] += 1; break
    c = args[0]
    cond[f.nodi[c][0] if c in f.nodi else 'reg/ing'] += 1
    if nxt is None: break
    y = nxt
print('posizione che continua', pc, 'condizioni', cond.most_common(5), 'larghezza', f.nodi[x][1])
