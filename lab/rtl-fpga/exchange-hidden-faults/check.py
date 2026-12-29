"""The table of the 106 faults, made from saved runs, and the rules it must obey. It stops if one is broken.

Usage: check.py --plan                                   every fault is in a drill or in a reason (before running anything)
       check.py results.jsonl refutations.jsonl cross.jsonl storms.jsonl measured.jsonl [--table where.md]

Rules: 1. every fault of not_shown.txt has a row, and nobody else;
       2. the class is the worst one seen in a run: silent, mute, stops, times; or the class of a reason that no stimulus has proved wrong (refute.py);
       3. a fault that is silent or mute has a drill that sees it on one FPGA among fakes and that a program on the board can do. The drills `bus_` ask for something that only the shell
          can do: they do not count, and their faults go in the exceptions;
       4. a fault that changes only the times has a reason too, and stimuli that have not proved it wrong (TIMED in refute.py); one that stops has a reason why it cannot be silent (LOUD), read in the circuit;
       5. that drill has been run in every place and from both starts, and sees it in every run, except those `timing_`: these go by attempts, and the table says in how many runs out of how many;
       6. without its ingredient the drill does not see the fault, in any run;
       7. the runs are of the drills and of the circuit that are in the repository now;
       8. the runs of `run_drills.py --cross` are all there, and none shows something worse than the class of its fault; those that have not reached their moment (`missed`) say nothing, and are counted apart.
          The same for the storms (storm.py), that the right circuit must pass; and no storm or crossed drill that is not `bus_` sees an exception;
       9. the right circuit passes every drill, with and without the ingredient, with every FPGA in the place of the real one, from both starts, without a word from the referee of the bus; the drills that give impossible addresses (`nowhere`) may make it say only that;
       10. with the memory of the host as it was measured on the board and with registers as slow (`run_drills.py --measured`) the right circuit passes every drill in every place, and every fault that is silent or mute, and not
          among the exceptions, is still seen by a drill that is not `bus_`, and no exception is; without the ingredient nobody
          sees anything; the runs are those of all the drills, and none is worse than the class."""
import argparse
import collections
import gzip
import json
import re
import sys

import board as B
import drills
import refute
import run_drills
import storm

OTHERS = {**refute.STIMULI, **storm.STORMS}                             # they are in drills.DRILLS to be run, and are not drills
ORDER = ('silent', 'mute', 'stops', 'times', 'nothing')
CLASSES = dict(silent='valore sbagliato in silenzio', mute='tace quando dovrebbe dare un errore', stops='si blocca o accende un errore', times='cambia solo i tempi', nothing='non cambia niente che si possa vedere')
# silent or mute, and nobody can cause them on a real FPGA: why
EXCEPTIONS = {
    'exchange, a poll with SLVERR believed': 'solo il guscio può rispondere SLVERR con dati giusti',
    'exchange, a header with SLVERR believed': 'solo il guscio può rispondere SLVERR con dati giusti',
    'exchange, a line with SLVERR believed': 'solo il guscio può rispondere SLVERR con dati giusti',
    'exchange, writes in flight without a limit': 'serve che il guscio tenga in sospeso 64 scritture senza confermarle',
    'exchange, `idle` with lines queued for itself': 'il falso dura poche decine di cicli, e una lettura sulla scheda circa 240: quando la risposta arriva è già vero; si vede solo confrontando ciclo per ciclo con il circuito giusto (`clocks_half_status_while_lines_for_itself_wait`)',
}

