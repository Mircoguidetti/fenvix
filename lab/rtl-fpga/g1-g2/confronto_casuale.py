"""G1: prima di scrivere il guscio, il chip in Verilator contro il suo FNX-IR nell'interprete della fase 1, con ingressi
a caso, ciclo per ciclo (revisori del giro 10). Il convertitore della fase 1 accetta alcune cose che traduce in modo
diverso da Verilator senza dirlo (indici con segno o già tagliati da Verilator, l'attributo `(* full_case *)`, e altre
trovate un giro dopo l'altro): nella fase 1 le prendeva questo confronto, dietro il guscio non c'era. Qui si usa lo
stesso confronto della fase 1 (`fase1/banco/confronto.py`, due Verilator con x-assign 0 e 1, uscite, registri e memorie
dopo ogni fronte), così com'è, da fuori; cambia solo il banco: ingressi a caso su tutte le porte.

confronta(file_v, top, f, cartella=None, cicli=2000, seme=7) -> testo per il resoconto; ErroreConfronto alla prima differenza o se
il confronto non si può fare (il guscio allora non si scrive: `--senza-confronto` per farlo lo stesso, scritto nel
resoconto e nel modulo).
"""
import os
import random
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.join(QUI, '..', 'fase1')
sys.path[:0] = [os.path.join(FASE1, 'fnxir'), os.path.join(FASE1, 'banco')]
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Differenza, confronta as confronta_fase1  # noqa: E402


class ErroreConfronto(Exception):
    pass


def _reset(nome):
    """None se non è un reset; altrimenti il valore attivo (1, o 0 per i nomi che finiscono in n / _n / _b)"""
    b = nome.lower()
    if 'rst' not in b and 'reset' not in b:
        return None
    return 0 if b.endswith(('n', '_n', '_b')) and not b.endswith('reset') else 1


class BancoCasuale:
    """Ingressi a caso su tutte le porte (seme fisso). Un ingresso che si chiama come un reset è attivo nei primi 3 cicli
    e poi nel 2% dei cicli, così il chip esce dal reset (come BancoGenerico di fase1/test/test_memorie.py)."""

    def __init__(self, ingressi, seme):
        self.ingr = ingressi
        self.r = random.Random(seme)
        self.finito = False

    def ingressi(self, k):
        d = {}
        for n, w in self.ingr:
            a = _reset(n)
            if a is None:
                d[n] = self.r.getrandbits(w)
            else:
                attivo = k < 3 or self.r.random() < 0.02
                d[n] = (a if attivo else 1 - a) if w == 1 else (self.r.getrandbits(w) if not attivo else 0)
        return d

    def osserva(self, k, o):
        pass

    def usate(self, k, o):
        return {}


def confronta(file_v, top, f, cartella=None, cicli=2000, seme=7):
    """cartella None: i due Verilator si costruiscono in una cartella temporanea, cancellata alla fine."""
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
        raise ErroreConfronto(f'Verilator del confronto non si costruisce: {str(e)[-400:]}')
    vl0 = V.ModelloVerilator(so0, top, ingr, usc, f.clock)
    vl1 = V.ModelloVerilator(so1, top, ingr, usc, f.clock, rand_reset=1)
    try:
        r = confronta_fase1(interprete.Interprete(f, 'generato'), vl0, vl1, f, top, BancoCasuale(ingr, seme), cicli)
    except Differenza as e:
        raise ErroreConfronto(f'il chip in Verilator e il suo FNX-IR danno valori diversi con ingressi a caso (seme '
                              f'{seme}): {e}')
    finally:
        vl0.chiudi()
        vl1.chiudi()
    return (f'{r["cicli"]} cicli uguali con ingressi a caso (seme {seme}), {r["registri_confrontati"]} registri e '
            f'{r["memorie_confrontate"]} memorie confrontati a ogni fronte')
