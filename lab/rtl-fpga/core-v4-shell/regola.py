"""La regola del 95 % (PIANO-sintesi-v4.md §4), con i numeri della corsa della v4: riga FNX|regola|finale.

  S        clock del peggior percorso che ha solo la v4
  oggi     peggiore fra i pezzi che ci sono uguali nel core di oggi
  scambio  peggiore fra gli altri che avrebbe anche la B (raccolta e consegna)
  host     peggiore fra il ponte o la porta dell'host e il resto. Non entra nel conto: è uguale in tutte le strade. Se è il più lento di tutti
           cambia il passo dopo (tabella STEPS)
  memoria  peggiore fra i percorsi che partono o arrivano nelle memorie dei core, che dal 24/12/2026 sono nelle URAM (programma e dati), tranne
           quelli con cui l'host le legge o le scrive, che stanno in host: il punto di partenza è nella riga FNX|da_a. Non entra
           nel conto, perché la B non le ha uguali, ma entra nel clock vero; se è sotto il 95 % di C il programma dice di correggerla per prima.
           La sintesi del 24/12 non ha questo numero: le sue righe si leggono lo stesso

  clock    la frequenza chiesta per i core: ogni numero qui sopra si conta al più quella, perché quando un percorso la tiene Vivado smette di
           migliorarlo. La sintesi del 24/12 aveva un clock solo e non ha questo numero: vale 250
  aws      peggiore sul clock di AWS, che è fisso a 250: lo scambio fra le FPGA, il lato AWS del passaggio, la shell
  passaggio  ok, o lento se un percorso fra i due clock arriva dopo il suo limite. Con aws sotto 250 o il passaggio lento il circuito non si può
           usare: si corregge lì, non si applica la tabella e la sintesi non conta come tentativo, perché la B li avrebbe uguali

Il clock della B è C = min(oggi, scambio): i pezzi della v4 che la B avrebbe uguali. La corsa del core di oggi (P10) è finita a 112,9 MHz
(MISURATO su AWS, RIPORTATO dal coordinatore il 23/12), ma il suo percorso peggiore è il filo fra il ponte dell'host e i core, che ora ha dei
registri nella v4 e li avrebbe anche nella B: non è il clock della B. I suoi rapporti danno un percorso solo, quindi degli altri pezzi si sa
solo che vanno almeno a 112,9. Così la regola vale come è scritta in PIANO-v4.md e in CONFRONTO-D4.md §5. Ogni clock conta al più quello
chiesto. Un V4 con un clock chiesto sotto 250 vale fino a quello, e il programma lo dice.

  regola          = min(S, C) / C                      è quella che decide: almeno 95 % v4, se no SOTTO
  conto severo    = S / oggi                           controlla che una raccolta lenta non nasconda una S lenta

SOTTO: una correzione sola, una seconda sintesi, poi la strada B. INCERTO: la regola dice v4, ma il conto severo no, oppure i pezzi di oggi
vanno meno del 95 % dei 112,9 MHz che hanno già fatto da soli. Lì decide Claude con gstack, con la proposta che il programma stampa.
Cosa si fa in ogni caso, anche alla seconda e alla terza sintesi, è in STEPS: la stessa tabella è nel piano, e --prova controlla che sia uguale.
Il secondo numero da guardare è il clock vero di questa v4 (il più basso dei quattro) contro 140 MHz: 3 volte Verilator con i numeri di oggi
(PIANO-v4.md, passo 5). Sotto non cambia la scelta fra v4 e B, ma il punto lento si corregge prima del resto del circuito.

Valgono solo se la riga finisce con "collegato tutto": se no i ritardi dei fili sono stime. host può essere ?: nessuna
ricerca ha trovato percorsi della sua porta, quindi non è lei la più lenta. La tabella STEPS vale solo per questa prova a 64 core: per la sintesi di
lr10 vale CONFRONTO-D4.md §5 punto 4.

Uso: python3 regola.py --corsa FILE [rifatte]        FILE: quello che stampa raccogli.sh, anche incollato
     python3 regola.py S oggi scambio host [rifatte] [memoria=MHZ] [clock=MHZ] [aws=MHZ] [passaggio=ok|lento]        python3 regola.py non-riesce [rifatte]        python3 regola.py senza-numeri
     python3 regola.py --prova        python3 regola.py --tabella
     rifatte: sintesi fatte dopo la prima andata male (SOTTO o NON RIESCE), contando questa ma non quelle SENZA NUMERI: 0 finché nessuna prima di questa è andata male,
     poi 1, poi sempre 2
"""
import hashlib
import itertools
import os
import re
import subprocess
import sys
import tempfile
from fractions import Fraction

TETTO, SOGLIA = 250, Fraction(95, 100)                        # MHz: il clock di AWS, e quello dei core se la corsa non ne dice un altro
P10 = 112.9                                                     # MHz, percorso peggiore del core di oggi: il filo dell'host
SERVONO = 140                                                   # MHz, PIANO-v4.md passo 5


def conti(s, oggi, scambio, clock=TETTO):
    """(regola, conto severo)"""
    s, oggi, scambio = (min(Fraction(str(x)), Fraction(str(clock))) for x in (s, oggi, scambio))
    c = min(oggi, scambio)
    return min(s, c) / c, s / oggi


def oggi_lento(oggi):
    return Fraction(str(oggi)) < SOGLIA * Fraction(str(P10))


def esito(s, oggi, scambio, clock=TETTO):
    regola, severo = conti(s, oggi, scambio, clock)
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
ORDER = ("Come è finita la corsa lo legge `python3 regola.py --corsa FILE [rifatte]` dalle righe FNX, in quest'ordine: (1) il file non è intero o non si "
         "capisce (più di una corsa o quella di un altro commit, manca FNX|FINE, le righe FNX non sono quante ne dice righe=, il loro testo non dà l'impronta= "
         "scritta dalla macchina, instradamento non letto), oppure il circuito è arrivato in fondo (c'è un post_route e non risulta scollegato) ma la riga "
         'finale della regola manca, non ha i numeri o ha errori= diverso da 0, o la build è stata fermata dal tempo massimo: il programma si ferma e lo dice, '
         'non si decide niente; (2) build fermata dal tempo massimo: NON RIESCE; (3) la riga finale della regola con i numeri di un circuito instradato e '
         'collegato tutto ("post_route: collegato tutto" o "post_route.VIOLATED: collegato tutto"): V4, SOTTO o INCERTO; (4) Vivado dà un errore di posto (DRC '
         'UTLZ), piazzamento o instradamento, o il circuito instradato non è collegato tutto: NON RIESCE, tranne quando non riesce a piazzare i clock: '
         "se l'unico errore di posto, piazzamento o instradamento è un generatore di clock dietro un altro (cascata di MMCM) ed era senza FNX_MMCM_CASCADE=1 è SENZA NUMERI, se no il programma si ferma e non si decide niente; (5) tutto il resto: SENZA NUMERI. Una corsa SENZA "
         'NUMERI non si conta fra le sintesi rifatte, ma conta nelle 5 e nei soldi.')
