"""Rifà la base del test del risveglio con lo stesso compilatore di S'.

Il revisore esterno (giro 3) ha visto che l'intero di test3-due-rocket.json era compilato prima del commit
ea5d8d5 (catene di mux trasformate in alberi), mentre S' è stato compilato dopo. Il giro 4 ha visto che la base
deve provare anche M2 (due copie in un programma), come due_rocket.py. Qui si compilano di nuovo, con il
compilatore di oggi e la stessa funzione due_rocket.misura, l'intero, S (101 istanze) e S' (con gli ingressi
per l'host): M1 a k = 9-32 e M2 a k = 16-40. Poi si rifanno i guadagni (il migliore fra M1 e M2 di ognuno),
la soglia per 1,15 e la tabella del ritorno all'intero.

Uso: python3 base_stesso_compilatore.py A.fnx A.ist.json test3-knockout.json risveglio.json USCITA.json
"""
import json
import sys
from concurrent.futures import ProcessPoolExecutor

import due_rocket
import knockout as KO
from risveglio import guadagno_core, guadagno_ritorno, C_PRUDENTE

KS1 = tuple(range(9, 33))
KS2 = tuple(range(16, 41))
_G = {}


def _prepara(A, MA, J, RIS):
    f = KO.fnx.leggi_testo(open(A).read())
    m = json.load(open(MA))
    r = json.load(open(J))
    S = set(r['AB']['spente_alte'])
    N, K = r['A']['N'], r['A']['K']
    tr = KO.traccia(f, m, N, K)
    cost, _ = KO.costanti_di(f, m, S, tr)
    ingr, _ = KO.ingressi_di(f, m, S)
    intero, _ = KO.knockout(f, m, set(), {})
    spento, _ = KO.knockout(f, m, S, cost, ingr)
    assert KO.confronta(f, spento, N, K)[0] is None
    S1 = S - set(json.load(open(RIS))['S_primo']['tolte'])
    c1, _ = KO.costanti_di(f, m, S1, tr)
    i1, _ = KO.ingressi_di(f, m, S1)
    primo, _ = KO.knockout(f, m, S1, c1, i1)
    assert KO.confronta(f, primo, N, K)[0] is None
    return {'intero': intero, 'spento': spento, 'S_primo': primo}


def _init(A, MA, J, RIS):
    _G.update(_prepara(A, MA, J, RIS))


def _uno(arg):
    nome, M, k = arg
    g = _G[nome] if M == 'M1' else _G.setdefault(nome + '2', due_rocket.due_copie(_G[nome]))
    return nome, M, k, due_rocket.misura(g, k)


def velocita(d, C):
    """Migliore copie / VCPL fra M1 e M2: copie = 1/k o C // k (M1), 2/k o 2 (C // k) (M2), come due_rocket.py."""
    v = {}
    for M, n in (('M1', 1), ('M2', 2)):
        for k, x in d[M].items():
            if x['sta']:
                v[f'{M} k={k}'] = (n / (int(k) * x['vcpl'])) if C is None else n * (C // int(k)) / x['vcpl']
    best = max(v, key=v.get)
    return v[best], best


def ritorno(carichi, K_S, c_i, c_s):
    out = {}
    for c, x in carichi.items():
        t = x['primo_sveglio']
        out[c] = {f'P{P}_D{Dd}': guadagno_ritorno(x['N'], K_S, t, P, Dd, c_i, c_s)
                  for P in (1000, 10000) for Dd in (0, 1000)}
        out[c]['peggiore'] = {f'P{P}_D{Dd}': guadagno_ritorno(x['N'], K_S, K_S, P, Dd, c_i, c_s)
                              for P in (1000, 10000) for Dd in (0, 1000)}
    return out


def main():
    A, MA, J, RIS, OUT = sys.argv[1:6]
    nomi = ('intero', 'spento', 'S_primo')
    lavori = [(n, 'M1', k) for n in nomi for k in KS1] + [(n, 'M2', k) for n in nomi for k in KS2]
    base = {n: {'M1': {}, 'M2': {}} for n in nomi}
    with ProcessPoolExecutor(4, initializer=_init, initargs=(A, MA, J, RIS)) as ex:
        for nome, M, k, x in ex.map(_uno, lavori):
            base[nome][M][str(k)] = x
            print(nome, M, k, json.dumps(x), flush=True)
    r = json.load(open(RIS))
    # controllo: S' M1 ricompilato qui deve dare gli stessi VCPL di risveglio.json
    vecchio = r['S_primo']['compilato']['con_ingressi']['tabella']
    diversi = {k: (x['vcpl'], base['S_primo']['M1'][k]['vcpl']) for k, x in vecchio.items()
               if x['sta'] and x['vcpl'] != base['S_primo']['M1'][k]['vcpl']}
    out = {'compilatore': "lo stesso per tutti (dopo ea5d8d5)", 'base': base, 'S_primo_uguale_a_risveglio_json': diversi or True}
    for C, nomeC in ((None, 'C_libero'), (C_PRUDENTE, 'C_266')):
        v = {n: velocita(base[n], C) for n in nomi}
        out[nomeC] = {'migliore': {n: v[n][1] for n in nomi},
                      'S_contro_intero': v['spento'][0] / v['intero'][0],
                      'S_primo_contro_intero': v['S_primo'][0] / v['intero'][0]}
    # soglia per 1,15 con 266 core: S' al suo k migliore (M1), VCPL massimo e istruzioni a pari qualità di divisione
    v_int, best_int = velocita(base['intero'], C_PRUDENTE)
    v_s1, best_s1 = velocita(base['S_primo'], C_PRUDENTE)
    M, k = best_s1.split(' k=')
    x = base['S_primo'][M][k]
    copie = (2 if M == 'M2' else 1) * (C_PRUDENTE // int(k))
    vcpl_max = copie / (1.15 * v_int)
    out['soglia_1_15'] = {'intero': best_int, 'S_primo': best_s1, 'copie_S_primo': copie, 'vcpl_S_primo': x['vcpl'],
                          'vcpl_max': vcpl_max, 'istruzioni_S_primo': x['istruzioni'],
                          'istruzioni_obiettivo': vcpl_max * x['istruzioni'] / x['vcpl'],
                          'tetto_S_primo_meno_S_M1_stesso_k': x['istruzioni'] - base['spento'][M][k]['istruzioni']}
    # ritorno all'intero: costo per copia = core per copia × VCPL (k o k/2), al migliore con C = 266
    def costo(n):
        _vv, b = velocita(base[n], C_PRUDENTE)
        M, k = b.split(' k=')
        return int(k) / (2 if M == 'M2' else 1) * base[n][M][k]['vcpl'], b
    (c_i, bi), (c_s, bs) = costo('intero'), costo('spento')
    out['ritorno'] = {'intero': bi, 'spento': bs, 'c_i': c_i, 'c_s': c_s,
                      'carichi': ritorno(r['carichi'], r['K_S'], c_i, c_s)}
    json.dump(out, open(OUT, 'w'), indent=1, sort_keys=True)
    print(json.dumps({k: v for k, v in out.items() if k not in ('base', 'ritorno')}, indent=1))
    print('c_i', c_i, bi, 'c_s', c_s, bs)


if __name__ == '__main__':
    main()
