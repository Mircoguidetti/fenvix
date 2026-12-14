#!/usr/bin/env python3
"""Modo 1 (Python). Conta, sul tempo totale dei job (somma dei passi):
 a) la ripartizione per categoria di passo (prepara, dipendenze, lavoro, pubblica);
 b) il tempo dei job rifatti su input identici: stesso repo, workflow, nome job e stesso albero dei file (tree_id)
    di un job di un run finito con successo, che era GIA' FINITO quando il job attuale e' partito.
    Una cache dei risultati avrebbe potuto saltarlo.
 Esclusi dal "rifatto" (contano solo nel totale): job con nome ripetuto nello stesso run (matrici con nomi troncati:
 non si sa quale e' quale) e job senza orari.
Uso: python3 analizza.py jobs2.tsv [chiave: tree_id|head_sha]"""
import csv, sys
from collections import defaultdict, Counter
csv.field_size_limit(10**8)
chiave = sys.argv[2] if len(sys.argv) > 2 else 'tree_id'
rows = [r for r in csv.DictReader(open(sys.argv[1]), delimiter='\t', quoting=csv.QUOTE_NONE)
        if r[chiave] not in ('', 'None')]
dup = Counter((r['run_id'], r['attempt'], r['job']) for r in rows)
cat = ['prepara', 'dipendenze', 'lavoro', 'pubblica']
def t(x):
    try: return float(x)
    except Exception: return None
rows.sort(key=lambda r: t(r['inizio_job']) if t(r['inizio_job']) is not None else float('inf'))
tot = defaultdict(float); rif = defaultdict(float); n = 0; rif_n = 0; amb = 0.0
per_ev = defaultdict(lambda: [0.0, 0.0]); fine_min = {}
for r in rows:
    s = float(r['sec_tot']); n += 1
    for c in cat: tot[c] += float(r['sec_' + c])
    tot['tutto'] += s; per_ev[r['evento']][0] += s
    ini, fin = t(r['inizio_job']), t(r['fine_job'])
    if dup[(r['run_id'], r['attempt'], r['job'])] > 1 or ini is None:
        amb += s; continue
    k = (r['repo'], r['workflow'], r['job'], r[chiave])
    if k in fine_min and fine_min[k] <= ini:
        rif_n += 1; rif['tutto'] += s; per_ev[r['evento']][1] += s
        for c in cat: rif[c] += float(r['sec_' + c])
    if r['esito'] == 'success' and fin is not None:
        fine_min[k] = min(fine_min.get(k, fin), fin)
T = tot['tutto']
print(f'chiave: {chiave}  job: {n}  repo: {len({r["repo"] for r in rows})}  ore totali: {T/3600:.0f}')
for c in cat: print(f'  quota {c}: {100*tot[c]/T:.1f}%')
print(f'escluso perche ambiguo o senza orari: {100*amb/T:.1f}% del tempo')
print(f'job rifatti su input identici dopo un successo gia finito: {rif_n} job, {100*rif["tutto"]/T:.1f}% del tempo')
for c in cat: print(f'  di cui {c}: {100*rif[c]/T:.1f}% del tempo totale')
ns = sum(a for e, (a, b) in per_ev.items() if e != 'schedule'); nb = sum(b for e, (a, b) in per_ev.items() if e != 'schedule')
print(f'senza i run a orario (schedule): rifatto {100*nb/ns:.1f}% del loro tempo')
for e, (a, b) in sorted(per_ev.items(), key=lambda x: -x[1][0])[:6]: print(f'  {e}: {100*a/T:.1f}% del tempo, rifatto {100*b/a:.1f}%')