# The exception to "one attempt, then B": the same words in the other two documents
EXCEPTION = ("Una sola eccezione: se dopo la correzione la v4 è ancora sotto, ma il pezzo più lento di tutti è la porta dell'host, si corregge lei e si chiede a Mirco un'altra "
             'sintesi, dentro le 5; se è sotto anche lì, B. Il tentativo si conta dalla prima sintesi andata male, cioè sotto il 95 % o non riuscita (tabella in `PIANO-sintesi-v4.md` §4).')
SOTTO_NOTE = ('se il percorso peggiore solo v4 va dalla consegna alle cassette, dal passo alla consegna, fra raccolta e code, o dallo stato o dal passo alle copie di ogni '
              'core (k_...), si corregge comunque: la B ne avrebbe uno simile. Se parte da una misura che l\'host scrive a motore fermo (elenco nel piano, §4), prima si '
              'guarda se è un percorso vero')
HOST_NOTE = "il più lento di tutti è la porta dell'host: Vivado lavora prima su quello, quindi gli altri numeri possono essere più bassi del vero"
HOST_URAM = ("se nella riga FNX|generale_da_a|host, o in quella FNX|da_a|host del percorso più lento, si parte da `mem` o `im` di un core, è l'host che legge una URAM: "
             'il numero memoria= non lo conta. Si corregge con un registro in più in quella lettura')
MEMORY_FIRST = ('prima si corregge la memoria nelle URAM, che va meno del 95 % del clock della B: prima di pagare un\'altra sintesi e prima del resto del circuito. Non entra '
                'nella regola e non è un motivo per passare alla B')
MEMORY_B = ('la memoria nelle URAM va meno del 95 % del clock della B, e la tabella non prevede questo caso insieme al passaggio alla B: prima di cambiare strada e prima di pagare '
            'un\'altra sintesi decide Claude con gstack')
UNUSABLE = 'quel circuito non si può usare, qualunque sia il core. Si corregge lì, e questa sintesi non conta come tentativo. Senza questo problema la risposta sarebbe '
AT_CLOCK = ('tiene tutta la frequenza chiesta: può andare anche più veloce, ma lo dice solo una sintesi con una frequenza più alta')
MEMORY_NOTE = 'il pezzo più lento di tutti è la memoria nelle URAM'
SCAMBIO_LENTO = ('raccolta o consegna vanno più piano dei pezzi di oggi e nascondono una S lenta. Proposta: si tiene la v4, si corregge prima quel pezzo, che '
                 'servirebbe anche alla B, insieme al peggiore solo v4, e si rifà il conto con la sintesi dopo')
OGGI_LENTO = ('i pezzi di oggi vanno più piano dentro la v4 che da soli. Proposta: si guarda perché (riga FNX|da_a: fili lunghi, posto) e si corregge '
              'quello prima di decidere')


def proposals(s, oggi, scambio, clock=TETTO):
    """what to do in an INCERTO case"""
    return [SCAMBIO_LENTO] * (conti(s, oggi, scambio, clock)[1] < SOGLIA) + [OGGI_LENTO] * oggi_lento(oggi)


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


def not_usable(aws, passaggio):
    """what is wrong around the cores, '' if nothing"""
    slow = [] if aws is None or aws >= TETTO else [f'il clock di AWS arriva a {aws:g} MHz e deve tenerne {TETTO}']
    return ' e '.join(slow + ['un percorso fra i due clock arriva dopo il suo limite (righe FNX|passaggio)'] * (passaggio == 'lento'))


def risposta(s, oggi, scambio, host, repeats=0, memoria=None, clock=TETTO, aws=None, passaggio=None):
    """le righe da leggere"""
    n = (s, oggi, scambio)
    clock = Fraction(str(clock))
    e = esito(*n, clock)
    where = not_usable(aws, passaggio)
    # the shared pieces hold all that was asked: nobody knows how much more road B would do
    only_up_to = e == V4 and clock < TETTO and max(oggi, scambio) >= clock and Fraction(str(s)) < SOGLIA * TETTO
    host_slowest = host is not None and host < min(*n, clock)
    r = ['regola del 95 %: {:.2f} %, conto severo {:.2f} %'.format(*(100 * float(x) for x in conti(*n, clock))), f'{e}: {next_step(e, host_slowest, repeats)}', count_used(repeats)]
    if only_up_to:
        r[1] = f'{e} fino a {float(clock):g} MHz: {next_step(e, host_slowest, repeats)}. Più su non si sa: i pezzi che avrebbe anche la B tengono tutta la frequenza chiesta, e Vivado lì smette'
    if where:
        r[1:3] = [f'{OTHER}: {STEPS[OTHER, None, None]}', f'{where}: {UNUSABLE}{e}']
    memory_slowest = memoria is not None and memoria < min(*n, clock, *[host] * (host is not None))
    if memory_slowest:
        r.append(MEMORY_NOTE + (". Fra gli altri lo è la porta dell'host" if host_slowest else '') + ': Vivado lavora prima su quello, quindi gli altri numeri possono essere più bassi del vero')
    elif host_slowest:
        r.append(HOST_NOTE)
        if memoria is not None:
            r.append(HOST_URAM)
    if memoria is not None and min(Fraction(str(memoria)), clock) < SOGLIA * min(*(Fraction(str(x)) for x in (oggi, scambio)), clock):
        r.append(MEMORY_B if 'strada B' in r[1] else MEMORY_FIRST)
    if e == INCERTO:
        r += ['proposta: ' + x for x in proposals(*n, clock)]
    if e == SOTTO:
        r.append(SOTTO_NOTE)
    if e == 'V4' and scambio < float(SOGLIA) * min(oggi, float(clock)):
        r.append('raccolta o consegna vanno più piano del core di oggi: la B le avrebbe uguali, ma si correggono comunque')
    if e != 'SOTTO' and min(s, clock) < float(SOGLIA * min(Fraction(str(max(oggi, scambio))), clock)):
        r.append('la S è sotto il 95 % del pezzo più veloce fra gli altri: può essere stata tirata poco, si guarda anche lei')
    q = {'solo v4': s, 'pezzi di oggi': oggi, 'raccolta e consegna': scambio, "porta dell'host": host}
    letta = host is not None
    if not letta:
        del q["porta dell'host"]                                # no search found a path of it (rapporti.tcl), so not the slowest
    if memoria is not None:
        q['memoria nelle URAM'] = memoria
    vero = min(min(q.values()), float(clock))
    chi = (f', {AT_CLOCK}' if clock < TETTO else '') if vero == clock else ', per ' + ' e '.join(k for k, v in q.items() if v == vero)
    r.append(f'clock vero di questa v4: {vero:g} MHz{chi}')
    if not letta:
        r.append("porta dell'host non trovata fra i percorsi: non è lei la più lenta")
    if e == 'SOTTO' and oggi_lento(oggi):
        r.append('anche i pezzi di oggi vanno più piano dentro la v4 che da soli: si guarda perché, prima di correggere')
    if vero < SERVONO:
        r.append(f'sotto i {SERVONO} MHz che servono per 3 volte Verilator con i numeri di oggi: il punto lento si corregge prima del resto del circuito '
                 '(0 €). Prima si rifà quel conto con il compilatore di adesso. Questo numero, da solo, non è un motivo per passare alla B')
    else:
        r.append(f'almeno {SERVONO} MHz: bastano per 3 volte Verilator con i numeri di oggi')
    return r


