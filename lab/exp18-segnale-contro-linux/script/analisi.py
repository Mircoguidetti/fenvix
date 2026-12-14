"""Analisi della prova 18 (primo metodo; il secondo, indipendente, e' analisi.sh in awk).

Uso: python3 analisi.py CARTELLA_RISULTATI > analisi.out
La cartella contiene una sottocartella per prova (meta.json, campioni.csv, passi_*.json, regolatore.json).

Cosa si conta (PIANO.md, "Cosa si misura" e "Regola per il verdetto"):
- RAM: integrale nel tempo (trapezi) di memory.usage_in_bytes del padre `docker`, da t0_rigioco a t1_rigioco, in GiB*s.
  RAM liberata = 1 - integrale / mediana degli integrali di N (stessa scala).
- Lavoro: durata di ogni azione (instance_id, passo, indice). Riferimento = mediana delle ripetizioni di N.
  Esclusa dalle statistiche un'azione il cui codice d'uscita cambia tra le ripetizioni di N, o che manca in una prova.
  Rallentamento = somma durate / somma durate di riferimento - 1, sulle azioni comuni.
  Ritardo per azione = durata - riferimento: mediana, p95, p99 (percentile con interpolazione lineare).
- Ripristini d'urgenza: (fault maggiori + refault dei file) dell'azione meno la mediana in N; azioni con > 0 e > 1000.
- Errori: OOM (oom_kill), codici d'uscita diversi dal valore comune di N, azioni fallite (errore).
"""
import csv
import glob
import json
import os
import random
import statistics
import sys

SOGLIA_RALL = 0.05
SOGLIA_P99 = 1.0


def percentile(v, p):
    v = sorted(v)
    if not v:
        return float('nan')
    k = (len(v) - 1) * p
    i = int(k)
    j = min(i + 1, len(v) - 1)
    return v[i] + (v[j] - v[i]) * (k - i)


def carica(d):
    meta = json.load(open(os.path.join(d, 'meta.json')))
    t0, t1 = meta['t0_rigioco'], meta['t1_rigioco']
    serie = []
    with open(os.path.join(d, 'campioni.csv')) as f:
        for r in csv.DictReader(f):
            if r['chi'] == 'padre':
                serie.append((float(r['t']), int(r['usage']), int(r['total_rss'])))
    serie = [x for x in serie if t0 <= x[0] <= t1]
    integ = anon = 0.0
    for (ta, ua, ra), (tb, ub, rb) in zip(serie, serie[1:]):
        integ += (ua + ub) / 2 * (tb - ta)
        anon += (ra + rb) / 2 * (tb - ta)
    azioni = {}
    for p in glob.glob(os.path.join(d, 'passi_*.json')):
        j = json.load(open(p))
        for passo in j['passi']:
            for k, a in enumerate(passo['azioni']):
                azioni[(j['instance_id'], passo['n'], k)] = {
                    'durata': a['durata_s'], 'exit': a.get('exit_code'), 'errore': 'errore' in a,
                    'fault': a.get('d_pgmajfault', 0) + a.get('d_workingset_refault_file', 0),
                    'refault_anon': a.get('d_workingset_refault_anon', 0)}
    reg = {}
    if os.path.exists(os.path.join(d, 'regolatore.json')):
        reg = json.load(open(os.path.join(d, 'regolatore.json')))
    return {'dir': os.path.basename(d), 'meta': meta, 'ram_gibs': integ / 2**30, 'anon_gibs': anon / 2**30,
            'azioni': azioni, 'reg': reg, 'oom': sum(meta.get('oom_kill', {}).values()),
            'rigioco_ko': sum(1 for v in meta.get('codice_rigioco', {}).values() if v != 0)}


def riferimento(ns):
    chiavi = set.intersection(*[set(n['azioni']) for n in ns])
    rif, escluse = {}, 0
    for c in chiavi:
        es = {n['azioni'][c]['exit'] for n in ns}
        if len(es) > 1 or any(n['azioni'][c]['errore'] for n in ns):
            escluse += 1
            continue
        rif[c] = {'durata': statistics.median(n['azioni'][c]['durata'] for n in ns),
                  'fault': statistics.median(n['azioni'][c]['fault'] for n in ns), 'exit': es.pop()}
    return rif, escluse


