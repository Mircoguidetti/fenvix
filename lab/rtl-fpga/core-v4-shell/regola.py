"""La regola del 95 % (PIANO-sintesi-v4.md §4), con i numeri della corsa della v4: riga FNX|regola|finale.

  S        clock del peggior percorso che ha solo la v4
  oggi     peggiore fra i pezzi che ci sono uguali nel core di oggi
  scambio  peggiore fra gli altri che avrebbe anche la B (raccolta e consegna)
  host     peggiore fra il ponte o la porta dell'host e il resto. Non conta per la scelta: è uguale in tutte le strade

Il clock della B è C = min(oggi, scambio): i pezzi della v4 che la B avrebbe uguali. La corsa del core di oggi (P10) è finita a 112,9 MHz
(MISURATO su AWS, RIPORTATO dal coordinatore il 23/12), ma il suo percorso peggiore è il filo fra il ponte dell'host e i core, che ora ha dei
registri nella v4 e li avrebbe anche nella B: non è il clock della B. I suoi rapporti danno un percorso solo, quindi degli altri pezzi si sa
solo che vanno almeno a 112,9. Così la regola vale come è scritta in PIANO-v4.md e in CONFRONTO-D4.md §5. Ogni clock conta al più 250 MHz.

  regola          = min(S, C) / C                      è quella che decide: almeno 95 % v4, se no SOTTO
  conto severo    = S / oggi                           controlla che una raccolta lenta non nasconda una S lenta

SOTTO: una correzione sola, una seconda sintesi, poi la strada B (se il più lento di tutti è l'host: vedi HOST_SLOWEST). INCERTO: la regola dice v4, ma il conto severo no, oppure i pezzi di oggi
vanno meno del 95 % dei 112,9 MHz che hanno già fatto da soli. Lì decide Claude con gstack, con la proposta che il programma stampa.
Il secondo numero da guardare è il clock vero di questa v4 (il più basso dei quattro) contro 140 MHz: 3 volte Verilator con i numeri di oggi
(PIANO-v4.md, passo 5). Sotto non cambia la scelta fra v4 e B, ma il punto lento si corregge prima del resto del circuito.

Valgono solo se la riga finisce con "collegato tutto": se no i ritardi dei fili sono stime. host può essere ? (la riga dei 20.000 arrivi, se i
rapporti si sono fermati a metà).

Uso: python3 regola.py S oggi scambio host        python3 regola.py --prova
"""
import itertools
import os
import sys
from fractions import Fraction

TETTO, SOGLIA = 250, Fraction(95, 100)
P10 = 112.9                                                     # MHz, percorso peggiore del core di oggi: il filo dell'host
SERVONO = 140                                                   # MHz, PIANO-v4.md passo 5


def conti(s, oggi, scambio):
    """(regola, conto severo)"""
    s, oggi, scambio = (min(Fraction(str(x)), TETTO) for x in (s, oggi, scambio))
    c = min(oggi, scambio)
    return min(s, c) / c, s / oggi


def oggi_lento(oggi):
    return Fraction(str(oggi)) < SOGLIA * Fraction(str(P10))


def esito(s, oggi, scambio):
    regola, severo = conti(s, oggi, scambio)
    return 'SOTTO' if regola < SOGLIA else 'V4' if severo >= SOGLIA and not oggi_lento(oggi) else 'INCERTO'


V4 = 'si tiene il core v4'
SOTTO = ('si corregge una volta il pezzo peggiore solo v4 (1-2 giorni), seconda sintesi, poi la strada B. Se il suo percorso va dalla consegna alle '
         'cassette, dal passo alla consegna, fra raccolta e code, o dallo stato o dal passo alle copie di ogni core (k_...), si corregge comunque: la B ne avrebbe uno simile. Se parte da una misura che '
         'l\'host scrive a motore fermo (elenco nel piano, §4), prima si guarda se è un percorso vero')
SCAMBIO_LENTO = ('raccolta o consegna vanno più piano dei pezzi di oggi e nascondono una S lenta. Proposta: si tiene la v4, si corregge prima quel pezzo, che '
                 'servirebbe anche alla B, insieme al peggiore solo v4, e si rifà il conto con la sintesi dopo')
OGGI_LENTO = ('i pezzi di oggi vanno più piano dentro la v4 che da soli. Proposta: si guarda perché (riga FNX|da_a: fili lunghi, posto) e si corregge '
              'quello prima di decidere')


