"""lr10-fnxir: i numeri derivati del documento, dai file di risultati/ (secondo modo: conti_lr10.awk, stessa uscita).
Uso: python3 conti_lr10.py   (dalla cartella lr10-fnxir)"""
import re

R = 'risultati/'


def righe(f):
    d = {}
    for r in open(R + f):
        p = r.rstrip('\n').split(' ', 1)
        if len(p) == 2:
            d.setdefault(p[0], p[1])
    return d


ops = int(re.search(r'operazioni (\d+)', open(R + 'conta-10x10.txt').read()).group(1))
dati = [r.split() for r in open('../fase2/numeri/dati.txt') if r.strip() and r[0] != '#']
FATTORE = float(next(r[1] for r in dati if r[0] == 'lr10_x86')) / float(next(r[4] for r in dati if r[1] == '64core-F8-k96'))  # come otto.py
stima = 34865 * FATTORE
print(f'operazioni per core: 266 core per FPGA {ops / 8 / 266:.0f}, 320 {ops / 8 / 320:.0f}, 420 {ops / 8 / 420:.0f}, 504 {ops / 8 / 504:.0f}')
print(f'porte per operazione {20e6 / ops:.2f}, istruzioni x86 per operazione {5.12e6 / ops:.2f}')
for f in ('divisione-10x10-s1.txt', 'divisione-10x10-senza-morti-s1.txt'):
    d = righe(f)
    w = {n: int(d[n]) for n in ('parole_scambiate', 'parole_stretti', 'parole_se_stretti_impacchettati_a', 'parole_minimo_senza_comprimere')}
    print(f'{f}\nparole: stimate {stima:.0f}, misurate {w["parole_scambiate"]}, {stima / w["parole_scambiate"]:.1f} volte meno')
    print(f'stretti {100 * w["parole_stretti"] / w["parole_scambiate"]:.0f}% delle parole; impacchettati {w["parole_se_stretti_impacchettati_a"]}'
          f' ({100 * (1 - w["parole_se_stretti_impacchettati_a"] / w["parole_scambiate"]):.0f}% in meno), minimo {w["parole_minimo_senza_comprimere"]}')
    for n in ('coppie', 'pacchi_a'):
        m = [list(map(int, d[f'{n}_da_{o}'].split())) for o in range(8)]
        b = [[64 * -(-2 * x // 64) for x in r] for r in m]
        scr, let = [sum(r) for r in b], [sum(c) for c in zip(*b)]
        print(f'{n}: byte dello scrittore più carico {max(scr)} (FPGA {scr.index(max(scr))}), del lettore più carico {max(let)}'
              f' (FPGA {let.index(max(let))}, {100 * sum(r[let.index(max(let))] for r in m) / sum(map(sum, m)):.0f}% delle parole), medio {sum(let) / 8:.0f}')