def misura(p, rif, ram_n):
    comuni = [c for c in rif if c in p['azioni']]
    mancanti = len(rif) - len(comuni)
    rit = [p['azioni'][c]['durata'] - rif[c]['durata'] for c in comuni]
    tot = sum(p['azioni'][c]['durata'] for c in comuni)
    tot_n = sum(rif[c]['durata'] for c in comuni)
    extra = [p['azioni'][c]['fault'] - rif[c]['fault'] for c in comuni]
    # bootstrap del p99 sulle traiettorie
    per_tr = {}
    for c, r in zip(comuni, rit):
        per_tr.setdefault(c[0], []).append(r)
    tr = sorted(per_tr)
    rng = random.Random(18)
    boot = []
    for _ in range(1000):
        v = []
        for t in (rng.choice(tr) for _ in tr):
            v += per_tr[t]
        boot.append(percentile(v, 0.99))
    return {'ram_liberata': 1 - p['ram_gibs'] / ram_n, 'ram_gibs': p['ram_gibs'], 'anon_gibs': p['anon_gibs'],
            'rall': tot / tot_n - 1 if tot_n else float('nan'),
            'mediana': percentile(rit, 0.5), 'p95': percentile(rit, 0.95), 'p99': percentile(rit, 0.99),
            'p99_boot_90': (percentile(boot, 0.05), percentile(boot, 0.95)),
            'azioni': len(comuni), 'mancanti': mancanti,
            'ripr_0': sum(1 for x in extra if x > 0), 'ripr_1000': sum(1 for x in extra if x > 1000),
            'fault_extra': sum(x for x in extra if x > 0),
            'exit_diversi': sum(1 for c in comuni if p['azioni'][c]['exit'] != rif[c]['exit']),
            'errori': sum(1 for c in comuni if p['azioni'][c]['errore']),
            'oom': p['oom'], 'rigioco_ko': p['rigioco_ko'],
            'cpu_reg_s': p['reg'].get('cpu_s', 0.0),
            'svuotamenti': sum(v['svuotamenti'] for v in p['reg'].get('sandbox', {}).values())}


def interpola(curva, x):
    """Rallentamento e p99 interpolati linearmente alla RAM liberata x; curva = [(ram, rall, p99)]."""
    c = sorted(curva)
    for (x0, r0, q0), (x1, r1, q1) in zip(c, c[1:]):
        if x0 <= x <= x1 and x1 > x0:
            w = (x - x0) / (x1 - x0)
            return r0 + w * (r1 - r0), q0 + w * (q1 - q0)
    return None


