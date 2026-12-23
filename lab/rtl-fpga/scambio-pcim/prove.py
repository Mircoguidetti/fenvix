#!/usr/bin/env python3
"""Tutte le prove dello scambio in Verilator (PROGETTO-scambio.md §5). Uso: prove.py [--veloce] [--processi 4] [gruppo ...]
Gruppi: statiche, dirette, caso, vere, durata. Scrive risultati/prove.txt e risultati/durata.txt quando li fa tutti e senza --veloce.
Prima: `bash lab/rtl-fpga/installa.sh` e `source` del suo ambiente.sh."""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
CARTELLA = os.environ.setdefault('FNXS_CARTELLA', os.path.join(QUI, 'costruito'))
A2 = os.path.join(QUI, '..', 'fase3a', 'risultati', 'a2-misura', 'A2-k96-a-a0.txt')
LR10 = os.path.join(QUI, '..', 'lr10-fnxir', 'risultati', 'compila-10x10-senza-morti-k266.txt')
# (costruzione, famiglia, primo seme, quante, quante per processo): `p` parte con la posizione vicino al giro dei 24 bit
CASO = [('n', 'caso', 1, 400, 10), ('n', 'ordine', 1, 100, 10), ('n', 'lontane', 1, 100, 5), ('n', 'rxpronto', 1, 100, 10), ('n', 'pieno', 1, 60, 6),
        ('n', 'mestesso', 1, 60, 10), ('n', 'spegni', 1, 100, 5), ('p', 'caso', 1000, 100, 10), ('p', 'ordine', 1000, 40, 10), ('p', 'spegni', 1000, 30, 5)]
VERE = [('circuiti', 60), ('densi', 100), ('cadute', 60), ('partenze', 30), ('uscite', 20), ('ingressi', 30), ('senza rst', 8)]
N_DIRETTE = 38


def esegui(cmd, **k):
    r = subprocess.run(cmd, capture_output=True, text=True, **k)
    return r.returncode, r.stdout + r.stderr


def statiche():
    """le cose che non hanno bisogno di una corsa"""
    out = []
    rtl = [os.path.join(QUI, 'rtl', n) for n in ('fnxs_scambio.sv', 'fnxs_manda.sv', 'fnxs_ricevi.sv')]
    r, t = esegui(['verilator', '--lint-only', '-Wall', '-I' + os.path.join(QUI, 'rtl'), '--top-module', 'fnxs_scambio', *rtl])
    out.append(('verilator --lint-only -Wall', r == 0 and '%Warning' not in t, t[-300:] if r else 'nessun avviso'))
    r, t = esegui([sys.executable, os.path.join(QUI, 'rtl', 'genera_crc.py')])
    out.append(('fnxs_crc.svh è quello che scrive genera_crc.py', r == 0 and t == open(os.path.join(QUI, 'rtl', 'fnxs_crc.svh')).read(), ''))
    host = os.path.join(QUI, 'host', 'fnxs_host.h')
    for nome, cmd in (('C11', ['gcc', '-std=c11', '-x', 'c']), ('C11 con SSE4.2', ['gcc', '-std=c11', '-msse4.2', '-x', 'c']), ('C++17', ['g++', '-std=c++17', '-x', 'c++'])):
        r, t = esegui([*cmd, '-Wall', '-Wextra', '-Werror', '-O2', '-fsyntax-only', host])
        out.append((f'fnxs_host.h in {nome} senza avvisi', r == 0, t[-300:]))
    return out


