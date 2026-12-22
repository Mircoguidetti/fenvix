"""lr10-fnxir, punti 3 e 4: divisione su 8 FPGA di un FNX-IR, valori che attraversano, impacchettamento possibile (solo
conto) e, con --k, compilazione intera. Il compilatore della fase 2 e fase3a/a2 si usano da fuori, com'è: si avvolge solo
dividi_fpga per tenere la divisione compilata (come fase3a/a2/misura.py, che accetta solo k 80 e 96 e il 64 core).

Passi:
  1. la divisione (KaHyPar, seme dato) si fa una volta sul FNX-IR dopo catene e letture anticipate e si salva in --divisione;
  2. poi, come compila_fpga con solo_tagliate, si rifanno le letture anticipate solo per quelle tagliate;
  3. si contano i registri letti in una FPGA diversa dal padrone: parole = lettori x ceil(larghezza / 16), matrice 8 x 8;
  4. impacchettamento (solo conto, STIMATO: nessun FNX-IR nuovo): valori da meno di 16 bit che attraversano,
     a) "stesso padrone e stessi lettori": tutti i bit dei valori con la stessa FPGA padrona e lo stesso insieme di FPGA
        che li leggono, 16 per parola;
     b) "per coppia": tutti i bit da una FPGA a un'altra, 16 per parola (serve un pacco diverso per ogni destinazione);
        contando anche i valori larghi (bit in tutto / 16) è il minimo se i registri viaggiano interi, senza comprimere;
  5. --tsv: un valore che attraversa per riga (nome, larghezza, padrone, lettori);
  6. con --k: compilazione, VCPL e, se compila, la stessa uscita di misura.py che legge conto/otto.py --matrice.
Uso (python di strumenti/venv): python -I misura_lr10.py FNX --divisione D.pkl --uscita U.txt [--tsv T.tsv] [--k K] [--seme 1]
"""
import argparse
import collections
import hashlib
import math
import os
import pickle
import re
import resource
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(QUI, '..', 'fase1', 'fnxir'),
                os.path.join(QUI, '..', 'fase3a', 'a2')]
import fnx  # noqa: E402
import anticipa as ANT  # noqa: E402
import catene_mux  # noqa: E402
import dividi_fpga as DF  # noqa: E402

F = 8


