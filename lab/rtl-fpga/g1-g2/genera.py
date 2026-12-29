"""G1 (PIANO-v4 fase 5): generatore del guscio dal FNX-IR.

Dal chip (Verilog, con il convertitore della fase 1, o un file `.fnx` v0) fa:
- il programma del motore e il file `.fnxm` (programma.py: compilatore e motore della fase 2 usati da fuori);
- `guscio_TOP.sv`: un modulo con lo stesso nome e le stesse porte (nomi, ordine, larghezze anche oltre 64 bit,
  intervalli, segno) del chip; a ogni fronte di salita del clock passa gli ingressi al motore con la DPI-C, fa un Vcycle
  e mette sulle porte di uscita il valore dei registri dopo il fronte (con `<=`, o con `=` se nel chip quell'uscita
  cambia con `=`); si ferma con un messaggio se il banco scrive o forza un'uscita da fuori;
- `guscio_TOP.cpp`: le funzioni DPI-C proprie del chip, sopra la parte comune (guscio_comune.cpp) e la ricerca dei nomi
  (nomi.cpp, G2).

Cosa copre (G1) e cosa no:
- un clock (FNX-IR v0: `clock NOME`), reset sincrono come ingresso normale. More clocks and asynchronous resets with `--clock`, or
  with an FNX-IR v2 (multi_clock.py). Without them, con `--verilog` un blocco con
  più di un fronte (`always @(posedge clk or posedge rst)`) ferma il generatore, anche su un registro interno.
- uscite che nel FNX-IR sono un registro (`out NOME %r`, %r dichiarato con `reg`): esatte dopo ogni fronte; uscite che
  sono una costante (`out NOME %c`, %c = `const`): la costante, controllata a ogni fronte. Ogni altra uscita (logica fra registri e
  porta, uscita che dipende da un ingresso dello stesso ciclo, filo) è G3: il generatore si ferma e le elenca; con
  `--senza NOME,...` le lascia a X (scritto nel modulo e nel resoconto).
- segno e intervallo delle porte (`[0:7]`, `[8:1]`): il FNX-IR non li porta, quindi si leggono dal sorgente con Verilator (`--json-only`, strumento
  usato così com'è, come `n5-clock/fnxir2/forme_negedge.py`): una porta `signed` nel chip è `signed` nel guscio. Con
  `--fnx` serve anche `--verilog` (per segno e intervalli), oppure `--nessun-segno` per dire che nessuna porta ha segno
  e che tutte hanno l'intervallo [w-1:0].
- ordine delle porte: con `--verilog` quello del sorgente (l'albero di Verilator le dà in quell'ordine), quindi
  un'istanza con le porte per posizione va (revisore esterno del giro 4); con il solo `--fnx` e `--nessun-segno`
  l'ordine è clock, ingressi, uscite, e si collega solo per nome. Il guscio è per i valori dei parametri con cui il
  chip è stato convertito: li dichiara, e un `#(...)` che ne cambia uno non si costruisce.
- ingressi del FNX-IR che il programma del motore non ha (non usati dal chip): la porta c'è, il valore non si passa.
- quello che il convertitore accetta ma dice che nel motore va diverso (avvisi H6/H6-ter di memorie e array con un
  indice che può uscire, asserzioni concorrenti `verif.*` perse): il generatore si ferma e lo elenca; con
  `--accetta-rapporto` fa il guscio e lo scrive nel resoconto e nel modulo. Lo stesso per quello che il convertitore
  accetta senza dirlo e G1 trova nell'albero di Verilator (controlla_albero): un bit o un pezzo di un vettore scelto
  con un indice che può uscire, `unique`/`unique0`/`priority` e `// synopsys full_case parallel_case`. Con `--fnx`
  (anche insieme a `--verilog`) il rapporto del convertitore non c'è; i controlli del sorgente ci sono con `--verilog`.
- prima di scrivere il guscio, con `--verilog`, il chip in Verilator contro il suo FNX-IR nell'interprete della fase 1,
  con ingressi a caso (`--cicli-confronto`, 8000 di serie; confronto_casuale.py; con 2000 un timer che scatta ogni
  300 cicli si prendeva 14 volte su 20 semi, con 8000 10 su 10, e PicoRV32 costa 130 s invece di 107: revisori dei
  giri 13 e 14): il confronto della fase 1, che dietro
  il guscio non c'era, prende anche quello che il convertitore traduce diverso senza dirlo (revisori del giro 10). Alla
  prima differenza il generatore si ferma; `--senza-confronto` lo salta, scritto nel resoconto e nel modulo.

Uso: venv/bin/python -I genera.py --top TOP (--verilog FILE... [--fnx FILE | --clock NAME=PERIOD[@PHASE]...] | --fnx FILE --nessun-segno) -o CARTELLA
     [-I FOLDER] [-D NAME[=VALUE]] [--senza A,B] [--F N] [--backdoor [--firtool-names FILE.json]] [--rapporto FILE.json] [--accetta-rapporto] [--cicli-confronto N | --senza-confronto]
Scrive in CARTELLA: TOP.fnx, TOP.fnxm, guscio_TOP.sv, guscio_TOP.cpp, guscio_TOP.txt (resoconto). With --backdoor also names_TOP.json (the names that
a bench reaches).
"""
import argparse
import contextlib
import hashlib
import json
import os
import re
import signal
import resource
import shutil
import subprocess
import sys
import tempfile
import threading
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import cone as CO  # noqa: E402
import deposit_check as DC  # noqa: E402
import early_reads as ER  # noqa: E402
import confronto_casuale as CC  # noqa: E402
import directives as D  # noqa: E402
import multi_clock as MC  # noqa: E402
import programma as PR  # noqa: E402
from directives import DESIGN_ELEMENTS, ErroreGuscio  # noqa: E402

NOME_OK = re.compile(r'[A-Za-z_][A-Za-z0-9_$]*\Z')
RISERVATI = re.compile(r'fnx_')            # nomi interni del modulo generato


def testo_c(s):
    """stringa C (e SystemVerilog) sicura: ogni byte fuori da [A-Za-z0-9_./$:-] in ottale (revisione gstack del giro 1:
    un nome con `\\` o `"` cambiava il nome o il codice generato)."""
    out = []
    for b in s.encode('utf-8', 'surrogatepass'):
        c = chr(b)
        out.append(c if re.match(r'[A-Za-z0-9_./$:-]', c) else f'\\{b:03o}')
    return '"' + ''.join(out) + '"'


CARTELLE_IN_PIU = []   # -I di genera.py, prima delle cartelle dei file del chip (revisione da capo, BASSO R3)
# il preprocessore come nel banco con `--binary` (che vuol dire anche `--timing`): `VERILATOR_TIMING` definita (revisore
# esterno del giro 24, BASSO: senza, il convertitore prendeva l'altro ramo e il guscio si fermava sempre); un banco con
# `--no-timing` ferma il guscio con il nome della macro
TEMPO_BANCO = ['--timing']


def _verilator():
    """Verilator's program without its Perl launcher, for the runs with no C++ build (-E, --json-only, --cc): the
    launcher sets VERILATOR_ROOT, raises the stack limit (main does it) and starts it (same output on `-E -P` and
    `-E --dump-defines`, MISURATO), and it is most of the time of a preprocessor run (114 ms with it, 7 ms without), and genera.py makes hundreds."""
    base = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'inst')
    os.environ['VERILATOR_ROOT'] = os.path.realpath(os.path.join(base, 'share', 'verilator'))
    return os.path.join(base, 'bin', 'verilator_bin')


def _cartelle(file_v):
    """-I date a genera.py, poi la cartella di lavoro, come le cerca Verilator 5.054 (prima le -I, poi la cartella di
    lavoro: provato con lo stesso header in tutte e due); poi, solo se lì non c'è, le cartelle dei file del chip, che
    Verilator non guarda (revisore esterno del giro 23, MEDIO: con `./cfg.vh` e `rtl/cfg.vh` diversi e nessuna -I il
    chip leggeva `./cfg.vh`, genera.py `rtl/cfg.vh`)."""
    # as they are given, and `.` for the working folder: `__FILE__ shows them (round 36, MEDIUM)
    dirs = list(dict.fromkeys([*CARTELLE_IN_PIU, '.', *sorted({os.path.dirname(x) or '.' for x in file_v})]))
    return [f'-I{c}' for c in dirs]


def _primo_errore(err):
    """Il primo `%Error` di Verilator e le righe che lo seguono (non la coda, che taglia il nome del file)."""
    k = err.find('%Error')
    return (err[k:] if k >= 0 else err)[:500]


def testo_unico(file_v, cartella, top):
    """Tutti i file del chip passati una volta dal preprocessore di Verilator, in un solo file con le righe `line (i
    messaggi nominano i file veri). Questo testo va al convertitore, all'albero di Verilator e al confronto: tutti
    vedono lo stesso chip, con le macro e gli `include` come li vede Verilator, e i file come una sola unità di
    compilazione come nel banco (revisione da capo, ALTO R1: circt-verilog prendeva i file uno per uno, e una macro
    definita in un file e provata in un altro dava un ramo diverso nel FNX-IR, chip q 42, guscio q 41 senza avvisi).
    -> (percorso del testo, file letti da Verilator)."""
    verilator = _verilator()
    r = subprocess.run([verilator, '-E', *TEMPO_BANCO, '-Wno-fatal', *_cartelle(file_v), *file_v], capture_output=True, text=True)
    if r.returncode:
        raise ErroreGuscio(f'Verilator -E (testo del chip) si è fermato: {_primo_errore(r.stderr)}')
    testo = r.stdout
    if '`begin_keywords' in testo:
        # il convertitore vuole il file che comincia con `begin_keywords` (Q2f-bis, fase1/fnxir/converti.py), e
        # `verilator -E` mette prima una riga `line (revisore gstack del giro 23, MEDIO: un chip che passava si fermava
        # sempre). Se il convertitore accetta i file veri (tutti cominciano con la stessa versione), il testo unico ha
        # una sola `begin_keywords` in testa e una sola `end_keywords` in fondo; le righe tolte restano vuote
        lingua = PR.converti._lingua_begin_keywords(file_v)
        if not lingua:
            raise ErroreGuscio('`begin_keywords solo in un include: non supportato (Q2f-bis)')
        versione = lingua[1]
        testo = re.sub(r'^[ \t]*`(?:begin_keywords[ \t]+"[^"]*"|end_keywords)[ \t]*$', '', testo, flags=re.M)
        testo = f'`begin_keywords "{versione}"\n{testo}`end_keywords\n'
    os.makedirs(cartella, exist_ok=True)
    out = os.path.join(cartella, f'chip-{top}.e.v')
    with open(out, 'w') as fh:
        fh.write(testo)
    letti = []
    for m in re.finditer(r'^`line \d+ "((?:\\.|[^"\\])*)"', r.stdout, re.M):
        f = m.group(1).replace('\\"', '"').replace('\\\\', '\\')
        if os.path.isfile(f) and os.path.abspath(f) not in letti:
            letti.append(os.path.abspath(f))
    return out, letti


def porte_da_verilog(file_v, top, more_edges=False):
    """-> ({porta: (signed, intervallo)} nell'ordine del sorgente, uscite che cambiano con `=` (uscite_bloccanti)),
    dall'albero di Verilator (`--json-only`) del modulo `top`; intervallo = (sinistra, destra) come scritto nel sorgente
    (`[0:7]`, `[8:1]`, anche attraverso typedef, enum, parametri di tipo), o None per 1 bit senza intervallo (le porte
    struct e a più dimensioni le ferma prima il convertitore). Porte ANSI (`varType PORT`) e alla vecchia maniera
    (`output [7:0] q; reg [7:0] q;`: `varType VAR`), tutte con `isPrimaryIO` (revisori del giro 2). more_edges: see uscite_bloccanti."""
    verilator = _verilator()
    with tempfile.TemporaryDirectory() as d:
        r = subprocess.run([verilator, '--json-only', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', top,
                            *SOURCE_TREE, '-Mdir', d, *_cartelle(file_v), *file_v], capture_output=True, text=True)
        if r.returncode:
            raise ErroreGuscio(f'Verilator --json-only (segno delle porte) si è fermato: {r.stderr[-500:]}')
        albero = json.load(open(os.path.join(d, f'V{top}.tree.json')))
        source = [x for x in os.listdir(d) if x.endswith('_cellsort.tree.json')]
        if len(source) != 1:
            raise ErroreGuscio('Verilator did not write its tree of the source (form not proven)')
        source = json.load(open(os.path.join(d, source[0])))
    # names with an index written as one escaped name (`\\count_reg[0] ` of a netlist): not an instance array
    escaped = {x for f in file_v for x in re.findall(r'\\(\S+\[-?\d+\])(?=\s)', open(f, errors='surrogateescape').read())}
    tipi, moduli, others = {}, [], []

    def visita(n):
        if isinstance(n, dict):
            if 'addr' in n and n.get('type', '').endswith('DTYPE'):
                tipi[n['addr']] = n
            if n.get('type') == 'MODULE':
                moduli.append(n)
            elif n.get('type') in ('IFACE', 'PACKAGE'):
                others.append(n)
            for v in n.values():
                visita(v)
        elif isinstance(n, list):
            for v in n:
                visita(v)
    visita(albero)
    cima = [m for m in moduli if m.get('name') == top]
    if len(cima) != 1:
        raise ErroreGuscio(f'segno delle porte: {len(cima)} moduli {top} nell\'albero di Verilator')
    porte, enums = {}, {}
    packages = _package_names(albero)
    for n in cima[0].get('stmtsp', []):          # le porte sono dichiarazioni dirette del modulo
        if isinstance(n, dict) and n.get('type') == 'VAR' and n.get('isPrimaryIO'):
            # un tipo con nome (typedef, anche in un package o uno dentro l'altro; enum; parametro di tipo) non ha
            # l'intervallo: si segue fino al tipo che lo ha (revisori del giro 3). REFDTYPE e PARAMTYPEDTYPE hanno in
            # dtypep il tipo già risolto, ENUMDTYPE ha in refDTypep il tipo di base.
            tipo, segno, visti = tipi.get(n.get('dtypep'), {}), False, set()
            while tipo and not tipo.get('range') and tipo.get('addr') not in visti:
                visti.add(tipo.get('addr'))
                segno = segno or bool(tipo.get('signed'))
                t = tipo.get('type')
                if t in ('REFDTYPE', 'PARAMTYPEDTYPE'):
                    dopo = tipo.get('dtypep') if tipo.get('dtypep') != tipo.get('addr') else tipo.get('refDTypep')
                elif t == 'ENUMDTYPE':
                    dopo = tipo.get('refDTypep')
                else:
                    break
                tipo = tipi.get(dopo, {})
            segno = segno or bool(tipo.get('signed'))
            e = _enum_port_type(n, tipi, packages)
            if e:
                enums[n['name']] = e
            m = re.fullmatch(r'(-?\d+):(-?\d+)', str(tipo.get('range') or ''))
            porte[n['name']] = (segno, (int(m.group(1)), int(m.group(2))) if m else None)
    # an interface is part of the chip as a module is, and so are the functions of a package that the chip calls (round 40, HIGH)
    chip = moduli + [m for m in others if m['type'] == 'IFACE']
    functions = {f.get('addr'): (m, f) for m in others if m['type'] == 'PACKAGE' for f in _nodi(m.get('stmtsp'), ('FUNC', 'TASK'))}
    todo, called = list(chip), []
    while todo:
        for r in _nodi(todo.pop(), ('FUNCREF', 'TASKREF', 'METHODCALL')):
            if r.get('taskp') in functions:
                m, f = functions.pop(r['taskp'])
                called.append({'type': 'PACKAGE', 'name': m.get('name'), 'stmtsp': [f]})
                todo.append(f)
    chip += called
    for m in chip:          # the converter forgets the delay of a net (round 39, HIGH; the other delays stop it)
        for n in [*(x for x in _nodi(m.get('stmtsp'), ('VAR',)) if x.get('delayp')),
                  *(x for x in _nodi(m.get('stmtsp'), ('ASSIGNW',)) if any(True for _d in _nodi(x.get('timingControlp'), ('DELAY',))))]:
            raise ErroreGuscio(f'{m["type"].lower()} {m.get("name")}: a delay on a net or on an assign ({n.get("name") or n.get("loc")}): the wrapper has no '
                               f'delays inside a cycle')
    released = _released(cima[0], chip)
    if released:        # the engine and the FNX-IR have no z: with a pull-up in the bench the chip gives 1, the wrapper 0
        raise ErroreGuscio(f'output {", ".join(released)} can be z (tri-state): the wrapper always drives its outputs')
    if more_edges:
        _arrays_with_reset(chip, tipi)
    return porte, uscite_bloccanti(cima[0], moduli, more_edges), controlla_albero(chip, tipi), \
        {**internals(albero, top, tipi, packages, escaped), 'enums': enums, 'effects': effects(chip), 'declared': source_names(source),
         'initial': _initial_registers(cima[0], moduli),
         'continuous': {n: v for n, v in _continuous(cima[0], source, top).items() if n in porte}}


def _released(cima, modules):
    """The outputs of cima that can take a z: from a constant with a z, or from bufif/notif, through assignments, the
    branches of `?:`, slices, concatenations and ports. A z that logic reads is no z any more, and the ones in a casez or
    in a comparison are patterns."""
    Z = 'z'
    to = {}     # {variable: the ones that take its value as it is}

    def parts(e):
        if isinstance(e, list):
            return [y for x in e for y in parts(x)]
        if not isinstance(e, dict):
            return []
        t = e.get('type')
        if t == 'CONST':
            return [Z] if re.search(r"'s?[bodh]?[\da-f_x]*z", str(e.get('name')).lower()) else []
        if t in RIF:
            return [e.get('varp')]
        if t.startswith(('BUFIF', 'NOTIF')):
            return [Z]
        inside = {'COND': ('thenp', 'elsep'), 'SEL': ('fromp',), 'ARRAYSEL': ('fromp',)}.get(t)
        if inside is None and t in ('CONCAT', 'REPLICATE', 'EXTEND', 'EXTENDS', 'CCAST', 'CAST', 'SIGNED', 'UNSIGNED', 'FUNCREF', 'EXPRSTMT'):
            inside = [k for k in e if isinstance(e[k], list)]
        if inside is None and 'EQ' not in t:        # Verilator writes `c ? 1'b0 : 1'bz` as `1'bz & ~c`
            return [Z for v in e.values() if isinstance(v, list) and Z in parts(v)]
        return [y for k in inside or () for y in parts(e.get(k))] + ([e.get('taskp')] if t == 'FUNCREF' else [])
    for m in modules:
        for a in _nodi(m.get('stmtsp'), ('ASSIGNW', 'ASSIGN', 'ASSIGNDLY')):
            for x in parts(a.get('rhsp')):
                to.setdefault(x, set()).update(y.get('varp') for y in _nodi(a.get('lhsp'), RIF))
        for a in _nodi(m.get('stmtsp'), ('PULL',)):       # pullup, pulldown: weaker than any driver of the bench
            to.setdefault(Z, set()).update(y.get('varp') for y in _nodi(a.get('lhsp'), RIF))
        for pin in _nodi(m.get('stmtsp'), ('PIN',)):
            for x in parts(pin.get('exprp')):
                to.setdefault(x, set()).add(pin.get('modVarp'))
                to.setdefault(pin.get('modVarp'), set()).add(x)
        for f in _nodi(m.get('stmtsp'), ('FUNC',)):
            for v in _nodi(f, ('VAR',)):
                to.setdefault(v.get('addr'), set()).add(f.get('addr'))
    seen, todo = set(), [Z]
    while todo:
        x = todo.pop()
        if x not in seen:
            seen.add(x)
            todo += to.get(x, ())
    return sorted(n['name'] for n in cima.get('stmtsp', []) if isinstance(n, dict) and n.get('type') == 'VAR'
                  and n.get('direction') == 'OUTPUT' and n.get('addr') in seen)


def _path(name):
    """a name inside the chip, the same from the FNX-IR and from Verilator's tree"""
    for a, b in (('__BRA__', '['), ('__KET__', ']'), ('__DOT__', '.')):
        name = name.replace(a, b)
    return re.sub(r'\W+', '/', name).strip('/')


def _initial_registers(cima, modules):
    """The paths of the variables that an `initial` block gives a value (comb_at_zero)."""
    by_address, got = {m.get('addr'): m for m in modules}, []
    names = {m.get('addr'): {v.get('addr'): v.get('name') for v in _nodi(m.get('stmtsp'), ('VAR',))} for m in modules}

    def walk(m, path):
        for i in _nodi(m.get('stmtsp'), ('INITIAL',)):
            got.extend(_path(path + names[m['addr']].get(x.get('varp'), '')) for x in _nodi(i, RIF) if x.get('access') in ('WR', 'RW'))
        for c in _nodi(m.get('stmtsp'), ('CELL',)):
            if c.get('modp') in by_address:
                walk(by_address[c['modp']], f'{path}{c.get("name")}/')
    walk(cima, '')
    return set(got)


def _continuous(cima, source, top):
    """{output: True if it is a constant} for the outputs driven by an `assign` or by an instance: the wrapper drives
    them with an `assign` too. With --public-flat-rw Verilator starts the others at 0 and a bench sees them change at
    time 0, while an `assign` of a constant is there from the start (round 35, MEDIUM: chip 1 edge of a `ready` from a
    register, wrapper 0). The tree of the source has them all; in the elaborated one `assign x = 1` is no `assign`."""
    ports = {n.get('addr'): n.get('name') for n in cima.get('stmtsp', []) if isinstance(n, dict)}
    source = {r.get('name') for m in _nodi(source, ('MODULE',)) if _module_name(m) == top
              for a in _nodi(m.get('stmtsp'), ('ASSIGNW',)) for r in _nodi(a.get('lhsp'), ('PARSEREF', 'VARREF'))}
    driven = {ports.get(r.get('varp')) for a in _nodi(cima.get('stmtsp'), ('ASSIGNW',)) for r in _nodi(a.get('lhsp'), RIF)}
    driven |= {ports.get(r.get('varp')) for p in _nodi(cima.get('stmtsp'), ('PIN',)) for r in _nodi(p.get('exprp'), RIF)
               if r.get('access') in ('WR', 'RW')}
    return {n: n not in driven for n in source | driven}


