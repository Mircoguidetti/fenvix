r"""G1: prima di scrivere il guscio, il chip in Verilator contro il suo FNX-IR nell'interprete della fase 1, con ingressi
a caso, ciclo per ciclo (revisori del giro 10). Il convertitore della fase 1 accetta alcune cose che traduce in modo
diverso da Verilator senza dirlo (indici con segno o già tagliati da Verilator, l'attributo `(* full_case *)` quando G1 lo deve tenere, e altre
trovate un giro dopo l'altro): nella fase 1 le prendeva questo confronto, dietro il guscio non c'era. Qui si usa lo
stesso confronto della fase 1 (`fase1/banco/confronto.py`, due Verilator con x-assign 0 e 1, uscite, registri e memorie
dopo ogni fronte), da fuori; cambiano il banco (ingressi a caso su tutte le porte) e come si leggono da Verilator i nomi
con una `\` (ModelloVerilator qui sotto).

confronta(file_v, top, f, cartella=None, cicli=8000, seme=7) -> testo per il resoconto (anche i bit mai confrontati in
modo stretto, perché X in Verilator); ErroreConfronto alla prima differenza o se
il confronto non si può fare (il guscio allora non si scrive: `--senza-confronto` per farlo lo stesso, scritto nel
resoconto e nel modulo).
"""
import itertools
import os
import random
import re
import shutil
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.join(QUI, '..', 'fase1')
sys.path[:0] = [os.path.join(FASE1, 'fnxir'), os.path.join(FASE1, 'banco')]
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Differenza, _maschera, confronta as confronta_fase1  # noqa: E402


class ErroreConfronto(Exception):
    pass


# un ingresso di 1 bit che si chiama come un reset: `rst` o `reset` in qualunque punto del nome (rst_ni, nrst, rstb,
# aresetn, S_AXI_ARESETN, HRESETn, PRESETn, srst: revisori del giro 12; anche burst e first, che allora hanno solo
# qualche corsa in più). Il verso non si indovina dal nome (revisori del giro 11: rst_ni, rst_l, rstb sono attivi
# bassi, rst_in alto): si fa una corsa per ogni combinazione dei versi (revisori del giro 12: `!rst_ni || sw_rst`)
RESET = re.compile(r'rst|reset', re.IGNORECASE)
# fino a 4 reset tutte le combinazioni dei versi (2, 4, 8 o 16); con di più tutti alti, tutti bassi e quelle con un
# solo reset di verso diverso dagli altri (revisore gstack del giro 13: con 4 reset 8 combinazioni a caso ne davano 6
# diverse e mancava `!rst_ni || !rst_aon_ni || !trst_ni || sw_rst_i`)
MAX_TUTTE = 4


def ingressi_reset(ingressi):
    return [n for n, w in ingressi if w == 1 and RESET.search(n)]


class BancoCasuale:
    """Ingressi a caso su tutte le porte (seme fisso). Con `attivo` = {nome: valore}, quei reset valgono il valore attivo
    nei primi 3 cicli e poi nel 2% dei cicli fino al ciclo `fine_rari`, e mai dopo; senza, ogni bit è a caso al 50%.
    Per ogni combinazione dei versi si fanno due corse: una con i reset rari in tutta la corsa (il chip riparte dal reset
    circa 160 volte in 8000 cicli: un processore che va in trap con un'istruzione a caso riparte e lavora di nuovo; revisore gstack
    del giro 14, ALTO: con i reset solo all'inizio PicoRV32 lavorava 63 cicli invece di 289 e un guasto dopo pochi
    cicli di lavoro passava) e una con i reset rari solo nel primo quarto, così il chip resta fuori dal reset almeno per
    gli ultimi 3/4 dei cicli (revisore esterno del giro 13, ALTO: con il 2% in tutta la corsa il chip non restava mai
    fuori dal reset più di 264 cicli e un contatore che scatta a 300 passava)."""

    def __init__(self, ingressi, seme, attivo=None, fine_rari=0):
        self.ingr = ingressi
        self.attivo = attivo or {}
        self.fine_rari = fine_rari
        self.r = random.Random(seme)
        self.finito = False

    def ingressi(self, k):
        d = {}
        for n, w in self.ingr:
            if n in self.attivo:
                a = self.attivo[n]
                d[n] = a if (k < 3 or (k < self.fine_rari and self.r.random() < 0.02)) else 1 - a
            else:
                d[n] = self.r.getrandbits(w)
        return d

    def osserva(self, k, o):
        pass

    def usate(self, k, o):
        return {}


