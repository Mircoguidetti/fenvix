"""Prova di corsia.v con Verilator (passo 2 del piano): programmi a caso che rispettano le regole della corsia,
modello semplice della ISA in Python, confronto di ogni scrittura dei posti e di ogni SEND.

Regole rispettate dai programmi (PIANO.md, "Idea da provare"): il posto s scrive solo nel banco 8 + s, la porta
d'arrivo j solo nel banco j; un registro si scrive una volta (indirizzi nuovi: niente scritture in volo sullo stesso
registro); si legge un valore scritto da un posto al ciclo t solo dal ciclo t + LF (a LF esatto passa dall'inoltro), un
arrivo del ciclo X dal ciclo X + 1, i valori dell'host dal ciclo 0; per ogni copia (banco, gruppo di porte) al più un
indirizzo diverso per ciclo fra le porte che leggono davvero (campi registro del codice); le costanti stanno nei
campi dei registri come nella ISA (`SHL`, `SLICE`, `FSHR`, `SEND`, `XSEND`, `SET`), anche nello stesso ciclo di
letture dello stesso banco. Conta quante letture passano a distanza LF, LF + 1, dagli arrivi al primo ciclo utile.

Uso: python prova_corsia.py [--ncop 4] [--lf 2] [--cicli 200] [--semi 20]   (stampa il riassunto; esce 1 se c'è un errore)
"""
import argparse
import collections
import os
import random
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
S, A = 8, 8                          # cambiano con --posti (due gruppi da 4: --posti 4)
CODICI = {'NOP': 0, 'SET': 1, 'ADD': 2, 'ADDC': 3, 'SUB': 4, 'SUBB': 5, 'GETC': 6, 'MUL': 7, 'MULH': 8, 'AND': 9,
          'OR': 10, 'XOR': 11, 'SHL': 12, 'SHR': 13, 'SRA': 14, 'FSHR': 15, 'SLICE': 16, 'SEQ': 17, 'SLTU': 18,
          'SLTS': 19, 'MUX': 20, 'SEND': 23, 'XSEND': 24, 'LUT': 30}
# campi registro letti (isa.csv) e campi che portano costanti
REG = {'SET': '', 'ADD': 'ab', 'ADDC': 'abc', 'SUB': 'ab', 'SUBB': 'abc', 'GETC': 'a', 'MUL': 'ab', 'MULH': 'ab',
       'AND': 'ab', 'OR': 'ab', 'XOR': 'ab', 'SHL': 'a', 'SHR': 'a', 'SRA': 'a', 'FSHR': 'ab', 'SLICE': 'a',
       'SEQ': 'ab', 'SLTU': 'ab', 'SLTS': 'ab', 'MUX': 'abc', 'SEND': 'a', 'XSEND': 'a', 'LUT': 'abcd'}
SCRIVE = {o for o in REG if o not in ('SEND', 'XSEND')}
M16 = 0xFFFF


def esegui(o, x, y, c, d, k, tab):
    """valore a 17 bit (bit 16 = riporto C) come in isa.csv. x, y, c, d: operandi a 17 bit; k: campi costanti."""
    a, b = x & M16, y & M16
    if o == 'SET':
        return ((k['a'] & 0xFF) << 8) | (k['b'] & 0xFF)
    if o == 'ADD':
        return a + b
    if o == 'ADDC':
        return a + b + (c >> 16)
    if o == 'SUB':
        return ((1 if a < b else 0) << 16) | ((a - b) & M16)
    if o == 'SUBB':
        cc = c >> 16
        return ((1 if a < b + cc else 0) << 16) | ((a - b - cc) & M16)
    if o == 'GETC':
        return x >> 16
    if o == 'MUL':
        return (a * b) & M16
    if o == 'MULH':
        return (a * b) >> 16
    if o == 'AND':
        return a & b
    if o == 'OR':
        return a | b
    if o == 'XOR':
        return a ^ b
    if o == 'SHL':
        return (a << (k['b'] & 15)) & M16
    if o == 'SHR':
        return a >> (k['b'] & 15)
    if o == 'SRA':
        sa = a - 0x10000 if a & 0x8000 else a
        return (sa >> (k['b'] & 15)) & M16
    if o == 'FSHR':
        return (((b << 16) | a) >> (k['c'] & 15)) & M16
    if o == 'SLICE':
        w = k['c'] & 31
        return (a >> (k['b'] & 15)) & (M16 if w >= 16 else (1 << w) - 1)
    if o == 'SEQ':
        return int(a == b)
    if o == 'SLTU':
        return int(a < b)
    if o == 'SLTS':
        sa = a - 0x10000 if a & 0x8000 else a
        sb = b - 0x10000 if b & 0x8000 else b
        return int(sa < sb)
    if o == 'MUX':
        return a if c & 1 else b
    if o == 'LUT':
        f = tab[k['f']]
        r = 0
        for i in range(16):
            j = ((a >> i) & 1) | (((b >> i) & 1) << 1) | (((c >> i) & 1) << 2) | (((d >> i) & 1) << 3)
            r |= ((f >> j) & 1) << i
        return r
    if o in ('SEND', 'XSEND'):
        return x & M16                # all'arrivo C = 0 (ISA §4)
    raise ValueError(o)