# a fault that stops, or lights an error: why it cannot give a wrong value and say nothing. Read in the circuit; the crossed runs look for the contrary
LOUD = {
    'core, host: lettura in corsa segnalata': 'il guasto accende soltanto un errore: nessun valore cambia',
    'core, ingressi fermi aspettati': 'aspetta ingressi che nessuno manda: può solo fermarsi',
    'exchange, bell of another session': 'il campanello vecchio fa leggere righe non scritte, o credere libero un posto che non lo è: il CRC è calcolato quando la riga entra, e la testata porta sessione e posizione: chi riceve rifiuta il messaggio e lo rilegge',
    'exchange, false error 6: who went ahead stays marked': 'il guasto accende soltanto un errore: nessun valore cambia',
    'exchange, outgoing buffer without margin': 'le righe riscritte prima di uscire non tornano con il loro CRC: il CRC è calcolato quando la riga entra, e la testata porta sessione e posizione: chi riceve rifiuta il messaggio e lo rilegge',
    'exchange, a wrong lot starts again halfway': "la prima riga sbagliata accende l'errore 4 in ogni caso, prima che il guasto conti",
    'exchange, the lines of a discarded lot stay in the buffer': "c'è già l'errore 4 (o 3, se il destinatario è spento) del lotto scartato, e il lotto dopo parte con righe non sue: il CRC è calcolato quando la riga entra, e la testata porta sessione e posizione: chi riceve rifiuta il messaggio e lo rilegge",
    'exchange, message without room in the ring': 'riscrive righe non ancora lette: il CRC è calcolato quando la riga entra, e la testata porta sessione e posizione: chi riceve rifiuta il messaggio e lo rilegge',
    'exchange, the credits alone leave only when there are no lots': 'i crediti partono più tardi o mai: può solo far aspettare',
    'exchange, the credits for who has no room stop the others': 'i crediti partono più tardi o mai: può solo far aspettare',
    'core, raccolta: fine del periodo e ultimo passo insieme': "la raccolta resta avanti di un periodo per sempre, finché toglie un valore che non c'è ancora: errore 6 della macchina",
    'core, agenda: due periodi avanti': 'il conto dei periodi avanti fa il giro e la macchina crede di essere più indietro: può solo aspettare di più',
    'ours, 16 bits of the position in the ring': "dopo 65.536 righe chi manda crede che l'anello sia pieno per sempre, e non manda più niente: può solo fermarsi",
    'exchange, the reader does not go round the participants': 'legge sempre dallo stesso: può solo far aspettare gli altri',
    'exchange, WLAST out of place': 'il guscio rifiuta la scrittura con SLVERR: errore 1',
    'exchange, the polls always go before the lines': 'le righe si leggono più tardi o mai: può solo far aspettare',
    'exchange, more than 8 polls': 'due letture dei campanelli in volo con lo stesso numero, e i conti delle letture che sbagliano: ogni risposta è una riga di campanelli intera, letta allo stesso indirizzo, quindi un campanello può essere vecchio ma non di un altro. Vale finché il guscio non tiene in sospeso più di 32 letture (AWS ne dichiara 32): oltre, anche `stopped` potrebbe dire il falso',
    'exchange, address of the bell aligned to 64 bytes': "se il guscio rifiuta la scrittura c'è l'errore 1; se la accetta cambia solo l'indirizzo detto, non i byte scritti",
}


def stop(text):
    raise SystemExit('check: ' + text)


def plan():
    seen = {f for d in drills.DRILLS.values() for f in d.sees}
    for f in (*seen, *refute.REASONS):
        if f not in B.HIDDEN:
            stop(f'{f} is not one of the {len(B.HIDDEN)}')
    if seen & set(refute.REASONS) != set(refute.TIMED):
        stop(f'seen by a drill and with a reason too: {seen & set(refute.REASONS) ^ set(refute.TIMED)}')
    missing = [f for f in B.HIDDEN if f not in seen and f not in refute.REASONS]
    if missing:
        stop(f'{len(missing)} faults with neither a drill nor a reason: {missing}')
    alone = [f for f in refute.REASONS if not any(f in s.against for s in refute.STIMULI.values())]
    if alone:
        stop(f'a reason that nobody tries to refute: {alone}')


def right_circuit(rows, kinds=('right', 'cut')):
    done = collections.defaultdict(set)
    for x in rows:
        if not x['fault']:
            if not run_drills.good(x):
                stop(f'the right circuit does not pass {x["drill"]} ({x["kind"]}, real {x["real"]}, seed {x["seed"]}, run {x["run"]}): {x["text"] or x["referee"]}')
            done[x['drill'], x['kind']].add((x['real'], x['run']))
    for name, d in drills.DRILLS.items():
        if name not in OTHERS:
            for kind in kinds:
                missing = {(r, s) for r in range(d.F) for s in run_drills.STARTS} - done[name, kind]
                if missing:
                    stop(f'{name} ({kind}): never on the right circuit with (real FPGA, first run) = {sorted(missing)}')


