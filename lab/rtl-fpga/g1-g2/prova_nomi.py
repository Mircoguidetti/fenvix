"""G2, prova della ricerca dei nomi in C++ (nomi.cpp) contro Python, sul motore della fase 2 usato da fuori.

Per ogni chip (il chip di prova `chip/largo.v` con porte oltre 64 bit e una memoria, anche diviso su 2 FPGA;
`chip/gerarchia.v`, con nomi con il percorso; PicoRV32, anche diviso su 2 FPGA):
1. elenco: ogni ingresso, registro, uscita e memoria del programma Python (modello_rif.Programma) si trova in C++
   con lo stesso tipo, larghezza, parole e profondità, e non ce ne sono altri;
2. lettura: per N cicli con ingressi a caso (veloce.Macchina), dopo ogni Vcycle ogni registro, uscita e voce di
   memoria letta in C++ è uguale allo stato di veloce (che legge la fotografia del motore);
3. scrittura degli ingressi: una seconda macchina riceve gli stessi ingressi da fnxn_scrivi: stesso stato a ogni ciclo;
4. scrittura dei registri: a cicli scelti a caso si scrivono valori a caso in registri a caso, nel motore con
   fnxn_scrivi e nell'interprete della fase 1 (riferimento) in R; lo stato per nome (sha256 di veloce.hash_stato:
   uscite, registri e memorie) è uguale a ogni ciclo dopo;
5. nomi con il percorso (`chip/gerarchia.v`: u0/q, u0/m, ...): la ricerca con `.` al posto di `/` dà la stessa voce;
6. errori: nome sconosciuto, bit sopra la larghezza, scrittura di un'uscita e di una memoria si fermano con un messaggio;
7. nomi scritti a mano nel FNX-IR (revisione del giro 1): due registri `a.b` e `a/b` (la ricerca di `a.b` si ferma:
   nome ambiguo; `a/b` dà il suo; la ricerca esatta del guscio dà `a.b`); un ingresso, un registro e un'uscita che si
   chiamano tutti e due `x`, più un registro chiamato `in:x` (quattro voci diverse, ognuna nel suo elenco).
Con --rotto la libreria è costruita con -DNOMI_ROTTO (scrive solo il padrone, non le copie): la prova 4 deve fallire su
ogni chip che ha registri con copie (gli altri si saltano) e lo script esce con 0 solo se è così.

Uso: venv/bin/python -I prova_nomi.py CARTELLA_LAVORO [--rotto] [--cicli N]
"""
import argparse
import ctypes
import os
import random
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import programma as PR  # noqa: E402
import interprete  # noqa: E402  (fase1/fnxir, nel percorso da programma.py)
import veloce  # noqa: E402

STRUMENTI = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
PICO = os.path.join(STRUMENTI, 'src-picorv32', 'picorv32.v')
TIPI = {1: 'in', 2: 'reg', 3: 'out', 4: 'mem'}


def libreria_nomi(cartella, rotto):
    """libmotore di veloce (stessa copia in memoria, promossa a RTLD_GLOBAL) e libnomi.so costruita qui sopra."""
    so = veloce.libreria()
    ctypes.CDLL(so._name, mode=ctypes.RTLD_GLOBAL)
    lib = os.path.join(cartella, 'libnomi-rotto.so' if rotto else 'libnomi.so')
    cmd = ['g++', '-std=c++17', '-O2', '-Wall', '-Wextra', '-Werror', '-shared', '-fPIC',
           *(['-DNOMI_ROTTO'] if rotto else []), os.path.join(QUI, 'nomi.cpp'), '-o', lib]
    subprocess.run(cmd, check=True)
    n = ctypes.CDLL(lib)
    n.fnxn_carica.restype = ctypes.c_void_p
    n.fnxn_carica.argtypes = [ctypes.c_char_p]
    n.fnxn_errore_caricamento.restype = ctypes.c_char_p
    n.fnxn_errore.restype = ctypes.c_char_p
    n.fnxn_errore.argtypes = [ctypes.c_void_p]
    n.fnxn_quanti.argtypes = [ctypes.c_void_p]
    for f in ('fnxn_trova', 'fnxn_trova_esatto', 'fnxn_trova_in', 'fnxn_trova_out'):
        getattr(n, f).argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    n.fnxn_descrivi.argtypes = [ctypes.c_void_p, ctypes.c_int] + [ctypes.POINTER(ctypes.c_int)] * 4 + \
        [ctypes.POINTER(ctypes.c_char_p)]
    n.fnxn_da_foto.argtypes = [ctypes.c_void_p, ctypes.c_int]
    n.fnxn_leggi.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_long, ctypes.c_void_p]
    n.fnxn_scrivi.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    return n