def gruppo(p, ncop):
    return p % 4 if ncop == 4 else p % 2 if ncop == 2 else p


def genera(seme, cicli, ncop, lf):
    rnd = random.Random(seme)
    valore = {}                       # indirizzo -> valore (modello)
    visibile = {}                     # indirizzo -> primo ciclo in cui si legge
    origine = {}                      # indirizzo -> ('posto', t) / ('arrivo', X) / ('host',)
    prossimo = collections.Counter()  # banco -> prossimo indirizzo locale libero
    righe, attese, conta = [], collections.defaultdict(list), collections.Counter()
    tab = [rnd.getrandbits(16) for _ in range(32)]
    pre = []                          # fase dell'host (prima del ciclo 0): tabella e valori in ogni banco
    for i, f in enumerate(tab):
        pre.append({'lut': (i, f)})
    for b in list(range(A)) + list(range(8, 8 + S)):
        for _ in range(6):
            a = (b << 8) | prossimo[b]
            prossimo[b] += 1
            val = rnd.getrandbits(17)
            pre.append({'host': (a, val)})
            valore[a], visibile[a], origine[a] = val, 0, ('host',)
    T0 = len(pre)
    for t in range(cicli):
        tt = T0 + t                                       # ciclo assoluto
        riga = {'posti': [None] * S, 'arrivi': [None] * A}
        usati = {}                                        # (banco, gruppo) -> indirizzo
        leggibili = [a for a in valore if visibile[a] <= tt]
        recenti = [a for a in leggibili if visibile[a] >= tt - 1]
        for s in range(S):
            if rnd.random() < 0.1:
                continue
            for _tent in range(30):
                o = rnd.choice(list(REG))
                campi = {}
                for f in 'abcd':
                    if f in REG[o]:
                        pool = recenti if (recenti and rnd.random() < 0.6) else leggibili
                        campi[f] = rnd.choice(pool)
                    else:
                        campi[f] = rnd.getrandbits(12)    # costante (o niente) nel campo del registro
                if o in ('SHL', 'SHR', 'SRA'):
                    campi['b'] = rnd.getrandbits(12)
                if o == 'SLICE':
                    lo = rnd.randrange(16)
                    campi['b'], campi['c'] = lo, rnd.randrange(1, 17 - lo)
                if o == 'FSHR':
                    campi['c'] = rnd.getrandbits(12)
                ok = True
                nuovi = {}
                for i, f in enumerate('abcd'):
                    if f in REG[o]:
                        key = (campi[f] >> 8, gruppo(s * 4 + i, ncop))
                        prima = usati.get(key, nuovi.get(key))
                        if prima is not None and prima != campi[f]:
                            ok = False
                        nuovi[key] = campi[f]
                if ok:
                    break
            else:
                continue
            usati.update(nuovi)
            ff = rnd.randrange(32)
            rd = 0
            if o in SCRIVE:
                b = 8 + s
                rd = (b << 8) | prossimo[b]
                prossimo[b] += 1
                assert prossimo[b] <= 256
            riga['posti'][s] = (CODICI[o], rd, campi['a'], campi['b'], campi['c'], campi['d'], ff)
            for f in REG[o]:
                a = campi[f]
                og = origine[a]
                if og[0] == 'posto':
                    conta['posto a distanza LF' if tt - og[1] == lf else
                          'posto a distanza LF+1' if tt - og[1] == lf + 1 else 'posto più lontano'] += 1
                elif og[0] == 'arrivo':
                    conta['arrivo al primo ciclo utile' if tt == og[1] + 1 else 'arrivo più lontano'] += 1
                else:
                    conta['host'] += 1
            if any(campi[f] >> 8 == campi[g] >> 8 and campi[f] != campi[g] for f in REG[o] for g in REG[o]):
                conta['istruzioni con due indirizzi diversi dello stesso banco'] += 1
            k = {'a': campi['a'], 'b': campi['b'], 'c': campi['c'], 'f': ff}
            x, y, c, d = (valore.get(campi[f], 0) if f in REG[o] else 0 for f in 'abcd')
            r = esegui(o, x, y, c, d, k, tab) & 0x1FFFF
            if o in SCRIVE:
                attese[s].append(('W', tt + lf, rd, r))   # scrittura alla fine del ciclo t + LF
                valore[rd], visibile[rd], origine[rd] = r, tt + lf, ('posto', tt)
            else:
                attese[s].append(('S', tt + lf, campi['b'], r))   # il SEND esce alla fine di t + LF
        for j in range(A):
            if rnd.random() < 0.5 and prossimo[j] < 256:
                a = (j << 8) | prossimo[j]
                prossimo[j] += 1
                val = rnd.getrandbits(16)     # un arrivo ha C = 0 (ISA §4)
                riga['arrivi'][j] = (a & 0xFF, val)
                valore[a], visibile[a], origine[a] = val, tt + 1, ('arrivo', tt)
        righe.append(riga)
    return pre, righe, attese, conta


