"""La regola del 95 % (PIANO-sintesi-v4.md §4), con i numeri della corsa della v4: riga FNX|regola|finale.

  S        clock del peggior percorso che ha solo la v4
  oggi     peggiore fra i pezzi che ci sono uguali nel core di oggi
  scambio  peggiore fra gli altri che avrebbe anche la B (raccolta e consegna)
  host     peggiore fra il ponte o la porta dell'host e il resto. Non entra nel conto: è uguale in tutte le strade. Se è il più lento di tutti
           cambia il passo dopo (tabella STEPS)

Il clock della B è C = min(oggi, scambio): i pezzi della v4 che la B avrebbe uguali. La corsa del core di oggi (P10) è finita a 112,9 MHz
(MISURATO su AWS, RIPORTATO dal coordinatore il 23/12), ma il suo percorso peggiore è il filo fra il ponte dell'host e i core, che ora ha dei
registri nella v4 e li avrebbe anche nella B: non è il clock della B. I suoi rapporti danno un percorso solo, quindi degli altri pezzi si sa
solo che vanno almeno a 112,9. Così la regola vale come è scritta in PIANO-v4.md e in CONFRONTO-D4.md §5. Ogni clock conta al più 250 MHz.

  regola          = min(S, C) / C                      è quella che decide: almeno 95 % v4, se no SOTTO
  conto severo    = S / oggi                           controlla che una raccolta lenta non nasconda una S lenta

SOTTO: una correzione sola, una seconda sintesi, poi la strada B. INCERTO: la regola dice v4, ma il conto severo no, oppure i pezzi di oggi
vanno meno del 95 % dei 112,9 MHz che hanno già fatto da soli. Lì decide Claude con gstack, con la proposta che il programma stampa.
Cosa si fa in ogni caso, anche alla seconda e alla terza sintesi, è in STEPS: la stessa tabella è nel piano, e --prova controlla che sia uguale.
Il secondo numero da guardare è il clock vero di questa v4 (il più basso dei quattro) contro 140 MHz: 3 volte Verilator con i numeri di oggi
(PIANO-v4.md, passo 5). Sotto non cambia la scelta fra v4 e B, ma il punto lento si corregge prima del resto del circuito.

Valgono solo se la riga finisce con "collegato tutto": se no i ritardi dei fili sono stime. host può essere ?: la sua
porta non è fra i 20.000 arrivi peggiori, quindi non è lei la più lenta. La tabella STEPS vale solo per questa prova a 64 core: per la sintesi di
lr10 vale CONFRONTO-D4.md §5 punto 4.

Uso: python3 regola.py --corsa FILE [rifatte]        FILE: quello che stampa raccogli.sh, anche incollato
     python3 regola.py S oggi scambio host [rifatte]        python3 regola.py non-riesce [rifatte]        python3 regola.py senza-numeri
     python3 regola.py --prova        python3 regola.py --tabella
     rifatte: sintesi fatte dopo la prima andata male (SOTTO o NON RIESCE), contando questa ma non quelle SENZA NUMERI: 0 finché nessuna prima di questa è andata male,
     poi 1, poi sempre 2
"""
import itertools
import os
import re
import subprocess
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