# The same sentence, word for word, in every document that states the rule: `documents_agree` checks it
HOST_SLOWEST = ("Se il pezzo più lento di tutti è la porta dell'host, gli altri numeri possono essere più bassi del vero, perché Vivado lavora prima sul percorso "
                'peggiore: si corregge anche lei e il conto si rifà con la sintesi dopo. Se dopo la seconda sintesi è ancora la più lenta, il caso è incerto: non si passa '
                'alla B in automatico, decide Claude con gstack, e una terza sintesi la lancia solo Mirco, dentro le 5.')
DOCUMENTS = ('PIANO-v4.md', 'core-v4/CONFRONTO-D4.md', 'core-v4/PIANO-sintesi-v4.md')


def consiglio(s, oggi, scambio):
    """[cosa fare]"""
    e = esito(s, oggi, scambio)
    if e != 'INCERTO':
        return [{'V4': V4, 'SOTTO': SOTTO}[e]]
    return [SCAMBIO_LENTO] * (conti(s, oggi, scambio)[1] < SOGLIA) + [OGGI_LENTO] * oggi_lento(oggi)


def risposta(s, oggi, scambio, host):
    """le righe da leggere"""
    n = (s, oggi, scambio)
    e = esito(*n)
    r = ['regola del 95 %: {:.2f} %, conto severo {:.2f} %'.format(*(100 * float(x) for x in conti(*n))), f'{e}: ' + '; e '.join(consiglio(*n))]
    if e == 'INCERTO':
        r.append('decide Claude con gstack: la regola da sola direbbe v4')
    if e == 'V4' and scambio < float(SOGLIA) * min(oggi, TETTO):
        r.append('raccolta o consegna vanno più piano del core di oggi: la B le avrebbe uguali, ma si correggono comunque')
    if e != 'SOTTO' and min(s, TETTO) < float(SOGLIA) * min(max(oggi, scambio), TETTO):
        r.append('la S è sotto il 95 % del pezzo più veloce fra gli altri: può essere stata tirata poco, si guarda anche lei')
    q = {'solo v4': s, 'pezzi di oggi': oggi, 'raccolta e consegna': scambio, "porta dell'host": host}
    letta = host is not None
    if not letta:
        del q["porta dell'host"]
    vero = min(min(q.values()), TETTO)
    chi = '' if vero == TETTO else ', per ' + ' e '.join(k for k, v in q.items() if v == vero)
    r.append(f'clock vero di questa v4: {"" if letta else "al più "}{vero:g} MHz{chi}')
    if not letta:
        r.append("porta dell'host non letta: potrebbe essere lei la più lenta")
    if letta and host < min(s, oggi, scambio, TETTO):
        r.append(HOST_SLOWEST)
    if e == 'SOTTO' and oggi_lento(oggi):
        r.append('anche i pezzi di oggi vanno più piano dentro la v4 che da soli: si guarda perché, prima di correggere')
    if vero < SERVONO:
        r.append(f'sotto i {SERVONO} MHz che servono per 3 volte Verilator con i numeri di oggi: il punto lento si corregge prima del resto del circuito '
                 '(0 €). Prima si rifà quel conto con il compilatore di adesso. Questo numero, da solo, non è un motivo per passare alla B')
    elif letta:
        r.append(f'almeno {SERVONO} MHz: bastano per 3 volte Verilator con i numeri di oggi')
    return r


def documents_agree():
    base = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'docs', 'rtl-fpga')
    for name in DOCUMENTS:
        with open(os.path.join(base, name), encoding='utf-8') as f:
            assert HOST_SLOWEST in ' '.join(f.read().split()), f'{name} does not state the host rule as regola.py does'


