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
- un clock (FNX-IR v0: `clock NOME`), reset sincrono come ingresso normale. Più clock e reset asincrono (FNX-IR v2 di
  N5) non qui: il guscio a più clock deve campionare come dice FNX-IR v2 §5 (U6 e G3). Con `--verilog` un blocco con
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

Uso: venv/bin/python -I genera.py --top TOP (--verilog FILE... [--fnx FILE] | --fnx FILE --nessun-segno) -o CARTELLA
     [--senza A,B] [--F N] [--accetta-rapporto] [--cicli-confronto N | --senza-confronto]
Scrive in CARTELLA: TOP.fnx, TOP.fnxm, guscio_TOP.sv, guscio_TOP.cpp, guscio_TOP.txt (resoconto).
"""
import argparse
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
import confronto_casuale as CC  # noqa: E402
import programma as PR  # noqa: E402

NOME_OK = re.compile(r'[A-Za-z_][A-Za-z0-9_$]*\Z')
RISERVATI = re.compile(r'fnx_')            # nomi interni del modulo generato


class ErroreGuscio(Exception):
    pass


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
    dirs = list(dict.fromkeys([*map(os.path.abspath, CARTELLE_IN_PIU), os.getcwd(),
                               *sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})]))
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


def porte_da_verilog(file_v, top):
    """-> ({porta: (signed, intervallo)} nell'ordine del sorgente, uscite che cambiano con `=` (uscite_bloccanti)),
    dall'albero di Verilator (`--json-only`) del modulo `top`; intervallo = (sinistra, destra) come scritto nel sorgente
    (`[0:7]`, `[8:1]`, anche attraverso typedef, enum, parametri di tipo), o None per 1 bit senza intervallo (le porte
    struct e a più dimensioni le ferma prima il convertitore). Porte ANSI (`varType PORT`) e alla vecchia maniera
    (`output [7:0] q; reg [7:0] q;`: `varType VAR`), tutte con `isPrimaryIO` (revisori del giro 2)."""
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
    tipi, moduli = {}, []

    def visita(n):
        if isinstance(n, dict):
            if 'addr' in n and n.get('type', '').endswith('DTYPE'):
                tipi[n['addr']] = n
            if n.get('type') == 'MODULE':
                moduli.append(n)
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
    return porte, uscite_bloccanti(cima[0], moduli), controlla_albero(moduli, tipi), \
        {**internals(albero, top, tipi, packages), 'enums': enums, 'declared': source_names(source)}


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
    return re.sub(r'__0([0-9A-F]{2})', lambda x: chr(int(x.group(1), 16)), m.get('origName') or m.get('name'))


def internals(tree, top, types, packages=()):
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
    mirror = _mirror(nodes, top, types)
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


def _mirror(nodes, top, types):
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
        top_lines = _mirror_lines([({}, top_items)], cell, shape, marks, checked)
        for k, xs in versions.items():
            mine = checked | {k}        # a recursive module is not checked from its own copy
            lines[k] = _mirror_lines([({'FNX_GUSCIO_V': i}, items_of[a]) for i, a in enumerate(xs)], cell, shape, marks,
                                     mine)
            checked |= mine if k in checked else mine - {k}
        out = {'top': top_lines, 'modules': lines, 'marks': list(dict.fromkeys(marks)), 'checked': checked,
               'used': set(versions), 'direct': {}}
    except NotMirrored as e:
        raise ErroreGuscio(f'the instance tree of the chip has a form that the wrapper cannot copy: {e} (form not '
                           f'proven)')
    for k, its in [(top, top_items), *((k, items_of[a]) for k, xs in versions.items() for a in xs)]:
        out['direct'].setdefault(k, set()).update(y for x in its for y in (x[1], re.sub(r'\[-?\d+\]\Z', '', x[1])))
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


def _mirror_lines(contexts, cell, shape, marks, checked, depth=0, ind='  '):
    """Verilog lines for the items of _mirror (placeholder instances, generate blocks, loops and instance arrays with
    the chip's names); raises NotMirrored for what it cannot write the same. contexts: [({parameter or genvar: value},
    items)], what the scope has inside for each version of the module and each step of the loops around: items that are
    not in all of them go in a generate if or in the bounds of a loop. shape(items): equal for items with the same
    names, modules and blocks."""
    if all(its == contexts[0][1] for _e, its in contexts):
        contexts = [({}, contexts[0][1])] if len(contexts) > 1 else contexts
    groups = []        # per context: {(kind, name): [(index, item)]}
    order = []
    for _env, its in contexts:
        g, at = {}, 0
        for it in its:
            m = re.fullmatch(r'(.+)\[(-?\d+)\]', it[1]) if it[0] != 'mark' else None
            key = (it[0], m.group(1)) if m else it[:2]
            if key not in g:
                if key not in order:
                    order.insert(at, key)
                at = order.index(key) + 1
            g.setdefault(key, []).append((int(m.group(2)) if m else None, it[2]))
        groups.append(g)
    out = []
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
            dims = at = ''
            idx = [[i for i, _x in xs] for _e, xs in have]
            if indexed != {False}:
                # an instance array, or the escaped names of a netlist: `\\t[0] ` and `\\t[1] ` of two cells, with a gap,
                # `\\t ` and `\\t[0] `, `\\m[0][1] ` (rounds 33 and 34, MEDIUM). What is not a plain array is written
                # instance by instance, with the same paths
                if '[' in b or indexed != {True} or any(len({x for _i, x in xs}) != 1 for _e, xs in have) or \
                        any(abs(y - x) != 1 for xs in idx for x, y in zip(xs, xs[1:])):
                    if any(xs != idx[0] for xs in idx):
                        raise NotMirrored(f'instances {b}[...] not the same in the versions of its module')
                    for j, i in enumerate(idx[0]):
                        text, k, check = cell(b, [(e, xs[j][1]) for e, xs in have])
                        name = _vname(b if i is None else f'{b}[{i}]')
                        out.append(f'{ind}{text} {name} ();')
                        if k not in checked:
                            checked.add(k)
                            out.append(f'{ind}wire fnx_dup_{_safe(k)} = {name}.{check};')
                    continue
                at = f'[{_choice([(e, xs[0]) for e, xs in zip([e for e, _xs in have], idx)])}]'
                dims = f'{at[:-1]}:{_choice([(e, xs[-1]) for e, xs in zip([e for e, _xs in have], idx)])}] '
            text, k, check = cell(b, [(e, xs[0][1]) for e, xs in have])
            out.append(f'{ind}{text} {_vname(b)} {dims}();')
            if k not in checked:
                # the first instance of each module, from its own block: a path from outside does not work when the
                # branches of a generate if have the same names (see testo_sv, fnx_dup)
                checked.add(k)
                out.append(f'{ind}wire fnx_dup_{_safe(k)} = {_vname(b)}{at}.{check};')
            continue
        if indexed == {False}:
            # the branches of a generate if can have the same name, or none (then both are genblk1), and other things
            # inside (six reviewers of round 33): one `if` for all when it can be written, or an `else if` for each
            parts, before = [[(e, xs[0][1]) for e, xs in have]], set(checked)
            try:
                blocks = [_mirror_lines(parts[0], cell, shape, marks, checked, depth + 1, ind + '  ')]
            except NotMirrored:
                checked.intersection_update(before)
                by_shape = {}
                for e, x in parts[0]:
                    by_shape.setdefault(shape(x), []).append((e, x))
                parts = list(by_shape.values())
                if len(parts) == 1:
                    raise
                blocks = [_mirror_lines(x, cell, shape, marks, checked, depth + 1, ind + '  ') for x in parts]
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
                               depth + 1, ind + '  '),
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


def uscite_bloccanti(cima, moduli):
    """porte di uscita di `cima` che nel chip cambiano con `=` in un processo svegliato da un fronte (revisori dei giri 5
    e 6): ogni scrittura (VARREF o VARXREF con accesso WR o RW) che non è il bersaglio di un `<=` (ASSIGNDLY), dentro un
    ALWAYS o un INITIAL che ha un fronte (SENITEM POS, NEG o BOTH) in qualunque punto, nella lista di sensibilità (`always @(posedge clk)`) o nel corpo (`always begin
    @(posedge clk) ...`, `initial forever @(posedge clk) ...`), scritta sulla porta stessa, su una variabile collegata
    con `assign porta = var` (anche a catena) o sulla porta di uscita di un'istanza collegata alla porta (`.y(porta)`).
    Le variabili si confrontano per indirizzo (`varp`), non per nome: una variabile locale con il nome della porta non
    conta. Nel guscio queste uscite si scrivono con `=` come nel chip: chi le usa come clock (un'altra istanza, un
    `@(posedge q)` del banco) o le legge al fronte vede il valore nello stesso punto del passo."""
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
            if len({v for _e, v in fronti}) > 1:
                raise ErroreGuscio(f'un blocco di {mod.get("name")} ha più di un fronte (reset asincrono o due clock): '
                                   f'il FNX-IR v0 legge tutto solo al fronte del clock, il chip no; è FNX-IR v2 (N5), '
                                   f'non G1')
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


def time_zero(chip, top, clock, inputs, outputs):
    """What the chip's outputs do at time 0, measured by running the chip alone in Verilator (rounds 33 and 34: read
    from the source tree, five reviewers found forms that the rules missed, or took for others, in both directions).
    A bench sees an output change at time 0 when the chip gives its first value in an `initial` block, on the port or
    behind it, and not when it is there before (a declaration, a tie-off): the wrapper must do the same. The probe
    reads each output before the chip's own `initial` blocks run (the top module's come first) and after time 0, and
    counts its changes; it runs once as a bench does and 16 times with random values in what nobody has written yet
    (`+verilator+rand+reset+2`), so a value nobody wrote shows because it is not always the same.
    outputs: [(name, width, first value in the engine)] -> {name: (declared value or None, value given in the wrapper's
    `initial` or None)}. An output that at the end of time 0 has another value than the engine's stops: the engine
    would give wrong values (an `always @*` that reads nothing never runs: round 34, MEDIUM)."""
    if not outputs:
        return {}
    ports = ', '.join([f'.{clock}(fnx_clk)', *(f".{n}({w}'d0)" for n, w in inputs)])
    lines = ['module fnx_time_zero;', '  reg fnx_clk = 0;', f'  {top} fnx_dut({ports});']
    show = []
    for k, (n, w, _v) in enumerate(outputs):
        lines += [f'  reg [{w - 1}:0] fnx_before_{k}; integer fnx_changes_{k} = 0;',
                  f'  always @(fnx_dut.{n}) fnx_changes_{k} = fnx_changes_{k} + 1;',
                  f'  initial fnx_before_{k} = fnx_dut.{n};']
        show.append(f'$display("FNX_TIME_ZERO {k} %h %h %0d", fnx_before_{k}, fnx_dut.{n}, fnx_changes_{k});')
    lines += ['  initial begin #1', *(f'    {x}' for x in show), '    $finish;', '  end', 'endmodule']
    with tempfile.TemporaryDirectory(prefix='fnx_time_zero_') as d:
        probe = os.path.join(d, 'probe.sv')
        open(probe, 'w').write('\n'.join(lines) + '\n')
        launcher = os.path.join(os.path.dirname(_verilator()), 'verilator')
        r = subprocess.run([launcher, '--binary', *TEMPO_BANCO, '-Wno-fatal', '-Wno-lint', '-Wno-style', '--x-initial',
                            'unique', '-CFLAGS', '-O0', '-j', '2', '--top-module', 'fnx_time_zero', '-Mdir',
                            os.path.join(d, 'obj'), chip, probe], capture_output=True, text=True)
        if r.returncode:
            raise ErroreGuscio(f'the probe of the outputs at time 0 does not build: {_primo_errore(r.stdout + r.stderr)}')
        runs = []
        for seed in range(17):
            random = ['+verilator+rand+reset+2', f'+verilator+seed+{seed}'] if seed else []
            r = subprocess.run([os.path.join(d, 'obj', 'Vfnx_time_zero'), *random], capture_output=True, text=True)
            got = {int(k): (int(x, 16), int(y, 16), int(c)) for k, x, y, c in
                   re.findall(r'^FNX_TIME_ZERO (\d+) (\w+) (\w+) (\d+)$', r.stdout, re.M)}
            if len(got) != len(outputs):
                raise ErroreGuscio(f'the probe of the outputs at time 0 stopped: {(r.stdout + r.stderr)[-300:]}')
            runs.append(got)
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
        else:
            raise ErroreGuscio(f'output {n} is {first:x} in Verilator before the chip\'s `initial` blocks too, but it '
                               f'changes at time 0 (a register that only an `initial` writes): the wrapper cannot do '
                               f'both')
    return out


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


def classifica(f, senza):
    """-> (ingressi [(nome, w)], uscite [(nome, w, tipo, valore)]) dal solo FNX-IR (prima di compilare); tipo = 'reg'
    (valore = nome del registro), 'const' (valore = la costante) o 'x' (in `senza`). Si ferma (ErroreGuscio) sulle
    uscite che non sono registri né costanti e non sono in `senza`."""
    if not f.clock:
        raise ErroreGuscio('il FNX-IR non ha un clock: nessun registro (chip combinatorio, o con solo uscite '
                           'costanti, revisore esterno del giro 5); il guscio di G1 serve un chip con registri')
    uscite, g3 = [], []
    for n, v in f.uscite:
        w = f.larghezza(v)
        if v in f.regs:
            uscite.append((n, w, 'reg', f.regs[v]['nome']))
        elif v in f.nodi and f.nodi[v][0] == 'const':
            uscite.append((n, w, 'const', f.nodi[v][3][0] % (1 << w)))
        elif n in senza:
            uscite.append((n, w, 'x', None))
        else:
            g3.append(n)
    if g3:
        raise ErroreGuscio(f'{len(g3)} uscite non sono registri né costanti (G3: dipendono da logica dopo i registri o '
                           f'da ingressi dello stesso ciclo): {", ".join(g3[:20])}; con --senza restano a X')
    ignoti = sorted(set(senza) - {n for n, _v in f.uscite})
    if ignoti:
        raise ErroreGuscio(f'--senza: uscite che il chip non ha: {ignoti}')
    ingressi = [(n, w) for _i, n, w in f.ingressi]
    for n in [f.clock] + [n for n, _w in ingressi] + [u[0] for u in uscite]:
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


APRE = ('module', 'macromodule', 'interface', 'program', 'package', 'class', 'checker', 'primitive', 'config')
# a directive anywhere outside a string, with its own arguments only (gstack reviewer of round 30, MEDIUM: after
# `endmodule : name` or after a /*verilator ...*/ comment on the same line it was not repeated after the wrapper)
PEZZO_TEMPO = re.compile(r'"(?:\\.|[^"\\\n])*"|(?P<dir>`(?:timescale[ \t]*\d+[ \t]*[munpf]?s[ \t]*/[ \t]*\d+[ \t]*[munpf]?s'
                         r'|default_nettype[ \t]+[A-Za-z_]\w*|unconnected_drive[ \t]+pull[01]|'
                         r'(?:nounconnected_drive|resetall|celldefine|endcelldefine)(?![\w$])))|'
                         r'(?P<apre>(?:^|(?<=;)|(?<=\*\))|(?<=endmodule)|(?<=endinterface)|(?<=endpackage)|(?<=endprogram))\s*(?:' + '|'.join(APRE) + r')\b(?:\s+(?:static|automatic))?\s*'
                         r'(?P<nome>[A-Za-z_][A-Za-z0-9_$]*)?)|'
                         r'(?P<chiude>\bend(?:' + '|'.join(APRE) + r')\b)|(?P<tempo>\btime(?:unit|precision)\b[^;]*;)',
                         re.MULTILINE)


CONTROLLO = re.compile(r'`(ifdef|ifndef|elsif)\b[ \t]*(\([^)\n]*\)|[A-Za-z_][A-Za-z0-9_$]*)')
NOME_MACRO = r'[A-Za-z_][A-Za-z0-9_$]*'
DIRETTIVA = re.compile(r'`(ifdef|ifndef|elsif|else|endif|define|undefineall|undef|include)\b')
COMMENTO = re.compile(r'"(?:\\.|[^"\\\n])*"|//[^\n]*|/\*.*?\*/', re.S)


def _senza_commenti(t):
    """I commenti diventano spazi (con gli stessi a capo); le stringhe restano (servono agli `include)."""
    return COMMENTO.sub(lambda m: m.group(0) if m.group(0).startswith('"') else '\n' * m.group(0).count('\n') + ' ', t)


def _espanse(file_v, pre):
    """-> (nomi delle macro usate come `NOME nei file letti da Verilator, anche le direttive come `undefineall; nomi
    provati con `ifdef/`ifndef/`elsif più di una volta in tutti quei file)."""
    testo = pre(*file_v, piatto=False)
    file_ = [os.path.abspath(x) for x in file_v]
    for m in re.finditer(r'^`line \d+ "((?:\\.|[^"\\])*)"', testo, re.M):
        f = m.group(1).replace('\\"', '"').replace('\\\\', '\\')
        if os.path.isfile(f):
            file_.append(os.path.abspath(f))
    nomi, prove = set(), {}
    for f in dict.fromkeys(file_):
        s = _senza_commenti(open(f, errors='surrogateescape').read())
        nomi |= set(re.findall(rf'`({NOME_MACRO})', s))
        for c in CONTROLLO.finditer(s):
            for x in re.findall(NOME_MACRO, c.group(2)):
                prove[x] = prove.get(x, 0) + 1
    return nomi, {x for x, k in prove.items() if k > 1}


def _guardia_del_file(t, espanse=frozenset(), provate_piu=frozenset()):
    """-> (nome, corpo) se tutto il file è dentro `ifndef X / `define X ... `endif e X non si usa mai come `X nei file
    letti (espanse): la guardia di un include, anche con un valore come `define X_VH 1, altrimenti (None, t). Solo la
    forma che copre tutto il file: un `ifndef X `define X 5 `endif in mezzo al file è il valore di serie di una macro, e
    va controllato (revisori del giro 20, ALTO). Una X usata come `X è un valore di serie anche se copre tutto il file
    (revisore esterno del giro 23, MEDIO: `ifndef PASSO / `define PASSO 8'h01 / `define BASE ... / `endif, con
    +define+PASSO=8'h05 chip q 45, guscio q 41 senza avvisi; il giro 23 voleva `define X senza valore, e così
    `define CFG_MH_VH 1 di chip/macro_header fermava il guscio: revisore gstack del giro 24, MEDIO)."""
    m = re.match(rf'\s*`ifndef[ \t]+({NOME_MACRO})[ \t]*\r?\n\s*`define[ \t]+\1\b[^\n]*\n', t)
    # X provata anche fuori dalla sua guardia (`ifdef GU_CFG_VH nel chip) non è solo una guardia: si controlla (revisore
    # esterno del giro 25, MEDIO: un file prima che include l'header, chip q 42, guscio q 41)
    if not m or m.group(1) in espanse or m.group(1) in provate_piu:
        return None, t
    fondo = 1
    for d in DIRETTIVA.finditer(t, m.end()):
        if d.group(1) in ('ifdef', 'ifndef'):
            fondo += 1
        elif d.group(1) == 'endif':
            fondo -= 1
            if fondo == 0:
                if t[d.end():].strip():
                    return None, t
                corpo = t[m.end():d.start()]
                return (m.group(1), corpo) if corpo.strip() else (None, t)
    return None, t


def macro_controllate(file_v, pre):
    """-> (nomi delle macro che i file del chip, e i loro `include`, controllano con `ifdef, `ifndef o `elsif e il cui
    stato all'inizio del chip conta; [(guardia, macro, definita)] per le macro della forma (a) dentro un header con la
    guardia (b); nomi tolti con `undef). Un banco che ne definisce una con `+define+` o in un file prima del chip
    cambierebbe il chip e non il guscio (revisore esterno del giro 18, MEDIO: con `+define+LUNGO` il banco dopo il chip
    faceva 20 cicli, dopo il guscio 5): il guscio le controlla tutte. Solo due forme, provate, non si controllano
    (giro 20, la strada "solo le forme già provate" dopo un ALTO del giro 20 sulla prova con -D del giro 19, che lasciava
    passare il valore di serie e due macro una dentro l'altra):
    (a) una macro che il chip definisce o toglie (`define, `undef) fuori da ogni `ifdef prima di provarla: da lì in
        poi il suo stato non dipende dal banco (revisori del giro 19, MEDIO: l'header del chip incluso anche dal banco);
    (b) la guardia che copre tutto un header (`ifndef X / `define X ... `endif fino alla fine del file).
    I file si leggono nell'ordine di Verilator, seguendo gli `include (anche quelli dentro un ramo che non si prende:
    più macro, mai meno). Se un `include non si trova da qui, o Verilator legge un file che qui non si è letto, non si
    toglie la forma (a): si controllano tutte le macro provate in tutti i file letti da Verilator, meno le guardie (b)."""
    cartelle = [x[2:] for x in _cartelle(file_v)]
    stato, letti, guardie, provate, legami, tolte = {}, set(), {}, set(), {}, set()
    tutte_tolte = [False]
    espanse = _espanse(file_v, pre)[0]

    class NonSeguito(Exception):
        pass

    da_verilator = []
    for m in re.finditer(r'^`line \d+ "((?:\\.|[^"\\])*)"', pre(*file_v, piatto=False), re.M):
        f = m.group(1).replace('\\"', '"').replace('\\\\', '\\')
        if os.path.isfile(f) and os.path.abspath(f) not in da_verilator:
            da_verilator.append(os.path.abspath(f))

    def trova(nome):
        # nelle cartelle di _cartelle, nello stesso ordine in cui le ha Verilator (le -I, la cartella di lavoro, poi
        # quelle dei file del chip: revisori dei giri 22 e 23): il primo che c'è, come Verilator
        for c in cartelle:
            q = os.path.abspath(os.path.join(c, nome))
            if os.path.isfile(q):
                return q
        raise NonSeguito(f'`include "{nome}" non trovato')

    def leggi(f, base, catena, sopra):
        if len(catena) > 40 or f in catena:
            raise NonSeguito(f'`include a catena troppo lunga o in cerchio ({f})')
        letti.add(os.path.abspath(f))
        # a guard tested outside its header is no longer read here (giro 25 provate_piu): from round 27 every guard is
        # measured by including its header before the chip (_measured_macros; gstack reviewer of round 27, HIGH: the
        # round 26 `ifndef X `include `endif rule took the guard of another header)
        g, t = _guardia_del_file(_senza_commenti(open(f, errors='surrogateescape').read()), espanse)
        if g and os.path.abspath(f) not in da_verilator:
            # a header Verilator does not read (in a branch not taken) is not a guard: its X, tested in the chip, is
            # checked (gstack reviewer of round 26, MEDIUM: chip q 42, wrapper q 41)
            g = None
        if g:
            guardie.setdefault(g, os.path.abspath(f))
            sopra = sopra + [g]
        fondo, pos = 0, 0
        while True:
            m = DIRETTIVA.search(t, pos)
            if not m:
                return
            d, pos = m.group(1), m.end()
            fine_riga = t.find('\n', pos)
            fine_riga = len(t) if fine_riga < 0 else fine_riga
            if d in ('ifdef', 'ifndef', 'elsif'):
                c = CONTROLLO.match(t, m.start())
                if not c or t.startswith('``', c.end()):
                    raise ErroreGuscio(f'un `{d} con un nome che non si legge da qui ({t[m.start():fine_riga].strip()[:60]}): '
                                       f'forma non provata')
                for n in re.findall(NOME_MACRO, c.group(2) if c else ''):
                    stato.setdefault(n, 'controllata')
                    provate.add(n)
                if d != 'elsif':
                    fondo += 1
            elif d == 'endif':
                fondo = max(fondo - 1, 0)
            elif d == 'undefineall':
                # toglie le macro del chip ma non quelle della riga di comando (V3PreProc.cpp, revisore esterno del giro
                # 24, MEDIO: `define VELOCE, `undefineall, `ifdef VELOCE: con +define+VELOCE chip q 42, guscio q 41): da
                # qui nessuna macro è più fissata dal chip
                for x in [x for x, k in stato.items() if k == 'fissata']:
                    del stato[x]
                tutte_tolte[0] = True
            elif d in ('define', 'undef'):
                n = re.match(rf'[ \t]*({NOME_MACRO})', t[pos:fine_riga])
                if n and d == 'undef':
                    tolte.add(n.group(1))
                if n and base + fondo == 0:
                    stato.setdefault(n.group(1), 'fissata')
                    for x in sopra:     # lo stato dopo l'header, se il banco l'ha già letto (vedi testo_sv)
                        legami.setdefault(x, {})[n.group(1)] = d == 'define'
                if d == 'define':    # il corpo, con le righe che continuano con \, non si legge come direttive, ma
                    while fine_riga < len(t) and t[fine_riga - 1:fine_riga] == '\\':   # le sue prove sì (revisori
                        nx = t.find('\n', fine_riga + 1)                              # del giro 21, MEDIO)
                        fine_riga = len(t) if nx < 0 else nx
                    par = re.match(rf'[ \t]*{NOME_MACRO}\(([^)]*)\)', t[pos:fine_riga])
                    parametri = {x.split('=')[0].strip() for x in par.group(1).split(',')} if par else set()
                    for c in CONTROLLO.finditer(t, pos, fine_riga):
                        if t.startswith('``', c.end()):
                            # un nome incollato (`ifdef USA_``n): lo sceglie chi usa la macro (revisori del giro 25,
                            # MEDIO: si controllava USA_, con +define+USA_VELOCE chip q 42, guscio q 41)
                            raise ErroreGuscio(f'un `ifdef con un nome incollato ({c.group(0)}``...) nella macro '
                                               f'{n.group(1) if n else "?"}: G1 non lo segue (forma non provata)')
                        for x in re.findall(NOME_MACRO, c.group(2)):
                            if x in parametri:
                                # il nome provato lo dà chi usa la macro: forma non provata (revisore esterno del giro 24,
                                # MEDIO: `define OPZ(nome, si, no) `ifdef nome ..., con +define+VELOCE chip q 42, guscio
                                # q 41, e controllata era "nome")
                                raise ErroreGuscio(f'un `ifdef sul parametro {x} della macro {n.group(1) if n else "?"}: '
                                                   f'il nome provato lo sceglie chi la usa, G1 non lo segue (forma non '
                                                   f'provata)')
                            stato.setdefault(x, 'controllata')
                            provate.add(x)
                    pos = fine_riga
            elif d == 'include':
                n = re.match(r'[ \t]*(?:"([^"\n]+)"|<([^>\n]+)>)', t[pos:fine_riga])
                if not n:
                    raise NonSeguito(f'`include scritto in una forma non provata ({t[pos:fine_riga].strip()[:60]})')
                leggi(trova(n.group(1) or n.group(2)), base + fondo, catena + [f], sopra)

    try:
        for x in file_v:
            leggi(os.path.abspath(x), 0, [], [])
        if not set(da_verilator) <= letti:
            raise NonSeguito('file letti da Verilator e non qui')
        if 'undefineall' in espanse:
            # un `undefineall in qualsiasi punto (anche in un ramo che non si prende o nel corpo di una macro): nessuna
            # macro è fissata dal chip, si controllano tutte quelle provate (revisore gstack del giro 25, BASSO)
            for x in [x for x, k in stato.items() if k == 'fissata']:
                stato[x] = 'controllata' if x in provate else 'tolta'
            legami.clear()
        fissate = {n for n, k in stato.items() if k == 'fissata'} & provate
        return (sorted(n for n, k in stato.items() if k == 'controllata' and n not in guardie),
                sorted((g, n, v) for g, m in legami.items() for n, v in m.items() if n in fissate), sorted(tolte),
                tutte_tolte[0], guardie)
    except NonSeguito as e:
        # forma non provata: prima (giri 20-24) qui si controllavano tutte le macro provate, ma senza i controlli del
        # ramo di sopra (parametri delle macro, legami delle guardie: revisori del giro 25, MEDIO, chip q 42, guscio q
        # 41); dal giro 25 genera.py si ferma, con il motivo
        raise ErroreGuscio(f'macro del chip: {e}; G1 legge le macro solo se segue tutti gli `include come Verilator '
                           f'(dare le -I del banco; forma non provata)')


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
            open(g, 'w').write(t)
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
        tail = lines[i:]
        h = len(tail) // 2
        if len(tail) % 2 == 0 and tail[:h] == tail[h:]:
            return tail[:h]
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


def macro_text(lines):
    """One `define as the wrapper writes it: every line but the last ends with a backslash (Verilator 5.054 prints a
    `// ... \\` comment line of a body empty and without it: external reviewer of round 26, LOW). The backslash is
    added with no space before it: one space more changes the macro text (a stringified macro, found by fuzz_env.py
    in round 29: chip "      8'd2", wrapper "       8'd2")."""
    return '\n'.join([y if y.endswith('\\') else y + '\\' for y in lines[:-1]] + lines[-1:])


def macro_key(lines):
    """A `define compared between the chip and the wrapper: the lines in order, without the trailing backslash and
    nothing else (one space more is a different macro text)."""
    return tuple(y[:-1] if y.endswith('\\') else y for y in lines)


DESIGN_ELEMENTS = {'module': 'endmodule', 'macromodule': 'endmodule', 'interface': 'endinterface',
                   'program': 'endprogram', 'package': 'endpackage', 'primitive': 'endprimitive',
                   'config': 'endconfig', 'checker': 'endchecker'}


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


def _candidate_names(file_v, pre):
    """Every name written in the files Verilator reads (comments too: more names, never fewer), except ours and the
    directive names (IEEE 1800-2017 section 22), which a bench cannot define. -> (names, files)."""
    files = [os.path.abspath(x) for x in file_v]
    for m in re.finditer(r'^`line \d+ "((?:\\.|[^"\\])*)"', pre(*file_v, piatto=False), re.M):
        f = m.group(1).replace('\\"', '"').replace('\\\\', '\\')
        if os.path.isfile(f):
            files.append(os.path.abspath(f))
    files = list(dict.fromkeys(files))
    names = set()
    for f in files:
        names |= set(re.findall(NOME_MACRO, open(f, errors='surrogateescape').read()))
    directives = {'define', 'undef', 'undefineall', 'ifdef', 'ifndef', 'elsif', 'else', 'endif', 'include',
                  'timescale', 'resetall', 'celldefine', 'endcelldefine', 'default_nettype', 'unconnected_drive',
                  'nounconnected_drive', 'line', 'begin_keywords', 'end_keywords', 'pragma', '__FILE__', '__LINE__'}
    return sorted(n for n in names if not n.startswith(('FNX_', 'fnx_')) and n not in directives), files


def _measured_macros(file_v, pre, candidates, guards, final, verilator_macros):
    """Bench macros that change the chip, measured with the Verilator preprocessor instead of read with regular
    expressions (rounds 26 to 28: each round found an `ifdef form the regexes missed). What is compared is the chip
    text after `verilator -E` and the list of macros the chip leaves at its end (`--dump-defines`, last list, without
    the names the bench defined): a bench macro can change what the chip leaves to the files after it without changing
    the chip text (external reviewer of round 27, MEDIUM: `define TOGLI `ifdef `SCELTA `undef TB_N `endif; gstack
    reviewer of round 28, MEDIUM: `ifdef `SCELTA `define TB_N 5 in a macro body). The definitions are compared, not
    their expansions: a macro the chip leaves and never uses is expanded in the bench's context after the wrapper as
    after the chip (gstack reviewer of round 28, LOW: the round 27 probe stopped such a chip). The names tried are
    those written in the files, plus those in the expansion of every macro the chip leaves (`final`, [(name, call)]:
    a name made by pasting, `define SCELTA VEL``OCE: both reviewers of round 27, MEDIUM). Returns (before,
    command_line, builtin, names, kept, skipped):
    - before: names whose `define in a file read before the chip changes the chip. A guard (`guards`, {name: header})
      is tried by including its header before the chip, as a bench does (reviewers of round 27, HIGH and MEDIUM).
      Then, with every other name defined (and every guarded header included), the names whose absence changes it,
      again with the names found left out, until nothing new is found (`ifdef A `ifdef B `ifndef C: gstack reviewer
      of round 27, MEDIUM). If at the end the chip with all the names left defined still differs from the chip with
      none, no single name explains it and genera.py stops (form not proven). A define that makes the preprocessor
      fail counts (safe side), except a built-in directive name (`verilog, `protect...), which no bench can define.
      Verilator's own macros (`verilator_macros`, VERILATOR, VERILATOR_TIMING...) are tried by removing them with -U
      (--no-timing removes VERILATOR_TIMING): a chip that changes counts (external reviewer of round 28, MEDIUM:
      `define SEL VERILATOR_TIMING and `ifdef `SEL, with --no-timing chip q 42, wrapper q 41);
    - command_line: names (guards too) whose -DNAME=FNX_PROBE_VALUE changes the chip. In Verilator 5.054 a
      command-line define wins over the chip's own `define (DEFOVERRIDE warning, MISURATO), a file before does not;
    - builtin: the built-in directive names found; names: the names tried;
    - kept: names that keep after the chip a value the bench gave them before it, not the chip's own;
    - skipped: (guard, name) for each macro the chip does not leave when the bench defines the guard by itself."""
    import concurrent.futures as cf
    workdir = tempfile.mkdtemp(prefix='fnx_macros_')
    builtin = set()

    def state(defs, includes=(), extra=()):
        # -> (chip text, {name: `define element} the chip leaves), None if the preprocessor fails
        f = os.path.join(workdir, f'before_{threading.get_ident()}.sv')
        # the headers after the defines: as a bench that includes a header, its macros keep the header's values
        open(f, 'w').write(''.join(f'`define {d} FNX_PROBE_VALUE\n' for d in defs) +
                           ''.join(f'`include "{h}"\n' for h in includes))
        try:
            chip = pre(*extra, f, *file_v)
            left = {n: macro_key(x) for n, x in final_macros(pre, [f, *file_v], workdir, extra).items()}
        except ErroreGuscio as e:
            if len(defs) == 1 and not includes and 'Attempting to define built-in directive' in str(e):
                builtin.add(defs[0])
            return None
        return chip, left

    def same(a, b, drop=()):
        if a is None or b is None:
            return a is b
        drop = set(drop)
        return a[0] == b[0] and {k: v for k, v in a[1].items() if k not in drop} == \
            {k: v for k, v in b[1].items() if k not in drop}
    try:
        base = state([])
        if base is None:
            raise ErroreGuscio('chip macros: the chip does not pass the preprocessor (form not proven)')
        # the names in the expansion of the macros the chip leaves (a call that fails alone is left out)
        after = os.path.join(workdir, 'after.sv')
        expanded = ''
        for n, c in final:
            open(after, 'w').write(f'FNX_PROBE_DEF_{n} {c}\n')
            try:
                expanded += pre(*file_v, after)
            except ErroreGuscio as e:
                if 'Recursive `define' in str(e):
                    # only a command-line define of the same name makes it usable, and the wrapper removes that one
                    # before its own checks can speak (fuzz_env.py, round 33: a build error without our name)
                    raise ErroreGuscio(f'chip macros: the chip leaves {n} defined with itself ({e}): form not proven')
        names = sorted((set(candidates) | {n for n in re.findall(NOME_MACRO, expanded)
                                           if not n.startswith(('FNX_', 'fnx_'))}) - set(guards))
        found, overridden, kept, skipped = set(), set(), set(), set()
        with cf.ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
            for n, s_ in zip(names, ex.map(lambda n: state([n]), names)):
                if not same(s_, base, [n]) and n not in builtin:
                    found.add(n)
                elif s_ is not None and n in base[1] and s_[1].get(n) != base[1][n]:
                    # the chip leaves n with its own value, but keeps a value the bench gave it before (a guard
                    # defined by the bench with another value): the wrapper writes the chip's value, so it checks
                    # the bench's one (found by fuzz_env.py in round 29: `define H_VH A before the chip, chip H_VH=A,
                    # wrapper H_VH empty)
                    kept.add(n)
            for g, s_ in zip(sorted(guards), ex.map(lambda g: state([], [guards[g]]), sorted(guards))):
                if not same(s_, base):
                    found.add(g)
            # a guard the bench defines itself, with another value than its header's: the chip skips the header and
            # keeps the bench's value (found by fuzz_env.py in round 29)
            for g, s_ in zip(sorted(guards), ex.map(lambda g: state([g]), sorted(guards))):
                if s_ is None:
                    continue
                if g in base[1] and s_[1].get(g) != base[1][g]:
                    kept.add(g)
                # without its header the chip can only lose macros (`skipped`, checked one by one if the bench defines
                # the guard: direttive_da_verilog). If something is there that the header removes, the guard itself or
                # another macro, or has another value, the header is not a plain one and the wrapper checks the guard
                # (fuzz_env.py, round 33: a header with `undef of its own guard, or with `undefineall)
                if any(k not in base[1] or (k != g and base[1][k] != v) for k, v in s_[1].items()):
                    found.add(g)
                skipped |= {(g, k) for k in base[1] if k not in s_[1]}
            own = sorted(set(verilator_macros) & set(names))
            # -U does not remove VERILATOR_TIMING, which --timing defines after it (MISURATO): --no-timing does
            for n, s_ in zip(own, ex.map(lambda n: state([], extra=['--no-timing' if n == 'VERILATOR_TIMING'
                                                                     else f'-U{n}']), own)):
                if not same(s_, base, [n]):
                    found.add(n)
            tried = [n for n in names + sorted(guards) if n not in builtin]
            for n, s_ in zip(tried, ex.map(lambda n: state([], extra=[f'-D{n}=FNX_PROBE_VALUE']), tried)):
                if not same(s_, base, [n]):
                    overridden.add(n)
            usable = [n for n in names if n not in builtin and n not in verilator_macros]
            headers = sorted(set(guards.values()))
            while True:
                defined = [n for n in usable if n not in found]
                ref = state(defined, headers)
                if ref is None:
                    # with every name defined the chip does not pass the preprocessor (a branch that does not
                    # compile): one level at a time, each found name defined with each other name
                    more, frontier = set(), set(found)
                    while frontier:
                        new = set()
                        for f_ in sorted(frontier):
                            r1 = state([f_])
                            rest = [n for n in usable if n not in found | more | new and n != f_]
                            for n, s_ in zip(rest, ex.map(lambda n: state([f_, n]), rest)):
                                if not same(s_, r1, [f_, n]):
                                    new.add(n)
                        more |= new
                        frontier = new
                    found |= more
                    break
                new = {n for n, s_ in zip(defined, ex.map(lambda n: state([x for x in defined if x != n], headers),
                                                          defined)) if not same(s_, ref, defined)}
                if not new:
                    if not same(ref, state([], headers), defined):
                        raise ErroreGuscio('chip macros: with all the bench names left defined the chip changes, but '
                                           'no single name explains it (form not proven)')
                    break
                found |= new
    finally:
        shutil.rmtree(workdir, ignore_errors=True)
    return found, overridden - found, builtin, names, kept - found, skipped


def _override_checks(names, builtin_values):
    """For the chip macros that a command-line define overrides (see _measured_macros): inside its module the wrapper
    redefines each one with a sentinel value and compares its stringified expansion with the sentinel. A command-line
    define wins over the redefinition (DEFOVERRIDE), the comparison fails and the wrapper does not compile; without one
    the sentinel is there and the macro is removed again (the `define lines after the module put back the chip's
    final values, as the chip leaves them). This catches a -D with any value, also the chip's own final one (external
    reviewer of round 27, MEDIUM: `define PASSO 8'd1 used, then `define PASSO 8'd2 at the end, +define+PASSO=8'd2
    chip q 42, wrapper q 41), and does not depend on `__LINE__ (both reviewers of round 27, LOW). A file read before
    the chip does not stop it, as with the chip. For Verilator's own macros (`SV_COV_OK...) the value is compared with
    Verilator's, without a redefinition (external reviewer of round 27, LOW). -> (checks [(name, lines)], names to
    stop on with `ifdef instead: a Verilator macro whose value cannot be written as a string)."""
    checks, fallback = [], []
    for i, n in enumerate(names):
        if n in builtin_values:
            v = builtin_values[n]
            if not re.fullmatch(r'[A-Za-z0-9_\-+ ]*', v):
                fallback.append(n)
                continue
            lines = [f'localparam string fnx_macro_{i} = `FNX_STR_CHECK(`{n});']
            expected = f'"{v}"'
        else:
            lines = ['/* verilator lint_save */', '/* verilator lint_off REDEFMACRO */',
                     f'`define {n} FNX_PROBE_SENTINEL',
                     f'localparam string fnx_macro_{i} = `FNX_STR_CHECK(`{n});',
                     f'`undef {n}', '/* verilator lint_restore */']
            expected = '"FNX_PROBE_SENTINEL"'
        checks.append((n, lines + [f'if (fnx_macro_{i} != {expected}) begin : fnx_stop_{i}',
                                   f'  FNX_GUSCIO_FERMO_macro_{n}_overridden_by_a_command_line_define fnx_stop();',
                                   'end']))
    return checks, fallback


def _kept_checks(names, fine, file_v, pre):
    """For the chip macros that keep a value a bench file before gave them (see _measured_macros, `kept`): inside its
    module, before the other checks, the wrapper compares the bench's value, if there is one, with the value the chip
    leaves (its stringified expansion, measured with `verilator -E` after the chip), and does not compile if they
    differ. A macro with arguments cannot be stringified: the wrapper stops if the bench defines it at all. ->
    (checks [(name, lines)], names to stop on with `ifdef)."""
    checks, stop = [], []
    with tempfile.TemporaryDirectory(prefix='fnx_kept_') as d:
        for i, n in enumerate(names):
            if re.match(rf'`define[ \t]+{re.escape(n)}\(', fine[n][0]):
                stop.append(n)
                continue
            p = os.path.join(d, 'probe.sv')
            open(p, 'w').write('`define FNX_STR_CHECK(x) `"x`"\nFNX_KEPT_BEGIN `FNX_STR_CHECK(`' + n + ') FNX_KEPT_END\n')
            m = re.search(r'FNX_KEPT_BEGIN\s*("(?:\\.|[^"\\\n])*")\s*FNX_KEPT_END', pre(*file_v, p))
            if not m:
                stop.append(n)
                continue
            checks.append((n, [f'`ifdef {n}', f'localparam string fnx_kept_{i} = `FNX_STR_CHECK(`{n});',
                               f'if (fnx_kept_{i} != {m.group(1)}) begin : fnx_stop_kept_{i}',
                               f'  FNX_GUSCIO_FERMO_macro_{n}_defined_before_the_wrapper_with_another_value fnx_stop();',
                               'end', '`endif']))
    return checks, stop


def _calls(define):
    """The calls of a macro (its `define line as `verilator --dump-defines` writes it) that show its text: `NAME, or
    with placeholder arguments; a second one, with the arguments that have a default left empty, shows the defaults."""
    m = re.match(rf'`define[ \t]+({NOME_MACRO})(\()?', define)
    if not m.group(2):
        return [f'`{m.group(1)}']
    depth, pieces = 1, ['']
    for x in re.findall(r'"(?:\\.|[^"\\])*"|.', define[m.end():], re.S):
        depth += (x in ('(', '[', '{')) - (x in (')', ']', '}'))
        if not depth:
            break
        if x == ',' and depth == 1:
            pieces.append('')
        else:
            pieces[-1] += x
    n = len(pieces) if ''.join(pieces).strip() else 0
    full = [f'FNX_ARG{j}' for j in range(n)]
    short = ['' if '=' in pieces[j] else x for j, x in enumerate(full)]
    return [f'`{m.group(1)}({", ".join(x)})' for x in ([full, short] if short != full else [full])]


def _header_checks(guards, base, fine, file_v, pre):
    """For the headers with a guard ({guard: header}): when the bench has the guard defined, the chip skips the header
    and uses the macros as the bench left them, so each macro must still be the header's (external reviewer of
    round 34, HIGH: a file before the chip includes the header, then `undef and `define TIMEOUT 8'd10, chip 10,
    wrapper 200; gstack reviewer, MEDIUM: two guards defined by hand, each header sets DW if the other did not). What
    each header leaves is measured by including it alone. The stringified expansion is compared inside the module of
    the wrapper, before the other checks; a macro that is one string is compared as a string. Only that it is defined
    is checked for one that uses `__LINE__ or `__FILE__, or that has a string inside other text (RISULTATI.md). One
    that uses a macro of another file can have two values: before that file is read, and after the chip.
    -> ([(guard, macro)] that must be defined, checks [(macro, lines)], {macro: guards whose header gives it, its value
    compared})."""
    must, checks, compared = [], [], {}
    with tempfile.TemporaryDirectory(prefix='fnx_header_') as d:
        for g, h in sorted(guards.items()):
            alone = os.path.join(d, 'alone.sv')
            open(alone, 'w').write(f'`include "{h}"\n')
            left = {n: x for n, x in final_macros(pre, [alone], d).items() if base.get(n) != x}
            must += [(g, n) for n in left if n != g]
            calls = {(n, c): c for n, x in sorted(left.items()) if n != g for c in _calls(macro_text(x))}

            def expansions(names, blank, files=()):
                f = os.path.join(d, f'lines_{blank}.sv')
                open(f, 'w').write('\n' * blank + ('' if files else f'`include "{h}"\n') + '`define FNX_STR_CHECK(x) `"x`"\n' + ''.join(
                    f'FNX_HEADER_BEGIN {i} `FNX_STR_CHECK({calls[n]}) FNX_HEADER_END\n' for i, n in enumerate(names)))
                try:
                    t = pre(*files, f)
                except ErroreGuscio:        # one that cannot be expanded here (it uses a macro of another file)
                    if len(names) == 1:
                        return {}
                    return {n: x for y in names for n, x in expansions([y], blank, files).items()}
                return {names[int(i)]: x for i, x in re.findall(r'FNX_HEADER_BEGIN (\d+) (.*?) FNX_HEADER_END', t, re.S)}
            one, two = expansions(list(calls), 0), expansions(list(calls), 7)
            others = expansions([y for y in one if '`' in one[y] and fine.get(y[0]) == left[y[0]]], 0, file_v)
            for (n, c), x in one.items():
                if two.get((n, c)) != x or '\n' in x:
                    continue
                call = f'`FNX_STR_CHECK({c})'
                if re.fullmatch(r'""(\\.|[^"\\])*""', x):
                    call, x = c, x[1:-1]
                elif '"' in x[1:-1]:
                    continue
                k, after = len(checks), others.get((n, c), x)
                after = f' && {call} != {after}' if after != x and '"' not in after[1:-1] else ''
                compared.setdefault(n, [])
                if g not in compared[n]:
                    compared[n].append(g)
                checks.append((n, [f'`ifdef {g}', f'`ifdef {n}', f'if ({call} != {x}{after}) begin : fnx_stop_header_{k}',
                                   f'  FNX_GUSCIO_FERMO_macro_{n}_not_as_the_header_of_{g}_leaves_it fnx_stop();',
                                   'end', '`endif', '`endif']))
    return must, checks, compared


def _measured_undefs(file_v, pre, candidates, files):
    """Names the chip removes (`undef, also inside a macro body or an `include) from a file read before it: a file
    before the chip defines them all, a file after tests them, through the Verilator preprocessor (gstack reviewer of
    round 26, LOW: `define DROP `undef TB_LONG used at the end, chip 5 cycles, wrapper 20). If the preprocessor fails
    with every name defined (the chip can take branches that do not compile), each name with a written `undef in any
    file Verilator reads is tried alone (gstack reviewer of round 27, LOW: only the chip files were read, not the
    headers). Returns the removed names."""
    def measure(names):
        with tempfile.TemporaryDirectory(prefix='fnx_undefs_') as d:
            before, after = os.path.join(d, 'before.sv'), os.path.join(d, 'after.sv')
            open(before, 'w').write(''.join(f'`define {n} FNX_PROBE_VALUE\n' for n in names))
            open(after, 'w').write(''.join(f'`ifdef {n}\nFNX_PROBE_KEPT_{n}\n`else\nFNX_PROBE_GONE_{n}\n`endif\n'
                                           for n in names))
            try:
                t_ = pre(before, *file_v, after)
            except ErroreGuscio:
                return None
        return {n for n in names if f'FNX_PROBE_GONE_{n}' in t_}
    gone = measure(candidates)
    if gone is not None:
        return gone
    written = set()
    for x in files:
        written |= set(re.findall(rf'`undef[ \t]+({NOME_MACRO})', open(x, errors='surrogateescape').read()))
    gone = set()
    for n in sorted(written):
        r = measure([n])
        if r is None:
            raise ErroreGuscio(f'chip macros: with {n} defined before it, the chip does not pass the preprocessor '
                               f'(form not proven)')
        gone |= r
    return gone


def _toglie_tutte(file_v, pre):
    """True se i file file_v, compilati dopo un file con `define FNX_SONDA_PRIMA, la tolgono (un `undefineall che vale
    davvero), misurato con il preprocessore di Verilator."""
    with tempfile.TemporaryDirectory(prefix='fnx_ua_') as d:
        a, b = os.path.join(d, 'prima.sv'), os.path.join(d, 'dopo.sv')
        open(a, 'w').write('`define FNX_SONDA_PRIMA 1\n')
        open(b, 'w').write('`ifdef FNX_SONDA_PRIMA\nFNX_SONDA_RESTA\n`else\nFNX_SONDA_TOLTA\n`endif\n')
        testo = pre(a, *file_v, b)
    return 'FNX_SONDA_TOLTA' in testo


def direttive_da_verilog(file_v, top=None):
    """-> (righe da mettere in testa al guscio, righe da mettere dopo il modulo del guscio, righe da mettere dentro,
    [(macro controllata dal chip, definita in genera.py)] (vedi macro_controllate), {macro di Verilator: corpo},
    [(guardia, macro, definita)] (vedi macro_controllate), checks inside the module [(macro, lines)], design elements,
    text of the top module, {macro: guards of the headers that give it} (see _header_checks)). Le direttive e i `define` di un file valgono anche per i file compilati dopo (IEEE 1800 §22.5.1, §22.7): un banco senza `timescale`
    dopo il chip prende quello del chip, un `ifdef del banco vede le macro del chip. Il guscio le ripete, nello stesso
    ordine, così il banco dopo il guscio vede lo stesso (revisore esterno del giro 14, ALTO: `#5` diventava 5 ps e il
    chip faceva 12 cicli, il guscio 12.000). Si leggono con il preprocessore di Verilator (`-E`, gli `include` già dentro);
    i `define` sono quelli che restano alla fine dei file (`--dump-defines`) meno quelli che Verilator ha già da solo.
    Anche `timeunit` e `timeprecision` fuori da un modulo valgono per i file dopo (IEEE 1800 §3.14.2.3; revisore esterno
    del giro 15, ALTO: lo stesso effetto con la forma SystemVerilog): vanno nella stessa lista, al loro posto. In testa
    vanno il `timescale e l'`unconnected_drive che valgono dove comincia il modulo del chip (contano anche per il chip
    stesso: revisore esterno del giro 15, BASSO, un ingresso scollegato tirato a 1 nel chip e a 0 nel guscio) e i
    `timeunit`/`timeprecision` fuori dai moduli scritti prima. Il terzo elenco: i `timeunit`/`timeprecision` scritti
    dentro il modulo del chip, che vanno dentro il modulo del guscio (in Verilator 5.054 valgono anche per i moduli dopo
    senza un tempo loro, V3LinkLevel.cpp: revisore gstack del giro 16, ALTO, il guscio faceva 12.000 cicli invece di
    12)."""
    verilator = _verilator()
    def pre(*arg, piatto=True):
        r = subprocess.run([verilator, '-E', *TEMPO_BANCO, *(['-P'] if piatto else []), '-Wno-fatal', *_cartelle(file_v), *arg],
                           capture_output=True, text=True)
        if r.returncode:
            raise ErroreGuscio(f'Verilator -E (direttive del chip) si è fermato: {_primo_errore(r.stderr)}')
        return r.stdout
    testo = pre(*file_v)
    elements = []
    unit = _unit_items(testo, elements)
    if unit:
        raise ErroreGuscio(f'declarations outside the modules (compilation unit, IEEE 1800-2017 3.12.1), first word '
                           f'"{unit[0]}": Verilator shares them with the bench files before and after the chip, and the '
                           f'wrapper does not have them (form not proven)')
    # the other design elements of the chip get a placeholder in the wrapper with the same name (see testo_sv)
    # (keyword, name, text): the text of a package is copied into the wrapper (see testo_sv)
    # The chip's other design elements keep their place around the top module and the directives between them
    # (gstack reviewer of round 30, HIGH: a package at 1us/1ns with a task `#3`, copied after the wrapper module,
    # took the wrapper's 1ns: chip "at 3030000", wrapper "at 33000"; and Verilator takes the time unit of the whole
    # simulation from the first design element, MISURATO). So each element before the top module goes before the
    # wrapper module and each one after goes after it, in the chip's order, each after the directives (and the
    # `timeunit`/`timeprecision` outside the elements) that come before it in the chip text, from the previous
    # element on. Directives inside a placeholder's module come right after the placeholder. The time and macro
    # probes (controlla_stato) then compare the result with the chip.
    spans = [(a, b or len(testo)) for _k, _n, a, b in elements]
    def replay(lo, hi):
        out = []
        for m in PEZZO_TEMPO.finditer(testo, lo, hi):
            if m.group('dir'):
                out.append(m.group('dir').strip())
            elif m.group('tempo') and not any(a <= m.start() < b for a, b in spans):
                out.append(m.group('tempo').strip())
        return out
    def source(a, b):
        return _escape_new_keywords(testo[a:b]) if _old_keywords(testo, a) else testo[a:b]
    top_span = next(((a, b or len(testo)) for k, n, a, b in elements if n == top), None)
    out, last = [], 0
    for k, n, a, b in elements:
        b = b or len(testo)
        if n == top:
            last = a          # directives inside the top module: the wrapper repeats them at the end (dopo)
            continue
        side = 'before' if top_span is None or a < top_span[0] else 'after'
        head, tail = replay(last, a), ([] if k == 'package' else replay(a, b))
        out.append((k, n, source(a, b), side, head, tail))
        last = b
    elements = out
    for k, n, *_x in elements:
        if k not in ('module', 'macromodule', 'interface', 'package'):
            raise ErroreGuscio(f'a {k} ({n}) in the chip files: the wrapper has no placeholder for it, and a bench '
                               f'{k} with the same name would change the chip and not the wrapper (form not proven)')
    righe, prima, scala, spinta, fondo, visto, nel_top, dentro = [], [], None, None, 0, False, False, []
    azzera, eredita, scala_vista, nel_primo, eredita_dentro = False, False, False, False, []
    for m in PEZZO_TEMPO.finditer(testo):
        if m.group('dir'):
            x = m.group('dir').strip()
            righe.append(x)
            if not visto:
                if x.startswith('`timescale'):
                    scala, scala_vista = x, True
                elif x.startswith(('`unconnected_drive', '`nounconnected_drive')):
                    spinta = x
                elif x.startswith('`resetall'):
                    scala, spinta, azzera = None, None, True
        elif m.group('apre'):
            if fondo == 0 and not visto and not scala_vista and m.group('nome') != top:
                nel_primo = not eredita
                eredita = True     # (il modulo in cima stesso: lo fa già il modulo del guscio)
            if fondo == 0 and top is not None and m.group('nome') == top and \
                    re.match(r'\s*(?:module|macromodule)\b', m.group('apre')):
                visto = nel_top = True
            fondo += 1
        elif m.group('chiude'):
            fondo = max(fondo - 1, 0)
            if fondo == 0:
                nel_top = nel_primo = False
        elif m.group('tempo') and fondo == 1 and nel_top:
            dentro.append(m.group('tempo').strip())
        elif m.group('tempo') and fondo == 1 and nel_primo:
            eredita_dentro.append(m.group('tempo').strip())
        elif m.group('tempo') and fondo == 0:
            righe.append(m.group('tempo').strip())
            if not visto:
                prima.append(m.group('tempo').strip())
    if top is not None and not visto:
        # the top module was never seen opening (external reviewer of round 26, LOW: `endmodule module TOP` on one
        # line, and a later `unconnected_drive went to the wrapper head): form not proven
        raise ErroreGuscio(f'cannot find where module {top} starts in the chip text (form not proven)')
    # anche un `resetall e un `nounconnected_drive prima del modulo vanno in testa: tolgono quello che ha lasciato un
    # file del banco compilato prima (revisore esterno del giro 24, BASSO: `unconnected_drive pull1 in un file prima,
    # chip con `resetall, ingresso scollegato: chip q 40, guscio q 41)
    # un modulo del chip che si apre prima di ogni `timescale del chip prende il `timescale lasciato dal file prima, e
    # Verilator ne unisce la precisione (revisore gstack del giro 24, ALTO: un sotto-modulo con solo timeunit e
    # timeprecision dentro, prima del file con il `timescale: con un file prima a 1ns/1ps chip 4049 fronti, guscio 4065):
    # in testa al guscio un modulo vuoto che si apre allo stesso punto, prima del `timescale del chip
    eredita_m = ['// verilator lint_off MULTITOP',
                 f'module fnx_eredita_{top or "chip"}; {" ".join(eredita_dentro)} endmodule',
                 '// verilator lint_on MULTITOP'] if eredita else []
    prima = (['`resetall'] if azzera else []) + eredita_m + [x for x in (scala, spinta) if x] + prima
    with tempfile.TemporaryDirectory() as d:
        vuoto = os.path.join(d, 'vuoto.v')
        open(vuoto, 'w').write('\n')
        base = final_macros(pre, [vuoto], d)
        fine = final_macros(pre, list(file_v), d)
    # the macros the chip leaves (read exactly, see final_macros) that Verilator does not have by itself, each written
    # with its lines (macro_text)
    definite = [macro_text(x) for n, x in fine.items() if base.get(n) != x]
    di_verilator = {n: re.match(rf'`define[ \t]+{re.escape(n)}([^\n]*)', x[0]).group(1).strip() for n, x in base.items()}
    nomi, legami, tolte, tutte_tolte, guardie = macro_controllate(file_v, pre)
    candidates, files = _candidate_names(file_v, pre)
    # an `ifdef on the result of a macro call (`ifdef `USE(FAST), the name USE_FAST written nowhere): the measurement
    # tries only names it can see, so this form stops (external reviewer of round 28, MEDIUM: +define+USE_FAST chip
    # q 42, wrapper q 41)
    # Also through other macros (`define SEL `USE(FAST), `ifdef `SEL: gstack reviewer of round 29, MEDIUM): an `ifdef
    # on a macro whose definition, or the definition of a macro it uses, has a call stops too.
    texts = {f: open(f, errors='surrogateescape').read() for f in files}
    bodies = {}
    for x in texts.values():
        for m in re.finditer(rf'`define[ \t]+({NOME_MACRO})((?:[^\n\\]|\\.|\\\r?\n)*)', x):
            bodies.setdefault(m.group(1), []).append(m.group(2))
    calls = {n for n, bs in bodies.items() if any(re.search(r'`[A-Za-z_][A-Za-z0-9_$]*[ \t]*\(', b) for b in bs)}
    while True:
        more = {n for n, bs in bodies.items() if n not in calls and
                any(set(re.findall(rf'`({NOME_MACRO})', b)) & calls for b in bs)}
        if not more:
            break
        calls |= more
    for f, x in texts.items():
        m = re.search(r'`(?:ifdef|ifndef|elsif)(?:[ \t]|\\\r?\n)*`[A-Za-z_][A-Za-z0-9_$]*[ \t]*\(', x)
        if not m:
            m = next((y for y in re.finditer(rf'`(?:ifdef|ifndef|elsif)(?:[ \t]|\\\r?\n)*`({NOME_MACRO})', x)
                      if y.group(1) in calls), None)
        if m:
            raise ErroreGuscio(f'chip macros: an `ifdef on a macro call in {f} ("{m.group(0)}"): the name it tests is '
                               f'made when the macro is used (form not proven)')
    # the macros the chip leaves at its end, expanded by the probe of _measured_macros (a function-like one with
    # placeholder arguments)
    final = []
    for x in definite:
        m = re.match(rf'`define[ \t]+({NOME_MACRO})', x)
        if m:
            final += [(m.group(1), c) for c in _calls(x)]
    before, command_line, builtin, names, kept, skipped = _measured_macros(file_v, pre, candidates, guardie, final,
                                                                           set(di_verilator))
    # a guard defined by the bench without the macros its header leaves
    must, header_checks, compared = _header_checks({g: h for g, h in guardie.items() if g not in before}, base, fine, file_v, pre)
    legami = sorted(set(legami) | {(g, n, True) for g, n in skipped if g not in before} | {(g, n, True) for g, n in must})
    nomi = set(nomi) | before
    # every macro the chip leaves defined is checked too, not only those a -D with FNX_PROBE_VALUE changes: a -D with
    # another value can change what the chip does at its end (`define SEL X, `define TOGLI `ifdef `SEL `undef TB_N
    # `endif, `TOGLI: +define+SEL=VERILATOR gave chip 20 cycles, wrapper 5; found while fixing round 27)
    # a Verilator macro tested with `ifdef (so in nomi) can also be used as a value: its value is checked too
    # (external reviewer of round 28, LOW: +define+SV_COV_OK=8'd5, chip q 45, wrapper q 41)
    kept_checks, kept_stop = _kept_checks(sorted(kept - nomi), fine, file_v, pre)
    nomi |= set(kept_stop)
    checks, fallback = _override_checks(sorted(((command_line | {n for n, _c in final}) - nomi) |
                                               (nomi & set(di_verilator))), di_verilator)
    checks = header_checks + kept_checks + checks
    nomi = sorted(nomi | set(fallback))
    controllate = [(n, n in di_verilator) for n in nomi]
    # un `undef del chip vale anche per i file dopo: se toglie una macro che il banco aveva già definito (provato con
    # -D), il guscio la toglie anche lui dopo il modulo, prima dei `define (revisore esterno del giro 22, BASSO: il
    # banco dopo il chip vedeva PIU non definita, dopo il guscio definita)
    alla_fine = set(fine)
    tolte = sorted(set(tolte) | _measured_undefs(file_v, pre, [n for n in names if n not in builtin], files))
    for n in tolte:
        if n in alla_fine:
            continue
        try:
            with tempfile.TemporaryDirectory() as d:
                con = final_macros(pre, list(file_v), d, [f'-D{n}'])
        except ErroreGuscio:     # con la macro definita il chip non passa il preprocessore: la si toglie lo stesso
            con = {}
        if n not in con:
            definite.insert(0, f'`undef {n}')
    # un `undefineall del chip toglie anche le macro dei file prima: lo stesso dopo il guscio, poi le macro che restano
    # (revisore esterno del giro 24, BASSO: 5 contro 20 cicli). Se lo fa si misura con Verilator, con un file prima che
    # definisce una macro e uno dopo che la prova (revisore gstack del giro 25, BASSO: la regola scritta a mano sbagliava
    # con `undefineall in un ramo che non si prende o dentro una macro)
    if tutte_tolte or 'undefineall' in _espanse(file_v, pre)[0]:
        if _toglie_tutte(file_v, pre):
            definite.insert(0, '`undefineall')
    return prima, righe + definite, dentro, controllate, di_verilator, legami, checks, elements, \
        source(*top_span) if top_span else '', compared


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
             direttive=None, case_tenuti=(), interni=None, at_zero=None):
    passati = [(n, w) for n, w, x in ingressi if x]
    reg_out = [(n, w) for n, w, t, _v in uscite if t == 'reg']
    # anche le uscite costanti sono `reg` con il primo valore (vedi time_zero), controllate a ogni fronte come quelle a
    # registro: nel chip possono essere un registro che il banco scrive da fuori (revisori del giro 4)
    tipo_porta = {'reg': 'reg', 'const': 'reg', 'x': 'wire'}
    def dp(n, w):
        s, rng = porte.get(n, (False, None))
        return _decl(w, s, rng)
    # what each output has in its declaration, and what the wrapper's `initial` gives it (time_zero); without the source
    # the first value of the register in the declaration
    first = {n: inizi[n] if t == 'reg' else v for n, _w, t, v in uscite if t != 'x'}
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
        if n in enums:
            return f"  output {'wire' if t == 'x' and enums[n][1] else 'var'} {enums[n][0]} {n}"
        return f'  output {tipo_porta[t]} {dp(n, w)}{n}'
    decl_porte = [(clock, f'  input wire {clock}')] + \
        [(n, decl_in(n, w)) for n, w, _x in ingressi] + \
        [(n, decl_out(n, w, t) + (' = ' + cast(n, f"{w}'h{declared[n]:x}") if declared.get(n) is not None else ''))
         for n, w, t, _v in uscite]
    if porte:   # l'ordine del sorgente, per le istanze con le porte per posizione (revisore esterno del giro 4)
        ordine = list(porte)
        decl_porte.sort(key=lambda d: ordine.index(d[0]))
    decl_porte = [d for _n, d in decl_porte]
    a_in = [f'input logic {_decl(w)}{n}' for n, w in passati]
    a_out = [f'output bit {_decl(w)}{n}' for n, w in reg_out]
    r = [f'// generato da lab/rtl-fpga/g1-g2/genera.py (G1): guscio del chip {top}. Il chip gira nel modello del motore',
         f'// (sha256 del file .fnxm {sha}); a ogni fronte di salita di {clock} il guscio passa gli',
         '// ingressi al motore, fa un Vcycle e mette sulle uscite il valore dei registri dopo il fronte.',
         ('// Porte: stessi nomi, larghezze, intervalli, segno e ordine del chip (connessione per nome o per posizione).'
          if porte else '// Porte: stessi nomi e larghezze del chip, senza segno, intervalli [w-1:0], ordine clock, '
          'ingressi, uscite:\n// collegare solo per nome. Fatto senza sorgente: tutte le uscite cambiano con <=, anche '
          'quelle che nel chip\n// cambiano con = (un\'altra istanza che le usa come clock può vedere ingressi diversi).')]
    senza = [n for n, _w, t, _v in uscite if t == 'x']
    if senza:
        r.append(f'// Uscite lasciate a X (non sono registri né costanti, G3; scelte con --senza): {", ".join(senza)}')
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
    prima, dopo, dentro, controllate = direttive[:4] if direttive is not None else ([], [], [], [])
    if direttive is None:
        r.append('// Direttive e `define del file del chip: non lette (senza --verilog); un banco che le eredita dal file '
                 'del chip qui non le trova')
    elif dopo:
        r.append('// Il `timescale, le direttive e i `define del file del chip sono ripetuti alla fine, così valgono per i '
                 'file compilati dopo come con il chip')
    guardie = []
    if controllate:
        guardie.append('// Macro che il file del chip controlla con `ifdef/`ifndef/`elsif prima di definirle da solo: il '
                       'guscio è fatto con lo stato scritto qui sotto (definite '
                       'solo quelle di Verilator: il convertitore riceve il testo già passato dal preprocessore di Verilator). Se dove si compila il guscio lo stato è diverso '
                       '(+define+, un file compilato prima, un altro simulatore), il guscio non compila e dice quale: lì serve '
                       'il chip vero (genera.py non passa ancora altri `define al chip, scritto fra i limiti)')
        given = direttive[9] if direttive is not None and len(direttive) > 9 else {}
        for n, c in controllate:
            # a header of the chip that the bench reads first can give the macro too (`ifndef W `define W 8): then its
            # value is compared inside the module (_header_checks), and it is not a bench macro
            by_header = [] if c else given.get(n, [])
            guardie += [*(f'`ifndef {g}' for g in by_header), f'`{"ifndef" if c else "ifdef"} {n}',
                        f'`FNX_GUSCIO_FERMO_la_macro_{n}_{"non_e_definita" if c else "e_definita"}_nel_banco_ma_il_guscio_e_fatto_'
                        f'{"con" if c else "senza"}', '`endif', *('`endif' for _g in by_header)]
    legami = direttive[5] if direttive is not None else []
    if legami:
        # forma (a) di macro_controllate dentro un header con la guardia: se il banco ha già letto l'header (la
        # guardia è definita), il chip lo salta e la macro ha lo stato che le ha lasciato il banco; deve essere quello
        # dell'header (revisore gstack del giro 21, BASSO: un file prima includeva l'header e poi toglieva la macro)
        guardie.append('// Macro che un header del chip definisce o toglie: se il banco ha già letto l\'header, devono avere lo '
                       'stato che l\'header lascia, altrimenti il guscio non compila e dice quale')
        for g in dict.fromkeys(x[0] for x in legami):
            guardie.append(f'`ifdef {g}')
            for _g, n, v in (x for x in legami if x[0] == g):
                guardie += [f'`{"ifndef" if v else "ifdef"} {n}',
                            f'`FNX_GUSCIO_FERMO_la_guardia_{g}_e_definita_ma_la_macro_{n}_'
                            f'{"non_e_definita" if v else "e_definita"}', '`endif']
            guardie.append('`endif')
    interni = interni or {'params': [], 'names': {}, 'declared': {}, 'enums_in_modules': set(), 'package_names': set(), 'mirror': None}
    params, mirror = interni['params'], interni['mirror']
    used = mirror['used'] if mirror else set()
    elements = direttive[7] if direttive is not None and len(direttive) > 7 else []
    top_text = direttive[8] if direttive is not None and len(direttive) > 8 else ''
    header_imports, top_imports = _module_imports(top_text)
    texts, stops = _wrapper_parameters(top_text, params)
    top_inner = [x for x in _marked_names(top, top_text, elements, interni)
                 if x not in texts and x not in {clock, *(n for n, *_x in ingressi), *(n for n, *_x in uscite)}] \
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

    def placed(side):
        """The chip's other modules, interfaces and packages on one side of the top module, in the chip's order with
        the directives between them (see direttive_da_verilog): a module or interface is a placeholder with its name,
        a package is the chip's own text with a mark. A bench element with the same name, or a bench use of a
        chip module or interface, stops the wrapper build and says which."""
        xs = [e for e in elements if e[3] == side]
        if not xs:
            return []
        p = ['// Placeholders with the names of the other modules, interfaces and packages of the chip, in the chip\'s '
             f'order ({side} the top module): if the bench has one with the same name,',
             '// or uses one of the chip\'s, the wrapper does not compile and says which']
        for k, n, x, _s, head, tail in xs:
            p += head
            p.append('/* verilator lint_save */ /* verilator lint_off UNUSEDSIGNAL */ /* verilator lint_off UNUSEDPARAM */')
            if k == 'package':
                # the chip's package itself (text after `verilator -E`), with the mark: a bench that imports it sees
                # the same names as with the chip (external reviewer of round 29, MEDIUM: an empty placeholder let a
                # bench `K` win over the package's, chip K 01, wrapper K 09)
                e = x.rindex('endpackage')
                p.append(x[:e] + f"  localparam bit FNX_GUSCIO_FERMO_package_{_safe(n)}_also_defined_by_the_bench = 1'b0;\n"
                         + x[e:])
            else:
                kw = 'interface' if k == 'interface' else 'module'
                imports, inner = scopes[n]
                copy = mirror['modules'].get(n.lstrip('\\'), []) if mirror else []
                # the module's own timeunit/timeprecision: with them it has the chip module's time unit, which
                # counts for the whole simulation when it is the first element (MISURATO with chip/eredita/: chip
                # timeunit 1ns, placeholder without them 1s after a `timescale 1s/1fs file before)
                own = [m.group('tempo').strip() for m in PEZZO_TEMPO.finditer(x) if m.group('tempo')]
                p += [f'{kw} {_ident(n)} #(parameter FNX_GUSCIO_PLACEHOLDER = 1, parameter FNX_GUSCIO_V = 0) ();', *[f'  {y}' for y in own + imports],
                      f"  wire FNX_GUSCIO_FERMO_{kw}_{_safe(n)}_also_defined_by_the_bench = 1'b0;",
                      *[f'  {_marker(x)}' for x in inner],
                      *copy,
                      '  if (FNX_GUSCIO_PLACEHOLDER != 2) begin : fnx_stop',
                      f'    FNX_GUSCIO_FERMO_{kw}_{_safe(n)}_of_the_chip_used_outside_the_wrapper fnx_stop();',
                      '  end',
                      f'end{kw}']
            p.append('/* verilator lint_restore */')
            p += tail
        return p
    # the wrapper's own style (one file with more modules, `=` at an edge) gives no warning with -Wall, where a warning
    # stops the build (external reviewer of round 32, LOW)
    r = ['/* verilator lint_save */', *[f'/* verilator lint_off {x} */' for x in (
        'DECLFILENAME', 'BLKSEQ', 'PROCASSINIT', 'SIMILARNAME')], *guardie, *placed('before'), *prima, *r]
    # gli argomenti delle funzioni DPI si chiamano come le porte: il chandle si chiama fnx_g (i nomi fnx_ sono
    # vietati alle porte), così una porta `g` non si scontra (revisore esterno del giro 1)
    head = f'module {top} ' + ''.join(f'{x} ' for x in header_imports) + \
        (f'#({", ".join(texts.values())}) (' if texts else '(')
    r += [head, ',\n'.join(decl_porte), ');', *[f'  {x}' for x in dentro],
          f'  import "DPI-C" function chandle fnxg_{top}_apri(input string fnx_file);',
          f'  import "DPI-C" function string fnxg_{top}_errore(input chandle fnx_g);',
          f'  import "DPI-C" function void fnxg_{top}_x_ferma(input chandle fnx_g);',
          f'  import "DPI-C" function int fnxg_{top}_iniziali(input chandle fnx_g' +
          ''.join(f', {x}' for x in a_out) + ');',
          f'  import "DPI-C" function int fnxg_{top}_ciclo(input chandle fnx_g' +
          ''.join(f', {x}' for x in a_in + a_out) + ');',
          f'  import "DPI-C" function void fnxg_{top}_chiudi(input chandle fnx_g);',
          '  chandle fnx_g;',
          '  string fnx_file;',
          '  realtime fnx_last_edge;',
          '  bit fnx_edge_seen;']
    checks = direttive[6] if direttive is not None and len(direttive) > 6 else []
    if checks:
        # chip macros overridden by a command-line define (see _override_checks)
        r += ['  // Chip macros that a command-line define (+define+, -D) would override inside the chip: the wrapper '
              'is built with the chip\'s own values and does not compile if one is overridden',
              '`define FNX_STR_CHECK(x) `"x`"']
        r += [f'  {x}' if not x.startswith('`') else x for _n, lines in checks for x in lines]
        r += ['`undef FNX_STR_CHECK']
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
        for i, (k, n, *_x) in enumerate(elements):
            if k == 'package':
                r.append(f'  wire fnx_dup_{i} = {_ident(n)}::FNX_GUSCIO_FERMO_package_{_safe(n)}_also_defined_by_the_bench;')
            elif n.lstrip('\\') in used and n.lstrip('\\') not in mirror['checked']:
                raise ErroreGuscio(f'module {n} of the chip has no check in the copy of the instance tree (form not proven)')
            # else checked in the copy of the instance tree, or a module the chip does not use: a bench one with its
            # name is used by the bench with the chip too (or it stops on the placeholder)
        r.append('  /* verilator lint_restore */')
    r += [f'  bit {_decl(w)}fnx_t_{n};' for n, w in reg_out]
    r += [f"  assign {n} = {cast(n, chr(39) + 'x')};" for n in senza]
    # al tempo 0 il guscio non riscrive le uscite (hanno già il valore iniziale nella dichiarazione): controlla che
    # valgano quello del motore, così una scrittura del banco al tempo 0 fatta prima di questo `initial` lo ferma
    # (fatta dopo, la ferma il controllo del primo fronte) invece di essere cancellata (revisore esterno del giro 5)
    controllo_0 = [f'    if ({n} !== fnx_t_{n}) $fatal(1, "guscio {top}: al tempo 0 l\'uscita {n} non vale il valore '
                   f'iniziale del suo registro: scritta da fuori al tempo 0? il suo registro sta nel motore, il guscio '
                   f'non lo sa fare");' for n, _w in reg_out if n not in late]
    controllo_0 += [f"    {n} = {cast(n, f'''{w}'h{late[n]:x}''')};" for n, w, _t, _v in uscite if n in late]
    # un'uscita che nel chip cambia con `=` in un always con un fronte cambia con `=` anche qui (revisore esterno del
    # giro 5); le altre con `<=`, come un registro normale
    copia = ' '.join(f"{n} {'=' if n in bloccanti else '<='} {cast(n, 'fnx_t_' + n)};" for n, _w in reg_out)
    t_out = ''.join(f', fnx_t_{n}' for n, _w in reg_out)
    r += ['  initial begin',
          f'    if (!$value$plusargs("FNXM_{top}=%s", fnx_file)) fnx_file = {testo_c(fnxm)};',
          f'    fnx_g = fnxg_{top}_apri(fnx_file);',
          f'    if (fnx_g == null) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(null));',
          f'    if ($test$plusargs("FNXG_X_FERMA")) fnxg_{top}_x_ferma(fnx_g);',
          f'    if (fnxg_{top}_iniziali(fnx_g{t_out}) != 0) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
          *controllo_0,
          '  end',
          '  // al fronte: gli ingressi letti qui sono quelli del ciclo che finisce (il banco li cambia dopo il fronte)',
          f'  always @(posedge {clock}) begin',
          f'    if (fnx_g == null) $fatal(1, "guscio {top}: fronte di {clock} prima che il guscio sia aperto");',
          # two rising edges in the same time step (#0 glitch): in the chip the second one reads the registers before
          # the nonblocking update of the first, the engine has already done a Vcycle (external reviewer of round
          # 29, LOW: chip q 01 at 45, wrapper q 01 at 35): the wrapper stops
          f'    if (fnx_edge_seen && $realtime == fnx_last_edge) $fatal(1, "guscio {top}: two rising edges of {clock} in '
          f'the same time step: the chip reads its registers before the update of the first edge, the wrapper cannot '
          f'(form not proven)");',
          '    fnx_edge_seen = 1; fnx_last_edge = $realtime;',
          # un'uscita a registro scritta da fuori (`dut.q = ...`, force) cambierebbe solo la porta e non il registro
          # nel motore: il guscio si ferma invece di dare valori sbagliati (revisore esterno del giro 3)
          *[f'    if ({n} !== fnx_t_{n}) $fatal(1, "guscio {top}: l\'uscita {n} e\' stata scritta da fuori (scrittura '
            f'gerarchica o force): il suo registro sta nel motore, il guscio non lo sa fare");' for n, _w in reg_out],
          *[f"    if ({n} !== {w}'h{v:x}) $fatal(1, \"guscio {top}: l'uscita costante {n} e' stata scritta da fuori "
            f"(scrittura gerarchica o force): nel guscio vale sempre {w}'h{v:x}\");"
            for n, w, t, v in uscite if t == 'const'],
          f'    if (fnxg_{top}_ciclo(fnx_g' + ''.join(f', {n}' for n, _w in passati) + t_out + ') != 0)',
          f'      $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
          f'    {copia}',
          '  end',
          f'  final fnxg_{top}_chiudi(fnx_g);',
          'endmodule']
    r += placed('after')
    r += [*dopo, '/* verilator lint_restore */']
    return '\n'.join(r) + '\n'