class Nomi:
    def __init__(self, lib, testo):
        self.lib = lib
        self.h = lib.fnxn_carica(testo.encode())
        if not self.h:
            raise SystemExit('fnxn_carica: ' + lib.fnxn_errore_caricamento().decode())

    def errore(self):
        return self.lib.fnxn_errore(self.h).decode()

    def trova(self, nome, elenco='stato'):
        f = {'stato': self.lib.fnxn_trova, 'esatto': self.lib.fnxn_trova_esatto, 'in': self.lib.fnxn_trova_in,
             'out': self.lib.fnxn_trova_out}[elenco]
        return f(self.h, nome.encode())

    def descrivi(self, i):
        t, w, np_, prof = (ctypes.c_int() for _ in range(4))
        nome = ctypes.c_char_p()
        if self.lib.fnxn_descrivi(self.h, i, ctypes.byref(t), ctypes.byref(w), ctypes.byref(np_), ctypes.byref(prof),
                                  ctypes.byref(nome)):
            raise SystemExit(self.errore())
        return TIPI[t.value], nome.value.decode(), w.value, np_.value, prof.value

    def leggi(self, m, i, np_, voce=0):
        buf = (ctypes.c_uint16 * np_)()
        if self.lib.fnxn_leggi(self.h, m.h, i, voce, buf):
            raise SystemExit('fnxn_leggi: ' + self.errore())
        return sum(x << (16 * j) for j, x in enumerate(buf))

    def scrivi(self, m, i, np_, valore):
        buf = (ctypes.c_uint16 * np_)(*[(valore >> (16 * j)) & 0xFFFF for j in range(np_)])
        return self.lib.fnxn_scrivi(self.h, m.h, i, buf)


def elenco(p, nn):
    atteso = {}
    for n, d in p.ingressi.items():
        atteso[('in', n)] = (d['w'], len(d['parole']), 1)
    for n, d in p.registri.items():
        atteso[('reg', n)] = (d['w'], len(d['padrone']), 1)
    for n, d in p.uscite.items():
        atteso[('out', n)] = (d['w'], len(d['parole']), 1)
    for n, d in p.memorie.items():
        atteso[('mem', n)] = (d['w'], d['parole_per_voce'], d['profondita'])
    visto = {}
    for i in range(nn.lib.fnxn_quanti(nn.h)):
        t, n, w, np_, prof = nn.descrivi(i)
        visto[(t, n)] = (w, np_, prof)
        if nn.trova(n, t if t in ('in', 'out') else 'esatto') != i:
            raise SystemExit(f'fnxn_trova({t} {n}) non dà la sua voce {i}: {nn.errore()}')
    if visto != atteso:
        diversi = sorted(set(visto.items()) ^ set(atteso.items()))[:5]
        raise SystemExit(f'elenco dei nomi diverso fra C++ e Python: {diversi}')
    return len(visto)


def indici(p, nn):
    return ({n: nn.trova(n, 'in') for n in p.ingressi}, {n: nn.trova(n) for n in p.registri},
            {n: nn.trova(n, 'out') for n in p.uscite}, {n: nn.trova(n) for n in p.memorie})