def impacca(pre, righe, lf):
    WS, WA = 71, 26
    out = []
    vuote = [{} for _ in range(lf + 3)]
    for r in pre + righe + vuote:
        x = 0
        for s, p in enumerate(r.get('posti', [None] * S)):
            if p:
                o, rd, a, b, c, d, ff = p
                v = 1 | (o << 1) | (rd << 6) | (a << 18) | (b << 30) | (c << 42) | (d << 54) | (ff << 66)
                x |= v << (s * WS)
        for j, q in enumerate(r.get('arrivi', [None] * A)):
            if q:
                x |= (1 | (q[0] << 1) | (q[1] << 9)) << (S * WS + j * WA)
        o = S * WS + A * WA
        if 'host' in r:
            a, val = r['host']
            x |= (1 | (a << 1) | (val << 13)) << o
        if 'lut' in r:
            i, f = r['lut']
            x |= (1 | (i << 1) | (f << 6)) << (o + 30)
        out.append('%x' % x)
    return out


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--ncop', type=int, default=4)
    p.add_argument('--lf', type=int, default=2)
    p.add_argument('--cicli', type=int, default=200)
    p.add_argument('--semi', type=int, default=20)
    p.add_argument('--posti', type=int, default=8, help='posti e porte d\'arrivo (8, o 4 per un gruppo da 4)')
    p.add_argument('--verilog', default=os.path.join(QUI, 'corsia.v'), help='per le prove dei guasti')
    a = p.parse_args()
    global S, A
    S = A = a.posti
    cart = f'/tmp/prova_corsia_s{a.posti}_n{a.ncop}_l{a.lf}_' + os.path.basename(a.verilog).replace('.v', '')
    os.makedirs(cart, exist_ok=True)
    N = 300 + a.cicli
    shutil.copy(a.verilog, os.path.join(cart, 'corsia.v'))
    shutil.copy(os.path.join(QUI, 'tb_corsia.sv'), cart)
    amb = '. /home/claude/strumenti/ambiente.sh && '
    cmd = (f'{amb}verilator --binary -Wno-fatal -Wno-WIDTH --top-module tb_corsia -GNCOP={a.ncop} -GLF={a.lf} -GS={S} -GA={A} '
           f'-GN={N} corsia.v tb_corsia.sv -o tb > comp.log 2>&1')
    subprocess.run(cmd, shell=True, cwd=cart, check=True, executable='/bin/bash')
    totale, errori = collections.Counter(), 0
    for seme in range(a.semi):
        pre, righe, attese, conta = genera(seme, a.cicli, a.ncop, a.lf)
        hx = impacca(pre, righe, a.lf)
        assert len(hx) <= N
        hx += ['0'] * (N - len(hx))
        open(os.path.join(cart, 'stimoli.hex'), 'w').write('\n'.join(hx) + '\n')
        subprocess.run('./obj_dir/tb > run.log 2>&1', shell=True, cwd=cart, check=True)
        visti = collections.defaultdict(list)
        for riga in open(os.path.join(cart, 'uscite.txt')):
            tipo, tc, s, x, val = riga.split()
            visti[int(s)].append((tipo, int(tc), int(x), int(val)))
        for s in range(S):
            att = attese[s]
            vis = visti[s]
            # ogni uscita con il suo ciclo: scritture e SEND alla fine del ciclo t + LF
            if any([u for u in att if u[0] == k] != [w for w in vis if w[0] == k] for k in 'WS'):
                errori += 1
                for k in 'WS':
                    ak, vk = [u for u in att if u[0] == k], [w for w in vis if w[0] == k]
                    for i, (u, w) in enumerate(zip(ak, vk)):
                        if u != w:
                            print(f'seme {seme} posto {s}: {i}a uscita {k} attesa {u}, vista {w}')
                            break
                    else:
                        if len(ak) != len(vk):
                            print(f'seme {seme} posto {s}: {len(ak)} uscite {k} attese, {len(vk)} viste')
            totale['uscite confrontate'] += len(att)
        totale.update(conta)
    print(f'NCOP {a.ncop} LF {a.lf}: {a.semi} programmi da {a.cicli} cicli; posti con uscite diverse: {errori}')
    for kx, vx in sorted(totale.items()):
        print(f'  {kx}: {vx}')
    sys.exit(1 if errori else 0)


if __name__ == '__main__':
    main()