# words of an error of placement that is about the clocks, and says nothing about the core
CLOCK_WORDS = ('MMCM', 'BUFG', 'u_clock', 'clk_core', 'fnx_core_clk', 'clk_main_a0', 'clk_hbm_ref', 'clock region', 'clock partition', 'clock nets?', 'clock placer')
CIRCUIT_ERROR = r'ERROR: \[(Place |Route |DRC UTLZ-)'            # there was no room, or no way to connect it
CLOCK_PLACE = rf'(?i)ERROR: \[Place .*({"|".join(CLOCK_WORDS)})'
CASCADE_PAIR = r'ERROR: \[Place .*Sub-optimal placement for an? \S*MMCM\S*-\S*MMCM\S* '       # one generator that feeds another: the only one FNX_MMCM_CASCADE=1 is for


class Unreadable(Exception):
    """The file does not say how the run ended: nothing may be decided, and above all nothing relaunched, from it."""


def as_printed(text):
    """what a console or a copy can change is left out: accented letters, tabs, double blanks"""
    return re.sub('[^ -~\n]', '', re.sub('[ \t]+', ' ', text))


def fingerprint(text):
    """of the FNX lines before the last one, like `fine` in aws/sulla_macchina.sh. Accented letters, tabs, double blanks and blanks at the end are left out, because a console or a copy
    can change them"""
    rows = re.findall(r'^[ \t]*(FNX\|(?!FINE\|).*)', text, re.M)
    return hashlib.md5(''.join(re.sub('[^ -~]', '', re.sub('[ \t]+', ' ', x)).rstrip(' ') for x in rows).encode()).hexdigest()[:12]


EXTRA = {'memoria': 'memoria nelle URAM {} MHz', 'clock': 'chiesti {} MHz', 'aws': 'clock di AWS {} MHz', 'passaggio': 'passaggio fra i due clock {}'}     # not in every run


def other_circuit(text):
    """what the reports have counted in the circuit and is not what was asked, '' if nothing"""
    for what, said, line in (('taglia', 'core, memorie o URAM contati nel circuito non sono quelli chiesti', 'taglia_costruita'),
                             ('forma', 'gli stadi, la cassetta o la coda degli invii dei core non sono quelli chiesti', 'forma_costruita'),
                             ('corsia', 'la corsia c\'è e non è stata chiesta, o è stata chiesta e non c\'è', 'corsia_costruita')):
        if f'il circuito non ha la {what} chiesta' in text:
            return f'{said} (riga FNX|{line}). I clock sono di un altro circuito, e si leggono solo nella riga FNX|regola|finale. Non si rilancia la sintesi: decide Claude con gstack'
    return ''


def read_run(text):
    """(verdict or None if the numbers decide, [S, oggi, scambio, host, and what the run has of EXTRA, as name=value] or None, why)"""
    as_it_is, text = text, as_printed(text)
    lines = [m[1].strip().split('|') for m in re.finditer(r'^[ \t]*(FNX\|.*)', text, re.M)]

    def of(*start):
        return [x for x in lines if x[1:1 + len(start)] == list(start)]
    if len(of('INIZIO')) > 1 or len(of('FINE')) > 1:
        raise Unreadable('nel file c\'è più di una corsa: ne serve uno per corsa, con l\'ultimo RIASSUNTO di raccogli.sh')
    if 'ALTRA CORSA' in text:
        raise Unreadable('raccogli.sh dice che il risultato è di un\'altra corsa, con un altro commit: decide Claude con gstack')
    if not of('FINE'):
        raise Unreadable('manca FNX|FINE: la corsa non è finita o la console è incompleta. Si rilancia raccogli.sh, non la sintesi; se la macchina è '
                         'già terminata o le righe sono perse, decide Claude con gstack')
    said = [x[6:] for x in of('FINE')[0] if x.startswith('righe=')]
    if said != [str(len(lines))]:
        raise Unreadable(f'le righe FNX nel file sono {len(lines)}, la corsa ne ha scritte {said[0] if said else "?"}. Si riprende tutto il RIASSUNTO di raccogli.sh; se mancano anche lì, '
                         'non si rilancia la sintesi: decide Claude con gstack')
    mark = [x[9:] for x in of('FINE')[0] if x.startswith('impronta=')]
    if mark != [fingerprint(as_it_is)]:
        raise Unreadable('le righe FNX non sono quelle scritte dalla macchina (impronta diversa o mancante): una riga è rovinata. Si riprende tutto il RIASSUNTO di raccogli.sh; se è '
                         'rovinata anche lì, non si rilancia la sintesi: decide Claude con gstack')
    for x in of('regola'):
        if not re.fullmatch(r'post_\w+(\.VIOLATED)?: (collegato tutto|NON COLLEGATO TUTTO, numeri solo indicativi)', x[-1]):
            raise Unreadable(f'la riga della regola finisce con "{x[-1]}": si guardano le righe FNX|instradamento. '
                             'Non si rilancia la sintesi: decide Claude con gstack')
    unrouted = any(len(x) > 4 and x[2].startswith('post_route') and (x[3] == 'collegato tutto=0' or x[4] == 'con errori=1') for x in of('instradamento'))
    if not unrouted and any('post_route' in '|'.join(x[2:]) for x in lines if x[1] in ('build', 'instradamento', 'regola')):
        # there is a circuit: only its complete final row may decide. Without it nobody pays for another one before reading what is there. The 20.000 worst
        # arrivals, or a failed search, can hide a slower path
        if of('build', 'tempo_scaduto'):
            raise Unreadable('la build si è fermata al tempo massimo, ma il circuito era già instradato: decide Claude con gstack')
        x = next((x for x in of('regola', 'finale') if x[-1].startswith('post_route')), [''])
        v = dict(y.split('=', 1) for y in x[3:] if '=' in y)
        if other_circuit(text):
            raise Unreadable(other_circuit(text))
        if 'S' not in v or v['errori'] != '0':
            raise Unreadable('il circuito c\'è, ma i suoi numeri mancano o sono parziali: i rapporti si sono fermati a metà o una ricerca è fallita (righe FNX|rapporti). Non si rilancia '
                             'la sintesi: decide Claude con gstack')
        if 'clock' in v and (v.get('aws', '?') == '?' or v.get('passaggio') not in ('ok', 'lento')):
            raise Unreadable('nella riga finale manca il clock di AWS o lo stato del passaggio fra i due clock (righe FNX|passaggio e FNX|percorso|aws). Non si rilancia la sintesi: decide '
                             'Claude con gstack')
        return None, [*(v[k] for k in ('S', 'oggi', 'scambio', 'host')), *(f'{k}={v[k]}' for k in v if k in EXTRA)], f'riga finale, {x[-1]}'
    if of('build', 'tempo_scaduto'):
        return FAILED, None, 'la build si è fermata al tempo massimo'
    errors = ['|'.join(x[2:]) for x in of('build_errore')]
    clocks = [x for x in errors if re.match(CLOCK_PLACE, x)]        # where the clocks go says nothing about the core
    if clocks:
        cascade = any('cascade of the MMCM on' in '|'.join(x) for x in of('clock_kit'))
        # [Place 30-99] only repeats that there was an error
        others = [x for x in errors if re.match(CIRCUIT_ERROR, x) and not re.match(CASCADE_PAIR + r'|ERROR: \[Place 30-99\]', x)]
        if not others and not cascade and any(re.match(CASCADE_PAIR, x) for x in clocks):
            return NO_NUMBERS, None, 'Vivado non riesce a piazzare il generatore del clock dei core: si rilancia con FNX_MMCM_CASCADE=1'
        already = ' e FNX_MMCM_CASCADE=1 c\'era già' if cascade else ''
        apart = [x for x in others if x not in clocks]
        if apart:
            raise Unreadable(f'Vivado dà insieme un errore dei clock{already} ({clocks[0][:150]}) e un altro ({apart[0][:150]}). Non si rilancia: decide Claude con gstack')
        raise Unreadable(f'Vivado non riesce a piazzare i clock{already}: {(others or clocks)[0][:150]}. Non dice niente sul core e non conta come tentativo. '
                         'La stessa corsa finirebbe uguale: non si rilancia, decide Claude con gstack')
    if any(re.match(CIRCUIT_ERROR, x) for x in errors):
        return FAILED, None, 'Vivado dà un errore di posto, di piazzamento o di instradamento'
    if unrouted:
        return FAILED, None, 'il circuito instradato non è collegato tutto'
    if of('build', 'memoria_finita'):
        return NO_NUMBERS, None, ('la memoria della macchina è finita e il sistema ha fermato Vivado (riga FNX|memoria_finita): la stessa corsa finirebbe uguale, ci vuole una macchina con più '
                                  'memoria o un circuito più piccolo')
    return NO_NUMBERS, None, 'la corsa è finita senza numeri validi'


