"""La regola del 95 % (PIANO-sintesi-v4.md §4), con i numeri delle due corse.

Dalla corsa della v4, riga FNX|regola|finale:
  S        clock del peggior percorso che ha solo la v4
  oggi     peggiore fra i pezzi che ci sono uguali nel core di oggi
  scambio  peggiore fra gli altri che avrebbe anche la B (raccolta e consegna)
  host     peggiore fra il ponte o la porta dell'host e il resto. Non entra nei conti: è uguale in tutte le strade e si corregge con un
           registro. Ma questa v4 va al più così: il programma dice sempre il suo clock vero, il più basso dei quattro
Dalla corsa del core di oggi (P10), se c'è:
  P10      il clock del suo percorso peggiore, riga FNX|percorso|clk_main_a0. Di qualunque pezzo sia (porta dell'host, buffer degli
           XSEND, ...), i pezzi comuni vanno almeno così: è un minimo per O, mai un massimo.

C = min(oggi, scambio), il clock dei pezzi che ha anche la B. O = max(oggi, P10), il core di oggi: un minimo. Tutti al più 250 MHz.
  D4 alla lettera   = min(S, B) / B, con B = min(C, P10); se il percorso peggiore di P10 è nel buffer degli XSEND, o senza P10, B = C
  conto dei pezzi   = min(S, C) / C
  conto severo      = S / O
D4 (CONFRONTO-D4.md §5) è il primo. Gli altri due li ha aggiunti chi ha scritto questo programma: sono uguali o più severi, nell'ordine.
Tutti e tre almeno 95 %: v4. Tutti e tre sotto: SOTTO. Se no INCERTO: decide Mirco, sapendo che D4 alla lettera direbbe v4.
INCERTO anche se i tre passano ma i pezzi di oggi, dentro la v4, vanno meno del 95 % di P10: la v4 costruita andrebbe piano come loro, e S alto lo nasconde.
Il posto del percorso di P10 (righe FNX|percorso_da|clk_main_a0 e percorso_a) si dice sempre:
  comune   ALU, banco, stadi, memoria, rete, stato, emissione, errori
  xsend    il buffer degli XSEND: D4 lo esclude, perché la B lo rimpicciolisce
  host     il ponte o la porta dell'host: D4 non lo esclude, quindi conta in B; nel conto dei pezzi no, perché è uguale in tutte le strade
Valgono solo se la riga della v4 finisce con "collegato tutto": se no i ritardi dei fili sono stime. P10 si usa solo se la sua riga dei
tempi è FNX|tempi|post_route o FNX|tempi|post_route.VIOLATED: gli altri punti della corsa sono prima dei fili veri.

host può essere ? (la riga dei 20.000 arrivi, se i rapporti si sono fermati a metà).

Uso: python3 regola.py S oggi scambio host [P10 comune|xsend|host]        python3 regola.py --prova
"""
import itertools
import sys
from fractions import Fraction

TETTO, SOGLIA = 250, Fraction(95, 100)
POSTI = ('comune', 'xsend', 'host')


def conti(s, oggi, scambio, p10=None, posto=None):
    """(D4 alla lettera, conto dei pezzi, conto severo)"""
    assert (p10 is None) == (posto is None) and posto in (None, *POSTI)
    s, oggi, scambio, p = (min(Fraction(str(x)), TETTO) for x in (s, oggi, scambio, p10 or 0))
    c = min(oggi, scambio)
    b = min(c, p) if posto in ('comune', 'host') else c
    return min(s, b) / b, min(s, c) / c, s / max(oggi, p)


def esito(*n):
    passa = [x >= SOGLIA for x in conti(*n)]
    return 'V4' if all(passa) and not oggi_lento(*n) else 'INCERTO' if any(passa) else 'SOTTO'


def oggi_lento(s, oggi, scambio, p10=None, posto=None):
    return p10 is not None and min(Fraction(str(oggi)), TETTO) < SOGLIA * min(Fraction(str(p10)), TETTO)


P10_LENTO = ('un pezzo comune va più piano nel core di oggi da solo (P10) che dentro la v4. D4 alla lettera direbbe v4, ma quei pezzi hanno '
             'appena fatto di più, e la B potrebbe farlo anche lei. Proposta: come SOTTO, cioè si corregge una volta il pezzo peggiore solo v4')
P10_HOST = ('il core di oggi (P10) è fermo nella porta dell\'host. D4 alla lettera la conta e direbbe v4, ma è uguale in tutte le strade e si corregge con un '
            'registro: i pezzi comuni, dentro la v4, hanno fatto di più. Proposta: come SOTTO, cioè si corregge una volta il pezzo peggiore solo v4')