def table(rows, tries):
    right_circuit(rows)
    verdicts, out = refute.verdict(tries), {}
    for f in B.HIDDEN:
        if f in refute.REASONS:
            kind, bad = verdicts[f]
            if bad:
                stop(f'{f}: {bad}')
        if f in refute.REASONS and f not in refute.TIMED:
            if (kind == 'mute') != (f in EXCEPTIONS):
                stop(f'{f} is {kind}, and {"" if f in EXCEPTIONS else "not "}among the exceptions')
            mine = [x for x in tries if x['fault'] == f]
            out[f] = dict(kind=kind, drill=', '.join(sorted({x['stimulus'] for x in mine})), runs=f'nessuna su {len(mine)}', text=refute.REASONS[f][1], reason=True)
            continue
        found = []
        for name, d in drills.DRILLS.items():
            if f in d.sees:
                with_it, without = ([x for x in rows if x['fault'] == f and x['drill'] == name and x['kind'] == k] for k in ('faults', 'cut'))
                hits = [x for x in with_it if x['seen'] not in (None, 'missed')]
                for x, blind in ((with_it, d.blind), (without, ())):
                    missing = {(r, s) for r in range(d.F) for s in run_drills.STARTS if r not in blind} - {(z['real'], z['run']) for z in x}
                    if missing:
                        stop(f'{f}: {name} ({"faults" if x is with_it else "cut"}) has never been run on it with (real FPGA, first run) = {sorted(missing)}')
                if any(x['seen'] for x in without):
                    stop(f'{f}: {name} sees it even without its ingredient')
                if not hits or len(hits) < len(with_it) and not name.startswith('timing_'):
                    stop(f'{f}: {name} sees it in {len(hits)} runs out of {len(with_it)}')
                worst = min(hits, key=lambda x: (ORDER.index(x['seen']), x['seed'], x['real']))
                found.append(dict(kind=worst['seen'], drill=name, runs=f'{len(hits)} su {len(with_it)}', text=f'{worst["text"]} (FPGA {worst["real"]}, seme {worst["seed"]}, corsa {worst["run"]})', reason=False))
        if not found:
            stop(f'{f}: no row')
        worst = min(found, key=lambda x: ORDER.index(x['kind']))
        if worst['kind'] in ('silent', 'mute'):
            for_real = [x for x in found if not x['drill'].startswith('bus_')]
            if not for_real and f not in EXCEPTIONS:
                stop(f'{f} is {worst["kind"]}, and no drill sees it that can be done on a real FPGA')
            if for_real and f in EXCEPTIONS:
                stop(f'{f} is among the exceptions, and {for_real[0]["drill"]} sees it')
        if (worst['kind'] == 'stops') != (f in LOUD):
            stop(f'{f} is {worst["kind"]}, and there is {"a" if f in LOUD else "no"} reason why it cannot be silent')
        if (worst['kind'] == 'times') != (f in refute.TIMED):
            stop(f'{f} is {worst["kind"]}, and there is {"a" if f in refute.TIMED else "no"} reason why only the times change')
        out[f] = worst
    return out


def kind_of(x):
    """a register that says something false is not `mute` if in that run an error is lit (Play.errors): somebody has been told"""
    lit = re.search(r'machine errors (0x[0-9a-f]+), exchange errors (0x[0-9a-f]+)', x['text'] or '')
    return 'stops' if x['seen'] == 'mute' and lit and any(int(e, 16) for e in lit.groups()) else x['seen']


def no_worse(t, x):
    kind = kind_of(x)
    if kind not in (None, 'missed') and ORDER.index(kind) < ORDER.index(t[x['fault']]['kind']):
        stop(f'{x["fault"]} is `{t[x["fault"]]["kind"]}`, and in {x["drill"]} it is worse: {kind}, {x["text"]}')


def as_on_the_board(t, rows):
    """how many silent or mute faults are seen"""
    right_circuit(rows)
    ran, seen = collections.defaultdict(set), collections.Counter()
    for x in rows:
        if not x['measured']:
            stop('a run that is not with the memory of the board')
        if x['fault']:
            ran[x['drill'], x['fault'], x['kind']].add((x['real'], x['run']))
        if x['kind'] == 'faults':
            no_worse(t, x)
            seen[x['fault']] += x['seen'] not in (None, 'missed') and not x['drill'].startswith('bus_')
        if x['kind'] == 'cut' and x['fault'] and x['seen']:
            stop(f'with the memory of the board {x["drill"]} sees {x["fault"]} even without its ingredient')
    for name, d in drills.DRILLS.items():
        for f in d.sees:
            for kind in ('faults', 'cut'):
                missing = {(r, s) for r in range(d.F) for s in run_drills.STARTS if kind == 'cut' or r not in d.blind} - ran[name, f, kind]
                if missing:
                    stop(f'{name} ({kind}) has never been run on {f} with the memory of the board and (real FPGA, first run) = {sorted(missing)}')
    known = [f for f in EXCEPTIONS if seen[f]]
    if known:
        stop(f'among the exceptions, and seen with the memory of the board: {known}')
    unseen = [f for f, x in t.items() if x['kind'] in ('silent', 'mute') and f not in EXCEPTIONS and not seen[f]]
    if unseen:
        stop(f'with the memory of the board nobody sees {unseen}')
    return sum(x['kind'] in ('silent', 'mute') and f not in EXCEPTIONS for f, x in t.items())