V4, SOTTO, INCERTO, FAILED, NO_NUMBERS = 'V4', 'SOTTO', 'INCERTO', 'NON RIESCE', 'SENZA NUMERI'
OTHER = 'un caso che qui non c\'è'                              # closes the table: nothing is ever paid or dropped by default
# What to do next, for the 64-core trial only. Key: (verdict, is the host port the slowest of all, how many syntheses were done after the first bad one, SOTTO or
# FAILED, this one included).
# None = whatever the value. The plan has the same table, printed by --tabella: `documents_agree` checks it.
STEPS = {
    (V4, False, None): 'si tiene il core v4',
    (V4, True, None): "si tiene il core v4 e si corregge la porta dell'host. Nessuna sintesi in più: la porta si riguarda nella prossima già in programma",
    (INCERTO, False, None): 'non si passa alla B: decide Claude con gstack, con la proposta del programma',
    (INCERTO, True, None): "non si passa alla B: decide Claude con gstack, con la proposta del programma, e si corregge anche la porta dell'host",
    (SOTTO, False, 0): 'si corregge il pezzo peggiore solo v4 (1-2 giorni) e si rifà la sintesi',
    (SOTTO, True, 0): "si correggono il pezzo peggiore solo v4 e la porta dell'host (1-2 giorni) e si rifà la sintesi",
    (SOTTO, False, 1): 'strada B',
    (SOTTO, True, 1): "si corregge la porta dell'host e si chiede a Mirco un'altra sintesi, dentro le 5; se dice no, strada B",
    (SOTTO, None, 2): 'strada B',
    (FAILED, None, 0): 'si corregge il punto che l\'ha fermata (1-2 giorni) e si rifà la sintesi',
    (FAILED, None, 1): 'strada B',
    (FAILED, None, 2): 'strada B',
    (NO_NUMBERS, None, None): 'si corregge quello che è andato storto e si rilancia, con un sì di Mirco. Non conta come tentativo',
    (OTHER, None, None): 'non si paga niente e non si cambia strada: decide Claude con gstack, e una sintesi in più la lancia solo Mirco',
}
# How a run ends is read by `read_run`, not by a person. The same words in the plan and in LEGGIMI.md
ORDER = ('Come è finita la corsa lo legge `python3 regola.py --corsa FILE [rifatte]` dalle righe FNX, in quest\'ordine: (1) build fermata dal tempo massimo: NON RIESCE; (2) una riga '
         'della regola con i numeri e "post_route: collegato tutto" (la finale, se manca quella dei 20.000 arrivi): V4, SOTTO o INCERTO; (3) Vivado dà un errore di posto (DRC UTLZ), '
         'piazzamento o instradamento, o il circuito instradato non è collegato tutto: NON RIESCE; (4) tutto il resto: SENZA NUMERI. Una corsa SENZA NUMERI non si conta fra le sintesi rifatte, ma '
         'conta nelle 5 e nei soldi.')
# The exception to "one attempt, then B": the same words in the other two documents
EXCEPTION = ("Una sola eccezione: se dopo la correzione la v4 è ancora sotto, ma il pezzo più lento di tutti è la porta dell'host, si corregge lei e si chiede a Mirco un'altra "
             'sintesi, dentro le 5; se è sotto anche lì, B. Il tentativo si conta dalla prima sintesi andata male, cioè sotto il 95 % o non riuscita (tabella in `PIANO-sintesi-v4.md` §4).')
SOTTO_NOTE = ('se il percorso peggiore solo v4 va dalla consegna alle cassette, dal passo alla consegna, fra raccolta e code, o dallo stato o dal passo alle copie di ogni '
              'core (k_...), si corregge comunque: la B ne avrebbe uno simile. Se parte da una misura che l\'host scrive a motore fermo (elenco nel piano, §4), prima si '
              'guarda se è un percorso vero')
HOST_NOTE = "il più lento di tutti è la porta dell'host: Vivado lavora prima su quello, quindi gli altri numeri possono essere più bassi del vero"
SCAMBIO_LENTO = ('raccolta o consegna vanno più piano dei pezzi di oggi e nascondono una S lenta. Proposta: si tiene la v4, si corregge prima quel pezzo, che '
                 'servirebbe anche alla B, insieme al peggiore solo v4, e si rifà il conto con la sintesi dopo')
OGGI_LENTO = ('i pezzi di oggi vanno più piano dentro la v4 che da soli. Proposta: si guarda perché (riga FNX|da_a: fili lunghi, posto) e si corregge '
              'quello prima di decidere')


def proposals(s, oggi, scambio):
    """what to do in an INCERTO case"""
    return [SCAMBIO_LENTO] * (conti(s, oggi, scambio)[1] < SOGLIA) + [OGGI_LENTO] * oggi_lento(oggi)


def next_step(verdict, host_slowest, repeats):
    found = [text for (v, h, c), text in STEPS.items() if v == verdict and h in (None, host_slowest) and c in (None, repeats)]
    assert len(found) == 1, (verdict, host_slowest, repeats, found)
    return found[0]


