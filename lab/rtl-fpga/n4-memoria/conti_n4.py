"""O8 e O5 (N4 di CONTROLLO.md): URAM di dati e di programma per FPGA, dai file scritti da compila_e_misura.py.

Cosa conta (per FPGA; 1 URAM = 16.384 parole da 16 bit, `contratti/ISA.md`, `compila.py` r. 27):
  O8, URAM di dati in quattro modi:
    oggi        = core × W / 16.384 (ogni core prende la memoria della memoria più grande del chip, `compila.py` r. 81)
    al_posto    = somma sui core di ceil(parole messe dal compilatore nel core / 16.384): le memorie restano nei core
                  dove le ha messe il compilatore di oggi, ma solo quei core prendono URAM (MISURATO il posto)
    insieme     = le memorie della FPGA messe insieme (first-fit decrescente in URAM da 16.384 parole; una memoria non si
                  divide: quelle più grandi di 1 URAM prendono ceil(parole / 16.384) URAM loro): minimo pratico
    una_a_testa = ogni memoria in un core suo: somma di ceil(parole / 16.384): massimo
  Core per FPGA con quella densità di URAM di dati per core (delta = URAM di dati / core):
    core = min(floor(URAM_libere / (programma + delta)), tetto BRAM), con URAM_libere 800 (prudente) e 960 (tetto),
    tetto BRAM 420 e 504 (4 BRAM per core come Manticore; tutti STIMATI in `capacita/CAPACITA.md` §2).
  O5, programma condiviso fra G copie uguali con quota s nelle copie: programma per core = (1 - s) + s / G URAM
    (formula di `CAPACITA.md` §6), con s MISURATO da quota_ripetuta.py.
Uso: python3 -I conti_n4.py PREFISSO [--s 0.9583 --G 8 ...] (--s e --G ripetibili, a coppie) [--bram 4] [--nome NOME]
"""
import argparse
import collections
import math
import sys

URAM = 16384
LIBERE = (800, 960)
BRAM = (1680, 2016)   # BRAM da 36 Kb: 2.016 nella VU47P, 800/960 della quota nel caso prudente (CAPACITA.md §2)
BRAM_TETTO = (420, 504)  # con 4 BRAM per core; --bram cambia i BRAM per core


def leggi(prefisso):
    core = [r.rstrip('\n').split('\t') for r in open(prefisso + '.core.tsv')][1:]
    mem = [r.rstrip('\n').split('\t') for r in open(prefisso + '.memorie.tsv')][1:]
    W = None
    for r in open(prefisso + '.info.txt'):
        if 'W per core' in r:
            W = int(r.split('W per core (parole) ')[1].split(';')[0])
    return [(int(a), int(b), int(c), int(d), int(e)) for a, b, c, d, e in core], \
        [(int(r[0]), int(r[1]), int(r[2]), r[6]) for r in mem], W


