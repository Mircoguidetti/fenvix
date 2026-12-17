"""T10 (docs/rtl-fpga/fase2/DEBUG-A.md): prova gratis del debug, alternativa A.

Per un chip (pico, piccolo, grande):
  1. corsa del modello C++ (programma compilato come in T5) col banco della fase 1 per N cicli; fotografia dello
     stato che entra nel ciclo N - W (tutti i registri del programma, anche `interno`, e tutte le memorie); ingressi
     e uscite registrati per i cicli [N - W, N) e stato finale;
  2. ripartenza dell'interprete della fase 1 dalla fotografia e rigioco dei W cicli con gli ingressi registrati;
     controlli: uscite uguali a quelle del modello a ogni ciclo, stato al ciclo N uguale;
  3. forme d'onda del rigioco, un punto per ciclo prima del fronte, con i nomi di Verilator (Mappa della fase 1):
     VCD (scrittore nostro, riletta per la copertura) e FST (scrittore di Verilator, fst_scrivi.cpp);
  4. due modelli Verilator con traccia (vl_traccia.cpp; x-assign 0 / x-initial 0 e x-assign 1 / x-initial unique
     con valori iniziali a 1) per la stessa finestra;
  5. confronto della nostra VCD con le due di Verilator sui bit stretti (regola P1), copertura (H5), nomi mai stretti
     con le regole (a) elenco della fase 1 e (b) valore iniziale in tutti e due i Verilator per tutta la finestra.
Guasti per le prove (DEBUG-A.md §3): fotografia, interno, ingresso, perdi, sposta, porta (prova 6, nomi doppi).
Uso: debug_a.py CHIP --lavoro DIR [--n N] [--w W] [--uscita FILE]
"""
import argparse
import ctypes
import os
import re
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
FASE2 = os.path.join(QUI, '..')
sys.path.insert(0, os.path.join(FASE2, 'modello'))
import confronto_verilator as CV  # noqa: E402  (mette nel percorso anche fase1, banco, fnxir, motore, compilatore)
import interprete  # noqa: E402
import veloce  # noqa: E402
from confronto import Mappa  # noqa: E402

STRUMENTI = CV.STRUMENTI
VERILATOR = os.path.join(STRUMENTI, 'inst', 'bin', 'verilator')
INCLUDE = os.path.join(STRUMENTI, 'inst', 'share', 'verilator', 'include')
LZ4 = '/lib/x86_64-linux-gnu/liblz4.so.1'
N_DI_SERIE = {'pico': 12000, 'piccolo': 10000, 'grande': 10000}
W_DI_SERIE = 1024
RESET_ROCKET = 20                     # come vl_traccia.cpp e T9: reset solo nei primi 20 cicli


class ErroreDebug(Exception):
    pass


