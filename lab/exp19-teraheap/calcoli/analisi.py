#!/usr/bin/env python3
"""Prova 19: legge i file grezzi dei giri (esito.txt, driver.out, campioni.tsv, t_inizio/fine_esterno) e calcola:
tempo mediano di A, rapporto di ogni variante con A, e la RAM minima (tetto T) entro +10% per G1 (A/B) e TeraHeap (C).
Uso: analisi.py <dir_campagna>   (stampa una tabella e il riepilogo)."""
import os, re, sys, statistics as st

root = sys.argv[1]
righe = []
for dp, dn, fn in os.walk(root):
    if 'esito.txt' not in fn:
        continue
    rel = os.path.relpath(dp, root).split(os.sep)   # conf/T<t>/H<h>/rep<r>
    if len(rel) != 4:
        continue
    conf, T, H, rep = rel
    es = open(os.path.join(dp, 'esito.txt')).read()
    m = re.search(r'esito=(\S+)', es); esito = m.group(1) if m else 'sconosciuto'
    oom = re.search(r'oom_kill (\d+)', es); oom = int(oom.group(1)) if oom else -1
    mu = re.search(r'max_usage=(\d+)', es); mu = int(mu.group(1)) if mu else -1
    tempo = None
    try:
        for l in open(os.path.join(dp, 'driver.out')):
            if l.startswith('PR_TEMPO_S '):
                tempo = float(l.split()[1])
    except FileNotFoundError:
        pass
    try:
        est = float(open(os.path.join(dp, 't_fine_esterno')).read()) - float(open(os.path.join(dp, 't_inizio_esterno')).read())
    except Exception:
        est = None
    h2 = 0
    try:
        for i, l in enumerate(open(os.path.join(dp, 'campioni.tsv'))):
            if i == 0: continue
            c = l.rstrip('\n').split('\t')
            if len(c) > 10 and c[10].isdigit():
                h2 = max(h2, int(c[10]))
    except FileNotFoundError:
        pass
    righe.append(dict(conf=conf, T=int(T[1:]), H=H[1:], rep=rep, esito=esito, tempo=tempo if esito == 'ok' else None,
                      est=est, oom=oom, max_usage=mu, h2_kb=h2))

righe.sort(key=lambda r: (r['conf'], -r['T'], r['H'], r['rep']))
print('conf\tT_GiB\theap\trep\tesito\ttempo_s\testerno_s\toom_kill\tmax_usage_GiB\th2_rss_max_MiB')
for r in righe:
    print(f"{r['conf']}\t{r['T']/2**30:.2f}\t{r['H']}\t{r['rep']}\t{r['esito']}\t{r['tempo'] if r['tempo'] is not None else '-'}\t"
          f"{r['est']:.1f}\t{r['oom']}\t{r['max_usage']/2**30:.2f}\t{r['h2_kb']/1024:.0f}" if r['est'] is not None else
          f"{r['conf']}\t{r['T']/2**30:.2f}\t{r['H']}\t{r['rep']}\t{r['esito']}\t-\t-\t{r['oom']}\t-\t-")

A = [r['tempo'] for r in righe if r['conf'] == 'A' and r['tempo'] is not None]
if not A:
    sys.exit('nessun giro A riuscito')
a = st.median(A)
print(f"\nA: mediana {a:.3f} s su {len(A)} giri; max/min {max(A)/min(A):.3f}")
gruppi = {}
for r in righe:
    gruppi.setdefault((r['conf'], r['T'], r['H']), []).append(r)
print('\nconf\tT_GiB\theap\tgiri_ok/giri\tmediana_s\trapporto_A\tentro_10%')
minimo = {}
for (c, T, H), rs in sorted(gruppi.items(), key=lambda k: (k[0][0], -k[0][1], k[0][2])):
    ok = [x['tempo'] for x in rs if x['tempo'] is not None]
    # una variante vale solo se TUTTI i suoi giri finiscono
    if ok and len(ok) == len(rs):
        med = st.median(ok); rap = med / a; dentro = rap <= 1.10
    else:
        med = rap = None; dentro = False
    print(f"{c}\t{T/2**30:.2f}\t{H}\t{len(ok)}/{len(rs)}\t{med if med is None else round(med,3)}\t{rap if rap is None else round(rap,3)}\t{dentro}")
    fam = 'G1' if c in ('A', 'B') else ('TeraHeap' if c == 'C' else c)
    if dentro:
        minimo[fam] = min(minimo.get(fam, T), T)
print()
for fam in ('G1', 'TeraHeap'):
    v = minimo.get(fam)
    print(f"RAM minima entro +10% {fam}: {v/2**30:.2f} GiB" if v else f"RAM minima entro +10% {fam}: nessun tetto provato")
if 'G1' in minimo and 'TeraHeap' in minimo:
    print(f"Risparmio di TeraHeap rispetto a G1: {(1 - minimo['TeraHeap']/minimo['G1'])*100:.1f}%")