def una_vera(x):
    sys.path.insert(0, os.path.join(QUI, 'banco'))
    import vera
    quale, seme = x
    vera.SENZA_RST = quale == 'senza rst'                        # il guasto della regola 8: qui ogni caso deve fallire
    if vera.SENZA_RST:
        try:
            vera.caso('cadute', seme)
        except Exception:                                        # noqa: BLE001
            return quale, seme, dict(programmi=1), None
        return quale, seme, {}, 'il guasto "senza rst" passa'
    try:
        return quale, seme, vera.caso(quale, seme), None
    except Exception as e:                                       # noqa: BLE001 — l'errore è il risultato della prova
        return quale, seme, {}, f'{type(e).__name__}: {e}'[:300]


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--veloce', action='store_true')
    p.add_argument('--processi', type=int, default=4)
    p.add_argument('gruppi', nargs='*')
    a = p.parse_args()
    fa = lambda g: not a.gruppi or g in a.gruppi
    t0, righe, male, durate = time.time(), [], 0, []

    def dice(x):
        righe.append(x)
        print(x, flush=True)

    if fa('statiche'):
        for nome, bene, t in statiche():
            male += not bene
            dice(f'{"bene" if bene else "MALE"}  {nome} {"" if bene else t}')
    with concurrent.futures.ThreadPoolExecutor(a.processi) as e:
        if fa('dirette') or fa('caso') or fa('durata'):
            for r, t in e.map(lambda x: esegui(['bash', os.path.join(QUI, 'costruisci.sh'), os.path.join(CARTELLA, x[0]), os.path.join(QUI, 'rtl'), x[1]]),
                              [('n', '000000'), ('p', 'FFFE00')]):
                if r:
                    raise SystemExit(t)
        lavori = []
        if fa('dirette'):
            lavori += [(c, 'dirette', n, 1) for c in 'np' for n in range(1, N_DIRETTE + 1)]
        if fa('caso'):
            lavori += [(c, f, s, min(q, s0 + n - s)) for c, f, s0, n, q in CASO for n in [max(q, n // 10) if a.veloce else n] for s in range(s0, s0 + n, q)]
        somma = {}
        for (c, f, s, n), (r, t) in zip(lavori, e.map(lambda x: esegui([os.path.join(CARTELLA, x[0], 'banco'), x[1], str(x[2]), str(x[3])]), lavori)):
            m = re.search(r'(\d+) corse, (\d+) male, (\d+) cicli, (\d+) lotti, (\d+) crediti, (\d+) riletture', t)
            v = [int(x) for x in m.groups()] if m else [n, n, 0, 0, 0, 0]
            k = f + (' (giro della posizione)' if c == 'p' else '')
            somma[k] = [x + y for x, y in zip(somma.get(k, [0] * 6), v)]
            for x in t.splitlines():
                if x.startswith('MALE') or not m:
                    dice(x)
        for k, v in somma.items():
            male += v[1]
            dice(f'{"MALE" if v[1] else "bene"}  {k}: {v[0]} corse, {v[1]} sbagliate, {v[2]} cicli, {v[3]} lotti, {v[4]} crediti, {v[5]} riletture')
        if fa('durata'):
            with tempfile.TemporaryDirectory() as d:
                casi = []
                for nome, da in (('Rocket a 64 core, k 96 (A2-k96-a-a0.txt)', A2), ('lr10 (compila-10x10-senza-morti-k266.txt)', LR10)):
                    f = os.path.join(d, os.path.basename(da))
                    with open(f, 'w') as g:
                        g.write('\n'.join(x.split(' ', 1)[1].strip() for x in open(da) if x.startswith('coppie_da_')))
                    casi += [(nome, k, x, f) for k, x in (('1', '0'), ('1.5', '101'))]
                giri = '3' if a.veloce else '10'
                for (nome, *_), (r, t) in zip(casi, e.map(lambda x: esegui([os.path.join(CARTELLA, 'n', 'banco'), 'durata', *x[1:], giri]), casi)):
                    male += r != 0
                    durate += [f'# {nome}', *t.splitlines()]
                dice(f'{"MALE" if any(x.startswith("MALE") for x in durate) else "bene"}  durata: {len(casi)} casi')
    if fa('vere'):
        casi = [(q, s) for q, n in VERE for s in range(max(4, n // 10) if a.veloce else n)]
        with concurrent.futures.ProcessPoolExecutor(a.processi) as e:
            somma = {}
            for q, s, c, err in e.map(una_vera, casi):
                v = somma.setdefault(q, [0, 0, 0, 0, 0, 0])
                for i, x in enumerate((c.get('programmi', 0), c.get('saltati', 0), err is not None, c.get('cicli', 0), c.get('lotti', 0), c.get('riletture', 0))):
                    v[i] += x
                if err:
                    dice(f'MALE  macchine v4, {q} {s}: {err}')
        for q, v in somma.items():
            male += v[2]
            if q == 'senza rst':
                dice(f'{"MALE" if v[2] else "bene"}  macchine v4 vere, host caduto e core senza `rst` (guasto apposta): preso {v[0]} volte su {v[0] + v[2]}')
                continue
            dice(f'{"MALE" if v[2] else "bene"}  macchine v4 vere, {q}: {v[0]} programmi, {v[1]} saltati (non compilano con queste misure), {v[2]} sbagliati, '
                 f'{v[3]} cicli, {v[4]} lotti con l\'host, {v[5]} riletture')
    dice(f'{"MALE: " + str(male) if male else "TUTTO BENE"} in {time.time() - t0:.0f} s con {a.processi} processi')
    print('\n'.join(durate))
    if not a.gruppi and not a.veloce:
        open(os.path.join(QUI, 'risultati', 'prove.txt'), 'w').write('\n'.join(righe) + '\n')
        open(os.path.join(QUI, 'risultati', 'durata.txt'), 'w').write('\n'.join(durate) + '\n')
    return male != 0


if __name__ == '__main__':
    raise SystemExit(main())
