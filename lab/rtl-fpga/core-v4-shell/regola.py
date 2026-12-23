"""La regola del 95 % (PIANO-sintesi-v4.md §4), con i numeri delle due corse.

  S  clock del peggior percorso che ha solo la v4       (riga FNX|regola|S=...)
  C  clock del peggior percorso che avrebbe anche la B  (riga FNX|regola|...|C=...)
  O  clock del core di oggi fuori dal buffer degli XSEND, dalla sua corsa (P10); se non si sa, 250

Uso: python3 regola.py S C [O]        python3 regola.py --prova
"""
import itertools
import sys
from fractions import Fraction

TETTO, SOGLIA = 250, Fraction(95, 100)


def conti(s, c, o=TETTO):
    """(conto di D4, conto severo): v4 / B, ogni clock al più 250 MHz."""
    s, c, o = (min(Fraction(str(x)), TETTO) for x in (s, c, o))
    return min(s, c) / min(c, o), s / o


def esito(s, c, o=TETTO):
    d4, severo = (x >= SOGLIA for x in conti(s, c, o))
    return 'V4' if d4 and severo else 'INCERTO' if d4 or severo else 'SOTTO'


TESTO = {'V4': 'si tiene il core v4', 'SOTTO': 'si corregge una volta il pezzo peggiore solo v4, poi la strada B',
         'INCERTO': 'un pezzo comune va piano e nasconde la differenza: si corregge quello e si rifà la sintesi'}


def prova():
    assert esito(240, 245) == 'V4' and esito(260, 251, 249) == 'V4'
    assert esito(125, 120, 240) == 'INCERTO' and [round(float(x), 2) for x in conti(125, 120, 240)] == [1, .52]   # l'esempio del piano
    assert esito(200, 250) == 'SOTTO' and esito(237.5, 250) == 'V4' and esito(237.4, 250) == 'SOTTO'
    assert esito(210, 230, 215) == 'V4'
    for s, c, o in itertools.product(range(100, 301, 10), repeat=3):                       # secondo modo, in interi
        s1, c1, o1 = min(s, 250), min(c, 250), min(o, 250)
        a, b = 100 * min(s1, c1) >= 95 * min(c1, o1), 100 * s1 >= 95 * o1
        assert esito(s, c, o) == {2: 'V4', 1: 'INCERTO', 0: 'SOTTO'}[a + b]
        assert s1 < c1 or s1 < o1 or esito(s, c, o) == 'V4'                                # la v4 non frena mai: non può perdere
    print('regola.py: prove passate')


if __name__ == '__main__':
    if sys.argv[1:] == ['--prova']:
        prova()
    else:
        n = [float(x) for x in sys.argv[1:]]
        assert len(n) in (2, 3) and min(n) > 0, __doc__
        d4, severo = conti(*n)
        e = esito(*n)
        print(f'conto di D4 {100 * float(d4):.1f} %, conto severo {100 * float(severo):.1f} %' + (' (core di oggi non misurato: 250)' if len(n) == 2 else ''))
        print(f'{e}: {TESTO[e]}')