def _solo_uscite(interp, vl0, vl1, f, banco, cicli):
    """Come confronta della fase 1 ma solo sulle uscite (bit stretti: uguali nei due Verilator), per i chip i cui nomi
    dei registri la fase 1 non traduce (H5, per esempio un registro in un blocco generate: revisore gstack del giro 11)."""
    w = {n: f.larghezza(v) for n, v in f.uscite}
    stretti = tutti = 0
    for k in range(cicli):
        ing = banco.ingressi(k)
        for sim in (interp, vl0, vl1):
            sim.imposta(ing)
        oi, o0, o1 = interp.valuta(), vl0.valuta(), vl1.valuta()
        for n in oi:
            m = _maschera(o0[n], o1[n], w[n])
            stretti += bin(m).count('1')
            tutti += w[n]
            if (oi[n] ^ o0[n]) & m:
                raise Differenza(f'ciclo {k}: uscita {n} diversa su bit stretti: interprete {oi[n]:#x}, verilator '
                                 f'{o0[n]:#x} (x-assign 1: {o1[n]:#x})')
        for sim in (interp, vl0, vl1):
            sim.fronte()
    return stretti, tutti


PREFISSO = (0, 0, 0, 1, 1, 1)


def _prefisso(sims, ingr, rst, seme):
    """Prima di confrontare, se il chip ha reset: 6 cicli con i reset a 0 e poi a 1 (gli altri ingressi a caso), così
    il chip ha avuto un reset in tutti e due i versi, e poi il banco della corsa. Senza, nella corsa con il verso
    sbagliato il chip non ha mai il reset all'inizio e si confrontano stati prima di ogni reset, che nel chip sono X:
    PicoRV32 con `cpu_state` a 0 (nessun caso del `(* full_case *) case (cpu_state)`) dà `set_mem_do_rdata` 0 in
    Verilator e 1 nel FNX-IR, che prende l'ultimo caso. Questi cicli non si confrontano (limite scritto in RISULTATI)."""
    if not rst:
        return
    r = random.Random(seme + 1000)
    for v in PREFISSO:
        ing = {n: (v if n in rst else r.getrandbits(w)) for n, w in ingr}
        for sim in sims:
            sim.imposta(ing)
            sim.valuta()
        for sim in sims:
            sim.fronte()


# a line of VPI's state: a register, or a memory with its range and its words
LINE = re.compile(r'R (.+) ([0-9a-fA-F]+)|M (.+) (-?\d+) (-?\d+)((?: -?\d+:[0-9a-fA-F]+)*)')