def main():
    cart = sys.argv[1]
    prove = [carica(d) for d in sorted(glob.glob(os.path.join(cart, '*'))) if os.path.exists(os.path.join(d, 'meta.json'))
             and os.path.exists(os.path.join(d, 'campioni.csv'))]
    for scala in sorted({p['meta']['scala'] for p in prove}):
        ps = [p for p in prove if p['meta']['scala'] == scala]
        ns = [p for p in ps if p['meta']['condizione'] == 'N']
        if not ns:
            continue
        rif, escluse = riferimento(ns)
        ram_n = statistics.median(n['ram_gibs'] for n in ns)
        tot_ns = [sum(n['azioni'][c]['durata'] for c in rif) for n in ns]
        rumore = (max(tot_ns) - min(tot_ns)) / statistics.mean(tot_ns)
        print(f'== scala {scala:g}')
        print(f'N: {len(ns)} ripetizioni, RAM {ram_n:.1f} GiB*s (mediana), azioni di riferimento {len(rif)}, '
              f'escluse {escluse}, rumore del tempo totale dei tool tra le N {100*rumore:.1f}%')
        gruppi = {}
        for p in ps:
            gruppi.setdefault((p['meta']['condizione'], p['meta']['parametro']), []).append(misura(p, rif, ram_n))
        print('cond\tparam\trip\tRAM_lib%\tanon_GiBs\trall%\tmed_s\tp95_s\tp99_s\tp99_boot90\tripr>0\tripr>1000\t'
              'fault_extra\texit_div\terrori\toom\tsvuot\tcpu_reg_s\tmancanti')
        print('-- per prova (da confrontare con analisi_awk.out)')
        for p in sorted(ps, key=lambda p: (p['meta']['condizione'], p['meta']['parametro'], p['dir'])):
            m = misura(p, rif, ram_n)
            print(f"{p['dir']}\t{p['meta']['condizione']}\t{p['meta']['parametro']}\t{100*m['ram_liberata']:.1f}\t"
                  f"{100*m['rall']:.1f}\t{m['p99']:.3f}")
        sintesi = {}
        for (c, par), ms in sorted(gruppi.items()):
            m = {k: statistics.mean(x[k] for x in ms) for k in ms[0] if k != 'p99_boot_90'}
            m['p99_max'] = max(x['p99'] for x in ms)
            m['rall_max'] = max(x['rall'] for x in ms)
            sintesi[(c, par)] = m
            b = ms[0]['p99_boot_90']
            print(f'{c}\t{par}\t{len(ms)}\t{100*m["ram_liberata"]:.1f}\t{m["anon_gibs"]:.1f}\t{100*m["rall"]:.1f}\t'
                  f'{m["mediana"]:.3f}\t{m["p95"]:.3f}\t{m["p99"]:.3f}\t{b[0]:.2f}-{b[1]:.2f}\t{m["ripr_0"]:.0f}\t'
                  f'{m["ripr_1000"]:.0f}\t{m["fault_extra"]:.0f}\t{m["exit_diversi"]:.0f}\t{m["errori"]:.0f}\t'
                  f'{m["oom"]:.0f}\t{m["svuotamenti"]:.0f}\t{m["cpu_reg_s"]:.1f}\t{m["mancanti"]:.0f}')
        print('-- punto migliore sotto soglia (rallentamento <= 5% e p99 <= 1 s, in ogni ripetizione)')
        migliori = {}
        for c in sorted({k[0] for k in sintesi} - {'N'}):
            ok = [(m['ram_liberata'], par) for (cc, par), m in sintesi.items()
                  if cc == c and m['rall_max'] <= SOGLIA_RALL and m['p99_max'] <= SOGLIA_P99]
            prov = sum(1 for k in sintesi if k[0] == c)
            if ok:
                r, par = max(ok)
                migliori[c] = (r, par)
                print(f'{c}: parametro {par}, RAM liberata {100*r:.1f}% ({prov} valori provati)')
            else:
                vicino = min(((max(m['rall_max'] / SOGLIA_RALL, m['p99_max'] / SOGLIA_P99), par, m)
                              for (cc, par), m in sintesi.items() if cc == c), key=lambda x: x[0])
                print(f'{c}: nessun punto sotto soglia ({prov} valori provati); il piu vicino: parametro {vicino[1]}, '
                      f'RAM {100*vicino[2]["ram_liberata"]:.1f}%, rall {100*vicino[2]["rall_max"]:.1f}%, '
                      f'p99 {vicino[2]["p99_max"]:.2f} s')
        segn = [c for c in ('C', 'Cpre') if c in migliori]
        if segn:
            s = max(segn, key=lambda c: migliori[c][0])
            rs = migliori[s][0]
            print(f'-- confronto: segnale {s} ({migliori[s][1]}) libera {100*rs:.1f}%')
            for c in ('A', 'Apadre', 'Binatt', 'Bpress'):
                if c in migliori:
                    print(f'   contro {c} migliore ({migliori[c][1]}): {100*migliori[c][0]:.1f}% -> rapporto '
                          f'{rs/migliori[c][0] if migliori[c][0] > 0 else float("inf"):.2f}, differenza '
                          f'{100*(rs-migliori[c][0]):.1f} punti')
                curva = [(m['ram_liberata'], m['rall'], m['p99']) for (cc, par), m in sintesi.items() if cc == c]
                if curva:
                    v = interpola(curva, rs)
                    if v:
                        print(f'   {c} alla stessa RAM ({100*rs:.1f}%), interpolato: rallentamento {100*v[0]:.1f}%, '
                              f'p99 {v[1]:.2f} s')
                    else:
                        print(f'   {c}: la curva misurata non arriva a {100*rs:.1f}% di RAM liberata '
                              f'(massimo {100*max(x[0] for x in curva):.1f}%)')


if __name__ == '__main__':
    main()