def crossed(t, others, storms):
    names = [n for n in drills.DRILLS if n not in OTHERS and run_drills.crossed(n)]
    missing = {(n, f) for f, x in t.items() if x['kind'] != 'silent' for n in names if f not in drills.DRILLS[n].sees} - {(x['drill'], x['fault']) for x in others if x['kind'] == 'cross'}
    if missing:
        stop(f'{len(missing)} crossed runs are missing, for example {min(missing)}')
    done = collections.defaultdict(set)
    for x in storms:
        if not x['fault'] and (x['seen'] or x['referee']):
            stop(f'the right circuit does not pass {x["drill"]}, seed {x["seed"]}: {x["text"] or x["referee"]}')
        done[x['fault'], x['drill']].add(x['seed'])
    few = [(f, n) for f in (None, *(f for f, x in t.items() if x['kind'] != 'silent')) for n in storm.STORMS if len(done[f, n]) < storm.AT_LEAST]
    if few:
        stop(f'{len(few)} storms are missing, for example {few[0]}')
    for x in others + [x for x in storms if x['fault']]:
        no_worse(t, x)
        if x['fault'] in EXCEPTIONS and x['seen'] not in (None, 'missed') and not x['drill'].startswith('bus_'):
            stop(f'{x["fault"]} is among the exceptions, and {x["drill"]} sees it: {x["text"]}')
    return len(others), sum(x['seen'] == 'missed' for x in others)


def markdown(t):
    count = collections.Counter(x['kind'] for x in t.values())
    lines = ['# I 106 guasti, uno per uno', '', 'Scritta da `check.py` con le corse salvate in `lab/rtl-fpga/exchange-hidden-faults/results/`: non si tocca a mano.', '',
             '| classe | quanti |', '|---|---|', *(f'| {CLASSES[k]} | {count[k]} |' for k in ORDER), f'| totale | {len(t)} |', '']
    for k in ORDER:
        lines += [f'## {CLASSES[k][0].upper()}{CLASSES[k][1:]} ({count[k]})', '',
                  '| guasto | prova | corse che lo vedono | che cosa si vede |' if not all(x['reason'] for x in t.values() if x['kind'] == k) else '| guasto | prove fatte per smentire | corse | ragione |', '|---|---|---|---|']
        for f, x in t.items():
            if x['kind'] == k:
                what = ('ragione: ' if x['reason'] else '') + x['text'] + (f' **Eccezione:** {EXCEPTIONS[f]}.' if f in EXCEPTIONS else '') + (f' **Perché non può tacere:** {LOUD[f]}.' if f in LOUD else '') + (f' **Perché cambiano solo i tempi:** {refute.TIMED[f]}' if f in refute.TIMED else '')
                lines.append('| ' + ' | '.join(z.replace('|', '\\|') for z in (f, x['drill'], x['runs'], what)) + ' |')
        lines.append('')
    return '\n'.join(lines)


def read(name):
    with (gzip.open if name.endswith('.gz') else open)(name, 'rt', encoding='utf-8') as f:
        return [json.loads(x) for x in f]


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('results', nargs='?')
    p.add_argument('refutations', nargs='?')
    p.add_argument('cross', nargs='?')
    p.add_argument('storms', nargs='?')
    p.add_argument('measured', nargs='?')
    p.add_argument('--plan', action='store_true')
    p.add_argument('--table')
    a = p.parse_args()
    plan()
    if a.plan:
        sys.exit(print(f'ok: {len(B.HIDDEN)} faults, {len(B.HIDDEN) - len(refute.REASONS) + len(refute.TIMED)} in {len(drills.DRILLS) - len(OTHERS)} drills, {len(refute.REASONS) - len(refute.TIMED)} with only a reason and {len(refute.STIMULI)} stimuli against it'))
    if not a.measured:
        p.error('the five files are needed')
    rows, tries, others, storms, board = (read(x) for x in (a.results, a.refutations, a.cross, a.storms, a.measured))
    old = {x['version'] for x in rows + tries + others + storms + board} - {drills.version()}
    if old:
        stop(f'runs of another version of the drills or of the circuit: {old}, today it is {drills.version()}. If nothing has changed, look at F2X_BUILD: its folder must come before that of the repository in alphabetical order (README.md)')
    t = table(rows, tries)
    if any(x['measured'] for x in rows):
        stop('runs with the memory of the board among the others')
    harm = as_on_the_board(t, board)
    n, missed = crossed(t, others, storms)
    if a.table:
        with open(a.table, 'w', encoding='utf-8') as f:
            f.write(markdown(t))
    print('ok:', ', '.join(f'{n} {k}' for k, n in collections.Counter(x['kind'] for x in t.values()).items()), f'-- {len(t)} faults; {n} crossed runs, {missed} of them without reaching the moment; {len(storms)} storms; with the memory of the board {harm} silent or mute faults are still seen')