def insieme(parole):
    """First-fit decrescente: URAM usate per mettere insieme le memorie (una memoria non si divide)."""
    urams, liberi = 0, []
    for p in sorted(parole, reverse=True):
        if p > URAM:
            urams += -(-p // URAM)
            continue
        for i, l in enumerate(liberi):
            if l >= p:
                liberi[i] -= p
                break
        else:
            liberi.append(URAM - p)
    return urams + len(liberi)


def core_per_fpga(prog, delta):
    return [min(math.floor(L / (prog + delta)), B) for L, B in zip(LIBERE, BRAM_TETTO)]


def main():
    a = argparse.ArgumentParser()
    a.add_argument('prefisso')
    a.add_argument('--nome', default='')
    a.add_argument('--s', type=float, action='append', default=[])
    a.add_argument('--G', type=int, action='append', default=[])
    a.add_argument('--bram', type=float, default=4, help='BRAM per core (STIMATO 4 come Manticore)')
    o = a.parse_args()
    global BRAM_TETTO
    BRAM_TETTO = tuple(int(b / o.bram) for b in BRAM)
    core, mem, W = leggi(o.prefisso)
    per_f = collections.defaultdict(lambda: {'core': 0, 'posto': 0, 'mem': [], 'con_mem': 0, 'prog': 0, 'prog_max': 0})
    for f, _c, pp, pm, _n in core:
        x = per_f[f]
        x['core'] += 1
        x['posto'] += -(-pm // URAM)
        x['con_mem'] += pm > 0
        x['prog'] += pp
        x['prog_max'] = max(x['prog_max'], pp)
    for f, _c, p, _nome in mem:
        per_f[f]['mem'].append(p)
    print(f'# {o.nome} ({o.prefisso}); W per core oggi {W} parole = {W // URAM} URAM di dati')
    print('FPGA | core | core con memorie | memorie | parole di memoria | URAM dati: oggi, al_posto, insieme, una_a_testa '
          '| parole di programma (media per core, massimo)')
    tot = collections.Counter()
    for f in sorted(per_f):
        x = per_f[f]
        oggi = x['core'] * (W // URAM)
        ins, una = insieme(x['mem']), sum(-(-p // URAM) for p in x['mem'])
        print(f"{f} | {x['core']} | {x['con_mem']} | {len(x['mem'])} | {sum(x['mem'])} | {oggi}, {x['posto']}, {ins}, "
              f"{una} | {x['prog'] / x['core']:.0f}, {x['prog_max']}")
        for k, v in (('core', x['core']), ('oggi', oggi), ('posto', x['posto']), ('insieme', ins), ('una', una),
                     ('prog', x['prog'])):
            tot[k] += v
        tot['max_posto'] = max(tot['max_posto'], x['posto'] / x['core'])
        tot['max_una'] = max(tot['max_una'], una / x['core'])
        tot['max_insieme'] = max(tot['max_insieme'], ins / x['core'])
    n = tot['core']
    print(f"in tutto: core {n}; URAM di dati oggi {tot['oggi']}, al_posto {tot['posto']}, insieme {tot['insieme']}, "
          f"una_a_testa {tot['una']}; riempimento del programma {100 * tot['prog'] / (n * 4096):.1f}% di {n} URAM")
    corti = sum(1 for _f, _c, pp, _pm, _n in core if pp <= 2048)
    print(f'due programmi in una URAM (una porta per core, al più 2.048 parole ciascuno): core che stanno {corti} su {n}'
          f" ({'tutti: URAM di programma ' + str(n) + ' -> ' + str(-(-n // 2)) if corti == n else 'non tutti'}); "
          f'core per FPGA con programma 0,5 URAM: oggi {core_per_fpga(0.5, W // URAM)}, 1 su 2 {core_per_fpga(0.5, 1.0)}, 1 su 4 {core_per_fpga(0.5, 0.5)}, '
          f'1 su 8 {core_per_fpga(0.5, 0.25)}')
    print(f'O8, core per FPGA (800 / 960 URAM libere, {o.bram:g} BRAM per core: tetto {BRAM_TETTO[0]} / {BRAM_TETTO[1]}), '
          'densità della FPGA più carica:')
    casi = [('oggi', W // URAM), ('al_posto', tot['max_posto']), ('insieme', tot['max_insieme']),
            ('una_a_testa', tot['max_una'])]
    for nome, d in casi:
        c = core_per_fpga(1, d)
        print(f'  {nome:11s} delta {d:.4f} URAM di dati per core -> {c[0]} / {c[1]} core per FPGA '
              f'({100 * (c[0] / core_per_fpga(1, W // URAM)[0] - 1):+.0f}% / {100 * (c[1] / core_per_fpga(1, W // URAM)[1] - 1):+.0f}%)')
    for N in (2, 4, 8):  # proposta: 1 core su N con 2 URAM di dati, gli altri senza (memorie messe insieme dal compilatore)
        disp = [per_f[f]['core'] // N * 2 for f in sorted(per_f)]
        serve_ins = [insieme(per_f[f]['mem']) for f in sorted(per_f)]
        con_mem = [per_f[f]['con_mem'] for f in sorted(per_f)]
        n_mem = [per_f[f]['core'] // N for f in sorted(per_f)]
        posto_ok = all(a <= b for a, b in zip(con_mem, n_mem))  # al posto: ogni core che oggi ha memorie deve averne una
        c = core_per_fpga(1, 2 / N)
        print(f'1 core su {N} con 2 URAM: URAM di dati per FPGA {min(disp)}; servono insieme al più {max(serve_ins)} '
              f"({'basta' if max(serve_ins) <= min(disp) else 'NON basta'}); al posto servono {max(con_mem)} core con "
              f"memoria contro {min(n_mem)} ({'basta' if posto_ok else 'NON basta'}); core per FPGA {c[0]} / {c[1]}")
    for s, G in zip(o.s, o.G):
        prog = (1 - s) + s / G
        print(f'O5, s {s:.4f}, G {G}: programma per core {prog:.4f} URAM; URAM di programma {n} -> {n * prog:.0f} '
              f'(risparmio {n * (1 - prog):.0f}, {100 * (1 - prog):.1f}%)')
        for nome, d in casi + [('1 su 2', 1.0), ('1 su 4', 0.5), ('1 su 8', 0.25)]:
            c = core_per_fpga(prog, d)
            print(f'  con O8 {nome:11s}: {c[0]} / {c[1]} core per FPGA')
    return 0


if __name__ == '__main__':
    sys.exit(main())
