"""Seguito del test 3: due Rocket spenti nei core di uno intero (docs/rtl-fpga/idee-fable/PIANO-TEST3-DUE-ROCKET.md).

- due_copie(f): un FNX-IR con due copie di f, nomi con prefisso c0/ e c1/, ingressi e uscite separati.
- M1: una copia, intera e spenta (A ∩ B del test 3, con gli ingressi per l'host), k = 8, 16, 32, 64, 128.
- M2: due copie nello stesso programma, k = 16, 32, 64, 128.
- Per ogni compilazione: VCPL, cammino critico (max priorità del calendario) e nodi nel core più carico, per capire
  cosa limita il VCPL (revisore esterno giro 1).
- K_IN_PIU, K2_IN_PIU (facoltativi): altri k per M1 e per M2, per esempio 9,10,...,14 (dove lo spento sta e
  l'intero no). Corsa salvata: K_IN_PIU = 9,10,11,12,13,14,20,24 e K2_IN_PIU = 20,22,24,26,28.
Uso: /home/claude/strumenti/venv/bin/python -I due_rocket.py A.fnx A.ist.json test3-knockout.json USCITA.json [K_IN_PIU [K2_IN_PIU]]
"""
import collections
import json
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'compilatore'))
import knockout as KO  # noqa: E402

C_PRUDENTE = 266          # core per FPGA con Rocket grande, caso prudente (PROGETTO-fase2.md T1, STIMATO)


def due_copie(f):
    g = KO.fnx.Fnx()
    g.nome, g.clock = f.nome, f.clock
    for c in ('c0', 'c1'):
        n = {}
        for i, nome, w in f.ingressi:
            n[i] = g.ingresso(f'{c}/{nome}', w)
        for r, d in f.regs.items():
            n[r] = g.registro(f'{c}/{d["nome"]}', d['larghezza'], d['init'], d['interno'])
        for x, d in f.mems.items():
            n[x] = g.memoria(f'{c}/{d["nome"]}', d['larghezza'], d['profondita'], f'{c}/{d["vnome"]}')
        for i, (op, w, args, interi) in f.nodi.items():
            n[i] = g.op(op, w, [n[a] for a in args], interi)
        for r, d in f.regs.items():
            g.prossimo(n[r], n[d['next']])
        for x, d in f.mems.items():
            for en, ind, dato in d['scritture']:
                g.scrivi(n[x], n[en], n[ind], n[dato])
        for nome, v in f.uscite:
            g.uscita(f'{c}/{nome}', n[v])
    return g


def misura(g, k):
    """Compila a k fisso. Solo gli errori con cui il compilatore stesso dice "non sta" (le tre classi che
    compila_fpga.py prende quando cerca k) diventano sta=False; ogni altro errore si ferma qui."""
    import calendario
    import compila
    import compila_fpga
    visto = {}
    originale = calendario._calendario

    def guarda(P, *a):                           # solo lettura, dopo il calendario vero: il compilatore non cambia
        originale(P, *a)
        visto['cammino_critico'] = max(z.prio for z in P.nodi)
        visto['nodi_core_max'] = max(collections.Counter(z.core for z in P.nodi).values())
    calendario._calendario = guarda
    t0 = time.time()
    try:
        _d, _p, info = compila_fpga.compila_fpga(g, 1, k=k)
    except (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi) as e:
        return {'sta': False, 'errore': f'{type(e).__name__}: {str(e)[:160]}'}
    finally:
        calendario._calendario = originale
    ist = info['istruzioni']
    return {'sta': True, 'vcpl': info['vcpl'], 'parole_max': max(ist.values()), 'nop': sum(info['nop'].values()),
            'istruzioni': sum(ist.values()), 'secondi': round(time.time() - t0, 1), **visto}


def main():
    A, MA, J, OUT = sys.argv[1:5]
    k_in_piu = tuple(int(x) for x in sys.argv[5].split(',')) if len(sys.argv) > 5 else ()
    k2_in_piu = tuple(int(x) for x in sys.argv[6].split(',')) if len(sys.argv) > 6 else ()
    f = KO.fnx.leggi_testo(open(A).read())
    m = json.load(open(MA))
    r = json.load(open(J))
    S = set(r['AB']['spente_alte'])
    N, K = r['A']['N'], r['A']['K']
    tr = KO.traccia(f, m, N, K)
    cost, _ = KO.costanti_di(f, m, S, tr)
    ingr, _bit = KO.ingressi_di(f, m, S)
    intero, _ = KO.knockout(f, m, set(), {})
    spento, _ = KO.knockout(f, m, S, cost, ingr)
    assert KO.confronta(f, spento, N, K)[0] is None
    out = {'M1': {}, 'M2': {}}
    for nome, g in (('intero', intero), ('spento', spento)):
        out['M1'][nome] = {k: misura(g, k) for k in sorted(set((8, 16, 32, 64, 128) + k_in_piu))}
        print('M1', nome, json.dumps(out['M1'][nome]), flush=True)
        g2 = due_copie(g)
        out['M2'][nome] = {k: misura(g2, k) for k in sorted(set((16, 32, 64, 128) + k2_in_piu))}
        print('M2', nome, json.dumps(out['M2'][nome]), flush=True)
        json.dump(out, open(OUT, 'w'), indent=1, sort_keys=True)     # i dati restano anche se il seguito si ferma
    # velocità totale ∝ copie / VCPL con C core: copie = C // k_per_copia (M1) o 2 * (C // k) (M2)
    for C in (None, C_PRUDENTE):
        tab = {}
        for nome in ('intero', 'spento'):
            v = {}
            for k, x in out['M1'][nome].items():
                if x['sta']:
                    v[f'M1 k={k}'] = (1 / (k * x['vcpl'])) if C is None else (C // k) / x['vcpl']
            for k, x in out['M2'][nome].items():
                if x['sta']:
                    v[f'M2 k={k}'] = (2 / (k * x['vcpl'])) if C is None else 2 * (C // k) / x['vcpl']
            tab[nome] = v
        if not tab['intero'] or not tab['spento']:
            print(f'C={C}: una delle due versioni non sta con nessun k', flush=True)
            continue
        mi, ms = max(tab['intero'].values()), max(tab['spento'].values())
        out[f'velocita_C={C}'] = {'tabella': tab, 'migliore_intero': mi, 'migliore_spento': ms,
                                  'guadagno': ms / mi}
        print(f'C={C}: guadagno spento/intero al migliore = {ms / mi:.3f}', flush=True)
    json.dump(out, open(OUT, 'w'), indent=1, sort_keys=True)


if __name__ == '__main__':
    main()