def ingressi_a_caso(p, rnd, k, reset):
    v = {n: rnd.getrandbits(d['w']) for n, d in p.ingressi.items()}
    for r, attivo in reset:              # reset attivo nei primi 3 cicli, poi nel 2% dei cicli
        if r in v:
            v[r] = attivo if k < 3 or rnd.random() < 0.02 else 1 - attivo
    return v


def prova_chip(nome, f, p, testo, lib, cicli, seme, reset, stampa):
    nn = Nomi(lib, testo)
    quanti = elenco(p, nn)
    i_in, i_reg, i_out, i_mem = indici(p, nn)
    da_foto = sum(lib.fnxn_da_foto(nn.h, i) for i in i_reg.values())
    rnd = random.Random(seme)
    a, b = veloce.Macchina(p), veloce.Macchina(p)
    letture = 0
    for k in range(cicli):
        v = ingressi_a_caso(p, rnd, k, reset)
        a.scrivi_ingressi(v)
        for n, x in v.items():                                        # 3. ingressi da C++
            if nn.scrivi(b, i_in[n], len(p.ingressi[n]['parole']), x):
                raise SystemExit(f'fnxn_scrivi {n}: {nn.errore()}')
        b.scritti = set(p.ingressi)        # veloce controlla che ogni ingresso sia scritto: qui li ha scritti C++
        sa, sb = a.vcycle(), b.vcycle()
        if sa != sb:
            raise SystemExit(f'{nome} ciclo {k}: ingressi scritti da C++ danno un altro stato')
        for n, i in i_reg.items():                                    # 2. lettura
            if nn.leggi(a, i, len(p.registri[n]['padrone'])) != sa['registri'][n]:
                raise SystemExit(f'{nome} ciclo {k}: registro {n} diverso fra C++ e veloce')
        for n, i in i_out.items():
            if nn.leggi(a, i, len(p.uscite[n]['parole'])) != sa['uscite'][n]:
                raise SystemExit(f'{nome} ciclo {k}: uscita {n} diversa fra C++ e veloce')
        for n, i in i_mem.items():
            d = p.memorie[n]
            for j in range(d['profondita']):
                if nn.leggi(a, i, d['parole_per_voce'], j) != sa['memorie'][n][j]:
                    raise SystemExit(f'{nome} ciclo {k}: memoria {n}[{j}] diversa fra C++ e veloce')
        letture += len(i_reg) + len(i_out) + sum(p.memorie[n]['profondita'] for n in i_mem)
    # 4. scrittura dei registri, contro l'interprete della fase 1
    rnd = random.Random(seme + 1)
    m = veloce.Macchina(p)
    rif = interprete.Interprete(f)
    id_reg = {d['nome']: i for i, d in f.regs.items()}
    scrivibili = [n for n in p.registri if n in id_reg]
    scritture = 0
    for k in range(cicli):
        if k >= 3 and rnd.random() < 0.2:
            for n in rnd.sample(scrivibili, min(3, len(scrivibili))):
                x = rnd.getrandbits(p.registri[n]['w'])
                if nn.scrivi(m, i_reg[n], len(p.registri[n]['padrone']), x):
                    raise SystemExit(f'fnxn_scrivi {n}: {nn.errore()}')
                rif.R[id_reg[n]] = x
                scritture += 1
        v = ingressi_a_caso(p, rnd, k, reset)
        m.scrivi_ingressi(v)
        try:
            s = m.vcycle()
        except veloce.ErroreModello as e:
            raise SystemExit(f'{nome} ciclo {k}: il motore si ferma dopo le scritture: {e}')
        rif.imposta(v)
        uscite = rif.valuta()
        rif.fronte()
        tutti = {d['nome']: rif.R[i] for i, d in f.regs.items()}
        tutti.update(rif.stato())
        if veloce.hash_stato(p, uscite, tutti) != veloce.hash_stato(p, s['uscite'], {**s['registri'], **s['memorie']}):
            diversi = [n for n in s['registri'] if s['registri'][n] != tutti.get(n)][:5]
            raise SystemExit(f'{nome} ciclo {k}: dopo le scritture dei registri lo stato è diverso dall\'interprete '
                             f'(registri diversi: {diversi})')
    # 5. nomi con il percorso: con `.` (banchi SystemVerilog) si trova la stessa voce che con `/` (FNX-IR)
    punti = 0
    for n in list(p.registri) + list(p.memorie):
        if '/' in n:
            if nn.trova(n.replace('/', '.')) != nn.trova(n):
                raise SystemExit(f'{nome}: {n} con i punti non dà la stessa voce')
            punti += 1
    # 6. errori
    errori = []
    if nn.trova('nome_che_non_esiste') != -1:
        raise SystemExit('un nome sconosciuto è stato trovato')
    errori.append(nn.errore())
    n0 = next(n for n, d in p.registri.items() if d['w'] % 16)
    if nn.scrivi(m, i_reg[n0], len(p.registri[n0]['padrone']), 1 << p.registri[n0]['w']) == 0:
        raise SystemExit('scritto un valore sopra la larghezza')
    errori.append(nn.errore())
    u0 = next(iter(p.uscite))
    if nn.scrivi(m, i_out[u0], len(p.uscite[u0]['parole']), 0) == 0:
        raise SystemExit('scritta un\'uscita')
    errori.append(nn.errore())
    for n0, i in i_mem.items():
        if nn.scrivi(m, i, p.memorie[n0]['parole_per_voce'], 0) == 0:
            raise SystemExit('scritta una memoria')
        errori.append(nn.errore())
        break
    copie = sum(len(d['copie']) for d in p.registri.values())
    stampa(f'{nome}: {quanti} nomi uguali fra C++ e Python ({len(i_in)} ingressi, {len(i_reg)} registri di cui '
           f'{da_foto} letti dalla fotografia, {copie} copie di registri, {len(i_out)} uscite, {len(i_mem)} memorie); {cicli} cicli: '
           f'{letture} letture uguali a veloce, ingressi scritti da C++ con lo stesso stato, {scritture} scritture di '
           f'registri con lo stato uguale all\'interprete a ogni ciclo; {punti} nomi con il percorso trovati anche con i '
           f'punti; errori: {" | ".join(errori)}')