def table():
    yes_no = {None: 'sì o no', True: 'sì', False: 'no'}
    counts = {None: 'qualsiasi', 0: '0', 1: '1', 2: '2 o più'}
    head = ["| Risposta | Il più lento di tutti è la porta dell'host? | Sintesi fatte dopo la prima andata male, contando questa (SENZA NUMERI non si conta) | Cosa si fa |", '| --- | --- | --- | --- |']
    return '\n'.join(head + [f'| {v} | {yes_no[h]} | {counts[c]} | {text} |' for (v, h, c), text in STEPS.items()])


def count_used(repeats):
    return f'conto usato: {repeats} sintesi rifatte dopo la prima andata male, questa compresa (si cambia con il numero in fondo al comando)'


def risposta(s, oggi, scambio, host, repeats=0):
    """le righe da leggere"""
    n = (s, oggi, scambio)
    e = esito(*n)
    host_slowest = host is not None and host < min(*n, TETTO)
    r = ['regola del 95 %: {:.2f} %, conto severo {:.2f} %'.format(*(100 * float(x) for x in conti(*n))), f'{e}: {next_step(e, host_slowest, repeats)}', count_used(repeats)]
    if host_slowest:
        r.append(HOST_NOTE)
    if e == INCERTO:
        r += ['proposta: ' + x for x in proposals(*n)]
    if e == SOTTO:
        r.append(SOTTO_NOTE)
    if e == 'V4' and scambio < float(SOGLIA) * min(oggi, TETTO):
        r.append('raccolta o consegna vanno più piano del core di oggi: la B le avrebbe uguali, ma si correggono comunque')
    if e != 'SOTTO' and min(s, TETTO) < float(SOGLIA) * min(max(oggi, scambio), TETTO):
        r.append('la S è sotto il 95 % del pezzo più veloce fra gli altri: può essere stata tirata poco, si guarda anche lei')
    q = {'solo v4': s, 'pezzi di oggi': oggi, 'raccolta e consegna': scambio, "porta dell'host": host}
    letta = host is not None
    if not letta:
        del q["porta dell'host"]                                # not among the 20.000 worst arrivals (rapporti.tcl), so not the slowest
    vero = min(min(q.values()), TETTO)
    chi = '' if vero == TETTO else ', per ' + ' e '.join(k for k, v in q.items() if v == vero)
    r.append(f'clock vero di questa v4: {vero:g} MHz{chi}')
    if not letta:
        r.append("porta dell'host fuori dai 20.000 arrivi peggiori: non è lei la più lenta")
    if e == 'SOTTO' and oggi_lento(oggi):
        r.append('anche i pezzi di oggi vanno più piano dentro la v4 che da soli: si guarda perché, prima di correggere')
    if vero < SERVONO:
        r.append(f'sotto i {SERVONO} MHz che servono per 3 volte Verilator con i numeri di oggi: il punto lento si corregge prima del resto del circuito '
                 '(0 €). Prima si rifà quel conto con il compilatore di adesso. Questo numero, da solo, non è un motivo per passare alla B')
    else:
        r.append(f'almeno {SERVONO} MHz: bastano per 3 volte Verilator con i numeri di oggi')
    return r


def read_run(text):
    """(verdict or None if the numbers decide, [S, oggi, scambio, host] or None, why)"""
    lines = [m[0].strip().split('|') for m in re.finditer(r'FNX\|.*', text)]
    of = lambda *start: [x for x in lines if x[1:1 + len(start)] == list(start)]
    if of('build', 'tempo_scaduto'):
        return FAILED, None, 'la build si è fermata al tempo massimo'
    for which in ('finale', 'dai 20.000 arrivi peggiori'):
        for x in of('regola', which):
            v = dict(y.split('=', 1) for y in x[3:] if '=' in y)
            if {'S', 'oggi', 'scambio', 'host'} <= set(v) and re.fullmatch(r'post_route(\.VIOLATED)?: collegato tutto', x[-1]):
                return None, [v[k] for k in ('S', 'oggi', 'scambio', 'host')], f'riga {which}, {x[-1]}, errori={v.get("errori", "?")}'
    if any(re.match(r'ERROR: \[(Place|Route|DRC UTLZ-)', '|'.join(x[2:])) for x in of('build_errore')):
        return FAILED, None, 'Vivado dà un errore di posto, di piazzamento o di instradamento'
    if any(len(x) > 4 and x[2].startswith('post_route') and (x[3] == 'collegato tutto=0' or x[4] == 'con errori=1') for x in of('instradamento')):
        return FAILED, None, 'il circuito instradato non è collegato tutto'
    return NO_NUMBERS, None, 'nessuna riga della regola con numeri validi' + ' (manca FNX|FINE: prima si rilancia raccogli.sh)' * (not of('FINE'))


