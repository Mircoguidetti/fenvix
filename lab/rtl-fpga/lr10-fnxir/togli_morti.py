"""lr10-fnxir: toglie dal FNX-IR lo stato che non arriva alle uscite: registri e memorie che non arrivano, nemmeno passando per
altro stato, a un'uscita del chip. Il convertitore toglie solo quello che nessuno legge; un contatore che legge soltanto se
stesso resta. Le uscite del chip sono uguali a ogni ciclo per costruzione (ogni riga del file nuovo sta uguale in quello vecchio,
controllato qui sotto). Chi vuole guardare quei registri nel debug non deve usarlo.
In lr10 i due contatori `debug_va_stall_ctr` e `debug_sa_stall_ctr` di NoC.sv (r. 9.639-9.697: somme in fila di tutti i
router, lette solo da un filo che nessuno usa) sono il cono più lungo del chip.
Uso: python3 -I togli_morti.py IN.fnx OUT.fnx      (stampa cosa ha tolto)
"""
import collections
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402

f = fnx.leggi_testo(open(sys.argv[1]).read())
vivi, pila = set(), [v for _n, v in f.uscite]
while pila:
    x = pila.pop()
    if x in vivi:
        continue
    vivi.add(x)
    if x in f.nodi:
        pila += f.nodi[x][2]                    # per memr anche la memoria (primo argomento)
    elif x in f.regs:
        pila.append(f.regs[x]['next'])
    elif x in f.mems:
        for s in f.mems[x]['scritture']:
            pila += s
tolti = collections.Counter(n[0] for i, n in f.nodi.items() if i not in vivi)
r = [d for i, d in f.regs.items() if i not in vivi]
m = [d for i, d in f.mems.items() if i not in vivi]
print(f'operazioni {len(f.nodi)} -> {len(f.nodi) - sum(tolti.values())}; registri {len(f.regs)} -> {len(f.regs) - len(r)} '
      f"({sum(d['larghezza'] for d in r)} bit tolti); memorie {len(f.mems)} -> {len(f.mems) - len(m)}")
print('operazioni tolte per tipo:', ', '.join(f'{a} {b}' for a, b in tolti.most_common(8)))
fam = collections.Counter(re.sub(r'\d+', '#', d['nome']) for d in r + m)
for n, q in fam.most_common(30):
    print(f'  {q} {n}')
f.nodi = {i: n for i, n in f.nodi.items() if i in vivi}
f.regs = {i: d for i, d in f.regs.items() if i in vivi}
f.mems = {i: d for i, d in f.mems.items() if i in vivi}
nuovo = f.testo()
vecchio = set(open(sys.argv[1]).read().split('\n'))
diverse = [r for r in nuovo.split('\n') if r not in vecchio]
if diverse:
    sys.exit(f'righe cambiate: {len(diverse)}, per esempio {diverse[0][:200]}')
fnx.leggi_testo(nuovo)                          # il lettore controlla che ogni nome usato sia definito
open(sys.argv[2], 'w').write(nuovo)
print(f"righe {len(vecchio)} -> {nuovo.count(chr(10))}: tutte quelle che restano sono uguali")