def prova():
    casi = {(240, 245, 250): 'V4', (260, 251, 270): 'V4', (200, 200, 200): 'V4', (237, 200, 200): 'V4', (250, 120, 130): 'V4',
            (200, 250, 250): 'SOTTO', (237.5, 250, 250): 'V4', (237.4, 250, 250): 'SOTTO', (165, 200, 200): 'SOTTO',
            (107.3, 113, 113): 'SOTTO',                         # il caso che la regola presa alla lettera avrebbe chiamato v4: 107,3 contro i 112,9 di P10
            (108, 120, 120): 'SOTTO', (150, 200, 200): 'SOTTO',
            (125, 240, 120): 'INCERTO',                         # la raccolta lenta nasconde S
            (200, 107, 200): 'INCERTO', (200, 107.3, 200): 'V4', (105, 107, 100): 'INCERTO', (105, 110, 110): 'V4'}
    for n, e in casi.items():
        assert esito(*n) == e, (n, esito(*n), e)
    for s, g, x in itertools.product(range(90, 301, 5), repeat=3):  # secondo modo, in interi (decimi di MHz per i 112,9)
        s1, g1, x1 = (min(v, 250) for v in (s, g, x))
        regola, severo, lento = 20 * s1 >= 19 * min(g1, x1), 20 * s1 >= 19 * g1, 200 * g1 < 19 * 1129
        assert esito(s, g, x) == ('SOTTO' if not regola else 'V4' if severo and not lento else 'INCERTO'), (s, g, x)
        assert regola or not severo                             # il conto severo non passa mai da solo
        piano = [t for t, vale in ((SCAMBIO_LENTO, regola and not severo), (OGGI_LENTO, regola and lento)) if vale]
        assert consiglio(s, g, x) == ([V4] if regola and severo and not lento else piano or [SOTTO]), (s, g, x, consiglio(s, g, x))
        assert severo or not regola or x1 < g1                  # se manca solo il conto severo, è perché raccolta o consegna vanno più piano
    for n in itertools.product(range(90, 291, 20), repeat=4):       # the host warning: exactly when the host is the slowest, whatever the verdict
        assert (HOST_SLOWEST in risposta(*n)) == (n[3] < 250 and n[3] < min(n[:3])), n
    for n, dentro, fuori in [((154.6, 151.1, 143.5, 125.2), ['V4: ', "125.2 MHz, per porta dell'host", 'sotto i 140', HOST_SLOWEST], ['la regola da sola', 'almeno 140']),
                             ((240, 245, 200, 220), ['V4: ', '200 MHz, per raccolta e consegna', 'si correggono comunque', 'almeno 140'], ['sotto i 140', 'tirata poco']),
                             ((260, 256, 270, 255), ['V4: ', 'questa v4: 250 MHz', 'almeno 140'], [', per ', 'si correggono comunque']),
                             ((145, 145, 240, 250), ['V4: ', 'tirata poco', 'almeno 140'], ['la regola da sola']),
                             ((105, 105, 240, 250), ['INCERTO: ', 'tirata poco'], ['almeno 140']), ((130, 200, 200, 250), ['SOTTO: '], ['tirata poco']),
                             ((120, 130, 130, 90), ['SOTTO: ', HOST_SLOWEST, '90 MHz'], ['anche i pezzi di oggi']),
                             ((120, 130, 130, 119), ['SOTTO: ', HOST_SLOWEST], []), ((120, 130, 130, 120), ['SOTTO: '], [HOST_SLOWEST]), ((100, 106, 200, 200), ['SOTTO: ', 'anche i pezzi di oggi'], ['la regola da sola']),
                             ((200, 200, 200, None), ['V4: ', 'al più 200 MHz', 'non letta'], ['almeno 140', 'sotto i 140']),
                             ((130, 200, 200, None), ['SOTTO: ', 'al più 130 MHz', 'sotto i 140'], ['almeno 140']),
                             ((125, 240, 120, 250), ['INCERTO: ', SCAMBIO_LENTO, 'la regola da sola', '120 MHz'], ['Mirco']),
                             ((139.9, 140, 140, 140), ['V4: ', 'sotto i 140'], ['almeno 140']), ((140, 140, 140, 140), ['V4: ', 'almeno 140'], ['sotto i'])]:
        t = '\n'.join(risposta(*n))
        assert all(y in t for y in dentro) and not any(y in t for y in fuori), (n, t)
    documents_agree()
    print('regola.py: prove passate')


if __name__ == '__main__':
    if sys.argv[1:] == ['--prova']:
        prova()
    else:
        a = sys.argv[1:]
        assert len(a) == 4, __doc__
        n = [None if (i, x) == (3, '?') else float(x) for i, x in enumerate(a)]
        assert all(x is None or 0 < x < 10000 for x in n), __doc__
        print('\n'.join(risposta(*n)))
