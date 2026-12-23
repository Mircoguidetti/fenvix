"""Guasti messi apposta: prova.py deve vederli tutti (PIANO.md §2).

Uso:  source /home/claude/strumenti/ambiente.sh
      $FNX_STRUMENTI/venv/bin/python lab/rtl-fpga/fase5/riscv-tests-pico/guasti.py [--lavoro DIR] [--scrivi FILE]
Esce con 1 se un guasto non è visto come atteso.
"""
import argparse
import concurrent.futures
import copy
import os
import random
import shutil
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova as P  # noqa: E402
from prova import CV, TESTS, veloce  # noqa: E402

SEME, N_ISTR = 1, 40
PROGRAMMI_ISTR = ('add', 'lb', 'sh', 'bge')
SOGLIA = 16                     # 70% delle 23 Differenza misurate dai due revisori del piano (gstack/01 e 02)
FW = {}
FUORI = []


def di(s):
    print(s, flush=True)
    FUORI.append(s)


def deve(cosa, va, visto):
    di(f'{"preso    " if va else "NON PRESO"} {cosa}: {str(visto)[:230]}')
    return bool(va)


def ferma(fn):
    """il messaggio con cui fn si ferma (SystemExit), o None se non si ferma."""
    try:
        fn()
    except SystemExit as x:
        return str(x)
    return None


class Guasta(CV.ModelloComeInterprete):
    """il modello con un bit di un registro cambiato a un ciclo, come lo vede il confronto."""
    guasto = None                                                 # (registro, ciclo, bit)

    def __init__(self, f, m):
        super().__init__(f, m)
        self.k = 0

    def stato(self):
        s = super().stato()
        nome, ciclo, bit = self.guasto
        if self.k == ciclo:
            s[nome] ^= 1 << bit
        self.k += 1
        return s


def istruzione_cambiata(p, core, j):
    """copia del programma compilato con il bit 0 del primo campo fra v, k, b, a dell'istruzione j invertito (la
    ricetta di fase2/modello/test/test_confronto_verilator.py)."""
    q = copy.copy(p)
    q.core = dict(p.core)
    q.core[core] = dict(p.core[core], prog=list(p.core[core]['prog']))
    ciclo, nome, val, testo = q.core[core]['prog'][j]
    campo = next(c for c in ('v', 'k', 'b', 'a') if c in val)
    q.core[core]['prog'][j] = (ciclo, nome, dict(val, **{campo: val[campo] ^ 1}), testo + ' (guasto)')
    return q


def solo_testo(q, nome):
    """come lo direbbe il programma da solo, senza Verilator: passato, non passato o errore del modello."""
    try:
        banco, _k = P.corri_solo_modello(q, FW[nome])
    except veloce.ErroreModello:
        return 'errore'
    return 'non passato' if P.giudica(nome, banco) else 'passato'


def una_istruzione(x):
    """(vista dal confronto con Verilator, vista dal solo testo, programma e messaggio)."""
    core, j = x
    pr = P.PRONTO['base']
    q = istruzione_cambiata(pr['programma'], core, j)
    testo = {n: solo_testo(q, n) for n in PROGRAMMI_ISTR}
    for n in PROGRAMMI_ISTR:
        r = P.prova_uno(pr, n, FW[n], q)
        if r['errori']:
            return r['tipo'] or 'non passato', testo, f'{n}: {r["errori"][0][:90]}'
    return 'nessuna', testo, ''


def guasti_istruzioni(pool):
    p = P.PRONTO['base']['programma']
    tutte = [(c, j) for c in p.core for j, i in enumerate(p.core[c]['prog']) if i[1] != 'NOP']
    scelte = random.Random(SEME).sample(tutte, N_ISTR)
    conti, solo, ok = {}, {'testo sbagliato': 0, 'solo errore del modello': 0, 'niente': 0}, True
    for (core, j), (tipo, testo, msg) in zip(scelte, pool.map(una_istruzione, scelte)):
        conti[tipo] = conti.get(tipo, 0) + 1
        come = ('testo sbagliato' if 'non passato' in testo.values() else
                'solo errore del modello' if 'errore' in testo.values() else 'niente')
        solo[come] += 1
        if come != 'niente' and tipo == 'nessuna':
            ok = deve(f'istruzione {j} del core {core}', False, f'vista senza Verilator e non dal confronto: {testo}')
        di(f'  core {core} istruzione {j}: {tipo}; senza Verilator: {come}; {msg}')
    return deve(f'{N_ISTR} istruzioni cambiate (seme {SEME}, programmi {PROGRAMMI_ISTR}), almeno {SOGLIA} differenze con '
                f'Verilator', conti.get('differenza', 0) >= SOGLIA and set(conti) <= {'differenza', 'errore del modello',
                                                                                     'nessuna'},
                f'{conti}; senza Verilator: {solo}') and ok