# Verilator writes also its tree of the source, before it elaborates the parameters and drops what is not used
SOURCE_TREE = ['--dumpi-tree-json', '1', '--dumpi-V3LinkLevel', '3']


def source_names(tree):
    """{module or interface name: the names it declares}, from Verilator's tree of the source (SOURCE_TREE): of every
    kind, used or not, in its generate blocks too, and not the ones local to a function, a class or a procedural
    block, which its scope does not have."""
    refs = ('PORT', 'PIN', 'CONST', 'PARSEREF', 'PACKAGEIMPORT', 'PACKAGEEXPORT', 'MEMBERDTYPE', 'MODULE', 'IFACE')
    closed = ('FUNC', 'TASK', 'LET', 'CLASS', 'PROPERTY', 'SEQUENCE', 'BEGIN', 'FORK', 'INITIAL', 'INITIALSTATIC', 'FINAL')
    out = {}

    def visit(n, names):
        if isinstance(n, list):
            for v in n:
                visit(v, names)
        elif isinstance(n, dict):
            t, x = n.get('type', ''), n.get('name')
            if t in ('MODULE', 'IFACE'):
                names = out.setdefault(_module_name(n), set())
            elif t in ('PACKAGE', 'PROGRAM'):
                return
            if names is not None and isinstance(x, str) and x and '__typeimp' not in x and \
                    not t.endswith(('DTYPE', 'REF')) and t not in refs:
                names.add(x)
            if t in closed or t.startswith('ALWAYS'):
                return
            for v in n.values():
                if isinstance(v, (list, dict)):
                    visit(v, names)
    visit(tree, None)
    return out


def _package_names(tree):
    names = set()

    def visit(n):
        if isinstance(n, dict):
            if n.get('type') == 'PACKAGE':
                names.add(n.get('name'))
            for v in n.values():
                visit(v)
        elif isinstance(n, list):
            for v in n:
                visit(v)
    visit(tree)
    return names


def _enum_port_type(port, types, packages):
    """(package::type, four_state) when the port has an enum type with a name in one of the chip's packages, else
    None. The wrapper has a copy of the package, so it declares the port with that type: with a vector, `.name()`,
    `$typename` and `%p` on the wrapper's port gave something else (external reviewer of round 29, LOW: `p STOP` with
    the chip, `p 2` with the wrapper). An enum without a package name (declared inside the module) stays a vector."""
    t, seen = types.get(port.get('dtypep'), {}), set()
    while t.get('type') in ('REFDTYPE', 'PARAMTYPEDTYPE') and t.get('addr') not in seen:
        seen.add(t.get('addr'))
        t = types.get(t.get('dtypep') if t.get('dtypep') != t.get('addr') else t.get('refDTypep'), {})
    if t.get('type') != 'ENUMDTYPE':
        return None
    name = t.get('typedefName') or ''
    pkg, sep, typ = name.partition('::')
    if not sep or pkg not in packages or not SIMPLE_NAME.match(pkg) or not SIMPLE_NAME.match(typ):
        return None
    base, seen = types.get(t.get('refDTypep'), {}), set()
    while base.get('type') in ('REFDTYPE', 'PARAMTYPEDTYPE') and base.get('addr') not in seen:
        seen.add(base.get('addr'))
        base = types.get(base.get('dtypep'), {})
    return name, base.get('keyword') in ('logic', 'reg', 'integer')


SIMPLE_NAME = re.compile(r'[A-Za-z_][A-Za-z0-9_$]*\Z')


# IEEE 1800-2017 Annex B: a chip name that is one of these (a Verilog-2001 chip with `begin_keywords` can have a
# signal `logic`, MISURATO with chip/parole.v) is written escaped in the wrapper, which is SystemVerilog
SV_KEYWORDS = set('''accept_on alias always always_comb always_ff always_latch and assert assign assume automatic before
begin bind bins binsof bit break buf bufif0 bufif1 byte case casex casez cell chandle checker class clocking cmos config
const constraint context continue cover covergroup coverpoint cross deassign default defparam design disable dist do
edge else end endcase endchecker endclass endclocking endconfig endfunction endgenerate endgroup endinterface endmodule
endpackage endprimitive endprogram endproperty endspecify endsequence endtable endtask enum event eventually expect
export extends extern final first_match for force foreach forever fork forkjoin function generate genvar global highz0
highz1 if iff ifnone ignore_bins illegal_bins implements implies import incdir include initial inout input inside
instance int integer interconnect interface intersect join join_any join_none large let liblist library local
localparam logic longint macromodule matches medium modport module nand negedge nettype new nexttime nmos nor
noshowcancelled not notif0 notif1 null or output package packed parameter pmos posedge primitive priority program
property protected pull0 pull1 pulldown pullup pulsestyle_ondetect pulsestyle_onevent pure rand randc randcase
randsequence rcmos real realtime ref reg reject_on release repeat restrict return rnmos rpmos rtran rtranif0 rtranif1
s_always s_eventually s_nexttime s_until s_until_with scalared sequence shortint shortreal showcancelled signed small
soft solve specify specparam static string strong strong0 strong1 struct super supply0 supply1 sync_accept_on
sync_reject_on table tagged task this throughout time timeprecision timeunit tran tranif0 tranif1 tri tri0 tri1 triand
trior trireg type typedef union unique unique0 unsigned until until_with untyped use uwire var vectored virtual void
wait wait_order wand weak weak0 weak1 while wildcard wire with within wor xnor xor'''.split())
# IEEE 1364-2005 Annex B
VERILOG_KEYWORDS = set('''always and assign automatic begin buf bufif0 bufif1 case casex casez cell cmos config
deassign default defparam design disable edge else end endcase endconfig endfunction endgenerate endmodule endprimitive
endspecify endtable endtask event for force forever fork function generate genvar highz0 highz1 if ifnone incdir include
initial inout input instance integer join large liblist library localparam macromodule medium module nand negedge nmos
nor noshowcancelled not notif0 notif1 or output parameter pmos posedge primitive pull0 pull1 pulldown pullup
pulsestyle_onevent pulsestyle_ondetect rcmos real realtime reg release repeat rnmos rpmos rtran rtranif0 rtranif1
scalared showcancelled signed small specify specparam strong0 strong1 supply0 supply1 table task time tran tranif0
tranif1 tri tri0 tri1 triand trior trireg unsigned use uwire vectored wait wand weak0 weak1 while wire wor xnor
xor'''.split())


def _vname(x):
    """A chip name (from Verilator's tree) as written in the wrapper: escaped when it is not a simple name or is a
    SystemVerilog keyword."""
    return x if SIMPLE_NAME.match(x) and x not in SV_KEYWORDS else '\\' + x + ' '


def _module_name(m):
    """The source name of a module in Verilator's tree: `origName` (without the parameters of an elaborated
    version), where Verilator writes each other character as __0XX (MISURATO: `\\inc8$1` is inc8__0241)."""
    return re.sub(r'__0([0-9A-Fa-f]{2})', lambda x: chr(int(x.group(1), 16)), m.get('origName') or m.get('name'))


def internals(tree, top, types, packages=(), escaped=frozenset()):
    """What a bench could reach inside the chip by name, from Verilator's tree (`--json-only`):
    - 'params': [(name, value, real, type)] for the parameters of the top module a bench can override (#(), defparam),
      in order, with their elaborated default value written as a Verilog constant (external reviewer of round 30,
      MEDIUM: `#(.STEP(5))` passed silently with -Wno-PINNOTFOUND, chip q 24, wrapper q 8) and their elaborated type
      (_type_text): without it `dut.TAB[1]` of a `logic [3:0][7:0]` read one bit (round 32, HIGH, four reviewers);
    - 'names': {module or interface name: the names it declares, as far as the tree shows them: signals, constants,
      types, enum literals, instances}. The tree does not show all of them, see _marked_names;
    - 'enums_in_modules': the literals of every enum outside the packages, 'package_names': those inside;
    - 'mirror': see _mirror."""
    nodes, enums, package_names = [], set(), set()

    def visit(n):
        if isinstance(n, dict):
            if n.get('type') in ('MODULE', 'IFACE'):
                nodes.append(n)
            elif n.get('type') == 'ENUMDTYPE':
                (package_names if (n.get('typedefName') or '').partition('::')[0] in packages else enums).update(
                    i.get('name') for i in n.get('itemsp') or [])
            for v in n.values():
                visit(v)
        elif isinstance(n, list):
            for v in n:
                visit(v)
    visit(tree)
    params, names = [], {}
    for m in nodes:
        k = _module_name(m) if m.get('name') != top else top
        mine = names.setdefault(k, [])
        for n in m.get('stmtsp', []):
            if not isinstance(n, dict) or n.get('type') not in ('VAR', 'CELL', 'TYPEDEF'):
                continue
            if k == top and n['type'] == 'VAR' and n.get('varType') == 'GPARAM':
                params.append((n['name'], *_parameter_value(n, types), _type_text(n.get('dtypep'), types, packages)))
                continue
            if k == top and n['type'] == 'VAR' and n.get('isPrimaryIO'):
                continue
            mine += _declared(n, types)
    mirror = _mirror(nodes, top, types, escaped)
    return {'params': params, 'names': {k: list(dict.fromkeys(v)) for k, v in names.items()},
            'enums_in_modules': enums, 'package_names': package_names, 'mirror': mirror}


def _parameter_value(n, types):
    """-> (elaborated value of a parameter as a Verilog constant, True for a real one)."""
    c = (n.get('valuep') or [{}])
    c = c[0] if isinstance(c, list) else c
    v = str(c.get('name', '')) if c.get('type') == 'CONST' else ''
    ty = types.get(n.get('dtypep'), {})
    while ty.get('type') == 'REFDTYPE' and ty.get('dtypep') not in (None, ty.get('addr')):
        ty = types.get(ty.get('dtypep'), {})
    if re.fullmatch(r"\d+'s?h[0-9a-f]+", v):
        v = v.replace("'sh", "'h")
        return (v.replace("'h", "'sh") if ty.get('signed') else v), False
    if re.fullmatch(r'-?\d+(\.\d+)?(e[-+]?\d+)?', v) and ty.get('keyword') in ('real', 'realtime'):
        return v, True
    raise ErroreGuscio(f'parameter {n.get("name")} of the top module with value {v or "(none)"}: the wrapper '
                       f'cannot write it (form not proven)')


ATOMS = {'int': True, 'byte': True, 'shortint': True, 'longint': True, 'integer': True, 'time': False,
         'real': False, 'realtime': False, 'shortreal': False}     # keyword: signed when nothing is said


def _type_text(a, types, packages):
    """A type of Verilator's tree as SystemVerilog text with numbers for the ranges (`logic signed [3:0][0:7]`,
    `pkg::st_t [1:0]`), or None for one the wrapper cannot name (an enum or a struct outside the packages)."""
    dims = ''
    for _ in range(100):
        t = types.get(a, {})
        kind = t.get('type')
        if kind == 'PACKARRAYDTYPE' and re.fullmatch(r'\[-?\d+:-?\d+\]', t.get('declRange') or ''):
            dims += t['declRange']
            a = t.get('refDTypep')
        elif kind in ('REFDTYPE', 'PARAMTYPEDTYPE') and t.get('dtypep') != t.get('addr'):
            a = t.get('dtypep')
        elif kind == 'BASICDTYPE' and t.get('keyword') in ATOMS:
            sign = '' if bool(t.get('signed')) == ATOMS[t['keyword']] or t['keyword'].endswith(('real', 'realtime')) \
                else ' signed' if t.get('signed') else ' unsigned'
            return None if dims else t['keyword'] + sign
        elif kind == 'BASICDTYPE' and t.get('keyword') in ('logic', 'bit', 'reg'):
            r = f'[{t["range"]}]' if t.get('range') else ''
            return ' '.join(x for x in (t['keyword'], 'signed' if t.get('signed') else '', dims + r) if x)
        elif kind in ('ENUMDTYPE', 'STRUCTDTYPE', 'UNIONDTYPE'):
            pkg, _sep, name = (t.get('typedefName') or '').partition('::')
            return f'{t["typedefName"]} {dims}'.strip() if pkg in packages and SIMPLE_NAME.match(name) else None
        else:
            return None
    return None


def _declared(n, types):
    """The names a VAR, CELL or TYPEDEF node of Verilator's tree puts in its scope: a type also the literals of its
    enum."""
    if n.get('type') in ('VAR', 'CELL'):
        return [n.get('name', '')]
    e = types.get(n.get('dtypep'), {})
    out = [i['name'] for i in e.get('itemsp') or [] if i.get('type') == 'ENUMITEM'] \
        if e.get('type') == 'ENUMDTYPE' and '::' not in (e.get('typedefName') or '') else []
    return out if n.get('name', '').startswith('__typeimp') else out + [n['name']]   # a type without a name


class NotMirrored(Exception):
    pass


def _mirror(nodes, top, types, escaped=frozenset()):
    """The instance tree of the chip, for the placeholders (external reviewer of round 30, HIGH, with a bind into a
    sub-module): a bench `bind inc8 mon u();` puts one `mon` in each instance of inc8, and with %m it prints the path.
    So the wrapper copies the chip's instances, generate blocks, loops and instance arrays with the same names,
    each instance a placeholder: a bind then makes as many instances, with the same paths, as with the chip.
    A module has one version for each set of parameter values, so the placeholders have versions too (parameter
    FNX_GUSCIO_V). The order in which the bound instances start is the simulator's choice (IEEE 1800-2017 4.7: it is not
    defined for processes of the same region) and Verilator's follows its inlining, which looks at what is inside
    each module: it can differ from the chip's (round 33; with the chip alone it changes with -fno-inline).
    -> {'top': lines, 'modules': {name: lines}, 'marks': names, 'checked': the modules with a check,
    'used': the modules with an instance, 'direct': {name: names of the instances and blocks right inside}}; a form
    that the copy cannot write stops."""
    by_addr = {m.get('addr'): m for m in nodes}
    seen, items_of, versions = {}, {}, {}      # items per version; versions: {module name: [address, ...]}

    def items(xs, block=False):
        """('cell', name, version address), ('block', name, items) and, inside a block, ('mark', name, '') for a
        declared name (its marker stops a bench read of `dut.g.w` and says why), in the chip's order (the order of
        the bound instances' initial blocks)."""
        out = []
        for n in xs or []:
            if not isinstance(n, dict):
                continue
            if n.get('type') == 'CELL':
                if n.get('modp') not in by_addr:
                    raise NotMirrored(f'instance {n.get("name")} of an unknown module')
                out.append(('cell', n.get('name'), n['modp']))
                version(n['modp'])
            elif n.get('type') == 'GENBLOCK' and n.get('name') is None:
                # a block without a scope of its own (the `else if` of a generate if, IEEE 1800-2017 27.5:
                # MISURATO in picorv32.v, its genblk1 is a direct item of the module)
                out += items(n.get('itemsp'), block)
            elif block and n.get('type') in ('VAR', 'TYPEDEF') and n.get('varType') != 'GENVAR':
                out += [('mark', x, '') for x in _declared(n, types)]
            elif n.get('type') == 'GENBLOCK':
                inner = items(n.get('itemsp'), True)
                if n.get('implied') and not inner:
                    # nothing to put there: Verilator adds one with the loop's name and only the genvar for
                    # `for (genvar i ...) begin : lu` (fuzz_scope.py: the whole copy was dropped)
                    continue
                out.append(('block', n.get('name'), inner))
        return tuple(out)

    def version(a):
        if a not in seen:
            xs = versions.setdefault(_module_name(by_addr[a]), [])
            seen[a] = len(xs)
            xs.append(a)
            items_of[a] = items(by_addr[a].get('stmtsp'))

    def cell(name, contexts):
        """`module #(...)` of the instances of one name: the version can depend on the context."""
        mods = {_module_name(by_addr[a]) for _env, a in contexts}
        if len(mods) != 1:
            raise NotMirrored(f'instance {name} of different modules')
        k = mods.pop()
        v = f', .FNX_GUSCIO_V({_choice([(env, seen[a]) for env, a in contexts])})' if len(versions[k]) > 1 else ''
        kw = 'interface' if by_addr[contexts[0][1]].get('type') == 'IFACE' else 'module'
        return f'{_mirror_name(k)} #(.FNX_GUSCIO_PLACEHOLDER(2){v})', k, \
            f'FNX_GUSCIO_FERMO_{kw}_{_safe(k)}_also_defined_by_the_bench'

    def shape(its):
        return tuple((kind, n, shape(x) if kind == 'block' else _module_name(by_addr[x]) if kind == 'cell' else '')
                     for kind, n, x in its)
    try:
        tops = [m for m in nodes if m.get('name') == top]
        top_items = items(tops[0].get('stmtsp')) if tops else ()
        marks, checked = [], set()
        lines = {}
        direct = {top: set()}
        top_lines = _mirror_lines([({}, top_items)], cell, shape, marks, checked, 0, '  ', escaped, direct[top])
        for k, xs in versions.items():
            mine = checked | {k}        # a recursive module is not checked from its own copy
            lines[k] = _mirror_lines([({'FNX_GUSCIO_V': i}, items_of[a]) for i, a in enumerate(xs)], cell, shape, marks,
                                     mine, 0, '  ', escaped, direct.setdefault(k, set()))
            checked |= mine if k in checked else mine - {k}
        out = {'top': top_lines, 'modules': lines, 'marks': list(dict.fromkeys(marks)), 'checked': checked,
               'used': set(versions), 'direct': direct}
    except NotMirrored as e:
        raise ErroreGuscio(f'the instance tree of the chip has a form that the wrapper cannot copy: {e} (form not '
                           f'proven)')
    return out


def _condition(yes, no):
    """A constant expression true in the contexts `yes` and false in `no` (contexts: {parameter or genvar: value})."""
    def any_of(xs):
        return ' || '.join(xs)
    if not no:
        return '1'
    for var in reversed(list(yes[0])):      # one variable is enough, most of the times
        a, b = (list(dict.fromkeys(e[var] for e in xs)) for xs in (yes, no))
        if not set(a) & set(b):
            return any_of(f'{var} == {x}' for x in a) if len(a) <= len(b) else f'!({any_of(f"{var} == {x}" for x in b)})'
    def full(xs):
        return any_of('(' + ' && '.join(f'{k} == {v}' for k, v in e.items()) + ')' for e in xs)
    return full(yes) if len(yes) <= len(no) else f'!({full(no)})'


def _choice(pairs):
    """An expression with the value of each (context, value) pair."""
    values = list(dict.fromkeys(v for _e, v in pairs))
    out = str(values[-1])
    rest = [e for e, v in pairs if v == values[-1]]
    for x in reversed(values[:-1]):
        mine = [e for e, v in pairs if v == x]
        out = f'({_condition(mine, rest)}) ? {x} : {out}'
        rest += mine
    return f'({out})' if len(values) > 1 else out


def _mirror_name(x):
    if re.fullmatch(r'[!-~]+', x) and '[' not in x:
        return _vname(x)
    raise NotMirrored(f'name {x}')