def par(w):
    return -(-w // 16)


def famiglia(nome):
    """nome senza i numeri d'istanza e d'indice, per raggruppare."""
    return re.sub(r'\d+', '#', nome)


def attraversano(g, d):
    """[(nome, larghezza, padrone, (lettori))] dei registri letti fuori dal padrone."""
    out = []
    for i, r in g.regs.items():
        o = d.fpga_reg[i]
        q = tuple(p for p in range(F) if p != o and i in d.letti[p])
        if q:
            out.append((r['nome'], r['larghezza'], o, q))
    return out


def conti(att):
    oggi, a, b = collections.Counter(), collections.Counter(), collections.Counter()
    gruppi, bit_stretti, bit_tutti = collections.Counter(), collections.Counter(), collections.Counter()
    for _n, w, o, q in att:
        for p in q:
            oggi[(o, p)] += par(w)
            bit_tutti[(o, p)] += w
        if w < 16:
            gruppi[(o, q)] += w
            for p in q:
                bit_stretti[(o, p)] += w
        else:
            for p in q:
                a[(o, p)] += par(w)
                b[(o, p)] += par(w)
    for (o, q), bit in gruppi.items():
        for p in q:
            a[(o, p)] += math.ceil(bit / 16)
    for k, bit in bit_stretti.items():
        b[k] += math.ceil(bit / 16)
    minimo = collections.Counter({k: math.ceil(v / 16) for k, v in bit_tutti.items()})
    return oggi, a, b, minimo, len(gruppi)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('fnx')
    p.add_argument('--divisione', required=True)
    p.add_argument('--uscita', required=True)
    p.add_argument('--tsv')
    p.add_argument('--k', type=int)
    p.add_argument('--seme', type=int, default=1)
    x = p.parse_args()
    t0 = time.time()
    sha = hashlib.sha256(open(x.fnx, 'rb').read()).hexdigest()
    f = fnx.leggi_testo(open(x.fnx).read())
    n_op = len(f.nodi)
    print(f'letto {time.time() - t0:.0f} s', flush=True)
    if os.path.exists(x.divisione):
        s = pickle.load(open(x.divisione, 'rb'))
        if s['fnx_sha'] != sha or s['seme'] != x.seme:
            sys.exit('divisione salvata di un altro FNX-IR o di un altro seme')
    else:
        g0, _l = ANT.anticipa(catene_mux.catene_mux(f)[0])
        d0 = DF.dividi_fpga(g0, F, seme=x.seme)
        s = {'fnx_sha': sha, 'seme': x.seme, 'blocco_pozzo': dict(d0.blocco_pozzo), 'metodo': d0.metodo, 'km1': d0.km1,
             'impronta': d0.impronta, 'vertici': d0.vertici, 'piu_grande': d0.piu_grande}
        pickle.dump(s, open(x.divisione + '.nuovo', 'wb'))
        os.replace(x.divisione + '.nuovo', x.divisione)
        del g0, d0
        print(f'divisione fatta {time.time() - t0:.0f} s', flush=True)
    righe = [('fnx_sha', sha), ('operazioni', n_op), ('seme', x.seme), ('metodo', s['metodo']), ('km1', s['km1']),
             ('vertici', s['vertici']), ('vertice_piu_grande', s['piu_grande'])]
    presa = {}
    _dividi = DF.dividi_fpga

    def tieni(g, FF, **kw):
        d = _dividi(g, FF, **kw)
        presa['d'], presa['g'] = d, g
        return d
    info = None
    if x.k:
        import compila_fpga
        compila_fpga.DF.dividi_fpga = tieni
        try:
            _doc, _prog, info = compila_fpga.compila_fpga(f, F, k=x.k, sposta=True,
                                                          divisione=lambda g: tieni(g, F, fissa=s['blocco_pozzo']))
        except Exception as e:                      # il compilatore si ferma (registri, memorie, programma): si scrive
            righe.append(('compilazione_fermata', f'{type(e).__name__}: {str(e)[:300]}'))
    if 'd' not in presa or (x.k and info is None):
        c = catene_mux.catene_mux(f)[0]
        g, letture = ANT.anticipa(c)
        d = _dividi(g, F, fissa=s['blocco_pozzo'])
        if d.impronta != s['impronta']:
            sys.exit('FNX-IR diviso diverso da quello della divisione salvata')
        nome_d = {n: i for i, n in letture.items()}
        id_d = {r['nome']: i for i, r in g.regs.items()}
        tagl = [nome_d[n] for n in nome_d if any(id_d[n] in d.letti[q] for q in range(F) if q != d.fpga_reg[id_d[n]])]
        g, _l = ANT.anticipa(c, solo=tagl)
        tieni(g, F, fissa=d.blocco_pozzo)
        righe += [('letture_anticipate', f'{len(tagl)} su {len(letture)}')]
    d, g = presa['d'], presa['g']
    ops_f = [len(o) for o in d.ops]
    righe += [('operazioni_dopo_catene_e_letture', len(g.nodi)), ('operazioni_fpga', ' '.join(map(str, ops_f))),
              ('operazioni_con_copie', sum(ops_f))]
    att = attraversano(g, d)
    oggi, a, b, minimo, n_gruppi = conti(att)
    st = [y for y in att if y[1] < 16]
    righe += [('valori_che_attraversano', len(att)), ('di_cui_stretti', len(st)), ('di_cui_da_1_bit', sum(y[1] == 1 for y in att)),
              ('parole_scambiate', sum(oggi.values())), ('parole_stretti', sum(len(y[3]) for y in st)),
              ('parole_contatori_A2', sum(len(y[3]) * par(y[1]) for y in att if 'tl2axi4/count' in y[0])),
              ('parole_se_stretti_impacchettati_a', sum(a.values())), ('gruppi_a', n_gruppi),
              ('parole_se_stretti_impacchettati_per_coppia_b', sum(b.values())),
              ('parole_minimo_senza_comprimere', sum(minimo.values()))]
    for nome, m in (('coppie', oggi), ('pacchi_a', a), ('pacchi_b', b)):
        for o in range(F):
            righe.append((f'{nome}_da_{o}', ' '.join(str(m.get((o, q), 0)) for q in range(F))))
    fam = collections.Counter()
    for n, w, _o, q in st:
        fam[famiglia(n)] += len(q)
    for n, v in fam.most_common(25):
        righe.append(('famiglia_stretta', f'{v} {n}'))
    if info:
        sp = {q: z for q, z, ok in info['sposta'] if ok}
        senza = max(sp[q]['vcpl_prima'] if q in sp else v for q, v in enumerate(info['vcpl_fpga']))
        righe += [('k', x.k), ('vcpl', info['vcpl']), ('vcpl_senza_sposta', senza), ('vcpl_fpga', ' '.join(map(str, info['vcpl_fpga'])))]
        if info['parole_scambiate'] != sum(oggi.values()):
            righe.append(('ATTENZIONE', f"parole del compilatore {info['parole_scambiate']} diverse dal conto mio"))
        ist = info['istruzioni']
        righe += [('istruzioni', sum(ist.values())), ('istruzioni_core_piu_pieno', max(ist.values()))]
    righe += [('secondi', round(time.time() - t0)), ('picco_mib', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024)]
    open(x.uscita, 'w').write(''.join(f'{u} {v}\n' for u, v in righe))
    if x.tsv:
        with open(x.tsv, 'w') as h:
            for n, w, o, q in att:
                h.write(f"{n}\t{w}\t{o}\t{','.join(map(str, q))}\n")
    print(open(x.uscita).read(), end='')


if __name__ == '__main__':
    main()