def hold_note(text):
    """a path that arrives too early does not depend on the frequency: Vivado must have none"""
    slack = re.findall(r'FNX\|tempi_tutto\|hold\|[^\n]*slack_ns=(-?[0-9.]+)', text)
    if not slack:
        # the lines of the synthesis of 24/12 have no clock=: nothing is said of them
        return '\nATTENZIONE: i percorsi che arrivano troppo presto (hold) non si leggono in questa corsa: si guarda tempi.rpt prima di usare il circuito' if 'FNX|regola|finale|clock=' in text else ''
    return f'\nATTENZIONE: un percorso arriva troppo presto (hold, {slack[-1]} ns): i numeri valgono per scegliere il core, ma questo circuito non funziona a nessuna frequenza e non si usa' if slack[-1][0] == '-' else ''


def from_run(text, repeats):
    try:
        verdict, numbers, why = read_run(text)
    except Unreadable as e:
        return f'NON SI DECIDE NIENTE: {e}'
    text = as_printed(text)
    which = re.search(r'FNX\|INIZIO\|([^|\n]*)(?:.*(commit=\w+))?', text)
    head = f'corsa partita il {which[1]} (UTC), {which[2] or "commit non scritto"}\nletto dalla corsa: {why}\n'
    # the cores asked for are written before Vivado starts, those counted only if there is a placed circuit. In the lines of the synthesis of 24/12, which had 64, there are neither
    if other_circuit(text):
        return head + 'NON SI DECIDE NIENTE: ' + other_circuit(text)
    cores = {int(x) * int(y) for x, y in re.findall(r'FNX\|taglia\|(\d+) x (\d+) core\|', text)} | {int(n) for n in re.findall(r'FNX\|taglia_costruita\|[^\n]*\|contati (\d+) core', text)}
    if cores - {64} and verdict != NO_NUMBERS:
        named = zip(('solo v4', 'pezzi di oggi', 'scambio', "porta dell'host"), numbers or ())
        extra = dict(y.split('=') for y in (numbers or ())[4:])
        clocks = [f'{n} {x} MHz' for n, x in named] + [EXTRA[k].format(x) for k, x in extra.items()]
        bad = not_usable(float(extra['aws']) if 'aws' in extra else None, extra.get('passaggio'))
        bad = bad and f'\n{bad}: quel circuito non si può usare, qualunque sia il core. Si corregge lì'
        return head + f'{", ".join(clocks) or verdict}{bad}{hold_note(text) * bool(numbers)}\nNON SI DECIDE NIENTE CON LA TABELLA: vale per la prova a 64 core, e questa corsa ne ha {" o ".join(map(str, sorted(cores)))}. Vale CONFRONTO-D4.md §5 punto 4: decide Claude con gstack'
    return head + main([*(numbers or [{FAILED: 'non-riesce', NO_NUMBERS: 'senza-numeri'}[verdict]]), *[repeats] * (verdict != NO_NUMBERS)]) + hold_note(text) * bool(numbers)