SCAMBIO_LENTO = 'raccolta o consegna vanno più piano del core di oggi e nascondono la differenza: si correggono quelle e si rifà la sintesi'
OGGI_LENTO = ('i pezzi del core di oggi vanno più piano dentro la v4 che da soli (P10): si guarda perché (riga FNX|da_a: fili lunghi, posto), '
              'prima di decidere')
SOTTO = ('si corregge una volta il pezzo peggiore solo v4, poi la strada B. Se il suo percorso va dalla consegna alle cassette, dal passo alla '
         'consegna, o fra raccolta e code, si corregge comunque: la B ne avrebbe uno simile. Se parte da una misura che l\'host scrive a motore fermo '
         '(elenco nel piano, §4), si dice a Mirco prima')


def consiglio(s, oggi, scambio, p10=None, posto=None):
    """[cosa fare]: l'esito INCERTO ha quattro cause. Se passano tutti, sono i pezzi di oggi. Se manca solo il conto severo si nomina chi, da solo, porta C sotto quello che gli serve."""
    e = esito(s, oggi, scambio, p10, posto)
    if e == 'V4':
        return ['si tiene il core v4']
    if e == 'SOTTO':
        return [SOTTO]
    c = conti(s, oggi, scambio, p10, posto)
    if min(c) >= SOGLIA:
        return [OGGI_LENTO]
    if c[1] < SOGLIA:
        return [P10_HOST if posto == 'host' else P10_LENTO]
    o = max(min(oggi, TETTO), min(p10 or 0, TETTO))
    return [t for v, t in ((scambio, SCAMBIO_LENTO), (oggi, OGGI_LENTO)) if v < o]


def risposta(s, oggi, scambio, host, *p10):
    """le righe da leggere"""
    n = (s, oggi, scambio, *p10)
    e, c = esito(*n), conti(*n)
    r = ['D4 alla lettera {:.2f} %, conto dei pezzi {:.2f} %, conto severo {:.2f} %'.format(*(100 * float(x) for x in c)), f'{e}: ' + '; e '.join(consiglio(*n))]
    if e == 'INCERTO':
        r.append('decide Mirco: con D4 alla lettera sarebbe v4')
    if e == 'V4' and (not p10 or p10[1] != 'comune'):
        r.append('il clock dei pezzi del core di oggi da soli non è misurato (P10 manca, o è fermo altrove): O è solo un minimo, e potrebbero fare di più')
    o = max(min(oggi, TETTO), min(p10[0], TETTO) if p10 else 0)
    if e == 'V4' and scambio < float(SOGLIA) * o:
        r.append('raccolta o consegna vanno più piano del core di oggi: la B le avrebbe uguali, ma si correggono comunque')
    q = {'solo v4': s, 'pezzi di oggi': oggi, 'raccolta e consegna': scambio, "porta dell'host": host}
    letta = host is not None
    if not letta:
        del q["porta dell'host"]
    vero = min(min(q.values()), TETTO)
    r.append(f'clock vero di questa v4: {"" if letta else "al più "}{vero:g} MHz' + ('' if vero == TETTO else ', per ' + ' e '.join(k for k, v in q.items() if v == vero)))
    if not letta:
        r.append("porta dell'host non letta: potrebbe essere lei la più lenta")
    elif host < min(s, oggi, scambio, TETTO):
        r.append("la porta dell'host è la più lenta e non entra nei conti: D4 non la nomina, è uguale in tutte le strade e si corregge con un registro. "
                 'Va corretta comunque prima di usare questo clock')
    return r


