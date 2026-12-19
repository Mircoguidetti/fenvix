#!/usr/bin/env python3
"""Confronta le ricerche GitHub rifatte (seconda passata, 19/12) con quelle salvate il 18/12.
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/confronta_github.py VECCHIO.csv NUOVO.csv
  per esempio dati/github-codice.csv ricontrollo/github-codice-19-12.csv
Secondo modo: ricontrollo/confronta_github.awk (zero / non zero per ogni ricerca).
Stampa: righe lette e chiavi doppie; ricerche passate da 0 a >0 e da >0 a 0 (con i primi file); ricerche fallite
(-1 o vuote) nella vecchia e nella nuova; ricerche fallite in una sola delle due;
per ogni ricerca con risultati in tutti e due, se l'insieme dei repo dei primi 10 file è cambiato."""
import csv, sys
def leggi(p):
    d, righe, doppie = {}, 0, []
    for r in csv.DictReader(open(p), delimiter=';'):
        righe += 1
        k = (r['azienda'], r['org'], r['parola'])
        if k in d: doppie.append(k)
        d[k] = r
    return d, righe, doppie
(v, rv_, dv), (n, rn_, dn) = leggi(sys.argv[1]), leggi(sys.argv[2])
chiavi = [k for k in v if k in n]
print(f'righe lette: vecchie {rv_}, nuove {rn_}; chiavi doppie: vecchie {len(dv)}, nuove {len(dn)}')
for k in dv + dn: print('  doppia:', ';'.join(k))
print(f'chiavi vecchie {len(v)}, nuove {len(n)}, in comune {len(chiavi)}; solo vecchie {len(set(v)-set(n))}, solo nuove {len(set(n)-set(v))}')
def fallita(r): return r['risultati'] in ('-1', '')
for nome, d in (('vecchia', v), ('nuova', n)):
    fall = [k for k in d if fallita(d[k])]
    print(f'fallite nella {nome}:', len(fall), *[';'.join(k) for k in fall], sep='\n  ')
una = [k for k in chiavi if fallita(v[k]) != fallita(n[k])]
print('fallite in una sola delle due:', len(una), *[';'.join(k) for k in una], sep='\n  ')
a, b, c = [], [], []
for k in chiavi:
    if fallita(v[k]) or fallita(n[k]): continue
    x, y = int(v[k]['risultati']), int(n[k]['risultati'])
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