def check_runs():
    """One case for every way a run can end; what each row does is checked in `check_steps`."""
    def numbers(host, end, s='130.0', errors=0, memory=''):       # without memory: the lines of the synthesis of 24/12
        return f'S={s}|oggi=200.0|scambio=210.0{memory}|host={host}|conto_pezzi=65.00%|conto_severo=65.00%|errori={errors}|{end}'
    final, worst, routed = 'FNX|regola|finale|', 'FNX|regola|dai 20.000 arrivi peggiori|', 'post_route: collegato tutto'
    start = 'FNX|INIZIO|2026-12-24T18:00:00Z|m7i|commit=0123456789ab|16 cpu\n'

    def run(text, extra=0):
        """a whole run: the last line says how many there are, like `fine` in sulla_macchina.sh"""
        return f'{start}{text}\nFNX|FINE|600min|build=codice_0|righe={len(re.findall(r"^ *FNX[|]", text, re.M)) + 2 + extra}|errori=0|impronta={fingerprint(start + text)}'
    good, missing = final + numbers('190.0', routed), 'manca la classe scambio: il conto non si può fare|errori=0|' + routed
    stopped = 'FNX|build|codice_1|300min|dcp: post_synth post_opt\nFNX|build_errore|'
    late, off = 'FNX|build|tempo_scaduto|1000min|dcp: post_route\n', 'NON COLLEGATO TUTTO, numeri solo indicativi'
    runs = {'SOTTO: ': [good, '\n  ' + good.replace('post_route:', 'post_route.VIOLATED:') + '  ', final + numbers('?', routed),
                        worst + numbers('190.0', routed, s='240.0') + '\n' + good,                                # the final row wins
                        'FNX|build_errore|ERROR: [Route 35-9] finto\n' + good, 'FNX|build|codice_1|500min|dcp: post_route.VIOLATED\n' + good],     # good numbers win over an error line
            'NON RIESCE: ': ['FNX|build|tempo_scaduto|1000min|dcp: post_place\n' + final + numbers('190.0', 'post_place: collegato tutto'), late.replace('route', 'place').strip(), late + 'FNX|instradamento|post_route|collegato tutto=0|con errori=0', stopped + 'ERROR: [Place 30-487] x', stopped + 'ERROR: [Route 35-7] x', stopped + 'ERROR: [DRC UTLZ-1] x',
                             stopped + 'ERROR: [Place 30-487] x\nFNX|tempi|nessun DCP dopo il collegamento si apre',
                             'FNX|instradamento|post_route|collegato tutto=1|con errori=1\n' + final + numbers('190.0', 'post_route: ' + off),
                             'FNX|instradamento|post_route.VIOLATED|collegato tutto=0|con errori=0\n' + final + numbers('190.0', 'post_route.VIOLATED: ' + off),
                             'FNX|instradamento|post_route|collegato tutto=0|con errori=0\n' + final + numbers('190.0', 'post_route: ' + off)],
            'SENZA NUMERI: ': ['', stopped + 'ERROR: [Synth 8-439] module not found', stopped + 'ERROR: [DRC NSTD-1] x', stopped + 'CRITICAL WARNING: [Place 30-1] x', 'FNX|ERRORE|kit|niente build',
                               'FNX|rapporti_non_aperto|post_route|x\nFNX|instradamento|post_phys_opt|collegato tutto=0|con errori=0\n' + final +
                               numbers('190.0', 'post_phys_opt: ' + off), final + missing.replace('post_route', 'post_place'), final + numbers('190.0', 'post_place: collegato tutto')]}
    for wanted, texts in runs.items():
        for text in texts:
            for repeats in '012':
                out = from_run(run(text), repeats).splitlines()
                assert out[0] == 'corsa partita il 2026-12-24T18:00:00Z (UTC), commit=0123456789ab' and any(x.startswith(wanted) for x in out[2:4]) and (wanted[:5] == 'SENZA' or any(x.startswith(f'conto usato: {repeats} ') for x in out)), (text, repeats, out)
    unread = 'post_route: INSTRADAMENTO NON LETTO, guardare le righe instradamento'
    unreadable = {'manca FNX|FINE': [good, '', start + good], 'più di una corsa': [run(good) + '\n' + run(good), run(good) + run('')[len(start):], start + run(good)],
                  'le righe FNX nel file sono': [run(good, 1), run(good, -1), run(good).replace('righe=3', 'x=3'), run(good).replace(good, ''), run(good).split('\n', 1)[1], '\n'.join(run(good).splitlines()[-1:])],
                  'impronta diversa o mancante': [run(good).replace('regola|finale', 'reg\nola|finale'), run(good).replace('|impronta', '|x'), run(good).replace('S=130.0', 'S=230.0'), run(good).replace('|regola|finale', '| regola|finale'), run(good).replace('S=130.0', 'S=1 30.0')],
                  'la riga della regola finisce con': [run(good + '`'), run(final + numbers('190.0', unread)),
                                                       run(final + missing.replace(routed, unread)), run(worst + numbers('190.0', unread) + '\n' + good), run(good + '\n' + worst + numbers('190.0', unread)), run(good + '\n' + worst + 'S=2')],
                  'i suoi numeri mancano o sono parziali': [run(final + missing), run(worst + missing), run(final + missing.replace('errori=0', 'errori=4')), run('FNX|build|codice_0|500min|dcp: post_place post_route'),
                                             run('FNX|instradamento|post_route|collegato tutto=1|con errori=0'),
                                             run('FNX|build|codice_0|500min|dcp: post_route\nFNX|rapporti_non_aperto|post_route|x\n' + final + numbers('190.0', 'post_phys_opt: collegato tutto')), run(worst + numbers('190.0', routed)), run(final + missing + '\n' + worst + numbers('190.0', routed)), run(final + numbers('190.0', routed, errors=2)),
                                             run(worst + numbers('190.0', routed) + '\n' + final + numbers('190.0', routed, errors=1))],
                  'è di un\'altra corsa': ['ATTENZIONE: ALTRA CORSA: queste righe\n' + run(good)],
                  'fermata al tempo massimo, ma': [run(late.strip()), run(late + 'FNX|rapporti_non_aperto|post_route|x'), run(late + 'FNX|instradamento|post_route|collegato tutto=1|con errori=0'),
                                                   run(late.replace('route', 'route.VIOLATED').strip()), run(late + good), run(late + worst + numbers('190.0', 'post_route.VIOLATED: collegato tutto'))]}
    for wanted, texts in unreadable.items():
        for text in texts:
            out = from_run(text, '0')
            assert out.startswith('NON SI DECIDE NIENTE: ') and wanted in out and '\n' not in out, (wanted, text, out)
    # every combination of what the scripts can write, against the rule written a second time: a circuit is paid again only if there is none
    for build, dcp, status, others, last, error in itertools.product(('codice_0', 'codice_1', 'tempo_scaduto'), ('nessuno', 'post_place', 'post_route', 'post_route.VIOLATED'), ('ok', 'open', 'shorted', 'unread'),
                                                                     ('', 'lost', 'numbers'), ('', 'lost', 'failed search', 'numbers'), ('', 'ERROR: [Place 30-487] x', 'ERROR: [Synth 8-439] x')):
        ends = dcp + {'ok': ': collegato tutto', 'unread': ': INSTRADAMENTO NON LETTO, guardare le righe instradamento'}.get(status, ': ' + off)
        row = {'': '', 'lost': 'manca la classe oggi: il conto non si può fare|errori=1|' + ends, 'numbers': numbers('190.0', ends), 'failed search': numbers('190.0', ends, errors=1)}
        said = {'ok': '1|con errori=0', 'open': '0|con errori=0', 'shorted': '1|con errori=1'}.get(status)
        text = '\n'.join([f'FNX|build|{build}|500min|dcp: {dcp}'] + [f'FNX|build_errore|{error}'] * bool(error) + ([f'FNX|instradamento|{dcp}|collegato tutto={said}'] * bool(said) +
                         [worst + row[others]] * bool(others) + [final + row[last]] * bool(last)) * (dcp != 'nessuno'))
        circuit = 'route' in dcp and status in ('ok', 'unread')
        if status == 'unread' and dcp != 'nessuno' and (others or last) or circuit and (build == 'tempo_scaduto' or last != 'numbers'):
            wanted = 'NON SI DECIDE NIENTE'
        elif circuit:
            wanted = 'SOTTO'
        else:
            wanted = 'NON RIESCE' if build == 'tempo_scaduto' or 'Place' in error or 'route' in dcp else 'SENZA NUMERI'
        assert re.search(f'^{wanted}: ', from_run(run(text), '0'), re.M), (wanted, text, from_run(run(text), '0'))
    for text in itertools.chain(*runs.values()):               # whatever is lost or broken in the file, the answer is the same or none at all
        whole = run(text)
        printed = f'== macchina i-0: attendo FNX|FINE (al più 10 min)\n== RIASSUNTO i-0 (da incollare in chat)\n{whole}\nCONTROLLO: righe FNX arrivate 5 di 5: complete\n== controllo finale\n'
        assert from_run(printed, '1') == from_run(printed.replace('\n', '  \r\n'), '1') == from_run(whole, '1')
        answer, rows = from_run(whole, '1'), whole.splitlines(keepends=True)
        assert all(from_run(whole.replace(' ', blank), '1') == answer for blank in ('  ', '\t')), answer      # what the fingerprint lets through
        damaged = [''.join(rows[:i] + rows[j:]) for i, j in itertools.combinations(range(len(rows) + 1), 2)] + [whole[:i] + '\n' + whole[i:] for i in range(len(whole))] + [whole.replace(' ', ' \u200b')]
        for other in damaged:
            assert from_run(other, '1').startswith(('NON SI DECIDE NIENTE: ', answer)), (other, answer)
    assert from_run(run(good), '1').endswith('\n'.join(risposta(130, 200, 210, 190, 1))) and 'memoria' not in from_run(run(good), '1')
    for memory, value in (('170.5', 170.5), ('250.0', 250)):
        assert from_run(run(final + numbers('190.0', routed, memory=f'|memoria={memory}')), '1').endswith('\n'.join(risposta(130, 200, 210, 190, 1, value))), memory
    assert from_run(run(final + numbers('190.0', routed, memory='|memoria=?')), '0').splitlines()[-1].startswith('memoria nelle URAM non trovata')
    # another number of cores: the clocks and no verdict. With 64, or with the lines of before, nothing changes
    built = lambda n: f'FNX|taglia_costruita|chiesti {n} core, 9 con la memoria di 32768 parole|contati {n} core, 9 con la memoria, 99 URAM\n'
    # two clocks: every number up to the one asked for; the clock of AWS and the crossing apart
    in_time = 'FNX|tempi_tutto|setup|gruppo=fnx_core_clk|slack_ns=-0.900\nFNX|tempi_tutto|hold|gruppo=fnx_core_clk|slack_ns=0.012\n'
    two = lambda aws='250.0', crossing='ok', clock='200.0', s='190.0', times=in_time: times + good.replace('S=130.0', f'clock={clock}|S={s}').replace('host=190.0', f'memoria=200.0|host=200.0|aws={aws}|passaggio={crossing}')
    for args, extra, wanted in (({}, (200, 250, 'ok'), 'V4 fino a 200 MHz: '), (dict(s='150.0'), (200, 250, 'ok'), 'SOTTO: '), (dict(aws='240.0'), (200, 240, 'ok'), OTHER), (dict(crossing='lento', s='150.0'), (200, 250, 'lento'), OTHER)):
        out = from_run(run(two(**args)), '1')
        assert out.endswith('\n'.join(risposta(float(args.get('s', 190)), 200, 210, 200, 1, 200, *extra))) and '\n' + wanted in out, out
    for text in (two(aws='?'), two(crossing='?'), two().replace('|aws=250.0', ''), two().replace('|passaggio=ok', '')):
        assert from_run(run(text), '1').startswith('NON SI DECIDE NIENTE: nella riga finale manca'), text
    # an error of placement about the clocks. One text for each word that is looked for, with that word alone: if one is lost its text is read against the core
    kit = 'FNX|clock_kit|constraints in cl_timing_user.xdc, check after the synthesis and before the placement, set_clock_groups removed, cascade of the MMCM on\n'
    place, more = 'ERROR: [Place 30-', '\nFNX|build_errore|'
    pair, generic = place + '718] Sub-optimal placement for an MMCM/PLL-BUFGCE-MMCM/PLL cascade pair', place + "99] Placer failed with error: 'IO Clock Placer failed'"
    words = {'MMCM': 'x is a MMCME4_ADV', 'BUFG': '574] Poor placement for routing between an IO pin and BUFGCE', 'u_clock': 'cell CL/u_clock/x', 'clk_core': 'net clk_core', 'fnx_core_clk': 'clock fnx_core_clk', 'clk_main_a0': 'net clk_main_a0',
             'clk_hbm_ref': 'net clk_hbm_ref', 'clock region': '678] Failed to do clock region x', 'clock partition': 'failed to resolve clock partition contention', 'clock placer': generic[len(place):],
             'clock nets?': '838] The following clock nets need to use the same clock routing resource'}
    assert tuple(sorted(words)) == tuple(sorted(CLOCK_WORDS)), words
    for word, x in words.items():
        assert [w for w in CLOCK_WORDS if re.search(w, x, re.I)] == [word], x
        out = from_run(run(stopped + place + x), '1')
        assert out.startswith('NON SI DECIDE NIENTE: Vivado non riesce a piazzare i clock: ') and 'non si rilancia' in out and 'CASCADE' not in out and 'strada B' not in out, out
    track = place + '678] Failed to do clock region partitioning: Cannot find an available clock routing track for clock net WRAPPER/IO_SHIM/MMCM_CLK_HBM_REF/inst/clk_out1'
    for text, advice in ((pair, True), (pair + more + generic, True), (generic + more + pair, True), (track, False), (pair + more + track, False), (pair.replace('MMCM/PLL cascade', 'BUFGCE'), False)):
        out, again = from_run(run(stopped + text), '1'), from_run(run(kit + stopped + text), '1')
        assert ('\nSENZA NUMERI: ' in out and 'si rilancia con FNX_MMCM_CASCADE=1' in out and 'strada B' not in out) if advice else out.startswith('NON SI DECIDE NIENTE: Vivado non riesce a piazzare i clock: '), out
        assert again.startswith("NON SI DECIDE NIENTE: Vivado non riesce a piazzare i clock e FNX_MMCM_CASCADE=1 c'era già: ") and 'non si rilancia' in again, again
    for other in ('ERROR: [DRC UTLZ-1] Resource utilization: LUT as Logic over-utilized', place + '640] Place Check : This design requires more CLB LUTs', 'ERROR: [Route 35-7] x'):
        for text in (other + more + pair, pair + more + generic + more + other, track + more + other):
            out = from_run(run(stopped + text), '1')
            assert out.startswith('NON SI DECIDE NIENTE: Vivado dà insieme un errore dei clock (ERROR: [Place 30-') and other[:40] in out and 'CASCADE' not in out and 'strada B' not in out, out
    # too early, or not read: said with every number of cores, and nothing else changes. A setup that is not met says nothing, nor do the lines of 24/12 or a run without numbers
    for before in ('', built(324)):
        plain = from_run(run(before + two()), '1')
        assert 'ATTENZIONE' not in plain and 'ATTENZIONE' not in from_run(run(before + good), '1'), plain
        for times, said in ((in_time.replace('=0.012', '=-0.350'), '(hold, -0.350 ns)'), ('', '(hold) non si leggono'), (in_time.splitlines()[0] + '\n', '(hold) non si leggono')):
            out = from_run(run(before + two(times=times)), '1')
            assert said in out and set(plain.splitlines()[1:]) < set(out.splitlines()) and len(out.splitlines()) == len(plain.splitlines()) + 1, out
        assert 'ATTENZIONE' not in from_run(run(before + in_time.replace('=0.012', '=-0.350') + stopped + 'ERROR: [Place 30-487] x'), '1')
    for args, said in ((dict(aws='215.0', crossing='lento'), ('215 MHz', 'FNX|passaggio')), (dict(aws='249.9'), ('249.9 MHz',)), ({}, ())):
        out = from_run(run(built(324) + two(**args)), '1')
        assert all(x in out for x in said) and ('quel circuito non si può usare' in out) == bool(said) and 'NON SI DECIDE NIENTE CON LA TABELLA' in out, out
    out = from_run(run(built(324) + two()), '1')
    assert 'chiesti 200.0 MHz' in out and 'clock di AWS 250.0 MHz' in out and 'passaggio fra i due clock ok' in out, out
    many, same = (from_run(run(built(n) + final + numbers('190.0', routed, memory='|memoria=150.0')), '1') for n in (324, 64))
    assert 'solo v4 130.0 MHz' in many and 'memoria nelle URAM 150.0 MHz' in many and 'NON SI DECIDE NIENTE' in many and not re.search('SOTTO|strada B|V4:', many), many
    assert same.endswith('\n'.join(risposta(130, 200, 210, 190, 1, 150))), same
    # Vivado stops before there is a placed circuit: only the cores asked for are there
    asked = lambda x, y: f'FNX|taglia|{x} x {y} core|32768 parole|maschera 41\n'
    for end in (stopped + 'ERROR: [Place 30-487] x', 'FNX|build|tempo_scaduto|1000min|dcp: post_opt'):
        many, same = (from_run(run(asked(*size) + end), '1') for size in ((18, 18), (8, 8)))
        assert 'NON SI DECIDE NIENTE CON LA TABELLA' in many and 'ne ha 324.' in many and 'NON RIESCE' in many and 'strada B' not in many, many
        assert same.endswith(main(['non-riesce', '1'])), same
    for old, new in ((' x ', '  x '), (' x ', ' x\t'), (' core', ' \u200bcore')):          # what the fingerprint lets through
        assert 'ne ha 324.' in from_run(run(asked(18, 18).replace(old, new) + stopped + 'ERROR: [Place 30-487] x'), '1'), (old, new)
    wrong = from_run(run(asked(8, 8) + built(64) + 'FNX|rapporti_errore|taglia|il circuito non ha la taglia chiesta: core 1: URAM 1+2, attese 1+0\nFNX|build|tempo_scaduto|1000min|dcp: post_place'), '1')
    assert 'NON SI DECIDE NIENTE: core' in wrong and 'strada B' not in wrong, wrong
    wrong = from_run(run(asked(8, 8) + built(64) + 'FNX|rapporti_errore|forma|il circuito non ha la forma chiesta, 1 core: core 1: coda 256 in lut, cassetta in lut, 14 stadi\nFNX|build|tempo_scaduto|1000min|dcp: post_place'), '1')
    assert 'NON SI DECIDE NIENTE: gli stadi' in wrong and 'strada B' not in wrong, wrong
    for what, said in (('forma', 'gli stadi'), ('taglia', 'core, memorie'), ('corsia', 'la corsia c\'è')):          # also when the circuit is whole: the reason is this, not a failed search
        wrong = from_run(run(asked(18, 18) + f'FNX|rapporti_errore|{what}|il circuito non ha la {what} chiesta\n' + final + numbers('190.0', routed, errors=1)), '1')
        assert f'NON SI DECIDE NIENTE: {said}' in wrong and 'si sono fermati a metà' not in wrong, wrong
    memory = asked(18, 18) + 'FNX|build|memoria_finita|300min|dcp: post_synth\nFNX|memoria_finita|build|Out of memory: Killed process 9 (vivado)'
    for text, wanted in ((memory, True), (memory.replace('build|memoria_finita', 'build|codice_1'), False), (memory.replace('build|memoria_finita', 'build|tempo_scaduto'), False)):
        said = from_run(run(text), '1')
        assert ('ci vuole una macchina con più memoria' in said and 'SENZA NUMERI: si corregge' in said) == wanted, said
    assert 'ne ha 64 o 324.' in from_run(run(asked(18, 18) + built(64) + final + numbers('190.0', routed)), '1')
    assert 'SENZA NUMERI: si corregge' in from_run(run(asked(18, 18) + 'FNX|build|codice_1|3min|dcp:'), '1')
    with tempfile.TemporaryDirectory() as d:
        name = os.path.join(d, 'corsa.txt')
        with open(name, 'w', encoding='utf-8') as f:
            f.write(run(good))
        assert main(['--corsa', name]) == from_run(run(good), '0') and main(['--corsa', name, '2']) == from_run(run(good), '2')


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