def prova():
    casi = {(240, 245, 250): 'V4', (260, 251, 270): 'V4', (200, 200, 200): 'V4', (237, 200, 200): 'V4', (250, 120, 130): 'V4',
            (200, 250, 250): 'SOTTO', (237.5, 250, 250): 'V4', (237.4, 250, 250): 'SOTTO', (165, 200, 200): 'SOTTO',
            (125, 240, 120): 'INCERTO',                         # l'esempio del piano: la raccolta lenta nasconde S
            (165, 200, 200, 170, 'host'): 'INCERTO',            # P10 ferma nella porta dell'host: solo D4 alla lettera la conta
            (160, 200, 200, 170, 'host'): 'SOTTO', (165, 200, 200, 170, 'xsend'): 'SOTTO',
            (130, 200, 200, 120, 'xsend'): 'SOTTO',             # P10 ferma nel buffer degli XSEND: D4 lo esclude
            (160, 170, 170, 150, 'comune'): 'INCERTO',          # P10 ferma in un pezzo comune: S è sopra P10 ma sotto i pezzi della v4
            (215, 240, 240, 200, 'comune'): 'INCERTO', (140, 170, 170, 150, 'comune'): 'SOTTO',
            (190, 195, 195, 240, 'comune'): 'INCERTO',          # P10 dice che i pezzi di oggi possono andare molto meglio
            (240, 195, 250, 240, 'comune'): 'INCERTO', (227, 195, 250, 240, 'comune'): 'INCERTO',     # la v4 costruita va a 195, S alto lo nasconde
            (240, 228, 250, 240, 'comune'): 'V4', (240, 195, 250): 'V4',
            (180, 200, 230, 180, 'host'): 'INCERTO', (160, 170, 170, 150, 'host'): 'INCERTO'}
    for n, e in casi.items():
        assert esito(*n) == e, (n, esito(*n), e)
    for (s, g, x, p), posto in itertools.product(itertools.product(range(100, 301, 20), repeat=4), POSTI):    # secondo modo, in interi
        n = (s, g, x, p, posto)
        s1, g1, x1, p1 = (min(v, 250) for v in (s, g, x, p))
        lettera = any(20 * s1 >= 19 * v for v in ((g1, x1, p1) if posto != 'xsend' else (g1, x1)))
        pezzi, severo = 20 * s1 >= 19 * min(g1, x1), 20 * s1 >= 19 * max(g1, p1)
        assert (lettera or not pezzi) and (pezzi or not severo)                            # nell'ordine, ognuno è più severo di quello prima
        lento = 20 * g1 < 19 * p1
        assert esito(*n) == {3: 'INCERTO' if lento else 'V4', 0: 'SOTTO'}.get(lettera + pezzi + severo, 'INCERTO')
        assert esito(*n) != 'V4' or esito(s, g, x) == 'V4'                                 # P10 non può far dire v4 se senza non lo si direbbe
        if esito(*n) == 'INCERTO':                                                         # il consiglio nomina solo chi va piano
            piano = [t for v, t in ((x1, SCAMBIO_LENTO), (g1, OGGI_LENTO)) if v < max(g1, p1)] if not severo and pezzi else [OGGI_LENTO] if severo else [{'comune': P10_LENTO, 'host': P10_HOST}[posto]]
            assert consiglio(*n) == piano != []
            assert pezzi or p1 < min(g1, x1)
    for n, t in {(125, 240, 120): [SCAMBIO_LENTO], (190, 195, 250, 240, 'comune'): [OGGI_LENTO], (240, 195, 200, 240, 'comune'): [OGGI_LENTO], (200, 200, 250, 250, 'xsend'): [OGGI_LENTO],
                 (190, 195, 195, 240, 'host'): [SCAMBIO_LENTO, OGGI_LENTO], (190, 240, 195, 240, 'comune'): [SCAMBIO_LENTO],
                 (160, 170, 170, 150, 'comune'): [P10_LENTO], (160, 170, 170, 150, 'host'): [P10_HOST]}.items():
        assert consiglio(*n) == t, (n, consiglio(*n))
    for n, dentro, fuori in [((154.6, 151.1, 143.5, 125.2), ['V4: ', '125.2 MHz, per porta dell', 'Va corretta comunque'], ['decide Mirco']),
                             ((240, 245, 200, 220), ['V4: ', '200 MHz, per raccolta e consegna', 'si correggono comunque'], ['Va corretta']),
                             ((239, 240, 121, 250, 240, 'comune'), ['121 MHz, per raccolta e consegna'], ['Va corretta']),
                             ((260, 256, 270, 255), ['V4: ', 'questa v4: 250 MHz'], ['Va corretta', 'si correggono comunque']),
                             ((200, 200, 200, None), ['V4: ', 'al più 200 MHz', 'non letta'], ['Va corretta']),
                             ((240, 245, 250, 250), ['V4: ', '240 MHz, per solo v4', 'non è misurato'], ['Va corretta']),
                             ((260, 251, 270, 255, 262, 'comune'), ['V4: ', 'questa v4: 250 MHz'], ['per ', 'Va corretta', 'non è misurato']),
                             ((240, 195, 250, 230, 240, 'comune'), ['INCERTO', 'decide Mirco', '195 MHz, per pezzi di oggi'], ['Va corretta']),
                             ((200, 200, 250, 200, 200, 'xsend'), ['V4: ', '200 MHz, per solo v4 e pezzi di oggi e porta', 'non è misurato'], ['Va corretta'])]:
        t = '\n'.join(risposta(*n))
        assert all(x in t for x in dentro) and not any(x in t for x in fuori), (n, t)
    print('regola.py: prove passate')


if __name__ == '__main__':
    if sys.argv[1:] == ['--prova']:
        prova()
    else:
        a = sys.argv[1:]
        assert len(a) == 4 or len(a) == 6 and a[5] in POSTI, __doc__
        n = [None if (i, x) == (3, '?') else float(x) for i, x in enumerate(a[:5])] + a[5:]
        assert all(x is None or 0 < x < 10000 for x in n[:5]), __doc__
        print('\n'.join(risposta(*n)))