def from_run(text, repeats):
    verdict, numbers, why = read_run(text)
    head = f'letto dalla corsa: {why}'
    return head + '\n' + main([*(numbers or [{FAILED: 'non-riesce', NO_NUMBERS: 'senza-numeri'}[verdict]]), *[repeats] * (verdict != NO_NUMBERS)])


def check_runs():
    numbers = 'S=130.0|oggi=200.0|scambio=210.0|host={}|conto_pezzi=65.00%|conto_severo=65.00%|errori=0|{}'.format
    final, worst = 'FNX|regola|finale|', 'FNX|regola|dai 20.000 arrivi peggiori|'
    good, end = numbers('190.0', 'post_route: collegato tutto'), '\nFNX|FINE|600min|build=codice_0|righe=90|errori=0'
    place = 'FNX|build|codice_1|300min|dcp: post_synth post_opt\nFNX|build_errore|ERROR: [Place 30-487] The packing of instances into the device could not be obeyed'
    runs = {'SOTTO: si corregge': [final + good, 'altro testo\n  ' + final + good.replace('post_route:', 'post_route.VIOLATED:'), worst + numbers('?', 'post_route: collegato tutto'),
                                   final + 'manca la classe scambio: il conto non si può fare|errori=0|post_route: collegato tutto\n' + worst + good],
            'NON RIESCE: si corregge': ['FNX|build|tempo_scaduto|1000min|dcp: post_place\n' + final + good, place, place.replace('[Place 30-487]', '[DRC UTLZ-1]'), place + '\nFNX|tempi|nessun DCP dopo il collegamento si apre',
                                        'FNX|instradamento|post_route|collegato tutto=1|con errori=1\n' + final + numbers('190.0', 'post_route: NON COLLEGATO TUTTO, numeri solo indicativi')],
            'SENZA NUMERI: ': ['', 'FNX|build|codice_1|20min|dcp: nessuno\nFNX|build_errore|ERROR: [Synth 8-439] module not found', 'FNX|ERRORE|kit|niente build',
                               'FNX|rapporti_non_aperto|post_route|x\nFNX|instradamento|post_phys_opt|collegato tutto=0|con errori=0\n' + final + numbers('190.0', 'post_phys_opt: NON COLLEGATO TUTTO, numeri solo indicativi'),
                               final + numbers('190.0', 'post_route: INSTRADAMENTO NON LETTO, guardare le righe FNX|instradamento'), final + 'manca la classe scambio: il conto non si può fare|errori=0|post_route: collegato tutto']}
    for wanted, texts in runs.items():
        for text in texts:
            out = from_run(text + end, '0').splitlines()
            assert any(x.startswith(wanted) for x in out[1:]) and 'raccogli' not in out[0], (text, out)
            assert text in ('',) or wanted[:4] == 'SENZ' or 'strada B' in from_run(text, '1'), text
    assert 'raccogli.sh' in from_run('', '0') and from_run(final + good, '1').endswith('\n'.join(risposta(130, 200, 210, 190, 1)))


def documents_agree():
    base = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'docs', 'rtl-fpga')
    for name, text in (('core-v4/PIANO-sintesi-v4.md', f'\n\n{table()}\n\n{ORDER}\n'), ('../../lab/rtl-fpga/core-v4-shell/LEGGIMI.md', ORDER), ('core-v4/CONFRONTO-D4.md', EXCEPTION), ('PIANO-v4.md', EXCEPTION)):   # nothing after the last row
        with open(os.path.join(base, name), encoding='utf-8') as f:
            assert text in f.read(), f'{name} does not state the rule as regola.py does'


