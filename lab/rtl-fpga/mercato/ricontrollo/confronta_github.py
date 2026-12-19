#!/usr/bin/env python3
"""Confronta le ricerche GitHub rifatte (seconda passata, 19/12) con quelle salvate il 18/12.
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/confronta_github.py VECCHIO.csv NUOVO.csv
  per esempio dati/github-codice.csv ricontrollo/github-codice-19-12.csv
Secondo modo: ricontrollo/confronta_github.awk (stesse voci, stesse definizioni).
Stampa: righe lette e chiavi doppie; per le ricerche con risultati in tutti e due, totale cambiato e stessi repo ma
file diversi; ricerche passate da 0 a >0 e da >0 a 0 (con i primi file); ricerche fallite
(-1 o vuote) nella vecchia e nella nuova; ricerche fallite in una sola delle due;
per ogni ricerca con risultati in tutti e due, se l'insieme dei repo dei primi 10 file è cambiato.
Formato richiesto: quello scritto in testa a confronta_github.awk, controllato qui da formato(); fuori formato il
programma si ferma con codice 2. Il totale si confronta come numero."""
import re, sys
ELEMENTO = re.compile(r'[^ /:|;"]+/[^ /:|;"]+:[^ |;"]+')
CAMPI = ['azienda', 'org', 'parola', 'risultati', 'file']
def formato(p):
    """Controlla il formato (vedi confronta_github.awk) e rende le righe di dati divise in campi; fuori formato: codice 2."""
    with open(p, 'rb') as h:
        dati = h.read()
    righe = dati.split(b'\n')
    if righe and righe[-1] == b'': righe.pop()
    fuori = []
    for i, b in enumerate(righe, 1):
        def ferma(msg): print(f'{p} riga {i}: {msg}', file=sys.stderr); sys.exit(2)
        if re.search(rb'[^ -~]', b): ferma('carattere non ASCII stampabile')
        x = b.decode('ascii')
        if i == 1:
            if x != ';'.join(CAMPI): ferma('intestazione diversa')
            continue
        c = x.split(';')
        if len(c) != 5: ferma('non ha 5 campi')
        if '"' in x: ferma('virgolette')
        if not re.fullmatch(r'(-1|[0-9]*)', c[3]) or len(c[3]) > 15: ferma('risultati non valido: ' + c[3])
        if c[4] != '':
            for t in c[4].split(' | '):
                if not ELEMENTO.fullmatch(t): ferma('file non valido: ' + t)
        fuori.append(dict(zip(CAMPI, c)))
    return fuori
def leggi(p):
    d, righe, doppie = {}, 0, []
    for r in formato(p):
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
a, b, c, t, f2 = [], [], [], [], []
def repo(r): return {f.split(':')[0] for f in r['file'].split(' | ') if f}
def file(r): return {f for f in r['file'].split(' | ') if f}
for k in chiavi:
    if fallita(v[k]) or fallita(n[k]): continue
    x, y = int(v[k]['risultati']), int(n[k]['risultati'])
    if x > 0 and y > 0 and x != y: t.append((k, x, y))  # passaggi fra 0 e >0 contati a parte
    if x == 0 and y > 0: a.append((k, y, n[k]['file']))
    elif x > 0 and y == 0: b.append((k, x, v[k]['file']))
    elif x > 0 and y > 0:
        rv, rn = repo(v[k]), repo(n[k])
        if rv != rn: c.append((k, x, y, sorted(rn - rv), sorted(rv - rn)))
        elif file(v[k]) != file(n[k]): f2.append((k, sorted(file(n[k]) - file(v[k])), sorted(file(v[k]) - file(n[k]))))
print('da 0 a >0:', len(a))
for k, y, f in a: print('  ', ';'.join(k), y, f[:300])
print('da >0 a 0:', len(b))
for k, x, f in b: print('  ', ';'.join(k), x, f[:300])
print('con risultati in tutte e due, repo dei primi 10 cambiati:', len(c))
for k, x, y, nu, via in c: print('  ', ';'.join(k), x, '->', y, 'entrati:', ' '.join(nu)[:300], 'usciti:', ' '.join(via)[:300])
print('stessi repo ma file dei primi 10 cambiati:', len(f2))
for k, nu, via in f2: print('  ', ';'.join(k), 'entrati:', ' '.join(nu)[:300], 'usciti:', ' '.join(via)[:300])
print('con risultati in tutte e due, totale cambiato:', len(t))
for k, x, y in t: print('  ', ';'.join(k), x, '->', y)