def _mirror_lines(contexts, cell, shape, marks, checked, depth=0, ind='  ', escaped=frozenset(), wrote=None):
    """Verilog lines for the items of _mirror (placeholder instances, generate blocks, loops and instance arrays with
    the chip's names); raises NotMirrored for what it cannot write the same. contexts: [({parameter or genvar: value},
    items)], what the scope has inside for each version of the module and each step of the loops around: items that are
    not in all of them go in a generate if or in the bounds of a loop. shape(items): equal for items with the same
    names, modules and blocks. escaped: the names with an index that are one name in the chip; wrote: a set that gets
    the names written right in this scope."""
    if all(its == contexts[0][1] for _e, its in contexts):
        contexts = [({}, contexts[0][1])] if len(contexts) > 1 else contexts
    groups = []        # per context: {(kind, name): [(index, item)]}
    order = []
    for _env, its in contexts:
        g, at = {}, 0
        for it in its:
            m = re.fullmatch(r'(.+)\[(-?(?:0|[1-9]\d*))\]', it[1]) if it[0] != 'mark' else None
            key = (it[0], m.group(1)) if m else it[:2]
            if key not in g:
                if key not in order:
                    order.insert(at, key)
                at = order.index(key) + 1
            g.setdefault(key, []).append((int(m.group(2)) if m else None, it[2]))
        groups.append(g)
    out = []
    written = set() if wrote is None else wrote
    envs = [e for e, _its in contexts]
    for kind, b in order:
        if kind == 'mark':
            marks.append(b)
            out.append(f'{ind}{_marker(b)}')
            continue
        have = [(e, g[(kind, b)]) for e, g in zip(envs, groups) if (kind, b) in g]
        no = [e for e, g in zip(envs, groups) if (kind, b) not in g]
        indexed = {i is not None for _e, xs in have for i, _x in xs}
        if (kind == 'block' and len(indexed) != 1) or (indexed == {False} and any(len(xs) != 1 for _e, xs in have)):
            raise NotMirrored(f'{b} with and without an index, or twice')
        if kind == 'cell':
            if no:
                raise NotMirrored(f'instance {b} only in some versions of its module')
            if re.search(r'["\\]', b):
                raise NotMirrored(f'name {b}')
            dims = at = ''
            idx = [[i for i, _x in xs] for _e, xs in have]
            if indexed != {False}:
                # an instance array, or the escaped names of a netlist: `\\t[0] ` and `\\t[1] ` of two cells, with a gap,
                # `\\t ` and `\\t[0] `, `\\m[0][1] ` (rounds 33 and 34, MEDIUM). What is not a plain array is written
                # instance by instance, with the same paths
                if '[' in b or indexed != {True} or any(f'{b}[{i}]' in escaped for xs in idx for i in xs) or any(len({x for _i, x in xs}) != 1 for _e, xs in have) or \
                        any(abs(y - x) != 1 for xs in idx for x, y in zip(xs, xs[1:])):
                    if any(xs != idx[0] for xs in idx):
                        raise NotMirrored(f'instances {b}[...] not the same in the versions of its module')
                    for j, i in enumerate(idx[0]):
                        text, k, check = cell(b, [(e, xs[j][1]) for e, xs in have])
                        name = b if i is None else f'{b}[{i}]'
                        written.add(name)
                        name = _vname(name)
                        out.append(f'{ind}{text} {name} ();')
                        if k not in checked:
                            checked.add(k)
                            out.append(f'{ind}wire fnx_dup_{_safe(k)} = {name}.{check};')
                    continue
                at = f'[{_choice([(e, xs[0]) for e, xs in zip([e for e, _xs in have], idx)])}]'
                dims = f'{at[:-1]}:{_choice([(e, xs[-1]) for e, xs in zip([e for e, _xs in have], idx)])}] '
            text, k, check = cell(b, [(e, xs[0][1]) for e, xs in have])
            written.add(b)
            out.append(f'{ind}{text} {_vname(b)} {dims}();')
            if k not in checked:
                # the first instance of each module, from its own block: a path from outside does not work when the
                # branches of a generate if have the same names (see testo_sv, fnx_dup)
                checked.add(k)
                out.append(f'{ind}wire fnx_dup_{_safe(k)} = {_vname(b)}{at}.{check};')
            continue
        written.add(b)
        if indexed == {False}:
            # the branches of a generate if can have the same name, or none (then both are genblk1), and other things
            # inside (six reviewers of round 33): one `if` for all when it can be written, or an `else if` for each
            parts, before = [[(e, xs[0][1]) for e, xs in have]], set(checked)
            try:
                blocks = [_mirror_lines(parts[0], cell, shape, marks, checked, depth + 1, ind + '  ', escaped)]
            except NotMirrored:
                checked.intersection_update(before)
                by_shape = {}
                for e, x in parts[0]:
                    by_shape.setdefault(shape(x), []).append((e, x))
                parts = list(by_shape.values())
                if len(parts) == 1:
                    raise
                blocks = [_mirror_lines(x, cell, shape, marks, checked, depth + 1, ind + '  ', escaped) for x in parts]
            for j, (part, lines) in enumerate(zip(parts, blocks)):
                rest = [e for x in parts[j + 1:] for e, _i in x] + no
                out += [f'{ind}{"end else " if j else ""}if ({_condition([e for e, _i in part], rest)}) '
                        f'begin : {_mirror_name(b)}', *lines]
            out.append(f'{ind}end')
            continue
        # a loop: from the first index to one past the last, up or down, by the distance between the indexes
        g = f'fnx_gv{depth}'
        first, end, steps = [(e, 0) for e in no], [(e, 0) for e in no], []
        for e, xs in have:
            idx = [i for i, _x in xs]
            step = [y - x for x, y in zip(idx, idx[1:])] or [1]
            if 0 in step or len({x > 0 for x in step}) != 1:
                raise NotMirrored(f'{b}: indexes that do not go up or down')
            first.append((e, idx[0]))
            end.append((e, idx[-1] + step[-1]))
            steps += [({**e, g: i}, s) for i, s in zip(idx, step + step[-1:])]
        out += [f'{ind}for (genvar {g} = {_choice(first)}; {g} != {_choice(end)}; {g} = {g} + ({_choice(steps)})) '
                f'begin : {_mirror_name(b)}',
                *_mirror_lines([({**e, g: i}, x) for e, xs in have for i, x in xs], cell, shape, marks, checked,
                               depth + 1, ind + '  ', escaped),
                f'{ind}end']
    return out


def _larghezza_tipo(a, tipi):
    """bit del tipo con indirizzo a (BASICDTYPE dopo i tipi con nome), o None se non si sa"""
    tipo, visti = tipi.get(a, {}), set()
    while tipo and tipo.get('type') in ('REFDTYPE', 'PARAMTYPEDTYPE', 'ENUMDTYPE') and tipo.get('addr') not in visti:
        visti.add(tipo.get('addr'))
        dopo = tipo.get('refDTypep') if tipo.get('type') == 'ENUMDTYPE' or tipo.get('dtypep') == tipo.get('addr') \
            else tipo.get('dtypep')
        tipo = tipi.get(dopo, {})
    if tipo.get('type') != 'BASICDTYPE':
        return None
    m = re.fullmatch(r'(-?\d+):(-?\d+)', str(tipo.get('range') or ''))
    if m:
        return abs(int(m.group(1)) - int(m.group(2))) + 1
    return 1 if tipo.get('keyword') in ('bit', 'logic') else None


def _costante(n):
    m = re.fullmatch(r"(\d+)'s?([hbdo])([0-9a-fA-F_]+)", str(n.get('name', '')))
    return int(m.group(3).replace('_', ''), {'h': 16, 'b': 2, 'd': 10, 'o': 8}[m.group(2)]) if m else None


def _intervallo(n, tipi):
    """(minimo, massimo) del valore di un indice nell'albero di Verilator, o None se non si sa. Prudente: un nodo che
    non conosce vale da 0 a 2^larghezza - 1; il SEL che Verilator mette per tagliare un indice troppo largo (senza
    declRange) non si conta come taglio, perché il taglio è proprio la cosa che il convertitore fa in un altro modo."""
    n = _unico(n)
    if not isinstance(n, dict):
        return None
    t = n.get('type')
    if t == 'CONST':
        v = _costante(n)
        return (v, v) if v is not None else None
    if t == 'EXTENDS':      # allargato con il segno da Verilator, con zeri dal FNX-IR: da -2^(w-1) (revisore gstack del giro 10)
        w = _larghezza_tipo((_unico(n.get('lhsp')) or {}).get('dtypep'), tipi)
        return (-(1 << (w - 1)), (1 << (w - 1)) - 1) if w else None
    if t in ('EXTEND', 'SEL') and not (t == 'SEL' and 'declRange' in n):
        return _intervallo(n.get('lhsp') if t == 'EXTEND' else n.get('fromp'), tipi)
    a, b = (_intervallo(n.get(k), tipi) if n.get(k) else None for k in ('lhsp', 'rhsp'))
    if t in ('ADD', 'SUB') and a and b:
        return (a[0] + b[0], a[1] + b[1]) if t == 'ADD' else (a[0] - b[1], a[1] - b[0])
    if t in ('MUL', 'SHIFTL') and a and b and b[0] == b[1] and b[0] >= 0 and a[0] >= 0:
        k = b[0] if t == 'MUL' else 1 << b[0]
        return (a[0] * k, a[1] * k)
    if t == 'AND' and a and b and min(a[0], b[0]) >= 0:
        return (0, min(a[1], b[1]))
    if t == 'COND':
        x, y = (_intervallo(n.get(k), tipi) for k in ('thenp', 'elsep'))
        return (min(x[0], y[0]), max(x[1], y[1])) if x and y else None
    w = n.get('widthConst') if t == 'SEL' else _larghezza_tipo(n.get('dtypep'), tipi)
    return (0, (1 << w) - 1) if w else None


# statements that print, stop, write outside or change how the bench prints, in Verilator's last tree (an `assert` or `assume`
# is there as DISPLAY and STOP; a `cover` is not here: it does nothing without --coverage-user); the calls of C functions (DPI) are counted apart.
# From the classes of V3AstNode*.h (5.054) with isOutputter() true or isPure() false, without what only moves a value
# or is made by Verilator itself (CEXPR: the test of $asserton in front of an assertion)
# Not counted: $readmem (in an `initial` the FNX-IR has it), plusargs, $dist_* and $time: only the comparison with random inputs
# sees those in another place
EFFECTS = ('DISPLAY', 'STOP', 'FINISH', 'FOPEN', 'FOPENMCD', 'FCLOSE', 'FFLUSH', 'SYSTEMT', 'SYSTEMF', 'DUMPCTL', 'CSTMT', 'CSTMTUSER',
           'WRITEMEM', 'STACKTRACET', 'TIMEFORMAT', 'MONITOROFF', 'FSEEK', 'FREWIND', 'FUNGETC', 'ASSERTCTL', 'PRINTTIMESCALE',
           'CEXPRUSER', 'SYSTEMCSECTION', 'STACKTRACEF', 'FEOF', 'FERROR', 'FGETC', 'FGETS', 'FREAD', 'FSCANF', 'FTELL', 'RAND',
           'RANDRNG', 'URANDOMRANGE')


def effects(modules):
    """What the chip prints or stops on and the engine does not have (G4, round 2, HIGH: the 75 assertions of the small
    Rocket were lost without a word). From a Verilog chip the converter stops on these; with --fnx it did not pass here,
    and a FNX-IR made from FIRRTL drops them. -> rows for controlla_rapporto."""
    rows = []
    for m in modules:
        found = list(_nodi(m.get('stmtsp'), EFFECTS))
        count = {k: sum(n['type'] == k for n in found) for k in EFFECTS}
        dpi = [f for f in _nodi(m.get('stmtsp'), ('FUNC', 'TASK')) if f.get('dpiImport')]
        found, count['DPI import'] = found + dpi, len(dpi)
        if found:
            rows.append(f'{m.get("name")}: {", ".join(f"{k} x{v}" for k, v in count.items() if v)} (first at {found[0].get("loc")}): '
                        f'assertions, prints or stops of the chip that the wrapper does not have')
    return rows


def controlla_albero(moduli, tipi):
    """Cose che il convertitore accetta senza dirlo nel suo rapporto ma che nel motore vanno diverse dal chip in Verilator
    (revisori del giro 9): un bit o un pezzo di un vettore letto o scritto con un indice che può uscire (`v[d[3:0]]` su
    8 bit: Verilator taglia l'indice, il FNX-IR no; nella fase 1 lo prendeva solo il confronto con Verilator,
    FNX-IR.md r. 181-191) e le asserzioni implicite di `unique`, `unique0` e `priority` (`case` e `if`) e di
    `// synopsys full_case parallel_case`, che il chip in Verilator controlla e il motore no. -> righe per
    controlla_rapporto."""
    righe = []
    for mod in moduli:
        for sel in _nodi(mod.get('stmtsp'), ('SEL',)):
            if 'declRange' not in sel or (_unico(sel.get('lsbp')) or {}).get('type') == 'CONST':
                continue
            m = re.fullmatch(r'\[(-?\d+):(-?\d+)\]', sel['declRange'])
            tutto = (abs(int(m.group(1)) - int(m.group(2))) + 1) * int(sel.get('declElWidth', 1)) if m else None
            iv = _intervallo(sel.get('lsbp'), tipi)
            if tutto is None or iv is None or iv[0] < 0 or iv[1] + int(sel.get('widthConst', 1)) > tutto:
                da = _unico(sel.get('fromp')) or {}
                righe.append(f'{mod.get("name")}, {da.get("name", "?")}{sel["declRange"]} (sorgente {sel.get("loc")}): '
                             f'bit o pezzo scelto con un indice che può uscire ({iv}): fuori misura Verilator taglia '
                             f'l\'indice o non scrive, il FNX-IR fa un\'altra cosa e il convertitore non lo dice')
        for n in _nodi(mod.get('stmtsp'), ('CASE', 'IF')):
            parole = [k for k in ('unique', 'unique0', 'priority', 'full', 'parallel') if n.get(k)]
            if parole and n['type'] == 'CASE' and n.get('caseType') == 'CASE' and not set(parole) & {'full', 'parallel'}:
                # `unique`/`priority` case con `default` e rami tutti costanti e diversi: l'asserzione non può fallire
                # (revisore gstack del giro 10, MEDIO: lo consiglia la guida di stile di lowRISC)
                voci = [it.get('condsp') or [] for it in n.get('itemsp') or []]
                valori = [_costante(c) if c.get('type') == 'CONST' else None for v in voci for c in v]
                if any(not v for v in voci) and None not in valori and len(set(valori)) == len(valori):
                    continue
                # senza `default` ma con tutti i valori del selettore, costanti e diversi: non può fallire nemmeno così
                # (revisore esterno del giro 17, BASSO: 4 valori su 2 bit, o un enum che usa tutti i valori dei suoi bit;
                # un enum con meno stati, o `0: 1: 2: 3:` senza larghezza su un selettore che Verilator porta a 32 bit, si
                # ferma: revisori del giro 18, BASSO)
                w = _larghezza_tipo((_unico(n.get('exprp')) or {}).get('dtypep'), tipi)
                if all(voci) and None not in valori and w is not None and w <= 16 and \
                        len(set(valori)) == len(valori) == 2 ** w:
                    continue
            if parole:
                righe.append(f'{mod.get("name")}, {n["type"].lower()} {"/".join(parole)} (sorgente {n.get("loc")}): '
                             f'asserzione implicita che il chip in Verilator controlla e il motore no')
    return righe


def _nodi(n, tipi):
    """tutti i nodi di quei tipi nel sotto-albero di n"""
    if isinstance(n, list):
        for x in n:
            yield from _nodi(x, tipi)
    elif isinstance(n, dict):
        if n.get('type') in tipi:
            yield n
        for v in n.values():
            if isinstance(v, (dict, list)):
                yield from _nodi(v, tipi)


def _unico(x):
    return x[0] if isinstance(x, list) and len(x) == 1 else x


# riferimenti a una variabile: per nome (VARREF) o per nome gerarchico (VARXREF, `u.q`); il convertitore li conta tutti e
# due (revisore gstack del giro 8)
RIF = ('VARREF', 'VARXREF')


def _arrays_with_reset(modules, types):
    """A block with an asynchronous reset that writes an array: circt-verilog 1.165 makes a memory of it and forgets the reset, both the
    values that it gives and that nothing is written while it is active, without a message (external reviewer of round 2, CRITICAL). The
    random comparison sees it only if it happens to write the array. The arrays that stay registers are stopped by the converter."""
    def is_array(t, seen=()):
        n = types.get(t)
        if not n or t in seen:
            return False
        if n['type'] == 'UNPACKARRAYDTYPE':
            return True
        below = [n.get('dtypep'), n.get('refDTypep'), *(x.get('dtypep') for x in _nodi(n.get('membersp'), ('MEMBERDTYPE',)))]
        return any(is_array(x, (*seen, t)) for x in below if x)
    variables = {v.get('addr'): v for m in modules for v in _nodi(m.get('stmtsp'), ('VAR',))}
    for m in modules:
        for block in _nodi(m.get('stmtsp'), ('ALWAYS',)):
            edges = {(x.get('edgeType'), tuple(sorted(r.get('varp') for r in _nodi(x, RIF)))) for x in _nodi(block, ('SENITEM',))
                     if x.get('edgeType') in ('POS', 'NEG', 'BOTH')}
            if len(edges) < 2:
                continue
            for r in _nodi(block, RIF):
                v = variables.get(r.get('varp'))
                if r.get('access') in ('WR', 'RW') and (v is None or is_array(v.get('dtypep'))):
                    raise ErroreGuscio(f'{m.get("name")}: the array {r.get("name")} is written in a block with an asynchronous reset: the converter '
                                       f'forgets that reset for a memory (circt-verilog 1.165). Write the array in a block of its own with the clock '
                                       f'only, or with a synchronous reset, or use one register for each element')


def uscite_bloccanti(cima, moduli, more_edges=False):
    """porte di uscita di `cima` che nel chip cambiano con `=` in un processo svegliato da un fronte (revisori dei giri 5
    e 6): ogni scrittura (VARREF o VARXREF con accesso WR o RW) che non è il bersaglio di un `<=` (ASSIGNDLY), dentro un
    ALWAYS o un INITIAL che ha un fronte (SENITEM POS, NEG o BOTH) in qualunque punto, nella lista di sensibilità (`always @(posedge clk)`) o nel corpo (`always begin
    @(posedge clk) ...`, `initial forever @(posedge clk) ...`), scritta sulla porta stessa, su una variabile collegata
    con `assign porta = var` (anche a catena) o sulla porta di uscita di un'istanza collegata alla porta (`.y(porta)`).
    Le variabili si confrontano per indirizzo (`varp`), non per nome: una variabile locale con il nome della porta non
    conta. Nel guscio queste uscite si scrivono con `=` come nel chip: chi le usa come clock (un'altra istanza, un
    `@(posedge q)` del banco) o le legge al fronte vede il valore nello stesso punto del passo. more_edges: the FNX-IR is
    the v2, which has the blocks with an asynchronous reset."""
    bloccanti, alias, celle = set(), {}, {}
    for mod in moduli:
        # una variabile del modulo scritta dentro il corpo di una funzione o di un task (non da un argomento): quando
        # cambia lo decide chi chiama, e G1 non lo segue: si ferma (revisore gstack del giro 7)
        for ft in _nodi(mod.get('stmtsp'), ('FUNC', 'TASK')):
            if any(True for _x in _nodi(ft, ('SENITEM', 'EVENTCONTROL', 'DELAY'))):
                raise ErroreGuscio(f'il task {ft.get("name")} di {mod.get("name")} aspetta un fronte o un tempo: G1 '
                                   f'vede i fronti solo nei blocchi always e initial')
            locali = {v.get('addr') for v in _nodi(ft, ('VAR',))}
            fuori = sorted({r.get('name') for r in _nodi(ft, RIF)
                            if r.get('access') in ('WR', 'RW') and r.get('varp') not in locali})
            if fuori:
                raise ErroreGuscio(f'la funzione o il task {ft.get("name")} di {mod.get("name")} scrive variabili del '
                                   f'modulo dal suo corpo ({", ".join(fuori[:5])}): G1 non sa dire quando cambiano')
        for proc in _nodi(mod.get('stmtsp'), ('ALWAYS', 'INITIAL')):
            fronti = {(si.get('edgeType'), tuple(sorted(r.get('varp') for r in _nodi(si, RIF))))
                      for si in _nodi(proc, ('SENITEM',)) if si.get('edgeType') in ('POS', 'NEG', 'BOTH')}
            # più di un fronte nello stesso blocco (`always @(posedge clk or posedge rst)`, reset asincrono): il
            # FNX-IR v0 legge il reset solo al fronte del clock, il chip subito; G1 si ferma (revisore esterno del
            # giro 7). Il caso di un'uscita con il reset asincrono lo ferma già il FNX-IR (G3)
            if len({v for _e, v in fronti}) > 1 and not more_edges:
                raise ErroreGuscio(f'un blocco di {mod.get("name")} ha più di un fronte (reset asincrono o due clock): '
                                   f'il FNX-IR v0 legge tutto solo al fronte del clock, il chip no; è FNX-IR v2 (N5), '
                                   f'non G1: give the clocks with --clock NAME=PERIOD[@PHASE], for one clock --clock NAME=2')
            if fronti:
                # ogni scrittura che non è il bersaglio di un `<=` cambia subito: `=`, un argomento output o ref di
                # una funzione o di un task, `++`, `+=` (revisori dei giri 6 e 7: si contano gli accessi WR e RW dei
                # VARREF e dei VARXREF, come fa il convertitore)
                ritardate = set()
                for a in _nodi(proc, ('ASSIGNDLY',)):
                    ritardate |= {id(r) for r in _nodi(a.get('lhsp'), RIF)}
                bloccanti |= {r.get('varp') for r in _nodi(proc, RIF)
                              if r.get('access') in ('WR', 'RW') and id(r) not in ritardate}
        for a in _nodi(mod.get('stmtsp'), ('ASSIGNW',)):
            sx, dx = _unico(a.get('lhsp')), _unico(a.get('rhsp'))
            if isinstance(sx, dict) and sx.get('type') in RIF and isinstance(dx, dict) and dx.get('type') in RIF:
                alias.setdefault(sx.get('varp'), set()).add(dx.get('varp'))
        for pin in _nodi(mod.get('stmtsp'), ('PIN',)):
            e = _unico(pin.get('exprp'))
            if isinstance(e, dict) and e.get('type') in RIF and pin.get('modVarp'):
                celle.setdefault(e.get('varp'), set()).add(pin.get('modVarp'))

    def cambia_con_uguale(v, visti):
        if v in visti:
            return False
        visti.add(v)
        return v in bloccanti or any(cambia_con_uguale(x, visti) for x in alias.get(v, set()) | celle.get(v, set()))

    return {n['name'] for n in cima.get('stmtsp', []) if isinstance(n, dict) and n.get('type') == 'VAR'
            and n.get('isPrimaryIO') and n.get('direction') == 'OUTPUT' and cambia_con_uguale(n.get('addr'), set())}