def check_clock():
    """the frequency asked for, and the clock of AWS"""
    grid = [150, 170, 185, 189, 190, 199, 200, 220, 240, 250, 260]
    for *n, h in itertools.product(grid, repeat=4):
        assert risposta(*n, h) == risposta(*n, h, clock=250, aws=250, passaggio='ok'), n
        for f in (170, 187.5, 200, 225):
            capped, r = [min(x, f) for x in n], risposta(*n, h, 1, clock=f, aws=250, passaggio='ok')
            up, low = 20 * capped[0] >= 19 * min(capped[1:]), 20 * capped[0] >= 19 * capped[1]        # the rule a second time
            wanted = V4 if low else INCERTO if up else SOTTO
            real = esito(*n)                                    # what it would be with nothing asked for: a V4 that is not one there is always said to be up to f
            assert r[1].startswith(wanted) and (wanted != SOTTO or real == SOTTO) and (wanted != V4 or real == V4 or r[1].startswith(f'V4 fino a {f:g} MHz: ')), (n, f, r)
            assert any(f'clock vero di questa v4: {min(*capped, h):g} MHz' in x and (AT_CLOCK in x) == (min(*capped, h) == f) for x in r), (n, f, r)
    for aws, crossing in ((249.9, 'ok'), (250, 'lento'), (215, 'lento')):
        for n in ((185, 200, 200, 200, 1), (200, 200, 200, 200, 1), (130, 200, 210, 120, 1, 110)):
            text = '\n'.join(risposta(*(*n, None)[:6], 200, aws, crossing))
            assert f'\n{OTHER}: non si paga niente' in text and 'strada B' not in text and 'non conta come tentativo' in text and ('250' in text) == (aws < 250) and ('FNX|passaggio' in text) == (crossing == 'lento'), text
    out = subprocess.run([sys.executable, os.path.abspath(__file__), '185', '200', '200', '200', '1', 'clock=200', 'aws=215', 'passaggio=lento'], capture_output=True, text=True, check=True).stdout
    assert out.strip() == '\n'.join(risposta(185, 200, 200, 200, 1, None, 200, 215, 'lento')), out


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
                             ((200, 200, 200, None), ['V4: ', 'questa v4: 200 MHz', 'non trovata fra i percorsi', 'almeno 140'], ['sotto i 140']),
                             ((130, 200, 200, None), ['SOTTO: ', 'questa v4: 130 MHz', 'sotto i 140'], ['almeno 140']),
                             ((125, 240, 120, 250), ['INCERTO: ', SCAMBIO_LENTO, 'proposta: ', '120 MHz'], ['Mirco']),
                             ((130, 200, 200, 190, 1), ['SOTTO: strada B'], ['seconda sintesi']), ((130, 200, 200, None, 1), ['SOTTO: strada B'], [HOST_NOTE]),
                             ((130, 200, 200, 120, 1), ["un'altra sintesi", HOST_NOTE], ['SOTTO: strada B']), ((130, 200, 200, 120, 2), ['SOTTO: strada B'], []), ((130, 200, 200, None, 2), ['SOTTO: strada B'], [HOST_NOTE]),
                             ((139.9, 140, 140, 140), ['V4: ', 'sotto i 140'], ['almeno 140']), ((140, 140, 140, 140), ['V4: ', 'almeno 140'], ['sotto i'])]:
        t = '\n'.join(risposta(*n))
        assert all(y in t for y in dentro) and not any(y in t for y in fuori), (n, t)
    # the memory changes neither the verdict nor the step, whatever it is; it is said when it is the slowest, and when it is under 95 % of C, also if something else is slower
    for *n, m in itertools.product(range(100, 291, 30), repeat=5):
        a, b, c = risposta(*n), risposta(*n, 0, m), min(n[1], n[2], 250)
        assert a[:3] == b[:3] and (MEMORY_FIRST in b) == (20 * min(m, 250) < 19 * c) and any(x.startswith(MEMORY_NOTE) for x in b) == (m < min(*n, 250)), (n, m, b)
        assert (HOST_NOTE in b) == (HOST_URAM in b) == (n[3] < 250 and n[3] < min(n[:3]) and n[3] <= m) and HOST_URAM not in a, (n, m, b)
        assert f'clock vero di questa v4: {min(*n, m, 250)} MHz' in '\n'.join(b) and ('memoria nelle URAM' in '\n'.join(x for x in b if 'clock vero' in x)) == (m == min(*n, m) < 250), (n, m, b)
    for n, dentro, fuori in [((230, 230, 230, 168, 0, 170), ['V4: ', HOST_NOTE, MEMORY_FIRST, "168 MHz, per porta dell'host"], [MEMORY_NOTE]),
                             ((160, 240, 240, 240, 0, 165), ['SOTTO: ', MEMORY_FIRST, '160 MHz, per solo v4'], [MEMORY_NOTE]),
                             ((230, 230, 230, 240, 0, 170), ['V4: ', MEMORY_NOTE, MEMORY_FIRST, '170 MHz, per memoria nelle URAM'], [HOST_NOTE, 'sotto i 140']),
                             ((230, 230, 230, 240, 0, 135), ['V4: ', MEMORY_FIRST, 'sotto i 140'], ['almeno 140']),
                             ((230, 230, 230, 240, 0, 225), ['V4: ', MEMORY_NOTE, '225 MHz'], [MEMORY_FIRST]), ((230, 230, 230, 240, 0, 260), ['230 MHz'], [MEMORY_FIRST, MEMORY_NOTE])]:
        t = '\n'.join(risposta(*n))
        assert all(y in t for y in dentro) and not any(y in t for y in fuori), (n, t)
    check_clock()
    # with a step that goes to road B it must not say the opposite two lines below
    for *n, k, m in itertools.product(range(100, 291, 38), range(100, 291, 38), range(100, 291, 38), range(100, 291, 38), range(3), range(100, 291, 38)):
        b = risposta(*n, k, m)
        slow, to_b = 20 * min(m, 250) < 19 * min(n[1], n[2], 250), 'strada B' in b[1]
        assert (MEMORY_FIRST in b, MEMORY_B in b) == (slow and not to_b, slow and to_b), (n, k, m, b)
    assert MEMORY_B in risposta(130, 200, 210, 150, 1, 110) and MEMORY_FIRST in risposta(130, 200, 210, 150, 0, 110)
    out = subprocess.run([sys.executable, os.path.abspath(__file__), '130', '200', '210', '120', '1', 'memoria=110'], capture_output=True, text=True, check=True).stdout
    assert out.strip() == '\n'.join(risposta(130, 200, 210, 120, 1, 110)), out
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
    extra = dict(x.split('=', 1) for x in args if '=' in x)
    args = [x for x in args if '=' not in x]
    assert len(args) in (4, 5) and args[4:] in ([], ['0'], ['1'], ['2']) and not set(extra) - set(EXTRA) and extra.get('passaggio', 'ok') in ('ok', 'lento'), __doc__
    n = [None if (i, x) == (3, '?') else float(x) for i, x in enumerate(args[:4])]
    m, clock, aws = (None if extra.get(k, '?') == '?' else float(extra[k]) for k in ('memoria', 'clock', 'aws'))
    assert all(x is None or 0 < x < 10000 for x in (*n, m, clock, aws)) and (clock is None or clock <= TETTO), __doc__
    out = risposta(*n, *map(int, args[4:] or ['0']), m, clock or TETTO, aws, extra.get('passaggio'))
    return '\n'.join(out + ['memoria nelle URAM non trovata fra i percorsi: il clock vero può essere più basso, si guardano le righe FNX|memorie'] * (extra.get('memoria') == '?'))


if __name__ == '__main__':
    if sys.argv[1:] == ['--prova']:
        prova()
    elif sys.argv[1:] == ['--tabella']:
        print(table() + '\n\n' + ORDER)
    else:
        print(main(sys.argv[1:]))
