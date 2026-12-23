"""Le tabelle di RISULTATI.md dai JSON di risultati/. Secondo modo: conti.sh (jq e awk). Uso: python3 conti.py [CARTELLA]"""
import collections
import glob
import json
import os
import statistics
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
F_MHZ, TX = 250, (0, 2.74, 6.38)                 # t_x in µs, STIMATI: lr10-fnxir/RISULTATI-LR10.md §4
SEMI = (1, 2, 3)
LUT_PRUDENTE, LUT_CORE, LUT_CORSIA = 1303680 * 5 // 6, 3273, 26716   # o8-memorie/RISULTATI-O8.md §3; corsia Lf 4 da registri/RISULTATI.md §4


def velocita(a, b, tx):
    """quante volte b è più veloce di a"""
    return (a + F_MHZ * tx) / (b + F_MHZ * tx)


def incroci(mandano, ricevono):
    """come registri/costo.py: 8 porte che scelgono fra chi manda (25 bit), ogni core che riceve sceglie fra 9 (28 bit)"""
    return 8 * 25 * -(-(mandano - 1) // 3) + ricevono * 28 * 3


def main():
    d = {}
    for f in sorted(glob.glob(os.path.join(sys.argv[1] if len(sys.argv) > 1 else os.path.join(QUI, 'risultati'), 'p*.json'))):
        with open(f) as h:
            x = json.load(h)
        d[(x['k'], x['corsia'], x['seme'], x['fpga'])] = x
    forme = ((331, False), (315, True), (420, True), (420, False))
    print('## VCPL di ogni FPGA (0-7) e della macchina: core, corsia, seme')
    macchina = {}
    for k, c in forme:
        for s in SEMI:
            v = [d.get((k, c, s, p), {}).get('vcpl') for p in range(8)]
            if None not in v:
                macchina[(k, c, s)] = max(v)
            print('vcpl', k, 'con' if c else 'senza', s, *('-' if x is None else x for x in v), macchina.get((k, c, s), '-'))
    print('## velocità a t_x 0, 2.74, 6.38 µs, seme per seme e mediana: da -> a')
    nome = {f: f"{f[0]}{'con' if f[1] else 'senza'}" for f in forme}
    for a, b in ((forme[0], forme[1]), (forme[1], forme[2]), (forme[0], forme[2]), (forme[0], forme[3]), (forme[3], forme[2])):
        r = []
        for s in SEMI:
            if a + (s,) in macchina and b + (s,) in macchina:
                r.append([velocita(macchina[a + (s,)], macchina[b + (s,)], t) for t in TX])
                print('velocita', nome[a], nome[b], s, *(f'{x:.3f}' for x in r[-1]))
        if len(r) == len(SEMI):
            print('velocita', nome[a], nome[b], 'mediana', *(f'{statistics.median(x):.3f}' for x in zip(*r)))
    print('## caso peggiore per la corsia: il 331 senza corsia al suo limite, sotto il quale quella divisione non può scendere, contro 315 con')
    for s in SEMI:
        v = [d.get((331, False, s, p), {}).get('limite') for p in range(8)]
        if None not in v and (315, True, s) in macchina:
            print('prudente', 331, 315, s, max(v), *(f'{velocita(max(v), macchina[(315, True, s)], t):.3f}' for t in TX))
    print('## per i core in più: il 315 al limite con le istruzioni trovate (altre possono averne uno più basso) contro il 420 misurato')
    for s in SEMI:
        v = [d.get((315, True, s, p), {}).get('limite') for p in range(8)]
        if None not in v and (420, True, s) in macchina:
            print('prudente', 315, 420, s, max(v), *(f'{velocita(max(v), macchina[(420, True, s)], t):.3f}' for t in TX))
    print('## dalla misura già fatta (2.570, 331 core senza corsia, seme 1)')
    for k, c in forme[1:3]:
        m = [macchina[(k, c, s)] for s in SEMI if (k, c, s) in macchina]
        if len(m) == len(SEMI):
            print('da2570', k, statistics.median(m), *(f'{velocita(2570, statistics.median(m), t):.3f}' for t in TX))
    print('## margine sul traguardo (3 volte Verilator): clock (35,96 µs - t_x) / VCPL, mediana dei semi, t_x 2.74 e 6.38')
    for k, c in forme:
        m = [macchina[(k, c, s)] for s in SEMI if (k, c, s) in macchina]
        if len(m) == len(SEMI):
            print('margine', k, 'con' if c else 'senza', *(f'{F_MHZ * (35.96 - t) / statistics.median(m):.2f}' for t in TX[1:]))
    print('## corsia: core, istruzioni, SEND fatti e arrivati, XSEND, chi manda e chi riceve (massimi), registri nel banco più pieno, distacco dal limite %')
    for k, c in forme[1:3]:
        v = [x for (kk, cc, _s, _p), x in d.items() if (kk, cc) == (k, c)]
        if v:
            n = [x['ricontrollo'] for x in v]
            print('corsia', k, max(x['istruzioni_corsia'] for x in v), *(max(y[q] for y in n) for q in (
                'send_corsia', 'arrivi_corsia', 'xsend_corsia', 'mandano', 'ricevono', 'registri_max_banco')),
                f"{min(100 * (x['vcpl'] / x['limite'] - 1) for x in v):.1f} {max(100 * (x['vcpl'] / x['limite'] - 1) for x in v):.1f}")
            lut = LUT_CORSIA + max(incroci(y['mandano'], y['ricevono']) for y in n)
            tutti = LUT_CORSIA + incroci(k, k)   # un circuito solo per tutte le FPGA: ogni core può parlare con la corsia
            for nome, y in (('lut', lut), ('lut_tutti', tutti)):
                print(nome, k, y, (LUT_PRUDENTE - y) // LUT_CORE, (LUT_PRUDENTE - y) // k)
    print('## registri dei core normali: pipeline, rete, core oltre 1.792 / 256 (massimi)')
    for k, c in forme:
        n = [x['ricontrollo'] for (kk, cc, _s, _p), x in d.items() if (kk, cc) == (k, c)]
        if n:
            print('registri', k, 'con' if c else 'senza', *(max(y[q] for y in n) for q in ('pipeline_max', 'rete_max', 'core_oltre_v2')))
    quante = collections.Counter((x['k'], x['corsia']) for x in d.values())
    print('## corse', *(f'{k}{"" if c else " senza"}: {quante[(k, c)]}' for k, c in forme))


if __name__ == '__main__':
    main()