def testo_cpp(top, ingressi, uscite, sha):
    passati = [(n, w) for n, w, x in ingressi if x]
    reg_out = [(n, w, v) for n, w, t, v in uscite if t == 'reg']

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
         tabella('int', 'TIPO_OUT', ['FNXN_REG' for _ in reg_out]),
         f'static const int N_IN = {len(passati)}, N_OUT = {len(reg_out)};',
         '',
         'extern "C" {',
         f'void *fnxg_{top}_apri(const char *file) {{',
         f'    return fnxg_apri(file, {testo_c(top)}, SHA, N_IN, NOMI_IN, W_IN, N_OUT, NOMI_OUT, W_OUT, TIPO_OUT);',
         '}',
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
    return '\n'.join(r) + '\n'


def genera(top, f, cartella, senza=(), F=1, porte_v=None, bloccanti=None, rapporto=None, accetta=False, albero=(),
           confronto=None, direttive=None, letti=(), stato=None, interni=None, chip=None):
    """porte_v: {porta: (signed, intervallo)} (porte_da_verilog) o {} se nessuna porta ha segno (intervalli [w-1:0]);
    bloccanti: uscite che nel chip cambiano con `=` (uscite_bloccanti), o None se non si sa (senza sorgente);
    rapporto: il rapporto del convertitore (controlla_rapporto), o None se il FNX-IR viene da un file (--fnx);
    albero: le righe di controlla_albero (dal sorgente, con --verilog); confronto: funzione senza argomenti che fa il
    confronto con Verilator a ingressi a caso (confronto_casuale.py) e ne dà il testo, o un testo che dice perché non
    si fa; direttive: (direttive_da_verilog) o None senza sorgente; stato: i file del chip per controlla_stato, o None;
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
    porte = {f.clock} | {n for n, _w in ingressi} | {u[0] for u in uscite}
    if porte_v and set(porte_v) != porte:
        raise ErroreGuscio(f'porte del sorgente diverse da quelle del FNX-IR: {sorted(set(porte_v) ^ porte)[:10]}')
    porte_v = porte_v or {}
    larghezze = {f.clock: 1, **{n: w for n, w in ingressi}, **{u[0]: u[1] for u in uscite}}
    for n, (_s, rng) in porte_v.items():
        if rng and abs(rng[0] - rng[1]) + 1 != larghezze[n]:
            raise ErroreGuscio(f'porta {n}: intervallo [{rng[0]}:{rng[1]}] nel sorgente, larga {larghezze[n]} nel FNX-IR')
    if porte_v.get(f.clock, (False, None))[0]:
        raise ErroreGuscio(f'il clock {f.clock} è signed')
    per_nome = {d['nome']: d for d in f.regs.values()}
    inizi = {n: per_nome[r]['init'] for n, _w, t, r in uscite if t == 'reg'}
    try:
        p, fnxm, info = PR.prepara(f, cartella, top, F=F)
    except ErroreGuscio:     # passa così com'è, non riscritto come errore del compilatore qui sotto
        raise
    except Exception as e:      # errori del compilatore della fase 2: un messaggio, non un traceback (revisore esterno
        raise ErroreGuscio(f'compilatore del motore: {type(e).__name__}: {e}')   # del giro 7)
    ingressi = controlla_programma(p, ingressi, uscite)
    testo = open(fnxm, 'rb').read()
    sha = hashlib.sha256(testo).hexdigest()
    fnxm = os.path.abspath(fnxm)
    first = [(n, w, inizi[n] if t == 'reg' else v) for n, w, t, v in uscite if t != 'x']
    at_zero = time_zero(chip, top, f.clock, [(n, w) for n, w, _x in ingressi], first) if chip else None
    testo_g = testo_sv(top, f.clock, ingressi, uscite, fnxm, sha, porte_v, inizi, set(bloccanti or ()), accettati,
                       esito_confronto, direttive, case_tenuti, interni, at_zero)
    if stato is not None:
        testo_g = controlla_stato(stato, testo_g, top, _cartelle(stato))
    with open(os.path.join(cartella, f'guscio_{top}.sv'), 'w') as fh:
        fh.write(testo_g)
    with open(os.path.join(cartella, f'guscio_{top}.cpp'), 'w') as fh:
        fh.write(testo_cpp(top, ingressi, uscite, sha))
    res = [f'chip {top}: clock {f.clock}, F = {F}, k = {info.get("k")}, VCPL {info.get("vcpl")}, core {len(p.core)}, '
           f'scambi {len(p.scambi)}',
           f'ingressi {len(ingressi)} (non usati dal motore: {[n for n, _w, x in ingressi if not x]})',
           f'ports with an enum type of a chip package: '
           f'{ {n: t for n, (t, _s) in sorted(((interni or {}).get("enums") or {}).items())} or "none"}',
           f'instance tree of the chip in the wrapper: ' + ('copied' if (interni or {}).get('mirror') else 'not known'),
           f'uscite a registro {sum(1 for u in uscite if u[2] == "reg")}; costanti: '
           f'{[u[0] for u in uscite if u[2] == "const"]}; a X (--senza): {[u[0] for u in uscite if u[2] == "x"]}',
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
           ('direttive e `define del file del chip ripetuti nel guscio: ' +
            (f'in testa {"; ".join(direttive[0]) or "niente"}, {len(direttive[1])} righe dopo il modulo, {" ".join(direttive[2]) or "niente"} dentro il modulo; macro controllate dal chip con `ifdef, il guscio si ferma se il banco le cambia: {", ".join(n for n, _c in direttive[3]) or "nessuna"}; macro degli header controllate se il banco ha già letto l\'header: {", ".join(f"{n} ({g})" for g, n, _v in direttive[5]) or "nessuna"}' +
             f'; chip macros checked against a command-line define (+define+, -D), measured: '
             f'{", ".join(n for n, _l in direttive[6]) or "none"}' if direttive is not None else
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


def _in_a_child(work):
    """work() -> a text, in a child process: on some chips (a real or a string among the values) Verilator's VPI
    aborts the whole process (testing specialist of round 31): here it becomes a message of genera.py. The temporary
    folder of the child is made here, so it is removed when the child is killed too."""
    with tempfile.TemporaryDirectory(prefix='fnx_child_', ignore_cleanup_errors=True) as d:
        return _child(work, d)


def _child(work, folder):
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
            except CC.ErroreConfronto as e:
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
        raise CC.ErroreConfronto('the process of the comparison died, the message of Verilator is above (a real or a '
                                 'string value in the chip does this)')
    kind, text = json.loads(got)
    if kind != 'ok':
        raise CC.ErroreConfronto(text)
    return text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--top', required=True)
    ap.add_argument('--verilog', nargs='+')
    ap.add_argument('--fnx')
    ap.add_argument('--nessun-segno', action='store_true')
    ap.add_argument('-o', required=True)
    ap.add_argument('--senza', default='')
    ap.add_argument('--F', type=int, default=1)
    ap.add_argument('--accetta-rapporto', action='store_true')
    ap.add_argument('--cicli-confronto', type=int, default=8000)
    ap.add_argument('--senza-confronto', action='store_true')
    ap.add_argument('-I', dest='cartelle', action='append', default=[],
                    help='cartella degli `include (come -I/+incdir+ del banco), cercata prima di quelle dei file del chip')
    a = ap.parse_args()
    for x in (signal.SIGTERM, signal.SIGHUP):       # end as on an error: the temporary folders are removed
        signal.signal(x, lambda n, _f: sys.exit(128 + n))
    CARTELLE_IN_PIU[:] = a.cartelle
    # as Verilator's launcher does (`ulimit -s`): a chip with a deep expression needs more stack than the usual 8 MB
    hard = resource.getrlimit(resource.RLIMIT_STACK)[1]
    resource.setrlimit(resource.RLIMIT_STACK, (hard, hard))
    if not a.verilog and not a.fnx:
        ap.error('serve --verilog, --fnx o tutti e due')
    if a.accetta_rapporto and not a.verilog:
        ap.error('--accetta-rapporto con il solo --fnx non serve: senza sorgente non c\'è né il rapporto del '
                 'convertitore né l\'albero di Verilator')
    if not a.verilog and not a.nessun_segno:
        ap.error('con il solo --fnx il segno delle porte non si conosce: dare anche --verilog, o --nessun-segno')
    try:
        try:
            direttive = direttive_da_verilog(a.verilog, a.top) if a.verilog else None
            unico, letti = testo_unico(a.verilog, a.o, a.top) if a.verilog else (None, [])
            f, rapporto = (PR.fnx_da_testo(open(a.fnx).read()), None) if a.fnx else PR.fnx_e_rapporto([unico], a.top)
        except ErroreGuscio:
            raise
        except Exception as e:      # errori del convertitore o del FNX-IR: un messaggio, non un traceback
            raise ErroreGuscio(f'convertitore o FNX-IR: {type(e).__name__}: {e}')
        if f.nome != a.top:
            raise ErroreGuscio(f'il FNX-IR è del modulo {f.nome}, non di {a.top}')
        porte_v, bloccanti, albero, interni = porte_da_verilog([unico], a.top) if a.verilog else ({}, None, [], None)
        if not a.verilog:
            confronto = 'non fatto: senza --verilog non c\'è il chip da far girare in Verilator'
        elif a.senza_confronto:
            confronto = 'NON FATTO, --senza-confronto: il guscio può dare valori diversi dal chip senza saperlo'
        else:
            def confronto():
                return _in_a_child(lambda: CC.confronta([unico], a.top, f, None, a.cicli_confronto))
        res = genera(a.top, f, a.o, [x for x in a.senza.split(',') if x], a.F, porte_v, bloccanti, rapporto,
                     a.accetta_rapporto, albero, confronto, direttive, letti, a.verilog or None, interni, unico)
    except ErroreGuscio as e:
        raise SystemExit(f'genera.py: {e}')
    print('\n'.join(res))


if __name__ == '__main__':
    main()
