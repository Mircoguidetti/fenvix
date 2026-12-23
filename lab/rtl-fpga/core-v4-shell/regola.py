"""La regola del 95 % (PIANO-sintesi-v4.md §4), con i numeri delle due corse.

Dalla corsa della v4, riga FNX|regola|finale:
  S        clock del peggior percorso che ha solo la v4
  oggi     peggiore fra i pezzi che ci sono uguali nel core di oggi
  scambio  peggiore fra gli altri che avrebbe anche la B (raccolta e consegna)
Dalla corsa del core di oggi (P10), se c'è:
  P10      il clock del suo percorso peggiore, riga FNX|percorso|clk_main_a0. Di qualunque pezzo sia (porta dell'host, buffer degli
           XSEND, ...), i pezzi comuni vanno almeno così: è un minimo per O, mai un massimo.

C = min(oggi, scambio), il clock dei pezzi che ha anche la B. O = max(oggi, P10), il core di oggi: un minimo. Tutti al più 250 MHz.
  conto di D4   = min(S, C) / C      conto severo = S / O
Valgono solo se la riga finisce con "collegato tutto": se no i ritardi dei fili sono stime.

Uso: python3 regola.py S oggi scambio [P10]        python3 regola.py --prova
"""
import itertools
import sys
from fractions import Fraction

TETTO, SOGLIA = 250, Fraction(95, 100)


def conti(s, oggi, scambio, p10=0):
    s, oggi, scambio, p10 = (min(Fraction(str(x)), TETTO) for x in (s, oggi, scambio, p10))
    c = min(oggi, scambio)
    return min(s, c) / c, s / max(oggi, p10)


def esito(*n):
    d4, severo = (x >= SOGLIA for x in conti(*n))
    return 'V4' if d4 and severo else 'INCERTO' if d4 or severo else 'SOTTO'


SCAMBIO_LENTO = 'raccolta o consegna vanno più piano del core di oggi e nascondono la differenza: si correggono quelle e si rifà la sintesi'
OGGI_LENTO = ('i pezzi del core di oggi vanno più piano dentro la v4 che da soli (P10): si guarda perché (riga FNX|da_a: fili lunghi, posto), '
              'prima di decidere')


def consiglio(s, oggi, scambio, p10=0):
    """[cosa fare]: l'esito INCERTO ha due cause, anche insieme. Conta chi, da solo, porta C sotto quello che serve al conto severo."""
    e = esito(s, oggi, scambio, p10)
    if e == 'V4':
        return ['si tiene il core v4']
    if e == 'SOTTO':
        return ['si corregge una volta il pezzo peggiore solo v4, poi la strada B. Se il suo percorso va dalla consegna alle cassette o dal passo '
                'alla consegna si corregge comunque: la B ne avrebbe uno simile']
    o = max(min(oggi, TETTO), min(p10, TETTO))
    return [t for v, t in ((scambio, SCAMBIO_LENTO), (oggi, OGGI_LENTO)) if v < o]


def prova():
    casi = {(240, 245, 250): 'V4', (260, 251, 270): 'V4', (200, 200, 200): 'V4', (237, 200, 200): 'V4', (250, 120, 130): 'V4',
            (200, 250, 250): 'SOTTO', (237.5, 250, 250): 'V4', (237.4, 250, 250): 'SOTTO', (165, 200, 200): 'SOTTO',
            (125, 240, 120): 'INCERTO',                         # l'esempio del piano: la raccolta lenta nasconde S
            (165, 200, 200, 170): 'SOTTO',                      # P10 ferma nella porta dell'host: non rende il conto più facile
            (130, 200, 200, 120): 'SOTTO',                      # P10 ferma nel buffer degli XSEND: idem
            (190, 195, 195, 240): 'INCERTO',                    # P10 dice che i pezzi di oggi possono andare molto meglio
            (180, 200, 230, 180): 'SOTTO'}
    for n, e in casi.items():
        assert esito(*n) == e, (n, esito(*n), e)
    for s, g, x, p in itertools.product(range(100, 301, 20), repeat=4):                    # secondo modo, in interi, e due leggi
        s1, g1, x1, p1 = (min(v, 250) for v in (s, g, x, p))
        a, b = 20 * s1 >= 19 * min(g1, x1), 20 * s1 >= 19 * max(g1, p1)
        assert esito(s, g, x, p) == {2: 'V4', 1: 'INCERTO', 0: 'SOTTO'}[a + b]
        assert a or not b                                                                  # se passa il severo passa quello di D4
        assert esito(s, g, x, p) != 'V4' or esito(s, g, x) == 'V4'                         # P10 può solo rendere il conto più severo
        if esito(s, g, x, p) == 'INCERTO':                                                 # il consiglio nomina solo chi va piano
            assert consiglio(s, g, x, p) == [t for v, t in ((x1, SCAMBIO_LENTO), (g1, OGGI_LENTO)) if v < max(g1, p1)] != []
    for n, t in {(125, 240, 120): [SCAMBIO_LENTO], (190, 195, 250, 240): [OGGI_LENTO], (190, 195, 195, 240): [SCAMBIO_LENTO, OGGI_LENTO],
                 (200, 200, 250, 250): [OGGI_LENTO], (190, 240, 195, 240): [SCAMBIO_LENTO]}.items():
        assert consiglio(*n) == t, (n, consiglio(*n))
    print('regola.py: prove passate')


if __name__ == '__main__':
    if sys.argv[1:] == ['--prova']:
        prova()
    else:
        n = [float(x) for x in sys.argv[1:]]
        assert len(n) in (3, 4) and min(n) > 0, __doc__
        d4, severo = conti(*n)
        e = esito(*n)
        print(f'conto di D4 {100 * float(d4):.1f} %, conto severo {100 * float(severo):.1f} %')
        print(f'{e}: ' + '; e '.join(consiglio(*n)))
        if e == 'V4' and len(n) == 3:
            print('senza la corsa del core di oggi: O è quello che i suoi pezzi fanno dentro la v4, e potrebbero fare di più')