class ModelloVerilator(V.ModelloVerilator):
    """The phase 1 model, that also reads the state of a chip with escaped names: VPI gives `TOP.b1.\\cnt_reg[0] .Q`,
    with a space, and phase 1 splits the line at the spaces (found on the netlists of round 34: ValueError, genera.py
    stopped unless --senza-confronto). The names are given as the FNX-IR writes them, `TOP.b1.cnt_reg[0].Q`; if two
    become the same, a register of the FNX-IR could be compared with another one of the chip: only the outputs are compared
    then (_una_corsa)."""

    CHECK = 50      # at every one of these readings all the lines are read again, and must give the same
    readings = 0

    def stato_grezzo(self):
        """At each cycle VPI gives every signal and memory word of the chip as text (16 MB on a chip with 6 cores): only the
        lines that changed since the reading before are read again (lab/rtl-fpga/uvm-bench-wrapper/genera_fast.py)."""
        lines = self.lib.vl_stato().decode().split('\n')
        if not self.readings:
            state = self._all(lines)
        else:
            if len(lines) != len(self.before):
                raise V.ErroreVerilator('state of the chip in Verilator: the number of signals changed during the run')
            state = tuple(dict(x) for x in self.state)
            self._read([(k, x) for k, (x, y) in enumerate(zip(lines, self.before)) if x != y], *state)
            if self.readings % self.CHECK == 0 and state != self._all(lines):
                raise V.ErroreVerilator('state of the chip in Verilator: the lines that changed do not give the whole state')
        self.readings += 1
        self.before, self.state = lines, state
        self.cifre = state[2]       # as in phase 1: the hexadecimal digits of each name
        return dict(state[0]), dict(state[1])

    def _all(self, lines):
        names = [n for _k, n, _m in self._rows(enumerate(lines))]
        if len(set(names)) != len(names):
            two = next(n for n in names if names.count(n) > 1)
            raise Differenza(f'copertura dei nomi: two registers of the chip have the name {two}')
        state = {}, {}, {}
        self._read(enumerate(lines), *state)
        return state

    @staticmethod
    def _rows(lines):
        for k, x in lines:
            m = LINE.fullmatch(x)
            if m:
                yield k, re.sub(r'\\(\S+) ', r'\1', m.group(1) or m.group(3)), m
            elif x:
                raise V.ErroreVerilator(f'state of the chip in Verilator: line not understood: {x[:200]}')

    def _read(self, lines, regs, mems, digits):
        for _k, n, m in self._rows(lines):
            if m.group(1):
                regs[n] = int(m.group(2), 16)
                digits[n] = {len(m.group(2))}
            else:
                words = [y.split(':') for y in m.group(6).split()]
                mems[n] = (int(m.group(4)), int(m.group(5)), {int(k): int(v, 16) for k, v in words})
                digits[n] = {len(v) for _k, v in words}


def _una_corsa(so0, so1, cartella, nome, top, f, ingr, usc, banco, cicli, rst=()):
    """una corsa con due Verilator nuovi (copie delle librerie: ogni copia caricata ha il suo stato)"""
    c0, c1 = os.path.join(cartella, f'v0-{nome}.so'), os.path.join(cartella, f'v1-{nome}.so')
    shutil.copy(so0, c0)
    shutil.copy(so1, c1)
    vl0 = ModelloVerilator(c0, top, ingr, usc, f.clock)
    vl1 = ModelloVerilator(c1, top, ingr, usc, f.clock, rand_reset=1)
    try:
        try:
            it = interprete.Interprete(f, 'generato')
            _prefisso((it, vl0, vl1), ingr, rst, banco.seme)
            r = confronta_fase1(it, vl0, vl1, f, top, banco, cicli)
            return ('tutto', r)
        except Differenza as e:
            if 'copertura dei nomi' not in str(e):
                raise
        vl0.chiudi()
        vl1.chiudi()
        shutil.copy(so0, c0 + '2')
        shutil.copy(so1, c1 + '2')
        vl0 = ModelloVerilator(c0 + '2', top, ingr, usc, f.clock)
        vl1 = ModelloVerilator(c1 + '2', top, ingr, usc, f.clock, rand_reset=1)
        banco.r = random.Random(banco.seme)
        it = interprete.Interprete(f, 'generato')
        _prefisso((it, vl0, vl1), ingr, rst, banco.seme)
        return ('uscite', _solo_uscite(it, vl0, vl1, f, banco, cicli))
    finally:
        vl0.chiudi()
        vl1.chiudi()


def _elenco(nomi, n=8):
    return 'nessuno' if not nomi else f'{len(nomi)} nomi: ' + ', '.join(nomi[:n]) + (', ...' if len(nomi) > n else '')