AMBIGUO = '''fnxir 0
modulo amb
clock clk
in %0 d 8
reg %1 a.b 8 0
reg %2 a/b 8 0
%3 = const 8 #1
%4 = add 8 %2 %3
next %1 %0
next %2 %4
out o %1
out p %2
'''
DOPPIO = '''fnxir 0
modulo dop
clock clk
in %0 x 8
reg %1 x 8 0
reg %2 in:x 8 0
next %1 %0
next %2 %1
out x %1
out o %2
'''


def prova_a_mano(lib, cartella, stampa):
    """prova 7: nomi ambigui e ingresso con lo stesso nome di un registro, da FNX-IR scritto a mano."""
    p, fnxm, _info = PR.prepara(PR.fnx_da_testo(AMBIGUO), os.path.join(cartella, 'ambiguo'), 'amb')
    nn = Nomi(lib, open(fnxm).read())
    if nn.trova('a.b') != -1 or 'nome ambiguo' not in nn.errore():
        raise SystemExit(f'a.b con a/b presente: atteso "nome ambiguo", avuto {nn.trova("a.b")} {nn.errore()}')
    amb = nn.errore()
    i = nn.trova('a/b')
    if i < 0 or nn.descrivi(i)[:2] != ('reg', 'a/b'):
        raise SystemExit(f'a/b non trovato come registro: {i} {nn.errore()}')
    i_es = nn.trova('a.b', 'esatto')
    if i_es < 0 or nn.descrivi(i_es)[:2] != ('reg', 'a.b'):
        raise SystemExit(f'a.b con la ricerca esatta: {i_es} {nn.errore()}')
    p, fnxm, _info = PR.prepara(PR.fnx_da_testo(DOPPIO), os.path.join(cartella, 'doppio'), 'dop')
    nn = Nomi(lib, open(fnxm).read())
    voci = {'ingresso x': (nn.trova('x', 'in'), ('in', 'x')), 'registro x': (nn.trova('x'), ('reg', 'x')),
            'uscita x': (nn.trova('x', 'out'), ('out', 'x')), 'registro in:x': (nn.trova('in:x'), ('reg', 'in:x'))}
    for k, (j, atteso) in voci.items():
        if j < 0 or nn.descrivi(j)[:2] != atteso:
            raise SystemExit(f'{k}: voce {j}, {nn.errore()}')
    if len({j for j, _a in voci.values()}) != 4:
        raise SystemExit(f'nomi uguali in elenchi diversi danno la stessa voce: {voci}')
    stampa(f'a mano: `a.b` con `a/b` presente si ferma ({amb}); `a/b` è il registro {i}, `a.b` esatto il registro '
           f'{i_es}; ingresso, registro e uscita `x` e registro `in:x`: voci '
           f'{", ".join(str(j) for j, _a in voci.values())}, separate')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('lavoro')
    ap.add_argument('--rotto', action='store_true')
    ap.add_argument('--cicli', type=int, default=300)
    a = ap.parse_args()
    os.makedirs(a.lavoro, exist_ok=True)
    righe = []

    def stampa(s):
        print(s, flush=True)
        righe.append(s)
    lib = libreria_nomi(a.lavoro, a.rotto)
    largo = PR.fnx_da_verilog([os.path.join(QUI, 'chip', 'largo.v')], 'largo')
    casi = [('largo', largo, 1, [('rst', 1)]), ('largo-2fpga', largo, 2, [('rst', 1)])]
    casi.append(('gerarchia', PR.fnx_da_verilog([os.path.join(QUI, 'chip', 'gerarchia.v')], 'gerarchia'), 1,
                 [('rst', 1)]))
    pico = PR.fnx_da_verilog([PICO], 'picorv32')
    casi += [('picorv32', pico, 1, [('resetn', 0)]), ('picorv32-2fpga', pico, 2, [('resetn', 0)])]
    esito = 0
    if not a.rotto:
        try:
            prova_a_mano(lib, a.lavoro, stampa)
        except SystemExit as e:
            stampa(f'a mano: ERRORE: {e}')
            esito = 1
    for nome, f, F, reset in casi:
        p, fnxm, info = PR.prepara(f, os.path.join(a.lavoro, nome), nome, F=F)
        stampa(f'{nome}: F = {F}, k = {info.get("k")}, core {len(p.core)}, scambi {len(p.scambi)}')
        if a.rotto and not any(d['copie'] for d in p.registri.values()):
            stampa(f'{nome}: saltato con --rotto (nessun registro con copie: la versione rotta non cambia niente)')
            continue
        try:
            prova_chip(nome, f, p, open(fnxm).read(), lib, a.cicli, 1, reset, stampa)
            if a.rotto:                  # la versione rotta deve essere presa su ogni chip con copie
                stampa(f'{nome}: ERRORE: la versione rotta non è stata presa')
                esito = 1
        except SystemExit as e:
            preso = a.rotto and 'dopo le scritture dei registri' in str(e)
            stampa(f'{nome}: {"PRESO (atteso)" if preso else "ERRORE"}: {e}')
            if not preso:
                esito = 1
    with open(os.path.join(a.lavoro, 'prova_nomi-rotto.txt' if a.rotto else 'prova_nomi.txt'), 'w') as fh:
        fh.write('\n'.join(righe) + '\n')
    sys.exit(esito)


if __name__ == '__main__':
    main()