def check_steps():
    """What each step does, written here a second time by hand, and the order of the rows a person reads."""
    marks = dict(keep='si tiene il core v4', stay='non si passa alla B: decide Claude con gstack', part='corregg', v4_part='il pezzo peggiore solo v4',
                 host="la porta dell'host", stop='il punto che l\'ha fermata', again='si rifà la sintesi', relaunch='si rilancia, con un sì di Mirco', free='Non conta come tentativo',
                 hold='non si paga niente e non si cambia strada: decide Claude con gstack', ask="si chiede a Mirco un'altra sintesi, dentro le 5", b='strada B')
    expected = {V4: ['keep', 'keep part host'] * 3, INCERTO: ['stay', 'stay part host'] * 3,
                SOTTO: ['part v4_part again', 'part v4_part host again', 'b', 'part host ask b', 'b', 'b'], FAILED: ['part stop again'] * 2 + ['b'] * 4, NO_NUMBERS: ['part relaunch free'] * 6, OTHER: ['hold'] * 6}
    for v, steps in expected.items():
        for wanted, (c, h) in zip(steps, itertools.product(range(3), (False, True)), strict=True):
            step = next_step(v, h, c)
            assert {k for k, x in marks.items() if x in step} == set(wanted.split()), (v, h, c, step)
            assert not ('ask' in wanted) or step.endswith('se dice no, strada B'), step
            assert ' passa alla strada B' not in step and ('più' in step) == (v == OTHER or v == V4 and h), step
            assert v != V4 or not h or 'Nessuna sintesi in più' in step, step
    for row in ("| SOTTO | sì | 1 | si corregge la porta dell'host e si chiede", '| SOTTO | no | 1 | strada B |', '| SOTTO | no | 0 | si corregge il', '| NON RIESCE | sì o no | 0 | si corregge',
                '| SOTTO | sì o no | 2 o più | strada B |'):
        assert row in table(), row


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
        assert not regola or proposals(s, g, x) == piano, (s, g, x, proposals(s, g, x))
        assert bool(piano) == (esito(s, g, x) == INCERTO), (s, g, x)
        assert severo or not regola or x1 < g1                  # se manca solo il conto severo, è perché raccolta o consegna vanno più piano
    check_steps()
    check_runs()
    for *n, c in itertools.product(*[range(90, 291, 20)] * 4, range(3)):    # verdict, host and repeats reach the table unchanged
        lines, slowest = risposta(*n, c), n[3] < 250 and n[3] < min(n[:3])
        assert lines[1] == f'{esito(*n[:3])}: {next_step(esito(*n[:3]), slowest, c)}' and (HOST_NOTE in lines) == slowest, (n, c)
        assert (SOTTO_NOTE in lines) == (esito(*n[:3]) == SOTTO), n
    for n, dentro, fuori in [((154.6, 151.1, 143.5, 125.2), ['V4: ', "125.2 MHz, per porta dell'host", 'sotto i 140', HOST_NOTE], ['proposta: ', 'almeno 140']),
                             ((240, 245, 200, 220), ['V4: ', '200 MHz, per raccolta e consegna', 'si correggono comunque', 'almeno 140'], ['sotto i 140', 'tirata poco']),
                             ((260, 256, 270, 255), ['V4: ', 'questa v4: 250 MHz', 'almeno 140'], [', per ', 'si correggono comunque']),
                             ((145, 145, 240, 250), ['V4: ', 'tirata poco', 'almeno 140'], ['proposta: ']),
                             ((105, 105, 240, 250), ['INCERTO: ', 'tirata poco'], ['almeno 140']), ((130, 200, 200, 250), ['SOTTO: '], ['tirata poco']),
                             ((120, 130, 130, 90), ['SOTTO: ', HOST_NOTE, '90 MHz'], ['anche i pezzi di oggi']),
                             ((120, 130, 130, 119), ['SOTTO: ', HOST_NOTE], []), ((120, 130, 130, 120), ['SOTTO: '], [HOST_NOTE]), ((100, 106, 200, 200), ['SOTTO: ', 'anche i pezzi di oggi'], ['proposta: ']),
                             ((200, 200, 200, None), ['V4: ', 'questa v4: 200 MHz', 'fuori dai 20.000', 'almeno 140'], ['sotto i 140']),
                             ((130, 200, 200, None), ['SOTTO: ', 'questa v4: 130 MHz', 'sotto i 140'], ['almeno 140']),
                             ((125, 240, 120, 250), ['INCERTO: ', SCAMBIO_LENTO, 'proposta: ', '120 MHz'], ['Mirco']),
                             ((130, 200, 200, 190, 1), ['SOTTO: strada B'], ['seconda sintesi']), ((130, 200, 200, None, 1), ['SOTTO: strada B'], [HOST_NOTE]),
                             ((130, 200, 200, 120, 1), ["un'altra sintesi", HOST_NOTE], ['SOTTO: strada B']), ((130, 200, 200, 120, 2), ['SOTTO: strada B'], []), ((130, 200, 200, None, 2), ['SOTTO: strada B'], [HOST_NOTE]),
                             ((139.9, 140, 140, 140), ['V4: ', 'sotto i 140'], ['almeno 140']), ((140, 140, 140, 140), ['V4: ', 'almeno 140'], ['sotto i'])]:
        t = '\n'.join(risposta(*n))
        assert all(y in t for y in dentro) and not any(y in t for y in fuori), (n, t)
    out = subprocess.run([sys.executable, os.path.abspath(__file__), '130', '200', '210', '120', '1'], capture_output=True, text=True, check=True).stdout
    assert out.strip() == '\n'.join(risposta(130, 200, 210, 120, 1)), out      # the real command line, all five numbers
    assert main(['non-riesce']).startswith('NON RIESCE: si corregge') and all(main(['non-riesce', x]).startswith('NON RIESCE: strada B') for x in '12')
    assert main(['senza-numeri']).startswith('SENZA NUMERI: si corregge') and main(['130', '200', '210', '120', '2']).splitlines()[1] == 'SOTTO: strada B'
    assert all(x in EXCEPTION for x in ("la v4 è ancora sotto, ma il pezzo più lento di tutti è la porta dell'host", "si chiede a Mirco un'altra sintesi, dentro le 5",
                                                                             'se è sotto anche lì, B', 'dalla prima sintesi andata male')), EXCEPTION
    assert table().startswith("| Risposta | Il più lento di tutti è la porta dell'host? | Sintesi fatte dopo la prima andata male, contando questa (SENZA NUMERI non si conta) | Cosa si fa |\n")
    assert main(['145', '200', '210', '190']) == '\n'.join(risposta(145, 200, 210, 190)) and main(['145', '200', '210', '?', '1']) == '\n'.join(risposta(145, 200, 210, None, 1))
    documents_agree()
    print('regola.py: prove passate')


def main(args):
    if args[:1] == ['--corsa'] and len(args) in (2, 3):
        with open(args[1], encoding='utf-8', errors='replace') as f:
            return from_run(f.read(), (args[2:] or ['0'])[0])
    if args == ['senza-numeri']:
        return f'{NO_NUMBERS}: {next_step(NO_NUMBERS, False, 0)}'
    if args[:1] == ['non-riesce'] and args[1:] in ([], ['0'], ['1'], ['2']):
        n = int((args[1:] or [0])[0])
        return f'{FAILED}: {next_step(FAILED, False, n)}\n{count_used(n)}'
    assert len(args) in (4, 5) and args[4:] in ([], ['0'], ['1'], ['2']), __doc__
    n = [None if (i, x) == (3, '?') else float(x) for i, x in enumerate(args[:4])]
    assert all(x is None or 0 < x < 10000 for x in n), __doc__
    return '\n'.join(risposta(*n, *map(int, args[4:])))


if __name__ == '__main__':
    if sys.argv[1:] == ['--prova']:
        prova()
    elif sys.argv[1:] == ['--tabella']:
        print(table() + '\n\n' + ORDER)
    else:
        print(main(sys.argv[1:]))