def esegui(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if r.returncode != 0:
        raise ErroreDebug(f'{os.path.basename(cmd[0])} uscito con {r.returncode}: {r.stderr[-3000:]}')
    return r


# ------------------------------------------------------------------------------------------------- preparazione

def prepara(chip, lavoro):
    """FNX-IR, banco, Verilog e mappa dei nomi (da un modello VPI della fase 1, come T5)."""
    if chip == 'pico':
        pronto = CV.prepara_pico(lavoro)
        pronto['verilog'] = os.path.join(STRUMENTI, 'src-picorv32', 'picorv32.v')
        pronto['firmware'] = os.path.join(lavoro, 'fw', 'firmware.bin')
        pronto['definizioni'] = ()
        pronto['permessi'] = set(CV.MAI_STRETTI_PICO)
    else:
        from prova_rocket import BancoReset
        pronto = CV.prepara_rocket(chip, lavoro, 2 * 10 ** 12)
        pronto['banco'] = lambda: BancoReset(RESET_ROCKET, 10 ** 12)
        pronto['verilog'] = os.path.join(lavoro, 'rocket.sv')
        pronto['firmware'] = None
        pronto['definizioni'] = ('SYNTHESIS',)
        with open(CV.MAI_STRETTI[chip]) as f:
            pronto['permessi'] = {x.split('#', 1)[0].strip() for x in f} - {''}
    vl0, vl1 = pronto['vl']()
    try:
        regs_v, mems_v = vl0.stato_grezzo()
    finally:
        vl0.chiudi()
        vl1.chiudi()
    mappa = Mappa(pronto['fnx'], pronto['top'], regs_v, mems_v, pronto['strada'], pronto['nomi'])
    if mappa.mancanti:
        raise ErroreDebug(f'nomi del FNX-IR senza nome in Verilator (H5): {mappa.mancanti[:5]}')
    pronto['mappa'] = mappa
    pronto['intervallo'] = {nv: (min(sx, dx), max(sx, dx)) for nv, (sx, dx, _p) in mems_v.items()}
    return pronto


# ------------------------------------------------------------------------------------------- 1. corsa del modello

def corsa_modello(pronto, programma, n, w, guasto=None):
    """Dà (fotografia, ingressi [(dict)], uscite [(dict)], stato finale). Fotografia = stato restituito dal Vcycle
    N - W - 1 (lo stato che entra nel ciclo N - W); col guasto 'fotografia' quella del Vcycle N - W - 2."""
    inizio = n - w
    if inizio < 2:
        raise ErroreDebug('serve N - W >= 2')
    presa = inizio - 1 if guasto and guasto[0] == 'fotografia' else inizio
    banco = pronto['banco']()
    m = veloce.Macchina(programma)
    foto, ingressi, uscite, s = None, [], [], None
    for k in range(n):
        if k == presa:
            foto = {'registri': dict(s['registri']), 'memorie': {x: list(v) for x, v in s['memorie'].items()}}
        ing = banco.ingressi(k)
        m.scrivi_ingressi(ing)
        s = m.vcycle()
        banco.osserva(k, s['uscite'])
        if k >= inizio:
            ingressi.append(dict(ing))
            uscite.append(dict(s['uscite']))
    return foto, ingressi, uscite, s


# ---------------------------------------------------------------------------------- 2. ripartenza e rigioco

def riparti(fnx, foto, guasto=None):
    """Un interprete nuovo con R e M riempiti dalla fotografia per nome (copertura H5, larghezze)."""
    it = interprete.Interprete(fnx)
    if guasto and guasto[0] == 'interno' and sum(d['nome'].endswith(guasto[1]) for d in fnx.regs.values()) != 1:
        raise ErroreDebug(f'guasto interno: {guasto[1]} non indica un registro solo')
    for i, d in fnx.regs.items():
        if d['nome'] not in foto['registri']:
            raise ErroreDebug(f'fotografia senza il registro {d["nome"]} (H5)')
        v = foto['registri'][d['nome']]
        if v >> d['larghezza']:
            raise ErroreDebug(f'fotografia: registro {d["nome"]} con bit oltre la larghezza {d["larghezza"]}')
        if guasto and guasto[0] == 'interno' and d['nome'].endswith(guasto[1]):
            if not d['interno']:
                raise ErroreDebug(f'guasto interno: {d["nome"]} non è un registro interno')
            v ^= (1 << d['larghezza']) - 1
        it.R[i] = v
    for i, d in fnx.mems.items():
        voci = foto['memorie'].get(d['nome'])
        if voci is None or len(voci) != d['profondita']:
            raise ErroreDebug(f'fotografia: memoria {d["nome"]} mancante o di lunghezza diversa (H5)')
        if any(x >> d['larghezza'] for x in voci):
            raise ErroreDebug(f'fotografia: memoria {d["nome"]} con bit oltre la larghezza')
        it.M[i] = list(voci)
    return it


def _senza_doppi(out):
    """Una porta `output reg` e il suo registro hanno lo stesso nome Verilator (8 sul PicoRV32): nella VCD/FST si
    scrive una voce sola (la prima, la porta); le altre restano come gemelle, e il rigioco controlla a ogni ciclo che
    diano lo stesso valore (così un nome della VCD non è mai ambiguo e niente sfugge al confronto)."""
    primo, unici = {}, []
    for x in out:
        if x[0] in primo:
            p = unici[primo[x[0]]]
            if p[1] != x[1]:
                raise ErroreDebug(f'nome doppio {x[0]} con larghezze diverse {p[1]} e {x[1]}')
            unici[primo[x[0]]] = p[:5] + (p[5] + [x],)
        else:
            primo[x[0]] = len(unici)
            unici.append(x + ([],))
    return unici


def segnali(pronto):
    """Elenco dei segnali delle forme d'onda: (nome Verilator, larghezza, nome FNX-IR per il conto dei mai stretti,
    direzione FST, funzione (I, uscite, R, M) -> valore)."""
    f, top, mappa = pronto['fnx'], pronto['top'], pronto['mappa']
    out = []
    for _i, nome, w in f.ingressi:
        out.append((f'TOP.{top}.{nome}', w, f'ingresso {nome}', 1, lambda I, O, R, M, nome=nome: I[nome]))
    for nome, v in f.uscite:
        out.append((f'TOP.{top}.{nome}', f.larghezza(v), f'uscita {nome}', 2,
                    lambda I, O, R, M, nome=nome: O[nome]))
    for i, d in f.regs.items():
        if not d['interno']:
            out.append((mappa.regs[d['nome']], d['larghezza'], d['nome'], 0, lambda I, O, R, M, i=i: R[i]))
    for i, d in f.mems.items():
        nv, indice = mappa.mems[d['nome']]
        a, b = pronto['intervallo'][nv]
        for iv in range(a, b + 1):
            out.append((f'{nv}[{iv}]', d['larghezza'], d['nome'], 0,
                        lambda I, O, R, M, i=i, j=indice(iv): M[i][j]))
    return _senza_doppi(out)


def rigioca(pronto, it, ingressi, uscite_modello, finale, inizio, guasto=None):
    """Rigioca i W cicli; dà (valori per segnale [lista per ciclo], errori del punto 2)."""
    f = pronto['fnx']
    sig = segnali(pronto)
    valori = [[] for _ in sig]
    errori = []
    if guasto and guasto[0] == 'ingresso':          # ('ingresso', ciclo, nome): tutti i bit invertiti
        k, nome = guasto[1:]
        w = {n: lw for _i, n, lw in f.ingressi}[nome]
        ingressi = [dict(x) for x in ingressi]
        ingressi[k - inizio][nome] ^= (1 << w) - 1
    for j, ing in enumerate(ingressi):
        it.imposta(ing)
        o = it.valuta()
        for s, (nome_v, _w, _f, _d, prendi, gemelle) in enumerate(sig):
            v = prendi(ing, o, it.R, it.M)
            valori[s].append(v)
            for g in gemelle:
                if g[4](ing, o, it.R, it.M) != v and not any(e.startswith('gemelle') for e in errori):
                    errori.append(f'gemelle diverse al ciclo {inizio + j}: {nome_v} ({g[2]})')
        if o != uscite_modello[j] and not any(e.startswith('uscite') for e in errori):
            diverse = sorted(x for x in o if o[x] != uscite_modello[j][x])
            errori.append(f'uscite diverse dal modello al ciclo {inizio + j}: {diverse[:5]}')
        it.fronte()
    diversi = [d['nome'] for i, d in f.regs.items() if it.R[i] != finale['registri'][d['nome']]]
    diversi += [d['nome'] for i, d in f.mems.items() if it.M[i] != finale['memorie'][d['nome']]]
    if diversi:
        errori.append(f'stato al ciclo {inizio + len(ingressi)} diverso dal modello: {len(diversi)} nomi, {diversi[:5]}')
    return sig, valori, errori


# ------------------------------------------------------------------------------------------- 3. forme d'onda

def _codice(k):
    s = ''
    k += 1
    while k:
        k, r = divmod(k - 1, 94)
        s += chr(33 + r)
    return s


def _albero(nomi):
    """Ordine di scrittura: [(percorso scope, foglia, indice del segnale)] raggruppati per scope."""
    return sorted(((tuple(n.split('.')[:-1]), n.split('.')[-1], s) for s, n in enumerate(nomi)))


def scrivi_onde(file_vcd, file_fst, sig, valori, inizio, libfst):
    """VCD (nostra) e FST (fstcpp di Verilator) dagli stessi valori; un tempo per ciclo, più uno di chiusura."""
    nomi = [s[0] for s in sig]
    ordine = _albero(nomi)
    fst = ctypes.CDLL(libfst)
    fst.fnx_fst_apri.restype = ctypes.c_void_p
    fst.fnx_fst_apri.argtypes = [ctypes.c_char_p]
    for nome in ('fnx_fst_scope', 'fnx_fst_upscope', 'fnx_fst_var', 'fnx_fst_tempo', 'fnx_fst_valore',
                 'fnx_fst_chiudi'):
        getattr(fst, nome).argtypes = {'fnx_fst_scope': [ctypes.c_void_p, ctypes.c_char_p],
                                       'fnx_fst_upscope': [ctypes.c_void_p],
                                       'fnx_fst_var': [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_uint32, ctypes.c_int],
                                       'fnx_fst_tempo': [ctypes.c_void_p, ctypes.c_uint64],
                                       'fnx_fst_valore': [ctypes.c_void_p, ctypes.c_uint32, ctypes.c_char_p],
                                       'fnx_fst_chiudi': [ctypes.c_void_p]}[nome]
    fst.fnx_fst_var.restype = ctypes.c_uint32
    h = fst.fnx_fst_apri(file_fst.encode())
    codici, maniglie = {}, {}
    with open(file_vcd, 'w') as v:
        v.write('$timescale 1ns $end\n')
        aperto = ()
        for scope, foglia, s in ordine:
            comune = 0
            while comune < min(len(aperto), len(scope)) and aperto[comune] == scope[comune]:
                comune += 1
            for _ in range(len(aperto) - comune):
                v.write('$upscope $end\n')
                fst.fnx_fst_upscope(h)
            for x in scope[comune:]:
                v.write(f'$scope module {x} $end\n')
                fst.fnx_fst_scope(h, x.encode())
            aperto = scope
            codici[s] = _codice(len(codici))
            w = sig[s][1]
            v.write(f'$var wire {w} {codici[s]} {foglia} $end\n')
            maniglie[s] = fst.fnx_fst_var(h, foglia.encode(), w, sig[s][3])
        for _ in aperto:
            v.write('$upscope $end\n')
            fst.fnx_fst_upscope(h)
        v.write('$enddefinitions $end\n')
        ultimo = [None] * len(sig)
        for j in range(len(valori[0]) if valori else 0):
            v.write(f'#{inizio + j}\n')
            fst.fnx_fst_tempo(h, inizio + j)
            for s, serie in enumerate(valori):
                x = serie[j]
                if x != ultimo[s]:
                    ultimo[s] = x
                    w = sig[s][1]
                    bit = format(x, f'0{w}b')
                    v.write(f'{bit}{codici[s]}\n' if w == 1 else f'b{bit} {codici[s]}\n')
                    fst.fnx_fst_valore(h, maniglie[s], bit.encode())
        fine = inizio + (len(valori[0]) if valori else 0)
        v.write(f'#{fine}\n')
        fst.fnx_fst_tempo(h, fine)
    fst.fnx_fst_chiudi(h)


def libreria_fst(lavoro):
    so = os.path.join(lavoro, 'libfst.so')
    fc = os.path.join(INCLUDE, 'fstcpp')
    esegui(['g++', '-std=c++17', '-O1', '-shared', '-fPIC', f'-I{INCLUDE}', f'-I{os.path.join(QUI, "lz4")}',
            os.path.join(QUI, 'fst_scrivi.cpp'), os.path.join(fc, 'fstcpp_writer.cpp'),
            os.path.join(fc, 'fstcpp_variable_info.cpp'), LZ4, '-lz', '-o', so])
    return so


# ------------------------------------------------------------------------------------ 4. riferimento Verilator

def traccia_verilator(pronto, lavoro, n, w, quale):
    """quale 0: --x-assign 0 --x-initial 0; 1: --x-assign 1 --x-initial unique, valori iniziali a 1."""
    top = pronto['top']
    obj = os.path.join(lavoro, f'traccia{quale}')
    os.makedirs(obj, exist_ok=True)
    with open(os.path.join(obj, 'vl_top.h'), 'w') as f:
        f.write(f'#include "V{top}.h"\n#define VTOP V{top}\n#define {"PICO" if top == "picorv32" else "ROCKET"}\n')
    xa, xi = ('0', '0') if quale == 0 else ('1', 'unique')
    esegui([VERILATOR, '--cc', '--exe', '--build', '-j', '4', '--trace', '--trace-max-array', '100000',
            '--trace-max-width', '0', '--trace-underscore', '--x-assign', xa, '--x-initial', xi, '--no-timing',
            '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', top, *[f'-D{d}' for d in pronto['definizioni']],
            '--Mdir', obj, os.path.join(QUI, 'vl_traccia.cpp'), pronto['verilog'], '-o', 'vl_traccia'])
    vcd = os.path.join(lavoro, f'verilator{quale}.vcd')
    esegui([os.path.join(obj, 'vl_traccia'), str(n), str(w), vcd, str(quale)] +
           ([pronto['firmware']] if pronto['firmware'] else []))
    return vcd


# ------------------------------------------------------------------------------------------- 5. lettura VCD

def leggi_vcd(file_vcd, voluti, inizio, w, sposta=0):
    """{nome: (larghezza, [valore per ciclo di [inizio, inizio + w)])} per i nomi voluti presenti nel file.
    sposta (guasto 'sposta'): legge il valore del ciclo k + sposta al posto del ciclo k."""
    id_di, larg = {}, {}
    scope = []
    with open(file_vcd) as f:
        for riga in f:
            t = riga.split()
            if not t:
                continue
            if t[0] == '$scope':
                scope.append(t[2])
            elif t[0] == '$upscope':
                scope.pop()
            elif t[0] == '$var':
                nome = '.'.join(scope + [t[4]])
                if nome in voluti:
                    if nome in id_di and id_di[nome] != t[3]:
                        raise ErroreDebug(f'{os.path.basename(file_vcd)}: nome {nome} due volte con codici diversi')
                    id_di[nome] = t[3]
                    larg[nome] = int(t[2])
            elif t[0] == '$enddefinitions':
                break
        cambi = {c: [] for c in set(id_di.values())}
        tempo = None
        for riga in f:
            c0 = riga[:1]
            if c0 == '#':
                tempo = int(riga[1:])
            elif c0 == 'b':
                val, cod = riga[1:].split()
                if cod in cambi:
                    if re.search('[xzXZ]', val):
                        raise ErroreDebug(f'{file_vcd}: valore X/Z inatteso: {riga.strip()}')
                    cambi[cod].append((tempo, int(val, 2)))
            elif c0 in '01':
                cod = riga[1:].strip()
                if cod in cambi:
                    cambi[cod].append((tempo, int(c0)))
            elif c0 in 'xzXZ':
                raise ErroreDebug(f'{file_vcd}: valore X/Z inatteso: {riga.strip()}')
    out = {}
    for nome, cod in id_di.items():
        serie, ch, v = [], cambi[cod], None
        p = 0
        for k in range(inizio + sposta, inizio + sposta + w):
            while p < len(ch) and ch[p][0] <= k:
                v = ch[p][1]
                p += 1
            serie.append(v)
        out[nome] = (larg[nome], serie)
    return out


# ------------------------------------------------------------------------------------------------ confronto

def confronta_onde(sig, nostra, v0, v1, permessi):
    """Copertura, bit stretti, nomi mai stretti con le regole (a) e (b). Dà (numeri, errori)."""
    errori = []
    attesi = {s[0] for s in sig}
    persi = sorted(attesi - set(nostra))
    if persi:
        errori.append(f'copertura: {len(persi)} segnali del FNX-IR mancano nella nostra VCD, {persi[:5]}')
    stretti = x_bit = diff = 0
    prima_diff = None
    per_fnx = {}                      # nome FNX -> [bit stretti, sempre valore iniziale]
    for nome, w, fnx_nome, _d, _p, _g in sig:
        if nome not in nostra:
            continue
        if nome not in v0 or nome not in v1:
            errori.append(f'copertura: {nome} non è nella VCD di Verilator')
            continue
        if not nostra[nome][0] == v0[nome][0] == v1[nome][0] == w:
            errori.append(f'larghezza di {nome}: FNX-IR {w}, nostra {nostra[nome][0]}, Verilator {v0[nome][0]}/'
                          f'{v1[nome][0]}')
            continue
        tutto = (1 << w) - 1
        acc = per_fnx.setdefault(fnx_nome, [0, True])
        for k, (o, a, b) in enumerate(zip(nostra[nome][1], v0[nome][1], v1[nome][1])):
            if a is None or b is None or o is None:
                errori.append(f'{nome}: nessun valore al ciclo {k} della finestra')
                break
            m = ~(a ^ b) & tutto
            nb = bin(m).count('1')
            stretti += nb
            x_bit += w - nb
            acc[0] += nb
            if not (a == 0 and b == tutto):
                acc[1] = False
            if (o ^ a) & m:
                diff += 1
                if prima_diff is None:
                    prima_diff = f'{nome} al ciclo {k} della finestra: nostro {o:#x}, Verilator {a:#x} / {b:#x}'
    if diff:
        errori.append(f'{diff} valori diversi su bit stretti; il primo: {prima_diff}')
    mai = sorted(n for n, (s, _i) in per_fnx.items() if s == 0)
    regola_a = [n for n in mai if n in permessi]
    regola_b = [n for n in mai if n not in permessi and per_fnx[n][1]]
    senza = [n for n in mai if n not in permessi and not per_fnx[n][1]]
    if senza:
        errori.append(f'{len(senza)} nomi mai stretti senza motivo (né elenco della fase 1 né valore iniziale): '
                      f'{senza[:5]}')
    numeri = {'segnali': len(sig), 'nomi_fnx': len(per_fnx), 'bit_stretti': stretti, 'bit_x': x_bit,
              'diff': diff, 'mai_a': regola_a, 'mai_b': regola_b}
    return numeri, errori


# ------------------------------------------------------------------------------------------------------- tutto

def prova(chip, lavoro, n, w, guasto=None, pronto=None, programma=None, tracce=None):
    """Una prova intera; dà (righe, errori, contesto per rifare con un guasto senza ricompilare)."""
    righe = []
    t0 = time.time()
    if pronto is None:
        pronto = prepara(chip, lavoro)
    if programma is None:
        programma, info = CV.compila_programma(pronto['fnx'])
        righe.append(f'programma: k {info.get("k")}, VCPL {programma.vcpl}')
    inizio = n - w
    foto, ingressi, uscite, finale = corsa_modello(pronto, programma, n, w, guasto)
    it = riparti(pronto['fnx'], foto, guasto)
    sig, valori, errori = rigioca(pronto, it, ingressi, uscite, finale, inizio, guasto)
    if guasto and guasto[0] == 'porta':             # ('porta', nome Verilator): valore scritto con i bit invertiti
        s = [x[0] for x in sig].index(guasto[1])
        valori[s] = [v ^ ((1 << sig[s][1]) - 1) for v in valori[s]]
    if guasto and guasto[0] == 'perdi':
        tenuti = [s for s, x in enumerate(sig) if x[0] != guasto[1]]
        if len(tenuti) == len(sig):
            raise ErroreDebug(f'guasto perdi: segnale {guasto[1]} non trovato')
        sig_scritti, valori = [sig[s] for s in tenuti], [valori[s] for s in tenuti]
    else:
        sig_scritti = sig
    vcd, fst = os.path.join(lavoro, 'nostra.vcd'), os.path.join(lavoro, 'nostra.fst')
    libfst = os.path.join(lavoro, 'libfst.so')
    sorgenti = [os.path.join(QUI, 'fst_scrivi.cpp'), os.path.join(QUI, 'lz4', 'lz4.h')]
    if not os.path.exists(libfst) or any(os.path.getmtime(x) > os.path.getmtime(libfst) for x in sorgenti):
        libfst = libreria_fst(lavoro)
    scrivi_onde(vcd, fst, sig_scritti, valori, inizio, libfst)
    if tracce is None:
        tracce = [traccia_verilator(pronto, lavoro, n, w, q) for q in (0, 1)]
    voluti = {s[0] for s in sig}
    nostra = leggi_vcd(vcd, voluti, inizio, w)
    sposta = 1 if guasto and guasto[0] == 'sposta' else 0
    v0 = leggi_vcd(tracce[0], voluti, inizio, w, sposta)
    v1 = leggi_vcd(tracce[1], voluti, inizio, w, sposta)
    numeri, err2 = confronta_onde(sig, nostra, v0, v1, pronto['permessi'])
    errori += err2
    tot = numeri['bit_stretti'] + numeri['bit_x']
    righe += [f'{chip}: N {n}, finestra [{inizio}, {n}), fotografia dello stato che entra nel ciclo {inizio}'
              f'{" (GUASTO " + str(guasto) + ")" if guasto else ""}',
              f'segnali {numeri["segnali"]} ({numeri["nomi_fnx"]} nomi FNX-IR); bit-ciclo stretti {numeri["bit_stretti"]}, '
              f'X {numeri["bit_x"]} ({numeri["bit_stretti"] / tot * 100 if tot else 0:.2f}% stretti); valori diversi '
              f'{numeri["diff"]}',
              f'mai stretti: {len(numeri["mai_a"])} con la regola (a) {numeri["mai_a"]}, '
              f'{len(numeri["mai_b"])} con la regola (b) {numeri["mai_b"]}',
              f'nomi doppi scritti una volta (porta e registro con lo stesso nome Verilator, controllati uguali a '
              f'ogni ciclo): {sum(len(x[5]) for x in sig)}',
              f'VCD nostra {os.path.getsize(vcd)} byte, FST nostra {os.path.getsize(fst)} byte (scritta, non riletta: '
              f'nessun lettore FST qui), VCD di Verilator {os.path.getsize(tracce[0])} e {os.path.getsize(tracce[1])} '
              f'byte; {time.time() - t0:.0f} s',
              'ESITO ' + ('tutti i controlli passati' if not errori else 'ERRORI: ' + ' | '.join(errori))]
    return righe, errori, {'pronto': pronto, 'programma': programma, 'tracce': tracce, 'ingressi': ingressi}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('chip', choices=sorted(N_DI_SERIE))
    a.add_argument('--lavoro', required=True)
    a.add_argument('--n', type=int)
    a.add_argument('--w', type=int, default=W_DI_SERIE)
    a.add_argument('--uscita')
    x = a.parse_args()
    n = x.n or N_DI_SERIE[x.chip]
    if x.w < 1 or n <= x.w + 1:
        a.error(f'serve 1 <= W e N > W + 1 (N {n}, W {x.w})')
    lavoro = os.path.abspath(x.lavoro)
    os.makedirs(lavoro, exist_ok=True)
    righe, errori, _c = prova(x.chip, lavoro, n, x.w)
    print('\n'.join(righe))
    if x.uscita:
        with open(x.uscita, 'a') as f:
            f.write('\n'.join(righe) + '\n\n')
    return 1 if errori else 0


if __name__ == '__main__':
    sys.exit(main())