def guasti_programmi(lavoro):
    base, muldiv = P.PRONTO['base'], P.PRONTO['muldiv']
    ok = []
    # 1. valore atteso sbagliato in una copia di add.S: il programma dice ERROR, i due simulatori restano uguali
    rotti = os.path.join(lavoro, 'tests-rotti')
    shutil.rmtree(rotti, ignore_errors=True)
    shutil.copytree(TESTS, rotti)
    with open(os.path.join(rotti, 'add.S')) as f:
        s = f.read()
    riga = 'TEST_RR_OP( 4,  add, 0x0000000a,'
    if s.count(riga) != 1:
        raise SystemExit('add.S non ha la riga da cambiare')
    with open(os.path.join(rotti, 'add.S'), 'w') as f:
        f.write(s.replace(riga, riga.replace('0a', '0b')))
    r = P.prova_uno(base, 'add', P.compila_programma('add', os.path.join(lavoro, 'rotti'), rotti))
    ok.append(deve('valore atteso sbagliato in add.S', r['tipo'] is None and r['testo'] == 'add..ERROR\n' and
                   len(r['errori']) == 2, r['errori']))
    # 2. moltiplicazioni e divisioni sul chip che non le ha
    for n in P.CON_M:
        r = P.prova_uno(base, n, FW[n])
        ok.append(deve(f'{n} sul chip base (trap)', r['tipo'] is None and r['testo'] == f'{n}..' and
                       r['cicli'] < P.TETTO and len(r['errori']) == 2, r['errori']))
    # 3. tetto di cicli, elenco dei programmi, sorgenti di un altro commit
    r = P.prova_uno(base, 'add', FW['add'], tetto=500)
    ok.append(deve('tetto di 500 cicli', any('tetto' in e for e in r['errori']), r['errori']))
    m = ferma(lambda: P.controlla_elenco(TESTS))
    ok.append(deve('elenco giusto: non si ferma', m is None, m))
    os.remove(os.path.join(rotti, 'xor.S'))
    m = ferma(lambda: P.controlla_elenco(rotti))
    ok.append(deve('programma tolto dalla cartella', m and "mancano ['xor']" in m, m))
    commit, P.FNX_COMMIT = P.FNX_COMMIT, '924dc4a9'              # fine della fase 2: fase1/ è cambiata dopo
    m = ferma(P.controlla_sorgenti)
    P.FNX_COMMIT = commit
    ok.append(deve('fase1 diversa dal commit fissato', m and 'fase1' in m, m))
    # 4. moltiplicatore e divisore: un bit cambiato a metà programma
    corri = CV.corri
    for nome, reg in (('mul', 'mul/rd'), ('div', 'div/quotient')):
        g = type('G', (Guasta,), {'guasto': (reg, 500, 3)})
        P.CV.corri = lambda pr, p, c, g=g: corri(pr, p, c, adattatore=g)
        r = P.prova_uno(muldiv, nome, FW[nome])
        ok.append(deve(f'{reg} cambiato al ciclo 500 in {nome}', r['tipo'] == 'differenza' and 'ciclo 500:' in
                       r['errori'][0] and reg in r['errori'][0], r['errori']))
    P.CV.corri = corri
    # 5. un nome che Verilator non ha: limite del banco, detto come tale
    finto = dict(muldiv, fnx=copy.deepcopy(muldiv['fnx']))
    next(d for d in finto['fnx'].regs.values() if d['nome'] == 'mul/rd')['nome'] = 'mul/inventato'
    r = P.prova_uno(finto, 'simple', FW['simple'])
    ok.append(deve('registro con un nome inventato', r['tipo'] == 'copertura' and 'mul/inventato' in r['errori'][0],
                   r['errori']))
    # 6. la seconda corsa diversa dalla prima (qui: con un altro programma nel banco)
    solo = P.corri_solo_modello
    P.corri_solo_modello = lambda q, fw, t: solo(q, FW['sub'], t)
    r = P.prova_uno(base, 'add', FW['add'])
    P.corri_solo_modello = solo
    ok.append(deve('seconda corsa diversa', len(r['errori']) == 1 and 'solo modello' in r['errori'][0], r['errori']))
    # 7. il verdetto sul chip intero
    buona = {'errori': [], 'mai_stretti': set(P.CHIP['base']['mai_stretti'])}
    rr = [dict(buona, nome=n) for n in P.SENZA_M + P.NOSTRI]
    for cosa, xs, parola in (
            ('verdetto giusto: nessun errore', rr, None),
            ('verdetto: un programma non corso', rr[1:], 'attesi'),
            ('verdetto: un programma non passato', [dict(rr[0], errori=['x']), *rr[1:]], 'non passati'),
            ('verdetto: un nome mai stretto in più', [dict(r, mai_stretti=r['mai_stretti'] | {'reg_pc'}) for r in rr],
             'mai stretti')):
        e = P.verdetto('base', xs)[1]
        ok.append(deve(cosa, e == [] if parola is None else len(e) == 1 and parola in e[0], e))
    return all(ok)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--lavoro', default='/tmp/riscv-tests-pico-guasti')
    a.add_argument('--scrivi')
    a = a.parse_args()
    P.segna_non_finita(a.scrivi)
    P.controlla_sorgenti()
    di(f'# Guasti messi apposta in prova.py (guasti.py; fase1 e fase2 al commit {P.FNX_COMMIT[:8]}); tutto MISURATO')
    FW.update({n: P.compila_programma(n, os.path.join(a.lavoro, 'programmi')) for n in P.SENZA_M + P.CON_M + P.NOSTRI})
    veloce.libreria()
    for chip in P.CHIP:
        P.PRONTO[chip] = P.prepara_chip(chip, a.lavoro)
    with concurrent.futures.ProcessPoolExecutor(os.cpu_count()) as pool:
        ok = guasti_istruzioni(pool)
    ok = guasti_programmi(a.lavoro) and ok
    di(f'esito: {"TUTTI PRESI" if ok else "QUALCUNO NON PRESO"}')
    if a.scrivi:
        with open(a.scrivi, 'w') as f:
            f.write('\n'.join(FUORI) + '\n')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