def time_zero(chip, top, clocks, inputs, outputs, constant=(), fixed=()):
    """What the chip's outputs do at time 0, measured by running the chip alone in Verilator (rounds 33 and 34: read
    from the source tree, five reviewers found forms that the rules missed, or took for others, in both directions).
    A bench sees an output change at time 0 when the chip gives its first value in an `initial` block, on the port or
    behind it, and not when it is there before (a declaration, a tie-off): the wrapper must do the same. The probe
    reads each output before the chip's own `initial` blocks run (the top module's come first) and after time 0, and
    counts its changes; it runs once as a bench does and 16 times with random values in what nobody has written yet
    (`+verilator+rand+reset+2`), so a value nobody wrote shows because it is not always the same.
    With --public-flat-rw (cocotb adds it) Verilator starts at 0 what is not a constant and runs an `always_comb` at time
    0, so the same probe built with it says what drives an output that is not 0 (round 36, MEDIUM: a constant from a
    cell, an `always_comb`), unless it is in `constant` (an `assign` of a constant). `fixed`: the outputs
    that are constant in the engine.
    outputs: [(name, width, first value in the engine)] -> {name: (declared value or None, value given in the wrapper's
    `initial` or None, 'constant', 'comb', 'behind' (an `assign` of a register), 'comb behind' (an `assign` of a variable that an
    `always_comb` gives), 'register' or None)}. An output that at the end of time 0 has another value than the engine's stops: the engine would give wrong values (an `always @*` that reads nothing never runs: round 34, MEDIUM)."""
    if not outputs:
        return {}
    ports = ', '.join([*(f'.{c}(fnx_clk)' for c in clocks), *(f".{n}({w}'d0)" for n, w in inputs)])
    lines = ['module fnx_time_zero;', '  reg fnx_clk = 0;', f'  {top} fnx_dut({ports});']
    show = []
    for k, (n, w, _v) in enumerate(outputs):
        lines += [f'  reg [{w - 1}:0] fnx_before_{k}; integer fnx_changes_{k} = 0;',
                  f'  always @(fnx_dut.{n}) fnx_changes_{k} = fnx_changes_{k} + 1;',
                  f'  initial fnx_before_{k} = fnx_dut.{n};']
        show.append(f'$display("FNX_TIME_ZERO {k} %h %h %0d", fnx_before_{k}, fnx_dut.{n}, fnx_changes_{k});')
    lines += ['  initial #1 $finish;', '  final begin', *(f'    {x}' for x in show), '  end', 'endmodule']
    with tempfile.TemporaryDirectory(prefix='fnx_time_zero_') as d:
        probe = os.path.join(d, 'probe.sv')
        open(probe, 'w').write('\n'.join(lines) + '\n')
        launcher = os.path.join(os.path.dirname(_verilator()), 'verilator')

        def measure(seeds, *options):
            obj = os.path.join(d, 'obj' + ''.join(options))     # a second build in the same folder can fail
            r = subprocess.run([launcher, '--binary', *TEMPO_BANCO, '-Wno-fatal', '-Wno-lint', '-Wno-style', '--x-initial',
                                'unique', '-CFLAGS', '-O0', '-j', '2', '--top-module', 'fnx_time_zero', '-Mdir',
                                obj, *options, chip, probe], capture_output=True, text=True, errors='replace')
            if r.returncode and options and re.search(r'^Vfnx_time_zero\w*\.(?:cpp|h):\d+:\d+: error: ', r.stdout + r.stderr, re.M):
                # the compiler refuses what Verilator writes for the chip with this option (5.054: a `specparam`):
                # no bench builds the chip with it, so there is nothing to be equal to
                return [{}]
            if r.returncode:
                raise ErroreGuscio(f'the probe of the outputs at time 0 does not build: {_primo_errore(r.stdout + r.stderr)}')
            runs = []
            for seed in range(seeds):
                random = ['+verilator+rand+reset+2', f'+verilator+seed+{seed}'] if seed else []
                r = subprocess.run([os.path.join(obj, 'Vfnx_time_zero'), *random], capture_output=True, text=True,
                                   errors='replace')
                got = {int(k): (int(x, 16), int(y, 16), int(c)) for k, x, y, c in
                       re.findall(r'^FNX_TIME_ZERO (\d+) (\w+) (\w+) (\d+)$', r.stdout, re.M)}
                if options and 'DIDNOTCONVERGE' in r.stdout + r.stderr:     # the chip does not run with this option
                    return [{}]
                if len(got) != len(outputs):
                    raise ErroreGuscio(f'the probe of the outputs at time 0 stopped: {(r.stdout + r.stderr)[-300:]}')
                runs.append(got)
            return runs
        runs = measure(17)
        public = measure(1, '--public-flat-rw')[0] if any(v and n not in constant for n, _w, v in outputs) else {}
        # a constant from an `always_comb` behind an `assign` changes at time 0 without --timing too (fuzz_env.py 13641)
        plain = measure(1, '--no-timing')[0] if any(k in public and n in fixed and public[k][0] != v and public[k][2]
                                                    for k, (n, _w, v) in enumerate(outputs)) else {}
    out = {}
    for k, (n, _w, first) in enumerate(outputs):
        before, after, changes = ([x[k][i] for x in runs] for i in range(3))
        if after[0] != first:
            raise ErroreGuscio(f'output {n} is {after[0]:x} in Verilator at the end of time 0, {first:x} in the engine '
                               f'(an `always @*` that reads nothing never runs): the wrapper would give other values')
        elif len(set(after)) > 1:       # never written at time 0: any value is right
            out[n] = (first, None)
        elif not any(changes):
            out[n] = (first, None)
        elif len(set(before)) > 1:      # no value until the chip's `initial`
            out[n] = (None, first)
        elif before[0] != first:
            out[n] = (before[0], first)
        elif not changes[0]:        # it changes only from a random value (round 35, MEDIUM: a false stop)
            out[n] = (first, None)
        else:
            raise ErroreGuscio(f'output {n} is {first:x} in Verilator before the chip\'s `initial` blocks too, but it '
                               f'changes at time 0 (a register that only an `initial` writes, or an `always_comb` '
                               f'on a signal with a `verilator public` comment): the wrapper cannot do both')
        shape = None
        if first and out[n] == (first, None) and k in public:
            shape = {(True, False): 'constant' if n in fixed else 'register', (True, True): 'comb' if n in fixed else None,
                     (False, True): 'comb behind' if k in plain and plain[k][2] else 'behind'}.get((public[k][0] == first, public[k][2] > 0))
            if shape is None:
                raise ErroreGuscio(f'output {n} at time 0 with --public-flat-rw is {public[k][0]:x} and changes '
                                   f'{public[k][2]} times: form not proven')
        elif first and n in constant:
            shape = 'constant'
        out[n] += shape,
    return out