def confronta(file_v, top, f, cartella=None, cicli=8000, seme=7):
    """cartella None: i due Verilator si costruiscono in una cartella temporanea, cancellata alla fine. Corse: una con
    ogni bit a caso al 50%, e per ogni combinazione dei versi dei reset (vedi MAX_TUTTE) due (vedi BancoCasuale): con i
    reset rari in tutta la corsa e solo nel primo quarto."""
    if cicli < 1:
        raise ErroreConfronto(f'cicli del confronto: {cicli}, ne serve almeno 1')
    if cartella is None:
        with tempfile.TemporaryDirectory(prefix='fnx_confronto_') as d:
            return confronta(file_v, top, f, d, cicli, seme)
    ingr = [(n, w) for _i, n, w in f.ingressi]
    usc = [(n, f.larghezza(v)) for n, v in f.uscite]
    try:
        so0 = V.compila(list(file_v), top, os.path.join(cartella, 'v0'), ingr, usc, f.clock, x_assign='0')
        so1 = V.compila(list(file_v), top, os.path.join(cartella, 'v1'), ingr, usc, f.clock, x_assign='1',
                        x_initial='unique')
    except V.ErroreVerilator as e:
        t = str(e)      # from the first error (the end has only notes)
        raise ErroreConfronto(f'Verilator del confronto non si costruisce: {t[max(t.find("%Error"), 0):][:400]}')
    rst = ingressi_reset(ingr)
    corse = [('a caso', None, 0)]
    if rst:
        if len(rst) <= MAX_TUTTE:
            versi = list(itertools.product((1, 0), repeat=len(rst)))
        else:
            versi = [tuple([1] * len(rst)), tuple([0] * len(rst))]
            for x in (1, 0):
                for i in range(len(rst)):
                    versi.append(tuple(1 - x if j == i else x for j in range(len(rst))))
        for v in versi:
            nome = ('reset attivi alti' if all(v) else 'reset attivi bassi') if len(set(v)) == 1 and len(rst) == 1 \
                else 'reset attivi ' + ', '.join(f'{n} {"alto" if x else "basso"}' for n, x in zip(rst, v))
            corse.append((nome, dict(zip(rst, v)), cicli))
            corse.append((nome + ', reset rari solo nel primo quarto', dict(zip(rst, v)), cicli // 4))
    righe = []
    for j, (nome, attivo, fine) in enumerate(corse):
        banco = BancoCasuale(ingr, seme + j, attivo, fine)
        banco.seme = seme + j
        try:
            tipo, r = _una_corsa(so0, so1, cartella, str(j), top, f, ingr, usc, banco, cicli, set(rst))
        except Differenza as e:
            raise ErroreConfronto(f'il chip in Verilator e il suo FNX-IR danno valori diversi con ingressi a caso '
                                  f'(corsa "{nome}", seme {seme + j}): {e}')
        if tipo == 'tutto':
            tot = r['bit_ciclo_stretti'] + r['bit_ciclo_x']
            righe.append(f'{nome}: {r["cicli"]} cicli uguali, {r["registri_confrontati"]} registri e '
                         f'{r["memorie_confrontate"]} memorie a ogni fronte, bit-ciclo dello stato confrontati in modo '
                         f'stretto {100 * r["bit_ciclo_stretti"] // max(tot, 1)}%, mai stretti (X in Verilator): '
                         f'{_elenco(r["mai_stretti"])}')
        else:
            righe.append(f'{nome}: {cicli} cicli uguali SOLO SULLE USCITE (i nomi dei registri non si traducono, H5), '
                         f'bit-ciclo stretti {100 * r[0] // max(r[1], 1)}%')
    return (f'reset riconosciuti {rst or "nessuno"}' + (f' (prima di ogni corsa 6 cicli non confrontati con i reset a 0 '
            f'e poi a 1; per ogni verso una corsa con i reset rari in tutta la corsa e una con i reset rari solo fino '
            f'al ciclo {cicli // 4})' if rst else '') + '; ' + '; '.join(righe))
