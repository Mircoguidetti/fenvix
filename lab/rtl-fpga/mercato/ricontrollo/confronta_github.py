#!/usr/bin/env python3
"""Confronta le ricerche GitHub rifatte (seconda passata, 19/12) con quelle salvate il 18/12.
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/confronta_github.py VECCHIO.csv NUOVO.csv
Stampa: righe confrontate; ricerche passate da 0 a >0 e da >0 a 0 (con i primi file); ricerche fallite (-1);
per ogni ricerca con risultati in tutti e due, se l'insieme dei repo dei primi 10 file è cambiato."""
import csv, sys
def leggi(p):
    d = {}
    for r in csv.DictReader(open(p), delimiter=';'):
        d[(r['azienda'], r['org'], r['parola'])] = r
    return d
v, n = leggi(sys.argv[1]), leggi(sys.argv[2])
chiavi = [k for k in v if k in n]
print(f'righe vecchie {len(v)}, nuove {len(n)}, in comune {len(chiavi)}; solo vecchie {len(set(v)-set(n))}, solo nuove {len(set(n)-set(v))}')
fall = [k for k in n if n[k]['risultati'] in ('-1', '')]
print('fallite nella nuova:', len(fall), *[';'.join(k) for k in fall], sep='\n  ')
a, b, c = [], [], []
for k in chiavi:
    x, y = int(v[k]['risultati'] or -1), int(n[k]['risultati'] or -1)
    if x == 0 and y > 0: a.append((k, y, n[k]['file']))
    elif x > 0 and y == 0: b.append((k, x, v[k]['file']))
    elif x > 0 and y > 0:
        rv = {f.split(':')[0] for f in v[k]['file'].split(' | ') if f}
        rn = {f.split(':')[0] for f in n[k]['file'].split(' | ') if f}
        if rv != rn: c.append((k, x, y, sorted(rn - rv)))
print('da 0 a >0:', len(a))
for k, y, f in a: print('  ', ';'.join(k), y, f[:300])
print('da >0 a 0:', len(b))
for k, x, f in b: print('  ', ';'.join(k), x, f[:300])
print('con risultati in tutte e due, repo nuovi fra i primi 10:', len(c))
for k, x, y, f in c: print('  ', ';'.join(k), x, '->', y, 'nuovi:', ' '.join(f)[:300])