def comb_at_zero(chip, wrapper, forms, top, clocks, inputs, outputs, first, zeros):
    """[late copies, kept outputs, reduced outputs, outputs that change another number of times] of the wrapper whose outputs do at time 0 what the chip's do.
    wrapper(late, kept, reduced) -> its text; forms: the sets of late copies to try, first the one of the chip's source.
    For each one, first as it is, then with a change for each output that differs:
    - it changes only in the chip: kept as a net. Verilator joins a net to its readers when it is simple logic, and a
      joined net does not change at time 0;
    - it changes only in the wrapper: with `~|x` in place of `x == 0` (zeros: the outputs that have one). The FNX-IR has
      one form for the two, and in Verilator 5.054 only the second one changes at time 0.
    If none is the same, the first wrapper with the right values where each output changes as many times as in the chip built
    with another optimization (-fno-dfg, -fno-gate, --public-flat-rw): then the chip alone has no fixed number either. A
    `case` or a chain of `?:` does this. With every input tied to a constant (Verilator then computes the chip's logic while
    it builds) any number is taken. Another value always stops. The outputs must have the same
    values and the same changes, with inputs tied to a constant, with a value in their declaration and with one given in
    an `initial`, with Verilator's default options, with --public-flat-rw (cocotb) and with --no-timing. The DPI
    functions here are small ones that give the first values (`first`: [(name, width, value)], in their order)."""
    lines, show = ['module fnx_time_zero;', '  reg fnx_clk = 0;'], []
    ways = ('constant', 'declared', 'initial')
    pattern = {n: sum(0x9e3779b97f4a7c15 << 64 * j for j in range(w // 64 + 1)) >> k & (1 << w) - 1
               for k, (n, w) in enumerate(inputs)}
    for i, form in enumerate(ways if inputs else ways[:1]):
        for n, w in inputs:
            if form != 'constant':
                lines.append(f"  reg [{w - 1}:0] fnx_{i}_{n}{f' = {w}{chr(39)}h{pattern[n]:x}' if form == 'declared' else ''};")
        if form == 'initial':
            lines.append('  initial begin ' + ' '.join(f"fnx_{i}_{n} = {w}'h{pattern[n]:x};" for n, w in inputs) + ' end')
        ports = ', '.join([*(f'.{c}(fnx_clk)' for c in clocks), *(f".{n}({f'fnx_{i}_{n}' if form != 'constant' else f'{w}{chr(39)}d0'})"
                                                   for n, w in inputs)])
        lines.append(f'  {top} fnx_dut_{i}({ports});')
        for k, n in enumerate(outputs):
            lines += [f'  integer fnx_changes_{i}_{k} = 0;',
                      f'  always @(fnx_dut_{i}.{n}) fnx_changes_{i}_{k} = fnx_changes_{i}_{k} + 1;',
                      *[f'  always @({edge}edge fnx_clk) $display("{edge} %h", fnx_dut_{i}.{n});' for edge in ('pos', 'neg')]]
            show.append(f'$display("FNX_AT_ZERO {form} {n} %h changes %0d", fnx_dut_{i}.{n}, fnx_changes_{i}_{k});')
    lines += ['  initial #1 $finish;', '  final begin', *(f'    {x}' for x in show), '  end', 'endmodule']
    arguments = ''.join(f', svBitVecVal *o{j}' if w > 1 else f', svBit *o{j}' for j, (_n, w, _v) in enumerate(first))
    values = ' '.join(f'o{j}[{k}] = 0x{v >> 32 * k & 0xffffffff:x}u;' if w > 1 else f'*o{j} = {v};'
                      for j, (_n, w, v) in enumerate(first) for k in range((w + 31) // 32))
    stub = f'''#include "svdpi.h"
extern "C" {{
void *fnxg_{top}_apri(const char *) {{ static int x; return &x; }}
const char *fnxg_{top}_errore(void *) {{ return "stub"; }}
void fnxg_{top}_x_ferma(void *) {{}}
void fnxg_{top}_chiudi(void *) {{}}
int fnxg_{top}_iniziali(void *{arguments}) {{ {values} return 0; }}
int fnxg_{top}_ciclo(void *, ...) {{ return 1; }}
int fnxg_{top}_names(void *, const char *) {{ return 0; }}
int fnxg_{top}_reset(void *, int) {{ return 0; }}
void *fnxg_moves(const char *, const char *) {{ return nullptr; }}
const char *fnxg_moves_why(void *) {{ return "stub"; }}
int fnxg_moves_change(void *, int, int, int) {{ return 0; }}
int fnxg_moves_open(void *, int, int, int) {{ return 0; }}
int fnxg_moves_reads(void *, int) {{ return 0; }}
int fnxg_moves_reset(void *, int, int, int, int) {{ return 0; }}
int fnxg_moves_gone(void *, int, int, int, int) {{ return 0; }}
int fnxg_moves_tick(void *) {{ return 0; }}
int fnxg_moves_edge(void *, int, int, int) {{ return 0; }}
int fnxg_moves_missing(void *, int) {{ return 0; }}
}}
'''
    with tempfile.TemporaryDirectory(prefix='fnx_at_zero_') as d:
        open(os.path.join(d, 'probe.sv'), 'w').write('\n'.join(lines) + '\n')
        open(os.path.join(d, 'stub.cpp'), 'w').write(stub)

        def run(name, files, *options):
            obj = os.path.join(d, f'{name}{"".join(options)}')
            r = subprocess.run([os.path.join(os.path.dirname(_verilator()), 'verilator'), '--binary', *TEMPO_BANCO,
                                '-Wno-fatal', '-Wno-lint', '-Wno-style', '-CFLAGS', '-O0', '-j', '2', '--top-module',
                                'fnx_time_zero', '-Mdir', obj, *options, *files, os.path.join(d, 'probe.sv')],
                               capture_output=True, text=True, errors='replace')
            if r.returncode:
                raise ErroreGuscio(f'the probe of the computed outputs at time 0 does not build ({name}): '
                                   f'{_primo_errore(r.stdout + r.stderr)}')
            r = subprocess.run([os.path.join(obj, 'Vfnx_time_zero')], capture_output=True, text=True, errors='replace')
            got = re.findall(r'^FNX_AT_ZERO (.*)$', r.stdout, re.M)
            if options and name == 'chip' and 'DIDNOTCONVERGE' in r.stdout + r.stderr:      # nothing to be equal to
                return None
            if len(got) != len(show):
                raise ErroreGuscio(f'the probe of the computed outputs at time 0 stopped ({name}): {(r.stdout + r.stderr)[-300:]}')
            return got
        kinds = [(), ('--public-flat-rw',), ('--no-timing',)]
        want = [run('chip', [chip], *x) for x in kinds]
        kinds, want = zip(*((x, y) for x, y in zip(kinds, want) if y is not None))
        different, near = [], None
        free = [y for y in (run('chip', [chip], x) for x in ('-fno-dfg', '-fno-gate')) if y] + list(want)
        for k, (late, step) in enumerate((x, step) for x in forms for step in range(3)):
            if step == 0:
                kept, reduced = set(), set()
            elif not more - kept and not less - reduced:
                continue
            else:
                kept, reduced = kept | more, reduced | less
            g = os.path.join(d, f'wrapper_{k}.sv')
            open(g, 'w', errors='surrogateescape').write(wrapper(late, kept, reduced))
            got = [run(f'wrapper_{k}', [g, os.path.join(d, 'stub.cpp')], *x) for x in kinds]
            if got == list(want):
                return [sorted(late), sorted(kept), sorted(reduced), []]
            if near is None and all(b in {y[i] for y in free} or b.startswith('constant') and b.split()[2] == free[0][i].split()[2]
                                    for v in got for i, b in enumerate(v)):
                near = [sorted(late), sorted(kept), sorted(reduced),
                        sorted({a.split()[1] for u, v in zip(want, got) for a, b in zip(u, v) if a != b})]
            other = [(a.split(), b.split()) for u, v in zip(want, got) for a, b in zip(u, v) if a != b]
            more = {a[1] for a, b in other if b[-1] == '0'}
            less = {a[1] for a, b in other if a[-1] == '0'} & zeros
            different = [f'{a} / {b}{f" with {x[0]}" if x else ""}' for x, u, v in zip(kinds, want, got) for a, b in zip(u, v) if a != b]
        if near:
            return near
        raise ErroreGuscio(f'computed outputs at time 0, chip / wrapper: {"; ".join(different[:4])} (form not proven)')


# avvisi del convertitore che non dicono una differenza di comportamento (il registro c'è, ha solo un nome inventato)
AVVISI_INNOCUI = ('registro senza nome alla riga MLIR',)
# operazioni scartate che nel chip hanno un effetto in simulazione (asserzioni, assume e cover concorrenti, stampe,
# fine della simulazione, codice SystemVerilog scritto così com'è) o un modulo esterno che il motore non fa girare
SCARTATE_CON_EFFETTO = ('verif.', 'sim.', 'sv.', 'hw.instance (esterno')


def controlla_rapporto(rapporto, accetta=False, albero=()):
    """Il rapporto del convertitore dice quello che ha accettato ma che nel motore va diverso dal chip in Verilator
    (revisore esterno del giro 8): avvisi H6 e H6-ter (memoria o array con un indice che può uscire), asserzioni e
    `assume`/`cover` concorrenti perse (`verif.*`), e ogni altro avviso o scartata con un effetto. Dietro il guscio non
    c'è il confronto con Verilator della fase 1, quindi G1 si ferma e li elenca; con `accetta` (`--accetta-rapporto`)
    va avanti e li scrive nel resoconto e in testa al guscio. -> righe da scrivere (vuota se non c'è niente)."""
    avvisi = [m for m in rapporto.get('avvisi', []) if not m.startswith(AVVISI_INNOCUI)]
    perse = sorted(f'{k} x{v}' for k, v in rapporto.get('scartate', {}).items() if k.startswith(SCARTATE_CON_EFFETTO))
    righe = [f'avviso del convertitore: {m}' for m in avvisi] + \
            [f'scartata dal convertitore, nel chip ha un effetto che il guscio non ha: {k}' for k in perse] + \
            [f'dal sorgente: {m}' for m in albero]
    if righe and not accetta:
        raise ErroreGuscio('il convertitore ha accettato il chip, ma qui il motore può andare diverso da Verilator (lo '
                           'dice il convertitore o lo trova G1 nel sorgente), e il confronto a ingressi a caso può non vederlo:\n  ' + '\n  '.join(righe) +
                           '\n  (--accetta-rapporto per fare lo stesso il guscio, con queste righe nel resoconto e '
                           'nel modulo)')
    return righe


def clock_ports(f):
    """The clock ports of the chip: one, or the ones of an FNX-IR v2 (multi_clock.py)."""
    return list(f.multi.ports) if getattr(f, 'multi', None) else [f.clock]


def classifica(f, senza):
    """-> (ingressi [(nome, w)], uscite [(nome, w, tipo, valore)]) dal solo FNX-IR (prima di compilare); tipo = 'reg'
    (valore = nome del registro), 'const' (valore = la costante), 'x' (in `senza`) o 'comb' (value = its id in the
    FNX-IR: the wrapper computes it, see cone.py)."""
    if not f.clock:
        raise ErroreGuscio('il FNX-IR non ha un clock: nessun registro (chip combinatorio, o con solo uscite '
                           'costanti, revisore esterno del giro 5); il guscio di G1 serve un chip con registri')
    uscite, multi = [], getattr(f, 'multi', None)
    for n, v in f.uscite:
        w = f.larghezza(v)
        v = multi.alias.get(v, v) if multi else v
        if v in f.regs:
            uscite.append((n, w, 'reg', f.regs[v]['nome']))
        elif v in f.nodi and f.nodi[v][0] == 'const':
            uscite.append((n, w, 'const', f.nodi[v][3][0] % (1 << w)))
        elif n in senza:
            uscite.append((n, w, 'x', None))
        else:
            uscite.append((n, w, 'comb', v))
    ignoti = sorted(set(senza) - {n for n, _v in f.uscite})
    if ignoti:
        raise ErroreGuscio(f'--senza: uscite che il chip non ha: {ignoti}')
    ingressi = [(n, w) for _i, n, w in f.ingressi]
    for n in clock_ports(f) + [n for n, _w in ingressi] + [u[0] for u in uscite]:
        if not NOME_OK.match(n) or RISERVATI.match(n):
            raise ErroreGuscio(f'porta {n}: nome che il guscio generato non sa scrivere (o che comincia con fnx_)')
    return ingressi, uscite


def controlla_programma(p, ingressi, uscite):
    """-> ingressi [(nome, w, passato)]: passato = il programma del motore ha l'ingresso (un ingresso che il chip non
    usa può non esserci). Si ferma se il registro di un'uscita non è nel programma."""
    for n, _w, t, r in uscite:
        if t == 'reg' and r not in p.registri:
            raise ErroreGuscio(f'uscita {n}: il registro {r} non è nel programma del motore')
    return [(n, w, n in p.ingressi) for n, w in ingressi]


def _decl(w, segno=False, intervallo=None):
    # anche [0:0] scritto nel sorgente resta [0:0]: senza intervallo `dut.q[0]` non si costruisce (revisore gstack
    # del giro 3); per una porta di 1 bit senza intervallo Verilator non dà `range`
    if intervallo and abs(intervallo[0] - intervallo[1]) + 1 == w:
        rng = f'[{intervallo[0]}:{intervallo[1]}] '
    else:
        rng = f'[{w - 1}:0] ' if w > 1 else ''
    return ('signed ' if segno else '') + rng


NOME_MACRO = r'[A-Za-z_][A-Za-z0-9_$]*'
# Lo stato del tempo e delle macro che il chip lascia ai file compilati dopo (e prima) si misura con Verilator, non si
# calcola con delle regole (revisione da capo e giro 23, tre ALTO di fila sulla precisione: un sotto-modulo più fine,
# un `timescale senza moduli dopo, un `resetall prima del modulo). Le sonde sono moduli mai usati dal chip; `verilator
# --cc` (senza compilare il C++, meno di un secondo) scrive nel C++ l'unità e la precisione di tutta la simulazione, l'unità
# di ogni sonda (`$printtimescale`) e i ritardi già nell'unità della simulazione (`#1.25`, `#2.4`).
SONDE = {
    'libera': 'module fnx_sonda_libera; initial begin $printtimescale; #1.25 $finish; end endmodule\n',
    'propria': '`timescale 1s/1s\nmodule fnx_sonda_propria; initial begin $printtimescale; #2.4 $finish; end endmodule\n',
    'cima': '`timescale 1s/1s\nmodule fnx_sonde; fnx_sonda_libera a(); fnx_sonda_propria b(); endmodule\n',
    'cima_sola': '`timescale 1s/1s\nmodule fnx_sonde; fnx_sonda_propria b(); endmodule\n',
    'prima_fine': '`timescale 1s/1fs\nmodule fnx_sonda_prima; endmodule\n',
    'prima_scala': '`timescale 1s/1fs\n',
}
# (nome, sonde prima del chip, sonde dopo): dopo il chip (il banco compilato dopo, senza e con un `timescale suo: la sonda
# libera, senza, apre un modulo e unisce anche la precisione che eredita), il banco compilato prima, un file
# prima con una precisione più fine (si vede un `resetall del chip), un `timescale prima senza moduli (lo prende il chip
# che non ne ha uno suo)
PROVE_TEMPO = [('banco dopo', [], ['libera', 'propria', 'cima']),
               ('banco dopo con il suo timescale', [], ['propria', 'cima_sola']),
               ('banco prima', ['propria'], ['libera', 'cima']),
               ('banco prima, niente dopo', ['propria'], ['cima_sola']),
               ('file prima più fine', ['prima_fine'], ['libera', 'propria', 'cima']),
               ('timescale prima', ['prima_scala'], ['libera', 'propria', 'cima'])]


def _stato_tempo(file_v, cartelle):
    """-> {prova: testo} con lo stato del tempo visto dalle sonde intorno ai file file_v (vedi SONDE)."""
    verilator = _verilator()
    stato = {}
    with tempfile.TemporaryDirectory(prefix='fnx_sonde_') as d:
        for k, v in SONDE.items():
            open(os.path.join(d, f'{k}.sv'), 'w').write(v)
        for nome, prima, dopo in PROVE_TEMPO:
            o = os.path.join(d, 'obj')
            shutil.rmtree(o, ignore_errors=True)
            r = subprocess.run([verilator, '--cc', '--timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-Wno-MULTITOP',
                                *cartelle, '--top-module', 'fnx_sonde', *[os.path.join(d, f'{k}.sv') for k in prima],
                                *file_v, *[os.path.join(d, f'{k}.sv') for k in dopo], '-Mdir', o],
                               capture_output=True, text=True)
            if r.returncode:
                raise ErroreGuscio(f'Verilator --cc (sonde del tempo, {nome}) si è fermato: {_primo_errore(r.stderr)}')
            testo = ''.join(open(os.path.join(o, x)).read() for x in sorted(os.listdir(o)) if x.endswith('.cpp'))
            stato[nome] = ' '.join(re.findall(r'timeunit\(-?\d+\)|timeprecision\(-?\d+\)', testo) +
                                   sorted(re.findall(r'VL_PRINTTIMESCALE\("[^"]*", "[^"]*"|delay\(0x[0-9a-fA-F]+', testo)))
    return stato


def _precisione_di(stato):
    """10^e secondi della simulazione dal testo di _stato_tempo -> `timeprecision` scritto come in Verilog."""
    e = int(re.search(r'timeprecision\((-?\d+)\)', stato).group(1))
    for u, b in (('s', 0), ('ms', -3), ('us', -6), ('ns', -9), ('ps', -12), ('fs', -15)):
        if e >= b:
            return f'{10 ** (e - b)}{u}'
    raise ErroreGuscio(f'precisione 1e{e} s: più fine di 1fs')


def controlla_stato(file_v, testo_guscio, top, cartelle):
    """Misura con Verilator (vedi SONDE) lo stato del tempo intorno al chip e intorno al guscio, e le macro che restano
    alla fine (`--dump-defines`). Se la precisione del guscio è più grossa, gli aggiunge in fondo un modulo vuoto con la
    `timeprecision` del chip (in Verilator vale per tutta la simulazione, IEEE 1800 §3.14.3) e misura di nuovo. Se resta
    diverso: ErroreGuscio, con i due stati. -> il testo del guscio (con il modulo in più, se serviva)."""
    chip = _stato_tempo(file_v, cartelle)
    with tempfile.TemporaryDirectory(prefix='fnx_guscio_') as d:
        g = os.path.join(d, f'guscio_{top}.sv')
        def misura(t):
            open(g, 'w', errors='surrogateescape').write(t)
            return _stato_tempo([g], [])
        gus = misura(testo_guscio)
        if gus != chip:
            p = _precisione_di(chip['banco dopo con il suo timescale'])
            testo_guscio += ('\n// la precisione del tempo che il chip lascia (misurata con Verilator, vedi genera.py, SONDE)\n'
                             f'// verilator lint_off MULTITOP\nmodule fnx_precisione_{top}; timeprecision {p}; endmodule\n'
                             '// verilator lint_on MULTITOP\n')
            gus = misura(testo_guscio)
        diverse = [k for k in chip if chip[k] != gus[k]]
        if diverse:
            k = diverse[0]
            raise ErroreGuscio(f'stato del tempo diverso fra chip e guscio con le sonde ({k}): chip "{chip[k]}", guscio '
                               f'"{gus[k]}": il banco avrebbe ritardi diversi (forma non provata)')
        verilator = _verilator()
        def macro(arg, fv):
            def run(*a):
                r = subprocess.run([verilator, '-E', *TEMPO_BANCO, '-P', '-Wno-fatal', *arg, *a], capture_output=True,
                                   text=True)
                if r.returncode:
                    raise ErroreGuscio(f'Verilator -E (macro alla fine) si è fermato: {_primo_errore(r.stderr)}')
                return r.stdout
            # each macro compared with its own lines, in order (external reviewer of round 29, HIGH: a set of lines
            # did not see a macro eaten by the one before); without the trailing backslash (a `// ... \` line:
            # external reviewer of round 26, LOW)
            return {n: macro_key(x) for n, x in final_macros(run, fv, d).items()}
        # senza niente prima, e con un file prima che definisce una macro sua (un `undefineall del chip la toglie:
        # revisore esterno del giro 24, BASSO)
        prima = os.path.join(d, 'fnx_sonda_macro.sv')
        open(prima, 'w').write('`define FNX_SONDA_PRIMA 1\n')
        for pre_ in ([], [prima]):
            mc, mg = macro(cartelle, pre_ + list(file_v)), macro([], pre_ + [g])
            if mc != mg:
                dif = sorted(n for n in set(mc) | set(mg) if mc.get(n) != mg.get(n))
                raise ErroreGuscio(f'macro diverse alla fine del chip e del guscio (`define {dif[0][:120]}'
                                   f'{", con un file prima" if pre_ else ""}): il banco dopo vedrebbe macro diverse '
                                   f'(forma non provata)')
        # --dump-defines non vede un `undefineall (tiene le macro dei file prima: revisore gstack del giro 25): lo si
        # misura con una macro di un file prima, provata in un file dopo
        def pre_(arg, fv):
            def f(*x):
                r = subprocess.run([verilator, '-E', *TEMPO_BANCO, '-P', '-Wno-fatal', *arg, *x], capture_output=True,
                                   text=True)
                if r.returncode:
                    raise ErroreGuscio(f'Verilator -E (sonda delle macro) si è fermato: {_primo_errore(r.stderr)}')
                return r.stdout
            return _toglie_tutte(fv, f)
        if pre_(cartelle, file_v) != pre_([], [g]):
            raise ErroreGuscio('un file compilato prima perde le sue macro con il chip e non con il guscio, o il '
                               'contrario (`undefineall): forma non provata')
    return testo_guscio


def _dump_last_list(text):
    """The list `--dump-defines` prints after the last file, read exactly: the run is made with one empty file after
    the chip files (`run_with_empty`), so its output ends with the same list twice (Verilator 5.054 prints one sorted
    list after each file, MISURATO). -> the lines of that list. Rounds 27 to 29 read the list with rules (where the
    sort order restarts, where a line ends with a backslash) and each round found a body that fooled them (external
    reviewer of round 29, HIGH: a macro that ends with an empty line ate the next one)."""
    lines = text.split('\n')
    if lines and lines[-1] == '':
        lines.pop()
    for i in range(len(lines) - 1, -1, -1):
        if not lines[i].startswith('`define'):
            continue
        h = (len(lines) - i) // 2
        if (len(lines) - i) % 2 == 0 and lines[i] == lines[i + h] and lines[i:i + h] == lines[i + h:]:
            return lines[i:i + h]
    raise ErroreGuscio('chip macros: the list of --dump-defines with an empty file at the end does not end with the '
                       'same list twice (form not proven)')


def _dump_macros(text, is_defined):
    """{name: lines of its `define} for the last list of `--dump-defines` (see _dump_last_list). A line that starts
    with `define is a new macro only if that name is defined at the end of the chip: `is_defined(names)` -> the
    subset defined, measured with `ifdef in a file after the chip. So a body line that starts with `define (gstack
    reviewer of round 29, MEDIUM: a `// ... \\` line, printed empty, then `define BUS_W 8 in the body) or an empty last
    line of a body (external reviewer of round 29, HIGH) are read as Verilator reads them. A defined name that starts
    two lines is ambiguous: genera.py stops (form not proven)."""
    lines = _dump_last_list(text)
    at = [(i, m.group(1)) for i, x in enumerate(lines) if (m := re.match(rf'`define[ \t]+({NOME_MACRO})', x))]
    defined = is_defined({n for _i, n in at})
    starts = [(i, n) for i, n in at if n in defined]
    seen = set()
    for _i, n in starts:
        if n in seen:
            raise ErroreGuscio(f'chip macros: two lines of --dump-defines start with `define {n} and {n} is defined: '
                               f'a macro body with that line (form not proven)')
        seen.add(n)
    if seen != set(defined) or not starts or any(x.strip() for x in lines[:starts[0][0]]):
        raise ErroreGuscio('chip macros: --dump-defines and the `ifdef probe do not agree (form not proven)')
    out = {}
    for k, (i, n) in enumerate(starts):
        out[n] = lines[i:starts[k + 1][0] if k + 1 < len(starts) else len(lines)]
    return out


def _probe_defined(run, files, workdir):
    """-> is_defined(names) for _dump_macros: one `verilator -E` with a file after `files` that tests each name with
    `ifdef. `run(*args)` -> its output."""
    def is_defined(names):
        names = sorted(names)
        p = os.path.join(workdir, f'fnx_defined_{threading.get_ident()}.sv')
        open(p, 'w').write(''.join(f'`ifdef {n}\nFNX_DEFINED_{n}\n`endif\n' for n in names))
        return set(re.findall(rf'FNX_DEFINED_({NOME_MACRO})', run(*files, p))) & set(names)
    return is_defined


def final_macros(run, files, workdir, extra=()):
    """{name: lines of its `define} the files leave at their end, read exactly (see _dump_macros). `run(*args)` ->
    the output of `verilator -E -P` with those arguments."""
    empty = os.path.join(workdir, 'fnx_empty.v')
    if not os.path.exists(empty):
        open(empty, 'w').write('\n')
    return _dump_macros(run(*extra, '--dump-defines', *files, empty),
                        _probe_defined(lambda *a: run(*extra, *a), files, workdir))


def macro_key(lines):
    """A `define compared between the chip and the wrapper: the lines in order, without the trailing backslash and
    nothing else (one space more is a different macro text)."""
    return tuple(y[:-1] if y.endswith('\\') else y for y in lines)


# directives that `verilator -E` leaves in the text, with their arguments (IEEE 1800-2017 section 22); any other
# directive word is removed alone, so its arguments stay and count as declarations (safe side)
DIRECTIVE_ARGS = {
    'timescale': r'[ \t]*\d+[ \t]*[munpf]?s[ \t]*/[ \t]*\d+[ \t]*[munpf]?s',
    'default_nettype': r'[ \t]+[A-Za-z_]\w*', 'unconnected_drive': r'[ \t]+pull[01]',
    'line': r'[ \t]+\d+[ \t]+"(?:\\.|[^"\\\n])*"[ \t]+\d+', 'begin_keywords': r'[ \t]*"[^"\n]*"',
    'pragma': r'[^\n]*', 'resetall': '', 'celldefine': '', 'endcelldefine': '', 'nounconnected_drive': '',
    'end_keywords': ''}
UNIT_SKIP = re.compile(
    r'"(?:\\.|[^"\\\n])*"'                     # strings
    r'|\(\*(?!\))[^;]*?\*\)'                       # attributes (not `@(*)`, never past a `;`)
    r'|/\*.*?\*/|//[^\n]*'                         # the comments `verilator -E` keeps (/*verilator lint_off*/)
    r'|`(?:' + '|'.join(rf'{k}(?![\w$]){v}' for k, v in DIRECTIVE_ARGS.items()) + r')'
    r'|`[A-Za-z_][A-Za-z0-9_$]*', re.S)
BLANK = re.compile(r'(?P<escaped>\\\S+)|' + UNIT_SKIP.pattern, re.S)


def _unit_items(text, elements=None):
    """Items of the compilation unit ($unit, IEEE 1800-2017 3.12.1) in the chip text after `verilator -E` (no
    comments): anything outside the design elements except `timeunit`/`timeprecision` (handled with the time state)
    and directives. Verilator 5.054 puts all the files in one compilation unit, so an `import pkg::*;` or a
    `localparam` outside the modules is shared with the bench files before and after the chip, and the wrapper does
    not have it (external reviewer of round 28, HIGH: `import ipkg::*;` at file level and a bench file before with
    its own `localparam K`, chip q 45, wrapper q 41; a `localparam TB_N` outside the module seen by the bench after).
    A directive is removed with its own arguments only, so a declaration after it on the same line counts (gstack
    and external reviewers of round 29, HIGH and MEDIUM: `default_nettype wire import ipkg::*;, and `resetall
    import ipkg::*; from a macro). `endmodule : name` labels are skipped (round 29, MEDIUM: a false stop); escaped
    names (\\inc8$1) are one word. -> the first words of those items; `elements`, if given, gets (keyword, name,
    start, end) for each design element at the top level, with its offsets in `text`."""
    s = _blank(text)   # same length: offsets stay
    words = re.finditer(r'\\\S+|[A-Za-z_][A-Za-z0-9_$]*|[^\sA-Za-z_]', s)
    items, stack, after, start, label = [], [], None, 0, 0
    for w in words:
        x = w.group(0)
        if label:   # `endmodule : name`
            if label == 1 and x == ':':
                label = 2
                continue
            if label == 2:
                label = 0
                if elements is not None and elements and elements[-1][3] is not None:
                    elements[-1] = elements[-1][:3] + (w.end(),)
                continue
            label = 0
        if after is not None:   # the name of a design element at the top level
            if x in ('static', 'automatic'):
                continue
            if after == 'interface' and x == 'class':   # `interface class`: a class in the compilation unit
                stack.pop()
                items.append('interface class')
                for y in words:
                    if y.group(0) == ';':
                        break
            elif elements is not None:
                elements.append((after, x.rstrip() if not x.startswith('\\') else x, start, None))
            after = None
            continue
        if stack:
            if x == DESIGN_ELEMENTS[stack[-1]] or (x == 'endmodule' and stack[-1] in ('module', 'macromodule')):
                stack.pop()
                if not stack:
                    label = 1
                    if elements:
                        elements[-1] = elements[-1][:3] + (w.end(),)
            elif x in ('module', 'macromodule') and stack[-1] in ('module', 'macromodule'):
                stack.append(x)
            continue
        if x in DESIGN_ELEMENTS:
            stack.append(x)
            after, start = x, w.start()
        elif x in ('timeunit', 'timeprecision'):
            for y in words:
                if y.group(0) == ';':
                    break
        elif x != ';':
            items.append(x)
            for y in words:
                if y.group(0) == ';':
                    break
    return items


def _blank(text, string=' '):
    """The chip text (after `verilator -E`) with strings, attributes, comments and directives as spaces, same length;
    a string starts with `string`. An escaped name stays (round 32, MEDIUM: the `//` of `\\a//b ` was a comment)."""
    return BLANK.sub(lambda m: m.group(0) if m.group('escaped') else
                     (string if m.group(0)[0] == '"' else ' ') + re.sub(r'[^\n]', ' ', m.group(0)[1:]), text)


WORD = r"(?<![\w$'`])[A-Za-z_][\w$]*"       # not a system task, a directive or a digit of a number (8'hff)


def _words(text):
    """The names written in a chip text: no keywords (an escaped `\\import ` is a name)."""
    return {x.lstrip('\\') for x in re.findall(rf'\\\S+|{WORD}', _blank(text)) if x not in SV_KEYWORDS}


def _old_keywords(text, start):
    """True if the chip text (after `verilator -E`) is Verilog 1995/2001/2005 at `start`, from `begin_keywords`."""
    versions = []
    for m in re.finditer(r'`begin_keywords[ \t]*"([^"\n]*)"|`end_keywords\b', text[:start]):
        if m.group(1):
            versions.append(m.group(1))
        elif versions:
            versions.pop()
    return bool(versions) and versions[-1].startswith('1364')


def _escape_new_keywords(text):
    """A Verilog 1995/2001/2005 text with its names that are SystemVerilog keywords (`reg [7:0] import;`) written as
    escaped names, so that the readers below take them as names (gstack reviewer of round 32, LOW: a false stop)."""
    return re.sub(rf'{BLANK.pattern}|(?P<word>{WORD})', lambda m: f'\\{m.group(0)} ' if m.group('word') and
                  m.group(0) in SV_KEYWORDS - VERILOG_KEYWORDS else m.group(0), text, flags=re.S)


def _module_imports(text):
    """The `import package::...;` items in the scope of a module or interface (text after `verilator -E`): -> (those
    before the ports, those after). A bench bind resolves the names of its connections in the scope of the target
    module, so with `.idle(st == IDLE)` and IDLE imported from a package the wrapper made an implicit net equal to 0
    (external reviewer of round 31, HIGH: chip `mon idle 1 ok 1`, wrapper `mon idle 0 ok 1`): the wrapper and the
    placeholders repeat the imports. An import inside a function, a task, a class, a nested module, a generate or
    begin block, or parentheses is not in the module's scope."""
    s = _blank(text, '"')
    ends = {'begin': 'end', 'function': 'endfunction', 'task': 'endtask', 'class': 'endclass', 'module': 'endmodule',
            'macromodule': 'endmodule', 'interface': 'endinterface'}
    words = re.finditer(r'\\\S+|`?[A-Za-z_][A-Za-z0-9_$]*|[^\sA-Za-z_]', s)
    imports, stack, paren, prev, header = ([], []), [], 0, '', True
    next(words, None)   # the module's own keyword
    for w in words:
        x = w.group(0)
        if x in '([{':
            header = False      # an import after the ports or the parameters
            paren += 1
        elif x in ')]}':
            paren -= 1
        elif stack and x == ends[stack[-1]]:
            stack.pop()
        elif paren or prev in ('typedef', 'virtual', 'extern', 'forkjoin', '.', '$'):
            pass
        elif x in ends and (not stack or stack[-1] in ('begin', 'module', 'macromodule', 'interface') or
                            stack[-1] == x == 'class'):
            stack.append(x)
        elif x in ('import', 'export') and not stack:
            dpi, end = re.match(r'\s*"', s[w.end():]), len(s)
            for y in words:     # to the `;` of this item
                if y.group(0) == ';':
                    end = y.end()
                    break
            if x == 'import' and not dpi and prev not in (')', 'else', ':'):    # `if (1) import p::X;`: a block
                imports[not header].append(' '.join(s[w.start():end].split()))
            x = ';'
        prev = x
    if any(imports) and (stack or paren):
        raise ErroreGuscio('the scope of the imports of a chip module is not clear (form not proven)')
    return imports


def _parameters(text):
    """The parameters of a module as they are written (text after `verilator -E`): [(name, kind, localparam, words
    before the name, default)], kind 'type' for a type parameter, 'typed' or '' (only a name, or a sign and a name);
    first the ones of the `#(...)`, then -> (header ones, `parameter` items of the body). Verilator's tree has no type
    parameters of the top module (testing specialist, round 31: a bench `#(.T(logic [3:0]))` passed with
    -Wno-PINNOTFOUND), and does not say which value parameters have no type of their own."""
    s = _blank(text)

    def split(a):
        """The pieces between commas from offset a to the `)` or `;` that ends the list -> (pieces, end)."""
        depth, start, pieces = 0, a, []
        for i in range(a, len(s)):
            if s[i] in '([{':
                depth += 1
            elif s[i] in ')]}' and depth:
                depth -= 1
            elif s[i] in ');' or (s[i] == ',' and not depth):
                pieces.append((start, i))
                start = i + 1
                if s[i] != ',':
                    return pieces, i
        return pieces, len(s)

    def read(pieces):
        out, local, kind, sign = [], False, '', []
        for a, b in pieces:
            left, eq, _r = s[a:b].partition('=')
            w = re.findall(r'\\\S+|[\w$]+|\[[^\]]*\]|\S', left)
            while w and w[-1].startswith('['):      # unpacked dimensions
                w.pop()
            if not w:
                continue
            if w[0] in ('parameter', 'localparam'):
                local, kind, sign = w.pop(0) == 'localparam', '', []
            if w[0] == 'type':
                kind = 'type'
            elif len(w) > 1:
                sign = w[:-1] if set(w[:-1]) <= {'signed', 'unsigned'} else []
                kind = '' if sign else 'typed'
            out.append((w[-1].lstrip('\\'), kind, local, sign, ' '.join(text[a + len(left) + 1:b].split()) if eq else ''))
        return out
    m = re.compile(r'\s*\w+(?:\s+(?:static|automatic))?\s+(?:\\\S+|[\w$]+)\s*(?:import\b[^;]*;\s*)*(#\s*\()?').match(s)
    header, end = split(m.end()) if m and m.group(1) else ([], 0)
    body = []
    if not header:
        for x in re.finditer(r'\bparameter\b', s):
            body += read(split(x.start())[0])
    return read(header), body


def _marked_names(name, text, elements, inside):
    """The names that get a marker (_marker) in the wrapper's copy of module `name` (its text after `verilator -E`):
    a bench bind or hierarchical read of one of them does not compile and says which. With a name the module's scope
    has in the chip and not in the wrapper, a bind finds an implicit net equal to 0 (rounds 30, 31 and 32, HIGH, each
    time for another kind of name), so here there is no list of kinds: every name written in the module gets a marker,
    except the ones the wrapper has too: those of the packages the module names (repeated with their imports) and the
    modules' own names. The names that Verilator says are declared in the module get one in any case, also when a
    package has them too (found by fuzz_scope.py: a `localparam type p2_t` with the name of a package type, chip 6,
    wrapper 1), and so do enum literals that are not written, `R[2:4]`."""
    known = [*inside['names'].get(name, []), *sorted(inside['declared'].get(name, ()))]
    written = _words(text)
    texts = {n: _words(x) for k, n, x, *_r in elements if k == 'package'}
    todo, packages = [n for n in texts if n in written], set()
    while todo:         # also the packages of the packages (`export`)
        n = todo.pop()
        if n not in packages:
            packages.add(n)
            todo += [x for x in texts if x in texts[n]]
    free = {n.lstrip('\\') for _k, n, *_r in elements} | {name} | set(texts).union(*(texts[n] for n in packages)) | \
        inside['package_names']
    ranged = [n for n in sorted(inside['enums_in_modules']) if n not in written and
              any(n[:i] in written and n[i:].isdigit() for i in range(1, len(n)))]
    mirror = inside['mirror']
    copied = mirror['direct'].get(name, set()) if mirror else set()
    return [x for x in dict.fromkeys([*known, *sorted(written - free), *ranged]) if x not in copied]


def controlla_costruzione(text, top):
    """The wrapper builds alone: none of its own checks (macro texts, parameters, placeholders) stops it here."""
    with tempfile.TemporaryDirectory(prefix='fnx_guscio_') as d:
        g = os.path.join(d, f'guscio_{top}.sv')
        with open(g, 'w', errors='surrogateescape') as fh:
            fh.write(text)
        r = subprocess.run([_verilator(), '--lint-only', *TEMPO_BANCO, '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module',
                            top, g], capture_output=True, text=True, errors='surrogateescape')
        if r.returncode:
            raise ErroreGuscio(f'the wrapper does not build alone: {_primo_errore(r.stderr)} (form not proven)')


def _toglie_tutte(file_v, pre):
    """True se i file file_v, compilati dopo un file con `define FNX_SONDA_PRIMA, la tolgono (un `undefineall che vale
    davvero), misurato con il preprocessore di Verilator."""
    with tempfile.TemporaryDirectory(prefix='fnx_ua_') as d:
        a, b = os.path.join(d, 'prima.sv'), os.path.join(d, 'dopo.sv')
        open(a, 'w').write('`define FNX_SONDA_PRIMA 1\n')
        open(b, 'w').write('`ifdef FNX_SONDA_PRIMA\nFNX_SONDA_RESTA\n`else\nFNX_SONDA_TOLTA\n`endif\n')
        testo = pre(a, *file_v, b)
    return 'FNX_SONDA_TOLTA' in testo


def chip_directives(file_v, top):
    """The chip's directives, macros and `include files as the wrapper repeats them -> directives.Skeleton, measured and
    proved, with:
    - top_text: the text of the top module after `verilator -E`;
    - others: {element index: (keyword, name, text)} of the other modules, interfaces and packages;
    - inside: the `timeunit` and `timeprecision` written in the top module, that go inside the wrapper's module (in
      Verilator 5.054 they count for the modules after it too, V3LinkLevel.cpp: round 16, HIGH)."""
    verilator, folders = _verilator(), [x[2:] for x in _cartelle(file_v)]

    def run(*arg):
        r = subprocess.run([verilator, '-E', '-P', *TEMPO_BANCO, '-Wno-fatal', *(f'-I{c}' for c in folders), *arg],
                           capture_output=True, text=True, errors='surrogateescape')
        if r.returncode:
            raise ErroreGuscio(f'Verilator -E (direttive del chip) si è fermato: {_primo_errore(r.stderr)}')
        return r.stdout
    d = D.Skeleton(file_v, top, folders, run, _unit_items)
    if d.unit:
        raise ErroreGuscio(f'declarations outside the modules (compilation unit, IEEE 1800-2017 3.12.1), first word '
                           f'"{d.unit[0]}": Verilator shares them with the bench files before and after the chip, and the '
                           f'wrapper does not have them (form not proven)')
    d.top_text, d.others, d.inside = '', {}, []
    for i, (k, n, a, b) in enumerate(d.elements):
        text = _escape_new_keywords(d.text[a:b]) if _old_keywords(d.text, a) else d.text[a:b]
        if n == top:
            d.top_text = text
            d.inside = _time_items(text)
            continue
        if k not in ('module', 'macromodule', 'interface', 'package'):
            raise ErroreGuscio(f'a {k} ({n}) in the chip files: the wrapper has no placeholder for it, and a bench '
                               f'{k} with the same name would change the chip and not the wrapper (form not proven)')
        d.others[i] = k, n, text
    if not d.top_text:
        raise ErroreGuscio(f'cannot find module {top} in the chip text (form not proven)')
    d.build()
    words = set().union(*(re.findall(NOME_MACRO, t) for t in d.reader.texts.values()))
    with tempfile.TemporaryDirectory(prefix='fnx_dir_') as folder:
        empty = os.path.join(folder, 'empty.v')
        with open(empty, 'w') as fh:
            fh.write('\n')
        builtin = set(final_macros(run, [empty], folder))
    d.prove({x for x in words if not x.startswith(('FNX_', 'fnx_'))}, builtin, _dump_last_list)
    return d


def _time_items(text):
    """The `timeunit` and `timeprecision` of a module."""
    return [m.group(0) for m in re.finditer(r'\btime(?:unit|precision)\b[^;]*;', _blank(text))]


def _ident(n):
    """A name as written in the wrapper: an escaped name (\\inc8$1) ends with a space."""
    return n + ' ' if n.startswith('\\') else n


def _marker(n):
    """A generate block with the name of something inside the chip: a bench bind or hierarchical read of it does not
    compile and says which ("Found definition of 'cnt' as a GENBLOCK but expected a variable"). Until round 33 it was
    an instance of an empty module, and Verilator's inlining, which counts instances, then started the instances that a
    bench binds in the chip's sub-modules in another order."""
    return f'if (1) begin : {_vname(n)} end'


def _safe(n):
    """A name inside our own identifiers (FNX_GUSCIO_FERMO_...): letters, digits and _ only."""
    return re.sub(r'[^A-Za-z0-9_]', '_', n.lstrip('\\'))


def _wrapper_parameters(text, params):
    """The parameters of the top module as the wrapper declares them, with the type, the order and the elaborated value
    they have in the chip -> ({name: declaration}, the checks that stop a bench that changes one)."""
    header, body = _parameters(text)
    written = {x[0]: x for x in [*header, *body] if not x[2]}
    local = {n for n, kind, loc, *_x in header if loc and kind != 'type'}
    texts, stops = {}, []

    def stop(n, condition):
        stops.extend([f'  if ({condition}) begin : fnx_stop_param_{_safe(n)}',
                      f'    FNX_GUSCIO_FERMO_parameter_{_safe(n)}_changed_by_the_bench fnx_stop();', '  end'])
    values = {}
    for n, v, real, typ in params:
        if n not in written:
            raise ErroreGuscio(f'parameter {n} of the top module: its declaration was not found (form not proven)')
        if written[n][1] == 'typed':
            if typ is None:
                raise ErroreGuscio(f'parameter {n} of the top module: the wrapper cannot write its type (an enum or a '
                                   f'struct outside the packages; form not proven)')
            v = f"{typ}'({v})" if '::' in typ and '[' not in typ else v
            values[n] = f'parameter {typ} {_vname(n)} = {v}', f'{_vname(n)} {"!=" if real else "!=="} {v}'
        else:
            # no type of its own: it takes the one of the value the bench gives, so `#(.K(2.0))` for 2 changes the
            # chip (`K / 4`; external reviewer of round 32, MEDIUM: chip q 10, wrapper q 9), and so does an 8-bit -3
            # for -3 (four reviewers of round 33, HIGH: chip q 258, wrapper q 2). When Verilator keeps the default
            # instead, because the bench gives the same value in another width, depends on how the default is written
            # (`2`, `(2)`, `'0`, `-3`, `signed` with `8'hFD`: three reviewers of round 34, MEDIUM), so it is written
            # as in the chip when it uses only numbers, system functions and other parameters of the header, else as
            # `v | v`, an expression with the same value, width and sign
            k, default = _vname(n), ' '.join(written[n][4].split())
            names = re.findall(r"(?<![\w$'])[A-Za-z_][\w$]*", re.sub(r"'\s*[sS]?[bodhBODH]\s*[\da-fA-F_xXzZ?]+", ' ', default))
            same = default and not re.search(r'[\\"`]|::', default) and all(x in values for x in names)
            bits, signed = v.partition("'")[0], "'s" in v
            values[n] = (f'parameter {" ".join([*written[n][3], k])} = {default if same else v if real else f"{v} | {v}"}',
                         f'type({k}) != type(real) || {k} != {v}' if real else
                         f"type({k}) == type(real) || $bits({k}) != {bits} || {'!' if signed else ''}({k} - {k} - 1 < 0) "
                         f'|| {k} !== {v}')
    for n, kind, loc, _w, default in header:
        if kind == 'type':
            # as they are written in the chip: they can use the names of the header's imports
            if not default or set(re.findall(r'[\w$]+', default)) & local or re.match(r'(enum|struct|union)\b', default):
                raise ErroreGuscio(f'type parameter {n} without a default, or with an enum, a struct, a union or a '
                                   f'localparam of the header in it (form not proven)')
            texts[n] = f'{"localparam" if loc else "parameter"} type {_vname(n)} = {default}'
            if not loc:
                stops.append(f'  localparam type fnx_type_{_safe(n)} = {default};')
                stop(n, f'type({_vname(n)}) != type(fnx_type_{_safe(n)})')
        elif n in values and not loc:
            texts[n] = values[n][0]
            stop(n, values[n][1])
    if any(x[1] == 'type' for x in body):
        raise ErroreGuscio('a type parameter declared outside the `#(...)` of the module (form not proven)')
    for n, (text_n, condition) in values.items():
        if n not in texts:
            texts[n] = text_n
            stop(n, condition)
    return texts, stops


def testo_sv(top, clock, ingressi, uscite, fnxm, sha, porte, inizi, bloccanti=(), accettati=(), confronto='',
             direttive=None, case_tenuti=(), interni=None, at_zero=None, cone=None, hidden=(), late_copies=(), kept=(),
             reduced=(), backdoor=False, multi=None):
    """backdoor: the wrapper exports the functions that the access by name needs (fnxg_names). cone, hidden: see cone.py; late_copies: the copies of registers whose first value is given in the wrapper's
    `initial` and not in the declaration; multi: see multi_clock.py, None for a chip with one clock and no asynchronous reset; kept: the outputs that Verilator must keep as nets; reduced: the
    outputs whose comparisons with 0 are written `~|x` (see comb_at_zero)."""
    passati = [(n, w) for n, w, x in ingressi if x]
    reg_out = [(n, w) for n, w, t, _v in uscite if t == 'reg']
    from_engine = reg_out + [(n, w) for n, w, _t, _v in hidden]     # what the engine gives at each edge
    comb = {n: v for n, _w, t, v in uscite if t == 'comb'}
    copies = [x for x in hidden if x[2] == 'reg']
    first_copy = {n: f"{w}'h{cone.f.regs[v]['init']:x}" for n, w, _t, v in copies}
    # anche le uscite costanti sono `reg` con il primo valore (vedi time_zero), controllate a ogni fronte come quelle a
    # registro: nel chip possono essere un registro che il banco scrive da fuori (revisori del giro 4)
    tipo_porta = {'reg': 'reg', 'const': 'reg', 'x': 'wire', 'comb': 'wire'}
    def dp(n, w):
        s, rng = porte.get(n, (False, None))
        return _decl(w, s, rng)
    # what each output has in its declaration, and what the wrapper's `initial` gives it (time_zero); without the source
    # the first value of the register in the declaration
    first = {n: inizi[n] if t == 'reg' else v for n, _w, t, v in uscite if t in ('reg', 'const')}
    declared = {n: at_zero[n][0] if at_zero else v for n, v in first.items()}
    late = {n: at_zero[n][1] for n in first if at_zero and at_zero[n][1] is not None}
    enums = (interni or {}).get('enums', {})

    def cast(n, x):
        """x as a value for output n: an enum port takes only its own type (IEEE 1800-2017 6.19.3)"""
        return f"{enums[n][0]}'({x})" if n in enums else x

    def decl_in(n, w):
        if n in enums:
            return f"  input {'wire' if enums[n][1] else 'var'} {enums[n][0]} {n}"
        return f'  input wire {dp(n, w)}{n}'

    def decl_out(n, w, t):
        net = ' /* verilator public_flat_rd */' if n in kept else ''
        if n in enums:
            return f"  output {'wire' if t in ('x', 'comb') and enums[n][1] else 'var'} {enums[n][0]} {n}{net}"
        return f'  output {tipo_porta[t]} {dp(n, w)}{n}{net}'
    # an output that the chip drives with an `assign` (see _continuous): fnx_o_NAME has its value
    # or, for a value that is not 0, as measured by time_zero: {name: what drives it}
    continuous = (interni or {}).get('continuous', {})
    behind = {n: 'constant' if continuous[n] and t == 'const' and n not in late else 'behind'
              for n, _w, t, _v in uscite if t in ('reg', 'const') and n in continuous}
    for n, (*_x, shape) in (at_zero or {}).items():
        if shape == 'register':
            behind.pop(n, None)
        elif shape:
            behind[n] = shape
    value = {n: f'fnx_o_{n}' if n in behind else n for n, *_x in uscite}

    def start(n, w):
        return ' = ' + cast(n, f"{w}'h{declared[n]:x}") if declared.get(n) is not None else ''
    clocks = multi.ports if multi else [clock]
    decl_porte = [(c, f'  input wire {c}') for c in clocks] + \
        [(n, decl_in(n, w)) for n, w, _x in ingressi] + \
        [(n, decl_out(n, w, t) + ('' if n in behind else start(n, w)))
         for n, w, t, _v in uscite]
    if porte:   # l'ordine del sorgente, per le istanze con le porte per posizione (revisore esterno del giro 4)
        ordine = list(porte)
        decl_porte.sort(key=lambda d: ordine.index(d[0]))
    decl_porte = [d for _n, d in decl_porte]
    a_in = [f'input logic {_decl(w)}{n}' for n, w in passati]
    a_out = [f'output bit {_decl(w)}{n}' for n, w in from_engine]
    r = [f'// generato da lab/rtl-fpga/g1-g2/genera.py (G1): guscio del chip {top}. Il chip gira nel modello del motore',
         f'// (sha256 del file .fnxm {sha}); a ogni fronte ' + (f'usato ({multi.text()}) il guscio passa gli' if multi else
                                                                f'di salita di {clock} il guscio passa gli'),
         '// ingressi al motore, fa un Vcycle e mette sulle uscite il valore dei registri dopo il fronte.',
         ('// Porte: stessi nomi, larghezze, intervalli, segno e ordine del chip (connessione per nome o per posizione).'
          if porte else '// Porte: stessi nomi e larghezze del chip, senza segno, intervalli [w-1:0], ordine clock, '
          'ingressi, uscite:\n// collegare solo per nome. Fatto senza sorgente: tutte le uscite cambiano con <=, anche '
          'quelle che nel chip\n// cambiano con = (un\'altra istanza che le usa come clock può vedere ingressi diversi).')]
    senza = [n for n, _w, t, _v in uscite if t == 'x']
    if senza:
        r.append(f'// Uscite lasciate a X (scelte con --senza): {", ".join(senza)}')
    if comb:
        r.append(f'// Outputs computed here from the registers of the engine and the inputs (cone.py): {", ".join(comb)}')
        r.append(f'// {cone.size()}')
    costanti = [n for n, _w, t, _v in uscite if t == 'const']
    if costanti:
        r.append(f'// Uscite costanti nel FNX-IR: {", ".join(costanti)}')
    non_passati = [n for n, _w, x in ingressi if not x]
    if non_passati:
        r.append(f'// Ingressi che il programma del motore non usa (valore non passato): {", ".join(non_passati)}')
    for m in accettati:   # --accetta-rapporto: il guscio può andare diverso dal chip qui (revisore esterno del giro 8)
        r.append(f'// ATTENZIONE, accettato con --accetta-rapporto: {m}')
    for m in case_tenuti:
        r.append(f'// ATTENZIONE: {m}')
    r.append(f'// Confronto del chip in Verilator con il suo FNX-IR prima di scrivere il guscio: {confronto}')
    if direttive is None:
        r.append('// Direttive e `define del file del chip: non lette (senza --verilog); un banco che le eredita dal file '
                 'del chip qui non le trova')
    else:
        r.append('// The directives of the chip files are repeated around this module as they are written, so they count '
                 'here and for the files after as with the chip (see directives.py)')
    interni = interni or {'params': [], 'names': {}, 'declared': {}, 'enums_in_modules': set(), 'package_names': set(), 'mirror': None}
    params, mirror = interni['params'], interni['mirror']
    used = mirror['used'] if mirror else set()
    others, top_text = (direttive.others, direttive.top_text) if direttive is not None else ({}, '')
    elements = list(others.values())
    header_imports, top_imports = _module_imports(top_text)
    texts, stops = _wrapper_parameters(top_text, params)
    top_inner = [x for x in _marked_names(top, top_text, elements, interni)
                 if x not in texts and x not in {*clocks, *(n for n, *_x in ingressi), *(n for n, *_x in uscite)}] \
        if top_text else []
    scopes = {}     # {module or interface: (its imports, the names that get a marker)}
    for k, n, x, *_r in elements:
        if k != 'package':
            before, after = _module_imports(x)
            scopes[n] = before + after, _marked_names(n.lstrip('\\'), x, elements, interni)
    for n in [*top_inner, *(x for _i, xs in scopes.values() for x in xs), *(mirror['marks'] if mirror else [])]:
        if RISERVATI.match(n) or n.startswith('FNX_'):
            raise ErroreGuscio(f'name {n} in the chip: the wrapper uses names that start with fnx_ and FNX_ '
                               f'(form not proven)')

    def placeholder(i):
        """A module or an interface with the name of one of the chip's own. A bench element with the same name, or a
        bench use of a chip module or interface, stops the wrapper build and says which."""
        k, n, x = others[i]
        kw = 'interface' if k == 'interface' else 'module'
        imports, inner = scopes[n]
        copy = mirror['modules'].get(n.lstrip('\\'), []) if mirror else []
        # the module's own timeunit/timeprecision: with them it has the chip module's time unit, which counts for the
        # whole simulation when it is the first element (MISURATO with chip/eredita/: chip timeunit 1ns, placeholder
        # without them 1s after a `timescale 1s/1fs file before)
        return '\n'.join([
            '/* verilator lint_save */ /* verilator lint_off UNUSEDSIGNAL */ /* verilator lint_off UNUSEDPARAM */',
            f'{kw} {_ident(n)} #(parameter FNX_GUSCIO_PLACEHOLDER = 1, parameter FNX_GUSCIO_V = 0) ();',
            *[f'  {y}' for y in _time_items(x) + imports],
            f"  wire FNX_GUSCIO_FERMO_{kw}_{_safe(n)}_also_defined_by_the_bench = 1'b0;",
            *[f'  {_marker(x)}' for x in inner], *copy,
            '  if (FNX_GUSCIO_PLACEHOLDER != 2) begin : fnx_stop',
            f'    FNX_GUSCIO_FERMO_{kw}_{_safe(n)}_of_the_chip_used_outside_the_wrapper fnx_stop();',
            '  end', f'end{kw}', '/* verilator lint_restore */'])
    # gli argomenti delle funzioni DPI si chiamano come le porte: il chandle si chiama fnx_g (i nomi fnx_ sono
    # vietati alle porte), così una porta `g` non si scontra (revisore esterno del giro 1)
    head = f'module {top} ' + ''.join(f'{x} ' for x in header_imports) + \
        (f'#({", ".join(texts.values())}) (' if texts else '(')
    r += [head, ',\n'.join(decl_porte), ');', *[f'  {x}' for x in (direttive.inside if direttive is not None else ())],
          f'  import "DPI-C" function chandle fnxg_{top}_apri(input string fnx_file);',
          f'  import "DPI-C" function string fnxg_{top}_errore(input chandle fnx_g);',
          f'  import "DPI-C" function void fnxg_{top}_x_ferma(input chandle fnx_g);',
          f'  import "DPI-C" function int fnxg_{top}_iniziali(input chandle fnx_g' +
          ''.join(f', {x}' for x in a_out) + ');',
          f'  import "DPI-C" function int fnxg_{top}_ciclo(input chandle fnx_g' +
          ''.join(f', {x}' for x in a_in + a_out) + ');',
          f'  import "DPI-C" function void fnxg_{top}_chiudi(input chandle fnx_g);',
          *([f'  import "DPI-C" context function int fnxg_{top}_names(input chandle fnx_g, input string fnx_path);',
             *[f'  export "DPI-C" function fnxg_{top}_{x};' for x in ('moment', 'refresh', 'stop', *(['covered'] if multi else []), *(['word'] if cone and cone.memories else []))],
             *([f'  import "DPI-C" context function int fnxg_{top}_reset(input chandle fnx_g, input int fnx_i);'] if multi else [])]
            if backdoor else [f'  import "DPI-C" function int fnxg_{top}_reset(input chandle fnx_g, input int fnx_i);'] if multi and multi.starts else []),
          '  chandle fnx_g;',
          '  string fnx_file;',
          f'  {"longint" if multi else "int"} unsigned fnx_edges = 0, fnx_edges_done = 0;']
    if direttive is not None and direttive.checks:
        r += ['  // The text each macro of the chip gives where the chip uses it (see directives.py)', f'`ifndef {OTHER}',
              *direttive.compared(), '`endif']
    if texts:
        # a parameter of the chip changed by the bench (#(), defparam): the engine program is made with the default
        # values, so the build stops and says which (see internals)
        r.append('  // Parameters of the chip with their types and values: the engine program is made with these, a '
                 'bench that changes one does not compile and says which')
        r += stops
    if top_imports:
        r.append('  // The chip module\'s own imports: a bench bind sees the same package names (see _module_imports)')
        r += [f'  {x}' for x in top_imports]
    if top_inner:
        r.append('  // A generate block with the name of each signal, constant, type and instance inside the chip: a bench bind or '
                 'hierarchical read of one of them does not compile and says which (see internals)')
        r += [f'  {_marker(x)}' for x in top_inner]
    if mirror and mirror['top']:
        r.append('  // The chip\'s instances, generate blocks and instance arrays with the same names, each instance a '
                 'placeholder (see _mirror): a bench bind into a chip module makes the same instances')
        r += ['  /* verilator lint_save */ /* verilator lint_off UNUSEDSIGNAL */', *mirror['top'],
              '  /* verilator lint_restore */']
    if elements:
        # A bench module, interface or package with the name of one of the chip's own (a library cell, a helper):
        # Verilator keeps the first one it reads (MODDUP is only a warning, MISURATO), so with the chip the bench's or
        # the chip's one changes the other side, and the wrapper, which has none of them, would not. So the wrapper
        # has a placeholder with each name and checks here that its own one was kept; a bench instance of the
        # placeholder stops it too (external reviewer of round 28, MEDIUM: a bench `inc8` before the chip, chip
        # q 50, wrapper q 41). The checks are hard errors also with -Wno-fatal and -Wno-PINNOTFOUND (MISURATO).
        r += ['  // Placeholders for the other modules, interfaces and packages of the chip (see after the module)',
              '  /* verilator lint_save */ /* verilator lint_off UNUSEDSIGNAL */']
        for i, (k, n, _x) in others.items():
            if k == 'package':
                r.append(f'  wire fnx_dup_{i} = {_ident(n)}::FNX_GUSCIO_FERMO_package_{_safe(n)}_also_defined_by_the_bench;')
            elif n.lstrip('\\') in used and n.lstrip('\\') not in mirror['checked']:
                raise ErroreGuscio(f'module {n} of the chip has no check in the copy of the instance tree (form not proven)')
            # else checked in the copy of the instance tree, or a module the chip does not use: a bench one with its
            # name is used by the bench with the chip too (or it stops on the placeholder)
        r.append('  /* verilator lint_restore */')
    r += [f'  bit {_decl(w)}fnx_t_{n};' for n, w in from_engine]
    if multi:
        r += [f"  reg [{w - 1}:0] {MC.expected(n)} = {w}'h{inizi[n]:x};" for n, w in reg_out]
    for n, w, _t, _v in uscite:
        if behind.get(n) in ('constant', 'comb'):
            r.append(f"  {'assign' if behind[n] == 'constant' else 'always_comb'} {n} = {cast(n, f'{w}{chr(39)}h{first[n]:x}')};")
        elif n in behind:
            comb_value = f"; always_comb fnx_o_{n} = {cast(n, f'''{w}'h{first[n]:x}''')}"
            r += [f'  {enums[n][0] if n in enums else "reg " + dp(n, w).rstrip()} fnx_o_{n}'
                  f'{comb_value if behind[n] == "comb behind" else start(n, w)};',
                  f'  assign {n} = fnx_o_{n};']
    r += [f"  assign {n} = {cast(n, chr(39) + 'x')};" for n in senza]
    if comb:
        # a register of the cone is the variable of the output it drives, if there is one, so a `force` on that output
        # reaches the others as in the chip
        variable = {v: n for n, _w, t, v in hidden if t == 'reg'}
        by_name = {cone.f.regs[x]['nome']: x for x in cone.registers}
        for n, _w, t, v in sorted(uscite, key=lambda u: value[u[0]] == u[0]):
            if t == 'reg' and v in by_name:
                variable[by_name[v]] = value[n]
        r += [f"  reg [{w - 1}:0] {n}{'' if n in late_copies else ' = ' + first_copy[n]};" for n, w, _t, _v in copies]
        r += cone.declarations(variable, {x for n in reduced if cone.zero(comb[n]) is None for x in cone.zeros_before(comb[n])})
        # an input that goes straight to an output is assigned as it is: Verilator joins the two
        r += [f'  assign {n} = {cast(n, cone.expression(v, {v}) if n in reduced and cone.zero(v) is not None else cone.inputs.get(v, CO.net(v)))};' for n, v in comb.items()]
        # the chip can read the output that a bench forces: the wrapper's logic and the engine cannot. One check for each
        # output, not another at the edge: Verilator joins a net to its readers when they are few, also in the chip, and
        # that changes what a bench sees at time 0
        r += [f'  always @({n} or {CO.net(v)}) if ({n} !== {CO.net(v)}) $fatal(1, "guscio {top}: output {n} written by the '
              f'bench (force): the logic of the chip that reads it is not in the wrapper");' for n, v in comb.items()]
        # and an output of a register behind an `assign`: the logic here reads the register, the chip's can read the output
        r += [f'  always @({n} or {value[n]}) if ({n} !== {value[n]}) $fatal(1, "guscio {top}: output {n} written by the bench '
              f'(force): the logic of the chip that reads it is not in the wrapper");' for n, _w, t, v in uscite
              if t == 'reg' and v in by_name and value[n] != n]
        # and a constant output: the converter has put its value in the logic
        r += [f'  always @({n}) if ({"$realtime > 0 && " if behind.get(n, "constant") != "constant" else ""}{n} !== {w}\'h{v:x}) $fatal(1, "guscio {top}: output {n} written by the bench '
              f'(force): the logic of the chip that reads it is not in the wrapper");' for n, w, t, v in uscite if t == 'const']
    # al tempo 0 il guscio non riscrive le uscite (hanno già il valore iniziale nella dichiarazione): controlla che
    # valgano quello del motore, così una scrittura del banco al tempo 0 fatta prima di questo `initial` lo ferma
    # (fatta dopo, la ferma il controllo del primo fronte) invece di essere cancellata (revisore esterno del giro 5)
    controllo_0 = [f'    if ({n} !== fnx_t_{n}) $fatal(1, "guscio {top}: al tempo 0 l\'uscita {n} non vale il valore '
                   f'iniziale del suo registro: scritta da fuori al tempo 0? il suo registro sta nel motore, il guscio '
                   f'non lo sa fare");' for n, _w in reg_out if n not in late and n not in behind]
    controllo_0 += [f'    {n} = {first_copy[n]};' for n, *_x in copies if n in late_copies]
    controllo_0 += [f"    {value[n]} = {cast(n, f'''{w}'h{late[n]:x}''')};" for n, w, _t, _v in uscite if n in late]
    # un'uscita che nel chip cambia con `=` in un always con un fronte cambia con `=` anche qui (revisore esterno del
    # giro 5); le altre con `<=`, come un registro normale
    given = [f'{n} <= fnx_t_{n};' for n, *_x in copies] + (cone.updates() if comb else [])
    copia = ' '.join(f"{value[n]} {'=' if n in bloccanti else '<='} {cast(n, 'fnx_t_' + n)};" for n, _w in reg_out)
    t_out = ''.join(f', fnx_t_{n}' for n, _w in from_engine)
    if backdoor:
        # called by uvm_hdl_* (guscio_comune.h, fnxg_names). moment: between a rising edge and the `always` below the chip has
        # already computed its logic from the old registers, and between that `always` and the `<=` it shows them
        r += [f'  bit {"" if multi else "fnx_high = 0, "}fnx_was_written = 0;', '  realtime fnx_written;',
              *(MC.moment(multi, top) if multi else [f'  always @(negedge {clock}) fnx_high = 0;',
              f'  function int fnxg_{top}_moment();',
              f'    return fnx_edges != fnx_edges_done ? 2 : {clock} === 1\'b1 && !fnx_high ? 1 : 0;',
              '  endfunction']),
              f'  function int fnxg_{top}_refresh();',
              f'    if (fnxg_{top}_iniziali(fnx_g{t_out}) != 0) return 1;',
              *[f"    {value[n]} = {cast(n, 'fnx_t_' + n)};{f' {MC.expected(n)} = fnx_t_{n};' if multi else ''}" for n, _w in reg_out], *[f'    {n} = fnx_t_{n};' for n, *_x in copies],
              '    fnx_written = $realtime; fnx_was_written = 1;', '    return 0;', '  endfunction',
              *(cone.word(f'fnxg_{top}_word') if cone and cone.memories else []),
              f'  function void fnxg_{top}_stop(input string fnx_text);',
              f'    $fatal(1, "guscio {top}: %s", fnx_text);', '  endfunction']
    r += ['  initial begin',
          f'    if (!$value$plusargs("FNXM_{top}=%s", fnx_file)) fnx_file = {testo_c(fnxm)};',
          f'    fnx_g = fnxg_{top}_apri(fnx_file);',
          f'    if (fnx_g == null) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(null));',
          f'    if ($test$plusargs("FNXG_X_FERMA")) fnxg_{top}_x_ferma(fnx_g);',
          f'    if (fnxg_{top}_iniziali(fnx_g{t_out}) != 0) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
          *controllo_0,
          *([*([f"    fnx_k_{k} = {c} === 1'b1;" for k, c in enumerate(multi.clocks)] if multi else [f'    fnx_high = {clock} === 1\'b1;']),
             f'    if (fnxg_{top}_names(fnx_g, $sformatf("%m")) != 0) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));']
            if backdoor else []),
          '  end']
    written = [
          # un'uscita a registro scritta da fuori (`dut.q = ...`, force) cambierebbe solo la porta e non il registro
          # nel motore: il guscio si ferma invece di dare valori sbagliati (revisore esterno del giro 3)
          *[f'    if ({"$realtime > 0 && " if n in behind else ""}{n} !== {MC.expected(n) if multi else f'fnx_t_{n}'}) $fatal(1, "guscio {top}: l\'uscita {n} e\' stata scritta da fuori (scrittura '
            f'gerarchica o force): il suo registro sta nel motore, il guscio non lo sa fare");' for n, _w in reg_out],
          *[f"    if ({'$realtime > 0 && ' if n in behind else ''}{n} !== {w}'h{v:x}) $fatal(1, \"guscio {top}: l'uscita costante {n} e' stata scritta da fuori "
            f"(scrittura gerarchica o force): nel guscio vale sempre {w}'h{v:x}\");"
            for n, w, t, v in uscite if t == 'const']]
    call = f'fnxg_{top}_ciclo(fnx_g' + ''.join(f', {"fnx_s_" if multi else ""}{n}' for n, _w in passati) + t_out + ')'
    if multi:
        registers = {d['nome']: i for i, d in multi.g.regs.items()}
        r += MC.body(multi, top, passati, [(n, w, registers[v], value[n], '=' if n in bloccanti else '<=', lambda x, n=n: cast(n, x))
                                           for n, w, t, v in uscite if t == 'reg'],
                     [(n, w, v) for n, w, _t, v in copies],
                     [copia + ' ' + ' '.join(f"{MC.expected(n)} {'=' if n in bloccanti else '<='} fnx_t_{n};" for n, _w in reg_out)],
                     given, [x.strip() for x in written], call, backdoor)
    else:
        r += [
              '  // al fronte: gli ingressi letti qui sono quelli del ciclo che finisce (il banco li cambia dopo il fronte)',
              f'  always @(posedge {clock}) begin',
              f'    if (fnx_g == null) $fatal(1, "guscio {top}: fronte di {clock} prima che il guscio sia aperto");',
              # two rising edges in the same time step (#0 glitch): in the chip the second one reads the registers before
              # the nonblocking update of the first, the engine has already done a Vcycle (external reviewer of round
              # 29, LOW: chip q 01 at 45, wrapper q 01 at 35): the wrapper stops
              # (counted, not timed: a C++ bench may never advance the time, round 36, MEDIUM)
              f'    if (fnx_edges != fnx_edges_done) $fatal(1, "guscio {top}: two rising edges of {clock} in '
              f'the same time step: the chip reads its registers before the update of the first edge, the wrapper cannot '
              f'(form not proven)");',
              *([f'    if (fnx_was_written && fnx_written == $realtime) $fatal(1, "guscio {top}: a register or a memory written by the bench at the '
                 f'same instant as a rising edge of {clock}: the chip would mix old and new values there. Write it at another '
                 f'moment, for example one time unit after the falling edge");', '    fnx_was_written = 0;'] if backdoor else []),
              '    fnx_edges = fnx_edges + 1; fnx_edges_done <= fnx_edges;' + (' fnx_high = 1;' if backdoor else ''),
              *written,
              f'    if ({call} != 0)',
              f'      $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
              f'    {copia}', *[f'    {x}' for x in given],
              '  end']
    r += [f'  final fnxg_{top}_chiudi(fnx_g);',
          'endmodule']
    module = '\n'.join(r)
    # the wrapper's own style (one file with more modules, `=` at an edge, a trial value of a macro) gives no warning
    # with -Wall, where a warning stops the build (external reviewer of round 32, LOW), nor what a copied package
    # declares only for the chip (round 37, MEDIUM)
    head = ['/* verilator lint_save */', *[f'/* verilator lint_off {x} */' for x in (
        'DECLFILENAME', 'BLKSEQ', 'PROCASSINIT', 'SIMILARNAME', 'REDEFMACRO', 'UNUSEDPARAM', 'UNUSEDSIGNAL',
        'CMPCONST', 'UNSIGNED', *(['BLKANDNBLK'] if backdoor or multi else []), *(['MULTIDRIVEN', 'SYNCASYNCNET'] if multi else []))]]     # CMPCONST, UNSIGNED: a comparison of cone.py
    # with a constant; BLKANDNBLK: an output changes with `<=` at an edge and with `=` when the bench writes its register
    if direttive is None:
        text = '\n'.join([*head, module]) + '\n'
    else:
        bodies = {i: placeholder(i) if x[0] != 'package' else x[2] for i, x in others.items()}
        text = '\n'.join(head) + '\n' + direttive.render(
            direttive.items, lambda i: bodies.get(i, module), lambda i: f"localparam bit FNX_GUSCIO_FERMO_package_"
            f"{_safe(others[i][1])}_also_defined_by_the_bench = 1'b0;", f'guscio_{top}.sv', len(head))
        for i, (k, n, x) in others.items():
            # the mark says which text it stands for: another wrapper can have a module with the same name (round 35,
            # MEDIUM: two chips with a `helper` of their own, the bench got the first one's for both)
            mark = f'FNX_GUSCIO_FERMO_{"interface" if k == "interface" else "package" if k == "package" else "module"}_' \
                f'{_safe(n)}_also_defined_by_the_bench'
            digest = hashlib.sha256((D._tokens(x) + bodies[i]).encode(errors='surrogateescape')).hexdigest()[:12]
            text = text.replace(mark, f'{mark}_{digest}')
        strings, end = D.STR, '`undef FNX_STR\n`undef FNX_QUOTES'       # on the same lines: the `line directives count them
        text = text.replace(strings, f'`ifndef {OTHER} {strings}').replace(end, f'{end} `endif')
    return text + '/* verilator lint_restore */\n'


# G4, P0: with `+define+FNX_OTHER_SIMULATOR` the wrapper has no comparison of the macro texts of the chip: they use a string in
# three quotes (IEEE 1800-2023) and read it before its line, which Verilator takes and the simulators that follow 1800-2017
# may not. There a macro that the bench changes is not found; one that the bench defines and the chip tests still stops.
OTHER = 'FNX_OTHER_SIMULATOR'


def testo_cpp(top, ingressi, uscite, sha, hidden=(), names=None, multi=None, registers=(), early='', copied=()):
    """early: early_reads.text; copied: the memories that the wrapper has a copy of, by their name in the engine (cone.py)"""
    passati = [(n, w) for n, w, x in ingressi if x]
    from_engine = [x for x in uscite if x[2] == 'reg'] + list(hidden)
    reg_out = [(n, w, v) for n, w, _t, v in from_engine]
    starts = names is None and multi and multi.starts      # with names the same table is below
    kinds = ['FNXN_OUT' if t == 'out' else 'FNXN_REG' for _n, _w, t, _v in from_engine]

    def tabella(tipo, nome, xs):
        return f'static const {tipo} {nome}[] = {{{", ".join(xs) if xs else "0"}}};'
    a_in = [('svLogic' if w == 1 else 'const svLogicVecVal *') + f' i{j}' for j, (_n, w) in enumerate(passati)]
    a_out = [('svBit *' if w == 1 else 'svBitVecVal *') + f' o{j}' for j, (_n, w, _r) in enumerate(reg_out)]
    r = [f'// generato da lab/rtl-fpga/g1-g2/genera.py (G1): funzioni DPI-C del guscio del chip {top}',
         '#include "guscio_comune.h"',
         '#include "nomi.h"',
         '#include <cstdint>',
         '',
         f'static const char *const SHA = "{sha}";',
         tabella('char *const', 'NOMI_IN', [testo_c(n) for n, _w in passati]),
         tabella('int', 'W_IN', [str(w) for _n, w in passati]),
         tabella('char *const', 'NOMI_OUT', [testo_c(rr) for _n, _w, rr in reg_out]),
         tabella('int', 'W_OUT', [str(w) for _n, w, _r in reg_out]),
         tabella('int', 'TIPO_OUT', kinds),
         f'static const int N_IN = {len(passati)}, N_OUT = {len(reg_out)};',
         '',
         *([*MC.cpp(multi, top, registers), ''] if starts else []),
         'extern "C" {',
         f'void *fnxg_{top}_apri(const char *file) {{',
         f'    {"void *g =" if starts else "return"} fnxg_apri(file, {testo_c(top)}, SHA, N_IN, NOMI_IN, W_IN, N_OUT, NOMI_OUT, W_OUT, TIPO_OUT);',
         *(['    if (g && fnxg_resets(g, RESETS, nullptr)) return nullptr;', '    return g;'] if starts else []),
         '}',
         *([f'int fnxg_{top}_reset(void *g, int k) {{ return fnxg_reset(g, k); }}'] if starts else []),
         f'const char *fnxg_{top}_errore(void *g) {{ return fnxg_errore(g); }}',
         f'void fnxg_{top}_x_ferma(void *g) {{ fnxg_x_ferma(g, 1); }}',
         f'void fnxg_{top}_chiudi(void *g) {{ fnxg_chiudi(g); }}']
    # uscite: le larghe vanno dritte; quelle di 1 bit passano da un pezzo da 32 bit
    pre_out = [f'    svBitVecVal t{j} = 0;' for j, (_n, w, _r) in enumerate(reg_out) if w == 1]
    vett_out = ', '.join(f'&t{j}' if w == 1 else f'o{j}' for j, (_n, w, _r) in enumerate(reg_out))
    post_out = [f'    *o{j} = (svBit)(t{j} & 1);' for j, (_n, w, _r) in enumerate(reg_out) if w == 1]
    r += [f'int fnxg_{top}_iniziali(void *g' + ''.join(f', {x}' for x in a_out) + ') {']
    r += pre_out + [f'    svBitVecVal *o[] = {{{vett_out or "nullptr"}}};', '    int e = fnxg_iniziali(g, o);']
    r += post_out + ['    return e;', '}']
    r += [f'int fnxg_{top}_ciclo(void *g' + ''.join(f', {x}' for x in a_in + a_out) + ') {']
    # svLogic: 0 = sv_0, 1 = sv_1, 2 = sv_z, 3 = sv_x (IEEE 1800 §H.7.2) -> aval = bit 0, bval = bit 1, come §H.7.7
    r += [f'    svLogicVecVal t_i{j} = {{(uint32_t)(i{j} & 1), (uint32_t)((i{j} >> 1) & 1)}};'
          for j, (_n, w) in enumerate(passati) if w == 1]
    vett_in = ', '.join(f'&t_i{j}' if w == 1 else f'i{j}' for j, (_n, w) in enumerate(passati))
    r += [f'    const svLogicVecVal *i[] = {{{vett_in or "nullptr"}}};']
    r += pre_out + [f'    svBitVecVal *o[] = {{{vett_out or "nullptr"}}};', '    int e = fnxg_ciclo(g, i, o);']
    r += post_out + ['    return e;', '}', '}  // extern "C"']
    if names is not None:
        # not weak: with a large bench the functions that Verilator makes are in an object of their own in its library, and a
        # weak name does not take it (seen on the small Rocket)
        def row(path, engine, *numbers, why, note):
            texts = ', '.join(testo_c(x) if x else 'nullptr' for x in (why, note))
            return f'    {{{testo_c(path)}, {testo_c(engine)}, {", ".join(map(str, numbers))}, {texts}}},'
        r += ['', '// the registers and the memories that a bench reaches by name (U3, guscio_comune.h)',
              'static const FnxgName NAMES[] = {', *[row(*x[:-2], why=x[-2], note=x[-1]) for x in names],
              '    {nullptr, nullptr, 0, 0, 0, 0, 0, 0, 0, 0, nullptr, nullptr}};', *(MC.cpp(multi, top, registers) if multi else []), 'extern "C" {',
              *[f'{t} fnxg_{top}_{n};' for t, n in
                (('int', 'moment()'), ('int', 'refresh()'), ('void', 'stop(const char *)'), *([('int', 'covered(int)')] if multi else []), *([('int', 'word(int, int, int, int)')] if copied else []))],
              *([f'int fnxg_{top}_reset(void *g, int k) {{ return fnxg_reset(g, k); }}'] if multi else []),
              f'int fnxg_{top}_names(void *g, const char *path) {{',
              # one word of a memory written by the bench: the reads done one cycle before, and the copies of the wrapper
              *([f'    static const char *const COPIED[] = {{{", ".join([*map(testo_c, copied), "nullptr"])}}};', '    static const char *const EARLY =',
                 *(f'        {testo_c(x)}' for x in early.splitlines(keepends=True) or ['']), '        ;',
                 f'    if (fnxg_memories(g, EARLY, COPIED, {f"fnxg_{top}_word" if copied else "nullptr"})) return 1;'] if early or copied else []),
              *([f'    if (fnxg_resets(g, RESETS, fnxg_{top}_covered)) return 1;'] if multi else []),
              f'    return fnxg_names(g, path, NAMES, {len(names)}, fnxg_{top}_moment, fnxg_{top}_refresh, fnxg_{top}_stop);',
              '}', '}  // extern "C"']
    return '\n'.join(r) + '\n'


def genera(top, f, cartella, senza=(), F=1, porte_v=None, bloccanti=None, rapporto=None, accetta=False, albero=(),
           confronto=None, direttive=None, letti=(), stato=None, interni=None, chip=None, backdoor=None, defines=()):
    """defines: the names given with -D; backdoor: None, or (the names of --firtool-names, or None if the FNX-IR comes from --verilog; kept of deposit_check.kept_cases): the wrapper gives
    the registers by name (deposit_check.py);
    porte_v: {porta: (signed, intervallo)} (porte_da_verilog) o {} se nessuna porta ha segno (intervalli [w-1:0]);
    bloccanti: uscite che nel chip cambiano con `=` (uscite_bloccanti), o None se non si sa (senza sorgente);
    rapporto: il rapporto del convertitore (controlla_rapporto), o None se il FNX-IR viene da un file (--fnx);
    albero: le righe di controlla_albero (dal sorgente, con --verilog); confronto: funzione senza argomenti che fa il
    confronto con Verilator a ingressi a caso (confronto_casuale.py) e ne dà il testo, o un testo che dice perché non
    si fa; direttive: (chip_directives) o None senza sorgente; stato: i file del chip per controlla_stato, o None;
    chip: the chip text for time_zero, or None."""
    if not NOME_OK.match(top) or RISERVATI.match(top):
        raise ErroreGuscio(f'nome del chip {top}: il guscio generato non lo sa scrivere')
    accettati = controlla_rapporto(rapporto or {}, accetta, albero or ())
    tenuti = (rapporto or {}).get('attributi_case_tenuti')
    # senza `full_case`/`parallel_case` il convertitore si ferma: si tengono, e lo si scrive (giro 15)
    case_tenuti = [f'{tenuti[0]} `full_case`/`parallel_case` tenuti negli attributi, perché senza il convertitore si '
                   f'ferma ({tenuti[1][:160]}): dove nessuna voce di quei case vale, il motore fa come la sintesi '
                   f'(l\'ultima voce) e il simulatore no (tiene il valore di prima); il confronto a ingressi a caso '
                   f'lo prova ma non arriva a uno stato raro'] if tenuti else []
    ingressi, uscite = classifica(f, set(senza))
    try:
        esito_confronto = confronto() if callable(confronto) else (confronto or 'non fatto (senza --verilog)')
    except CC.ErroreConfronto as e:
        raise ErroreGuscio(f'confronto con Verilator a ingressi a caso: {e} (--senza-confronto per fare lo stesso il '
                           f'guscio, scritto nel resoconto e nel modulo)')
    multi = getattr(f, 'multi', None)
    porte = set(clock_ports(f)) | {n for n, _w in ingressi} | {u[0] for u in uscite}
    if porte_v and set(porte_v) != porte:
        raise ErroreGuscio(f'porte del sorgente diverse da quelle del FNX-IR: {sorted(set(porte_v) ^ porte)[:10]}')
    porte_v = porte_v or {}
    larghezze = {**{c: 1 for c in clock_ports(f)}, **{n: w for n, w in ingressi}, **{u[0]: u[1] for u in uscite}}
    for n, (_s, rng) in porte_v.items():
        if rng and abs(rng[0] - rng[1]) + 1 != larghezze[n]:
            raise ErroreGuscio(f'porta {n}: intervallo [{rng[0]}:{rng[1]}] nel sorgente, larga {larghezze[n]} nel FNX-IR')
    for c in clock_ports(f):
        if porte_v.get(c, (False, None))[0]:
            raise ErroreGuscio(f'il clock {c} è signed')
    cone, hidden = None, []
    if any(t == 'comb' for _n, _w, t, _v in uscite):
        names = [n for n, _w, t, _v in uscite if t == 'comb']
        if chip is None:
            # FNX-IR v0 has the same `mux` for an asynchronous reset, which the reading of the source stops
            raise ErroreGuscio(f'outputs {", ".join(names[:20])} depend on logic after the registers or on inputs of the '
                               f'same cycle: they need the source too (--verilog)')
        cone = CO.Cone(f, [v for _n, _w, t, v in uscite if t == 'comb'], multi and multi.alias)
        shown = {v for _n, _w, t, v in uscite if t == 'reg'}
        hidden = [(f'fnx_r_{x}', f.larghezze[x], 'reg', x) for x in cone.registers if f.regs[x]['nome'] not in shown]
        hidden += [(n, w, 'out', n) for _m, writes in cone.write_names() for write in writes for n, w, _x in write]
    per_nome = {d['nome']: d for d in f.regs.values()}
    inizi = {n: per_nome[r]['init'] for n, _w, t, r in uscite if t == 'reg'}
    compiled = cone.with_writes() if cone else f
    try:
        p, fnxm, info = PR.prepara(compiled, cartella, top, F=F)
    except ErroreGuscio:     # passa così com'è, non riscritto come errore del compilatore qui sotto
        raise
    except Exception as e:      # errori del compilatore della fase 2: un messaggio, non un traceback (revisore esterno
        raise ErroreGuscio(f'compilatore del motore: {type(e).__name__}: {e}')   # del giro 7)
    engine_hidden = [(n, w, t, f.regs[v]['nome'] if t == 'reg' else v) for n, w, t, v in hidden]
    if multi:
        with open(os.path.join(cartella, f'{top}.fnx2'), 'w') as fh:
            fh.write(multi.f2.testo())
    if cone:        # the chip's own FNX-IR in the folder, without the outputs for the wrapper
        with open(os.path.join(cartella, f'{top}.fnx'), 'w') as fh:
            fh.write(f.testo())
    ingressi = controlla_programma(p, ingressi, uscite + engine_hidden)
    testo = open(fnxm, 'rb').read()
    sha = hashlib.sha256(testo).hexdigest()
    fnxm = os.path.abspath(fnxm)
    first = [(n, w, inizi[n] if t == 'reg' else v) for n, w, t, v in uscite if t in ('reg', 'const')]
    at_zero = _in_a_child(lambda: time_zero(chip, top, clock_ports(f), [(n, w) for n, w, _x in ingressi], first,
                                              {n for n, c in (interni or {}).get('continuous', {}).items() if c},
                                              {n for n, _w, t, _v in uscite if t == 'const'}),
                          ErroreGuscio) if chip else None
    names, early, names_report = None, '', 'not made (without --backdoor): uvm_hdl_* stops with a message'
    if backdoor is not None:
        try:
            early = ER.text(compiled, p, info)
            names, names_report = DC.table(chip, top, f, p, fnxm, *backdoor, warnings=[*(rapporto or {}).get('avvisi', ()), *albero], early=early)
        except (DC.DepositError, ER.EarlyError) as e:
            raise ErroreGuscio(f'--backdoor: {e}')

    def wrapper(late=(), kept=(), reduced=()):
        return testo_sv(top, f.clock, ingressi, uscite, fnxm, sha, porte_v, inizi, set(bloccanti or ()), accettati, esito_confronto,
                        direttive, case_tenuti, interni, at_zero, cone, hidden, late, kept, reduced, names is not None, multi)
    late, kept, reduced, other = (), (), (), ()
    if cone:
        given = [(n, w, inizi[n]) for n, w, t, _v in uscite if t == 'reg'] + \
            [(n, w, f.regs[v]['init'] if t == 'reg' else 0) for n, w, t, v in hidden]
        copies = {n: _path(f.regs[v]['nome']) for n, _w, t, v in hidden if t == 'reg'}
        forms = []
        for x in ({n for n, path in copies.items() if path in interni['initial']}, set(), set(copies)):
            if x not in forms:
                forms.append(x)
        late, kept, reduced, other = _in_a_child(lambda: comb_at_zero(chip, wrapper, forms, top, clock_ports(f), [(n, w) for n, w, _x in ingressi],
                                                      [n for n, _w, t, _v in uscite if t in ('comb', 'const')], given,
                                                      {n for n, _w, t, v in uscite if t == 'comb' and cone.zeros_before(v)}), ErroreGuscio)
    testo_g = wrapper(late, kept, reduced)
    if stato is not None:
        testo_g = controlla_stato(stato, testo_g, top, _cartelle(stato))
        controlla_costruzione(testo_g, top)
    # a bench without the -D would build another chip. On the first line: the `line directives count the lines
    testo_g = ''.join(f'`ifndef {n} FNX_GUSCIO_FERMO_the_bench_needs_the_define_{n} `endif ' for n in defines) + testo_g
    with open(os.path.join(cartella, f'guscio_{top}.sv'), 'w', errors='surrogateescape') as fh:
        fh.write(testo_g)
    with open(os.path.join(cartella, f'guscio_{top}.cpp'), 'w') as fh:
        fh.write(testo_cpp(top, ingressi, uscite, sha, engine_hidden, names, multi, p.registri, early,
                           [f.mems[m]['nome'] for m in cone.memories] if cone else ()))
    if names is not None:       # the same table for other programs
        with open(os.path.join(cartella, f'names_{top}.json'), 'w') as fh:
            json.dump([dict(zip(('path', 'engine', 'memory', 'width', 'left', 'right', 'first', 'last', 'reversed', 'blocking', 'no_write', 'note'), x))
                       for x in names], fh, indent=0)
    res = [f'chip {top}: clock {multi.text() if multi else f.clock}, F = {F}, k = {info.get("k")}, VCPL {info.get("vcpl")}, core {len(p.core)}, '
           f'scambi {len(p.scambi)}',
           f'ingressi {len(ingressi)} (non usati dal motore: {[n for n, _w, x in ingressi if not x]})',
           f'ports with an enum type of a chip package: '
           f'{ {n: t for n, (t, _s) in sorted(((interni or {}).get("enums") or {}).items())} or "none"}',
           f'instance tree of the chip in the wrapper: ' + ('copied' if (interni or {}).get('mirror') else 'not known'),
           f'uscite a registro {sum(1 for u in uscite if u[2] == "reg")}; costanti: '
           f'{[u[0] for u in uscite if u[2] == "const"]}; a X (--senza): {[u[0] for u in uscite if u[2] == "x"]}',
           'outputs computed in the wrapper (cone.py): ' +
           (f'{[u[0] for u in uscite if u[2] == "comb"]}: {cone.size()}; first values given in the `initial`: '
            f'{late}; outputs kept as nets: {kept}; with `~|x` for `x == 0`: {reduced}; whose number of changes at time 0 can be another one (RISULTATI-g3.md, limit 3): {other}' if cone else 'none'),
           f'porte signed: {sorted(n for n, (s, _r) in porte_v.items() if s)}; intervalli diversi da [w-1:0]: '
           f'{sorted(n for n, (_s, r) in porte_v.items() if r and r != (larghezze[n] - 1, 0))}',
           (f'uscite che cambiano con = nel chip (e nel guscio): {sorted(set(bloccanti) & {u[0] for u in uscite if u[2] == "reg"})}'
            if bloccanti is not None else 'uscite che cambiano con = nel chip: non si sa senza --verilog (nel guscio tutte '
            'con <=; revisore esterno del giro 6)'),
           'rapporto del convertitore: ' + (f'letto (al convertitore il chip senza `full_case`/`parallel_case` negli '
                                             f'attributi, che il simulatore ignora: '
                                             f'{rapporto.get("senza_attributi_case", 0)} tolti)'
                                             if rapporto is not None else 'non c\'è, il FNX-IR viene da --fnx (il '
                                             'convertitore non è passato di qui; revisori dei giri 8 e 9)') +
           '; controlli del sorgente (indici che possono uscire, unique e priority): ' +
           ('fatti' if bloccanti is not None else 'non fatti, senza --verilog') + '; ' +
           ('niente che vada diverso' if not accettati else 'ACCETTATO con --accetta-rapporto: ' + '; '.join(accettati)) +
           ''.join(f'; ATTENZIONE: {m}' for m in case_tenuti),
           f'confronto con Verilator a ingressi a caso: {esito_confronto}',
           f'registers and memories by name (uvm_hdl_*): {names_report}',
           ('direttive e `define del file del chip ripetuti nel guscio: ' +
            (f'as written, {len(direttive.checks)} macro texts compared; measured with the preprocessor in '
             f'{sum(direttive.count.values())} bench contexts: {direttive.count["same"]} the same, {direttive.count["stop"]} '
             f'stopped because the chip changes, {direttive.count["false stop"]} stopped with the same chip text '
             f'({"; ".join(x[:60] for x in direttive.false_stops[:5]) or "none"}), {direttive.count["no chip"]} where the '
             f'chip does not pass; macros whose text cannot be compared (their owner is): '
             f'{", ".join(sorted(direttive.owned)) or "none"}' if direttive is not None else
             'non letti, senza --verilog')),
           'file del chip letti da Verilator (il guscio vale per questi; il banco deve trovare gli stessi `include): ' +
           ('; '.join(f'{x} (sha256 {hashlib.sha256(open(x, "rb").read()).hexdigest()[:12]})' for x in letti) or
            'nessuno, senza --verilog'),
           ('stato del tempo e macro alla fine, misurati con Verilator e le sonde intorno al chip e al guscio: uguali in '
            f'{len(PROVE_TEMPO)} prove (' + '; '.join(n for n, _p, _d in PROVE_TEMPO) + ')' +
            (f', con il modulo vuoto fnx_precisione_{top} per la precisione' if f'module fnx_precisione_{top};' in testo_g
             else '') if stato is not None else 'stato del tempo e macro alla fine: non misurati, senza --verilog'),
           f'larghezze: {sorted({w for _n, w, _x in ingressi} | {u[1] for u in uscite})}',
           f'file .fnxm {fnxm}, sha256 {sha}']
    with open(os.path.join(cartella, f'guscio_{top}.txt'), 'w') as fh:
        fh.write('\n'.join(res) + '\n')
    return res


def _define(x):
    """-D NAME[=VALUE] -> (name, value); without a value 1, as Verilator does."""
    m = re.fullmatch(rf'({NOME_MACRO})(?:=(.*))?', x)
    if not m or RISERVATI.match(x) or x.startswith('FNX_') or re.search(r'//|/\*|\\$', m.group(2) or ''):
        raise ErroreGuscio(f'-D {x}: not of the form NAME or NAME=VALUE on one line, or a value with a comment')
    return m.group(1), '1' if m.group(2) is None else m.group(2)


def _in_a_child(work, error=CC.ErroreConfronto):
    """work() -> a value that JSON can hold, in a child process: on some chips (a real or a string among the values)
    Verilator's VPI aborts the whole process (testing specialist of round 31): here it becomes a message of genera.py;
    and a genera.py that a signal stops leaves no compiler running. The temporary folder of the child is made here, so
    it is removed when the child is killed too."""
    with tempfile.TemporaryDirectory(prefix='fnx_child_', ignore_cleanup_errors=True) as d:
        return _child(work, d, error)


def _child(work, folder, error):
    sys.stdout.flush()
    sys.stderr.flush()
    back, out = os.pipe()
    pid = os.fork()
    if pid == 0:
        try:
            os.setpgid(0, 0)
            os.close(back)
            for x in (signal.SIGTERM, signal.SIGHUP):       # not main's: it would clean up twice
                signal.signal(x, signal.SIG_DFL)
            tempfile.tempdir = os.environ['TMPDIR'] = folder        # and of the compilers it starts
            try:
                kind, text = 'ok', work()
            except error as e:
                kind, text = 'stop', str(e)
            except Exception as e:
                kind, text = 'stop', f'{type(e).__name__}: {e}'
            with os.fdopen(out, 'w') as fh:
                json.dump([kind, text], fh)
        finally:
            os._exit(0)
    os.close(out)
    # a stop of genera.py stops the comparison too, with the Verilator or C++ compiler it started (round 33, LOW)
    def stop(n, _f):
        try:
            for _ in range(50):     # until the whole group is gone, at most 5 s
                os.killpg(pid, signal.SIGKILL)
                os.waitpid(pid, os.WNOHANG)
                time.sleep(0.1)
        except (ProcessLookupError, ChildProcessError):
            pass
        sys.exit(128 + n)
    before = {x: signal.signal(x, stop) for x in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP)}
    try:
        with os.fdopen(back) as fh:
            got = fh.read()
        os.waitpid(pid, 0)
    finally:
        for x, y in before.items():
            signal.signal(x, y)
    if not got:
        raise error('the process of the comparison died, the message of Verilator is above (a real or a string value in '
                    'the chip does this)')
    kind, text = json.loads(got)
    if kind != 'ok':
        raise error(text)
    return text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--top', required=True)
    ap.add_argument('--verilog', nargs='+')
    ap.add_argument('--fnx')
    ap.add_argument('--rapporto', help='with --fnx: the report of the converter that made that file (JSON)')
    ap.add_argument('--clock', action='append', default=[], metavar='NAME=PERIOD[@PHASE]', help='with --verilog, for a chip with an '
                    'asynchronous reset or with more clocks: one for each clock, period (even) and phase in the same unit; for one clock NAME=2')
    ap.add_argument('--nessun-segno', action='store_true')
    ap.add_argument('-o', required=True)
    ap.add_argument('--senza', default='')
    ap.add_argument('--F', type=int, default=1)
    ap.add_argument('--accetta-rapporto', action='store_true')
    ap.add_argument('--cicli-confronto', type=int, default=8000)
    ap.add_argument('--senza-confronto', action='store_true')
    ap.add_argument('--backdoor', action='store_true', help='a bench can read and write the registers by name (uvm_hdl_*, '
                    'uvm_hdl_fnx.cpp): with the table of the names and the check of the writes (deposit_check.py)')
    ap.add_argument('--firtool-names', metavar='FILE.json', help='with --fnx and --backdoor: firtool_names.py for the same FNX-IR')
    ap.add_argument('-I', dest='cartelle', action='append', default=[],
                    help='cartella degli `include (come -I/+incdir+ del banco), cercata prima di quelle dei file del chip')
    ap.add_argument('-D', dest='defines', action='append', default=[], metavar='NAME[=VALUE]',
                    help='macro of the command line that builds the chip; the bench must give it too, with the same value')
    a = ap.parse_args()
    if a.defines and not a.verilog:
        ap.error('-D goes with --verilog')
    for x in (signal.SIGTERM, signal.SIGHUP):       # end as on an error: the temporary folders are removed
        signal.signal(x, lambda n, _f: sys.exit(128 + n))
    CARTELLE_IN_PIU[:] = a.cartelle
    # as Verilator's launcher does (`ulimit -s`): a chip with a deep expression needs more stack than the usual 8 MB
    hard = resource.getrlimit(resource.RLIMIT_STACK)[1]
    resource.setrlimit(resource.RLIMIT_STACK, (hard, hard))
    if not a.verilog and not a.fnx:
        ap.error('serve --verilog, --fnx o tutti e due')
    if a.rapporto and not a.fnx:
        ap.error('--rapporto goes with --fnx: from --verilog the converter gives it')
    if a.rapporto:
        try:
            report = json.load(open(a.rapporto))
        except (OSError, ValueError) as e:
            ap.error(f'--rapporto {a.rapporto}: {e}')
        if not isinstance(report, dict) or not {'scartate', 'avvisi'} <= set(report):
            ap.error(f'{a.rapporto} is not a report of the converter (it has no `scartate` and `avvisi`)')
    if a.clock and a.fnx:
        ap.error('--clock goes with --verilog alone: a file of the FNX-IR v2 has its clocks')
    if a.accetta_rapporto and not a.verilog:
        ap.error('--accetta-rapporto con il solo --fnx non serve: senza sorgente non c\'è né il rapporto del '
                 'convertitore né l\'albero di Verilator')
    if a.backdoor and not a.verilog:
        ap.error('--backdoor needs --verilog: the names are the ones of the chip in the simulator')
    if a.backdoor and a.fnx:
        # the words of a memory `[0:N]` are the other way round in the FNX-IR of the converter's Verilog way, and which `case` keeps
        # its attribute is known only when the converter runs here
        if not a.firtool_names or not a.rapporto:
            ap.error('--backdoor with --fnx needs --rapporto and --firtool-names (firtool_names.py), and an FNX-IR made from FIRRTL (g4/fnx_da_firrtl.py): '
                     'for the one that the converter makes from Verilog give --verilog alone')
        if report.get('attributi_case_tenuti'):
            ap.error('--backdoor with --fnx: the report has `full_case` attributes that were kept (attributi_case_tenuti), so the FNX-IR '
                     'comes from Verilog: give --verilog alone')
        try:
            given = json.load(open(a.firtool_names))
            if given['fnx'] != hashlib.sha256(open(a.fnx, 'rb').read()).hexdigest() or given['top'] != a.top:
                ap.error(f'--firtool-names {a.firtool_names}: it is of another FNX-IR')
        except (OSError, ValueError, KeyError, TypeError) as e:
            ap.error(f'--firtool-names {a.firtool_names}: {type(e).__name__}: {e}')
    if not a.verilog and not a.nessun_segno:
        ap.error('con il solo --fnx il segno delle porte non si conosce: dare anche --verilog, o --nessun-segno')
    try:
        given_defines = [_define(x) for x in a.defines]
        if given_defines:       # as a first file of the chip: the wrapper repeats and compares these macros as the chip's own
            os.makedirs(a.o, exist_ok=True)
            first = os.path.join(a.o, f'defines-{a.top}.v')
            with open(first, 'w') as fh:
                fh.write(''.join(f'`define {n} {v}\n' for n, v in given_defines))
            # a macro that the chip defines itself: Verilator keeps the value of the command line, the file above does not
            texts = []
            for x in ([f'-D{n}={v}' for n, v in given_defines] + a.verilog, [first, *a.verilog]):
                r = subprocess.run([_verilator(), '-E', '-P', *TEMPO_BANCO, '-Wno-fatal', *_cartelle(a.verilog), *x], capture_output=True, text=True)
                if r.returncode:
                    raise ErroreGuscio(f'-D: the preprocessor of Verilator stops: {(r.stdout + r.stderr)[-600:]}')
                texts.append([y for y in r.stdout.split('\n') if y.strip() and not y.startswith('`line')])
            if texts[0] != texts[1]:
                raise ErroreGuscio(f'-D {" ".join(n for n, _v in given_defines)}: the chip defines or undefines one of them itself, so the simulator and '
                                   f'this program would read another chip. Take the -D or the `define of the chip away')
            a.verilog.insert(0, first)
        try:
            direttive = chip_directives(a.verilog, a.top) if a.verilog else None
            unico, letti = testo_unico(a.verilog, a.o, a.top) if a.verilog else (None, [])
            multi, convert, clocks = None, unico, MC.read_clocks(a.clock) if a.clock else None
            if a.fnx:
                text = open(a.fnx).read()
                multi = MC.read_text(text)
                f, rapporto = multi.g if multi else PR.fnx_da_testo(text), report if a.rapporto else None
            elif clocks:
                convert = MC.without_line(unico, os.path.join(a.o, f'chip-{a.top}.n.v'))
                with MC.converter(clocks):
                    f, rapporto = PR.fnx_e_rapporto([convert], a.top)
            else:
                f, rapporto = PR.fnx_e_rapporto([unico], a.top)
        except (ErroreGuscio, MC.MultiError):
            raise
        except Exception as e:      # errori del convertitore o del FNX-IR: un messaggio, non un traceback
            raise ErroreGuscio(f'convertitore o FNX-IR: {type(e).__name__}: {e}')
        needed = ()
        if a.backdoor and not a.fnx and rapporto.get('attributi_case_tenuti'):
            with MC.converter(clocks) if clocks else contextlib.nullcontext():
                f, fewest, needed = PR.fewest_kept(convert, a.top)
            why = rapporto['attributi_case_tenuti'][1]
            rapporto = {**fewest, 'senza_attributi_case': 'the others', **({'attributi_case_tenuti': (len(needed), why)} if needed else {})}
        if clocks:
            multi = MC.Multi(f, clocks)
            f = multi.g
        if f.nome != a.top:
            raise ErroreGuscio(f'il FNX-IR è del modulo {f.nome}, non di {a.top}')
        porte_v, bloccanti, albero, interni = porte_da_verilog([unico], a.top, multi is not None) if a.verilog else ({}, None, [], None)
        if a.fnx and a.verilog:
            albero = albero + interni['effects'] + \
                ([] if a.rapporto else ['the FNX-IR comes from --fnx without --rapporto: what its converter dropped or warned about is not known'])
        if not a.verilog:
            confronto = 'non fatto: senza --verilog non c\'è il chip da far girare in Verilator'
        elif a.senza_confronto:
            confronto = 'NON FATTO, --senza-confronto: il guscio può dare valori diversi dal chip senza saperlo'
        else:
            def confronto():
                return _in_a_child(lambda: MC.compare([unico], a.top, multi, None, a.cicli_confronto) if multi else
                                   CC.confronta([unico], a.top, f, None, a.cicli_confronto))
        res = genera(a.top, f, a.o, [x for x in a.senza.split(',') if x], a.F, porte_v, bloccanti, rapporto,
                     a.accetta_rapporto, albero, confronto, direttive, letti, a.verilog or None, interni, unico,
                     (given['names'] if a.fnx else None, needed) if a.backdoor else None, [n for n, _v in given_defines])
    except (ErroreGuscio, MC.MultiError) as e:
        raise SystemExit(f'genera.py: {e}')
    print('\n'.join(res))


if __name__ == '__main__':
    main()
