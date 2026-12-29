"""RA: chips with an asynchronous reset from a port, and with more clocks that come from outside (FNX-IR v2, contract
docs/rtl-fpga/contratti/FNX-IR-v2.md; plan docs/rtl-fpga/multi-clock-wrapper/PIANO.md). genera.py uses this file only for them.

The engine runs the one-clock form that n5-clock/fnxir2/abbassa.py makes: one Vcycle for each active tick (an instant with an edge
that a register uses). The wrapper has the real clocks as ports and
- does the Vcycle at the first used edge of an instant, with the inputs read there, and checks that the edges come in the order of
  the calendar given with --clock;
- shows a register with an asynchronous reset as the chip does: its copy in the wrapper takes the reset value with `<=` at the
  edge of the reset, and the engine's value after each Vcycle. The FNX-IR reads such a register as mux(E, V, q), where E is "the
  reset came"; in the wrapper that node is the copy (Multi.alias);
- stops where the model cannot follow the bench (contract, section 5)."""
import contextlib
import itertools
import os
import random
import re
import shutil
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
N5 = os.path.join(QUI, '..', 'n5-clock', 'fnxir2')


def _load_n5():
    """The modules of N5, with their own calendario.py: the compiler of phase 2 has another file with that name."""
    other = sys.modules.pop('calendario', None)
    sys.path.insert(0, N5)
    try:
        import abbassa
        import banco2
        import converti2
        import forme_negedge  # noqa: F401 (converti2 imports it later, by name)
        return abbassa, banco2, converti2, abbassa.fnx2
    finally:
        sys.path.remove(N5)
        sys.modules.pop('calendario', None)
        if other is not None:
            sys.modules['calendario'] = other


import programma as PR  # noqa: E402  (first: it loads the compiler's calendario)
AB, B2, C2, FNX2 = _load_n5()
import confronto_casuale as CC  # noqa: E402
import interprete  # noqa: E402

ErroreFnx2 = FNX2.ErroreFnx2


class MultiError(Exception):
    pass


class Reset:
    """An edge that resets registers: port, low (True: active low), registers [(id in the one-clock FNX-IR, value)]."""

    def __init__(self, port, low):
        self.port, self.low, self.registers = port, low, []

    @property
    def edge(self):
        return f'{"neg" if self.low else "pos"}edge {self.port}'


def _with_edges(f):
    """A register with an active-high reset is read as mux(R, V, q) by the converter of N5: right only if the chip saw the edge of a reset that is 1. A
    reset that is 1 from its declaration has no edge, and the register keeps its first value until its clock. So, for each such reset with a
    register whose first value is not V, E becomes `R and not R at the tick before (1 at the start)`, the form of an active-low one. Done here,
    before abbassa.py: where E is not R it keeps `R at the edge of the clock gives V` in the next value. f as it is, if no reset needs it.
    The circuits with a memory filled from a file do not come here: the converter of N5 does not take them."""
    ports = {i: n for i, n, _w in f.ingressi}
    high = {q: r for q, (r, _v, e) in f.areset.items() if r in ports and e == r}
    need = dict.fromkeys(r for q, r in high.items() if f.nodi[f.areset[q][1]][3][0] % (1 << f.regs[q]['larghezza']) != f.regs[q]['init'])
    if not need:
        return f
    free, came = max([*f.larghezze, *f.mems, *f.nodi, *f.regs]) + 1, {}
    registers, operations, nexts, domains = [], [], [], []
    for r in need:
        before, one, no, e = range(free, free + 4)
        free, came[r] = free + 4, e
        registers.append(f'reg %{before} fnx_rh_{ports[r]} 1 1 interno')
        operations += [f'%{one} = const 1 #1', f'%{no} = xor 1 %{before} %{one}', f'%{e} = and 1 %{r} %{no}']
        nexts.append(f'next %{before} %{r}')
        domains.append(f'dom %{before} {FNX2.OGNI_TICK}')
    reads = {f'%{i}': came[a[0]] for i, (op, _w, a, _k) in f.nodi.items() if op == 'mux' and high.get(a[2], None) == a[0] and a[0] in came}
    resets = {f'%{q}': came[r] for q, r in high.items() if r in came}
    out = []
    for line in f.testo().split('\n'):
        x = line.split()
        e = reads.get(x[0]) if line.startswith('%') else resets.get(x[1]) if x[:1] == ['areset'] else None
        out.append(line if e is None else ' '.join([*x[:4], f'%{e}', *x[5:]]))
    # the new lines in front of the first one of their kind; `reg` before the operations
    for first, lines in (('reg ', registers), ('%', operations), ('next ', nexts), ('dom ', domains)):
        at = next(i for i, x in enumerate(out) if x.startswith(first))
        out[at:at] = lines
    return FNX2.leggi_testo('\n'.join(out))


class Multi:
    """What the wrapper needs to know that the one-clock FNX-IR g does not say.
    clocks: {name: (period, phase)}, the used ones; ports: every clock port, in order, the ones that no register uses too;
    used: the domains (`clk`, `clk~`); resets: [Reset]; alias: {node mux(E, V, q) of g: q}; ticks: the active ticks of a period."""

    def __init__(self, f2, more_clocks=()):
        f2 = _with_edges(f2)
        self.f2 = f2
        try:
            self.g, self.info = AB.abbassa(f2)
        except AB.cal.ErroreCalendario as e:
            c = ' '.join(f'{n}={p}@{f}' for n, (p, f) in f2.clocks.items())
            raise MultiError(f'--clock {c}: {e}. The edges of all the clocks together have to repeat after at most {64 * AB.cal.MAX_TICK_ATTIVI} steps '
                             f'and {AB.cal.MAX_TICK_ATTIVI} instants. Give the bench periods with a simple ratio, for example 10000 and 7500 and not '
                             f'10000 and 7518, and the same ones here, each with @ and how long after the first clock it rises the first time: '
                             f'10000@1250 and 7500 if they start at 0 and turn every 5000 and 3750')
        self.clocks = dict(f2.clocks)
        self.ports = [*self.clocks, *(c for c in more_clocks if c not in self.clocks)]
        self.used = f2.domini_usati()
        g = self.g
        # abbassa.py writes registers and operations in the order of f2, then its own
        new = dict(zip(f2.regs, g.regs))
        new.update(zip(f2.nodi, g.nodi))
        for a, b in new.items():
            same = f2.regs[a]['nome'] == g.regs[b]['nome'] if a in f2.regs else \
                (f2.nodi[a][0], f2.nodi[a][1], list(f2.nodi[a][3])) == (g.nodi[b][0], g.nodi[b][1], list(g.nodi[b][3]))
            if not same:
                raise MultiError(f'the one-clock form does not follow the order of the FNX-IR v2 at %{a} (form not proven)')
        inputs = {i: n for i, n, _w in f2.ingressi}
        self.alias, found = {}, {}
        for q, (r, v, e) in f2.areset.items():
            port, low = self._level(r, inputs)
            value = f2.nodi[v][3][0] % (1 << f2.regs[q]['larghezza'])
            found.setdefault((port, low), Reset(port, low)).registers.append((new[q], value))
            for i, (op, _w, a, _k) in f2.nodi.items():
                if q not in a:
                    continue
                if op != 'mux' or a[2] != q or a[0] == q or self._constant(a[1]) != value or not self._came(a[0], port, low, inputs):
                    raise MultiError(f'register {f2.regs[q]["nome"]} is read without its asynchronous reset at %{i} (form not proven)')
                self.alias[new[i]] = new[q]
            others = [n for n, x in f2.uscite if x == q] + \
                [d['nome'] for i, d in f2.regs.items() if d['next'] == q and i != q] + \
                [d['nome'] for d in f2.mems.values() if any(q in w for w in d['scritture'])] + \
                [f2.regs[i]['nome'] for i, (_d, gate) in f2.dom_reg.items() if gate == q]
            if others:
                raise MultiError(f'register {f2.regs[q]["nome"]} is read without its asynchronous reset by {others[0]} (form not proven)')
        self.resets = list(found.values())
        g.multi = self

    def _constant(self, i):
        op, w, _a, k = self.f2.nodi.get(i, ('', 0, (), ()))
        return k[0] % (1 << w) if op == 'const' else None

    def _not(self, i):
        """x if node i is xor(x, 1), or None"""
        op, w, a, _k = self.f2.nodi.get(i, ('', 0, (), ()))
        if op != 'xor' or w != 1:
            return None
        return a[0] if self._constant(a[1]) == 1 else a[1] if self._constant(a[0]) == 1 else None

    def _level(self, r, inputs):
        """(port, active low) of the level of a reset"""
        if r in inputs:
            return inputs[r], False
        if self._not(r) in inputs:
            return inputs[self._not(r)], True
        raise MultiError('an asynchronous reset that is not a port, or a port with `!` (FNX-IR v2, section 4)')

    def _came(self, e, port, low, inputs):
        """node e says that the reset of that port came: the port itself, or its level and not the level at the tick before"""
        if not low and inputs.get(e) == port:
            return True

        def level(x):
            return inputs.get(self._not(x) if low else x)
        op, _w, a, _k = self.f2.nodi.get(e, ('', 0, (), ()))
        if op != 'and':
            return False
        for r, p in (a, a[::-1]):
            before = self._not(p)
            if level(r) == port and before in self.f2.regs:
                d = self.f2.regs[before]
                return d['init'] == 1 and self.f2.dom_reg[before][0] == FNX2.OGNI_TICK and level(d['next']) == port
        return False

    @property
    def calendar(self):
        """The edges are checked against --clock. Not with one clock of which the chip uses one edge: each one is a tick."""
        return len(self.clocks) > 1 or len(self.used) > 1

    def always_reset(self, x):
        """The registers of the reset start with their reset value: before the first tick no form of the reset changes them."""
        return all(self.g.regs[q]['init'] == v for q, v in x.registers)

    @property
    def starts(self):
        """Some reset can change its registers before the first tick (see body): the wrapper needs their table (cpp)"""
        return any(not self.always_reset(x) for x in self.resets)

    def readers(self):
        """{input: the domains whose registers and memory writes read it, through any logic, or None: every tick}"""
        f, below, out = self.f2, {}, {}
        names = {i: n for i, n, _w in f.ingressi}
        for i, (_op, _w, a, _k) in f.nodi.items():      # each node comes after what it reads
            below[i] = frozenset().union(*(below.get(x, {names[x]} if x in names else ()) for x in a))
        roots = [(f.dom_reg[q], [d['next']]) for q, d in f.regs.items()] + \
            [(way, list(write)) for m, d in f.mems.items() for way, write in zip(f.dom_memw[m], d['scritture'])]
        for (domain, gate), nodes in roots:
            for x in nodes + ([gate] if gate is not None else []):
                for n in below.get(x, {names[x]} if x in names else ()):
                    out[n] = None if domain == FNX2.OGNI_TICK or out.get(n, 0) is None else {*out.get(n, ()), domain}
        return out

    def text(self):
        c = ', '.join(f'{n}={p}@{f}' for n, (p, f) in self.clocks.items())
        r = '; '.join(f'{x.edge}: {len(x.registers)} registers' for x in self.resets) or 'none'
        return f'clocks {c}, edges used {sorted(self.used)}, {self.info["tick_attivi"]} active ticks in a period of ' \
               f'{self.info["periodo_comune"]}; asynchronous resets: {r}'


# ---------- from the chip to the FNX-IR ----------
class _Converter:
    """The three functions of phase 1's converter that programma.py uses, with the converter of N5 behind them."""

    def __init__(self, plain, clocks):
        self.plain, self.clocks, self.forms = plain, clocks, None

    def __getattr__(self, name):
        return getattr(self.plain, name)

    def mlir_da_verilog(self, files, top, defines=()):
        got = self.plain.mlir_da_verilog(files, top, defines)
        forms = C2._forme_negedge([os.path.abspath(x) for x in files], top, defines)
        # programma.py gives a copy of the file, and then writes the name of the real one in the MLIR
        self.forms = forms and {(re.sub(r'^\.fnx_senza_case_\d+_\d+_', '', k[0]), *k[1:]) if len(k) == 3 else k: v
                                for k, v in forms.items()}
        return got

    def converti_testo(self, text, way):
        try:
            return C2.converti2_testo(text, way, self.clocks, self.forms)
        except ErroreFnx2 as e:
            raise self.plain.ErroreConversione(str(e))


@contextlib.contextmanager
def converter(clocks):
    """programma.py with the converter of N5. It cannot take it as an argument yet: another work is changing that file."""
    plain = PR.converti
    PR.converti = _Converter(plain, clocks)
    try:
        yield
    finally:
        PR.converti = plain


def read_clocks(texts):
    try:
        return C2.leggi_clock(texts)
    except (C2.ErroreConversione, ErroreFnx2) as e:
        raise MultiError(f'--clock: {e}')


def without_line(source, out):
    """A copy of the text without the `line directives (same number of lines): with them the converter cannot tell the form of an
    active-low reset or of a falling edge."""
    with open(source, errors='surrogateescape') as fh, open(out, 'w', errors='surrogateescape') as to:
        to.write(re.sub(r'(?m)^[ \t]*`line\b.*$', '', fh.read()))
    return out


def read_text(text):
    """Multi from a text `fnxir 2` or `fnxir 102`, or None if it is another version."""
    if not re.match(r'fnxir (2|102)\n', text):
        return None
    return Multi(FNX2.leggi_testo(text, images=True))


# ---------- the random comparison (confronto_casuale.py) ----------
class ModelloVerilator(CC.ModelloVerilator, B2.ModelloVerilator2):
    """N5's model with all the clocks, and the fast reading of the state."""

    def __init__(self, *a, **k):
        B2.ModelloVerilator2.__init__(self, *a, **k)


class Bench(CC.BancoCasuale):
    """The inputs of a run; in the first cycles of a run with resets these are at 0 and then at 1 (confronto_casuale._prefisso)."""

    def __init__(self, inputs, seed, active, last, resets):
        super().__init__(inputs, seed, active, last)
        self.first = len(CC.PREFISSO) if resets else 0
        self.resets, self.before = set(resets), random.Random(seed + 1000)

    def ingressi(self, k):
        if k < self.first:
            return {n: CC.PREFISSO[k] if n in self.resets else self.before.getrandbits(w) for n, w in self.ingr}
        return super().ingressi(k - self.first)


def compare(files, top, m, folder=None, cycles=8000, seed=7):
    """As confronto_casuale.confronta, for an FNX-IR v2: the chip in Verilator with all its clocks against the one-clock form that the
    engine runs, `cycles` active ticks for each run. The inputs, resets too, change between two ticks, in an `eval` of their own,
    and the outputs are compared there; registers and memories after each tick. The bits where two Verilator with other values for X
    differ are not compared, except in the registers with an asynchronous reset. -> text for the report."""
    if folder is None:
        with CC.tempfile.TemporaryDirectory(prefix='fnx_confronto_') as d:
            return compare(files, top, m, d, cycles, seed)
    if cycles < 1:
        raise CC.ErroreConfronto(f'cicli del confronto: {cycles}, ne serve almeno 1')
    f2, g = m.f2, m.g
    inputs = [(n, w) for _i, n, w in f2.ingressi]
    outputs = [(n, f2.larghezza(v)) for n, v in f2.uscite]
    clocks = {n: m.clocks.get(n, (2, 0)) for n in m.ports}
    try:
        sos = [B2.compila2(list(files), top, os.path.join(folder, f'v{x}'), inputs, outputs, clocks, x_assign=x, x_initial=i)
               for x, i in (('0', '0'), ('1', 'unique'))]
    except CC.V.ErroreVerilator as e:
        t = str(e)
        raise CC.ErroreConfronto(f'Verilator del confronto non si costruisce: {t[max(t.find("%Error"), 0):][:400]}')
    # the resets with an asynchronous edge have a known active value; a port with both, and one known by its name, have two
    known = {}
    for x in m.resets:
        known.setdefault(x.port, set()).add(int(not x.low))
    for n in CC.ingressi_reset(inputs):
        known.setdefault(n, {0, 1})
    names = list(known)
    ways = list(itertools.product(*(sorted(known[n], reverse=True) for n in names)))
    if len(ways) > 2 ** CC.MAX_TUTTE:
        first, last = ways[0], ways[-1]
        ways = list(dict.fromkeys([first, last, *(tuple(b if j == i else a for j, a in enumerate(way)) for way, b_of in
                                                  ((first, last), (last, first)) for i, b in enumerate(b_of))]))
    runs = [('a caso', None, 0)]
    for v in ways if names else ():
        name = 'reset attivi ' + ', '.join(f'{n} {"alto" if x else "basso"}' for n, x in zip(names, v))
        runs += [(name, dict(zip(names, v)), cycles), (name + ', reset rari solo nel primo quarto', dict(zip(names, v)), cycles // 4)]
    strict = {f2.regs[i]['nome'] for i in f2.areset}
    rows = []
    for j, (name, active, last) in enumerate(runs):
        bench = Bench(inputs, seed + j, active, last, names)
        try:
            r = _run(sos, folder, str(j), top, m, inputs, outputs, clocks, bench, cycles, strict)
        except CC.Differenza as e:
            raise CC.ErroreConfronto(f'il chip in Verilator e il suo FNX-IR danno valori diversi con ingressi a caso '
                                     f'(corsa "{name}", seme {seed + j}): {e}')
        rows.append(f'{name}: {cycles} tick attivi uguali' + (f', {r["regs"]} registri e {r["mems"]} memorie a ogni tick' if r['names'] else
                    ' SOLO SULLE USCITE (i nomi dei registri non si traducono, H5)') + f', bit confrontati '
                    f'{100 * r["seen"] // max(r["all"], 1)}%, mai confrontati (X in Verilator): {CC._elenco(r["never"])}')
    return (f'{m.text()}; reset riconosciuti {names or "nessuno"}; ' + '; '.join(rows))


def _run(sos, folder, name, top, m, inputs, outputs, clocks, bench, cycles, strict):
    copies = [os.path.join(folder, f'v{k}-{name}.so') for k in (0, 1)]
    for a, b in zip(sos, copies):
        shutil.copy(a, b)
    chips = [ModelloVerilator(c, top, inputs, outputs, clocks, rand_reset=k) for k, c in enumerate(copies)]
    engine = B2.InterpreteV0Abbassato(interprete.Interprete(m.g, 'generato'), m.info['attivi'], m.info['periodo_comune'])
    depth = {d['nome']: d['profondita'] for d in m.f2.mems.values()}
    count = {'seen': 0, 'all': 0}
    never = {}

    def same(where, what, w, e, a, b, all_bits):
        mask = (1 << w) - 1 if all_bits else (1 << w) - 1 & ~(a ^ b)
        count['all'] += w
        count['seen'] += mask.bit_count()
        never[what] = never.get(what, True) and not mask
        if (e ^ a) & mask:
            raise CC.Differenza(f'{where}: {what} diverso: motore {e:#x}, chip {a:#x} (con altre X {b:#x})')
    try:
        try:
            table = B2.CF.Mappa(m.f2, top, *chips[0].stato_grezzo(), 'verilog', None, chips[0].cifre)
            chips[1].stato_grezzo()
            if table.mancanti:
                table = None
        except CC.Differenza as e:
            if 'copertura dei nomi' not in str(e):
                raise
            table = None
        widths = {d['nome']: d['larghezza'] for d in [*m.f2.regs.values(), *m.f2.mems.values()]}
        now = -1
        for k in range(cycles + bench.first):
            t = engine.tick_reale()
            for u in range(now + 1, t):
                for c in chips:
                    c.livelli(u)
            now = t
            values = bench.ingressi(k)
            for x in (engine, *chips):
                x.imposta(values)
            where, compared = f'tick attivo {k} (tick base {t})', k >= bench.first
            o = [x.valuta() for x in (engine, *chips)]
            if compared:
                for n, w in outputs:
                    same(where, f'uscita {n}', w, o[0][n], o[1][n], o[2][n], False)
            engine.fronte()
            for c in chips:
                c.livelli(t)
            if table and compared:
                s = engine.stato()
                a, b = (table.da_verilator(*c.stato_grezzo(), depth) for c in chips)
                for n, x in s.items():
                    if isinstance(x, list):
                        if x == a[n] == b[n]:
                            count['all'] += len(x) * widths[n]
                            count['seen'] += len(x) * widths[n]
                            never[n] = False
                            continue
                        for i, row in enumerate(zip(x, a[n], b[n])):
                            same(where, f'{n}[{i}]', widths[n], *row, False)
                    elif n in widths:       # not the counter of abbassa.py
                        same(where, n, widths[n], x, a[n], b[n], n in strict)
        return {**count, 'never': sorted(n for n, x in never.items() if x), 'names': table is not None,
                'regs': len(table.regs) if table else 0, 'mems': len(table.mems) if table else 0}
    finally:
        for c in chips:
            c.chiudi()
        for c in copies:
            os.remove(c)


# ---------- the wrapper ----------
def expected(n):
    """The variable with the value that output n must have at an edge: it changes together with the output."""
    return f'fnx_x_{n}'


MOVES = ('chandle fnxg_moves(input string fnx_inputs, input string fnx_clocks)', 'string fnxg_moves_why(input chandle fnx_m)',
         'int fnxg_moves_change(input chandle fnx_m, input int fnx_k, input int fnx_same, input int fnx_ticks)',
         'int fnxg_moves_open(input chandle fnx_m, input int fnx_k, input int fnx_changes, input int fnx_later)',
         'int fnxg_moves_reads(input chandle fnx_m, input int fnx_k)',
         'int fnxg_moves_reset(input chandle fnx_m, input int fnx_k, input int fnx_i, input int fnx_sampled, input int fnx_ticks)',
         'int fnxg_moves_gone(input chandle fnx_m, input int fnx_k, input int fnx_i, input int fnx_active, input int fnx_number)',
         'int fnxg_moves_tick(input chandle fnx_m)', 'int fnxg_moves_edge(input chandle fnx_m, input int fnx_k, input int fnx_v, input int fnx_steps)',
         'int fnxg_moves_missing(input chandle fnx_m, input int fnx_steps)')


def body(m, top, passed, outputs, copies, shown, given, checks, call, backdoor):
    """The lines of the wrapper from the edges to the engine. passed: [(input, width)] that the engine has; outputs: [(name, width,
    register id, value variable, `=` or `<=`, a function that writes a value for it)] of the outputs that are registers; copies:
    [(name, width, register id)] of the other registers of the logic; shown: the lines that write all of them from the engine's values;
    given: the lines for the memories; checks: the lines that find an output written by the bench; call: the call of the engine."""
    def stop(ind, condition, text, *values):
        return f'{ind}if ({condition}) $fatal(1, "guscio {top}: {text}"{"".join(f", {x}" for x in values)});'
    watched = [n for n, _w in passed] + [n for n in dict.fromkeys(x.port for x in m.resets) if n not in {y for y, _w in passed}]
    widths = {**{x.port: 1 for x in m.resets}, **dict(passed)}
    ports = list(dict.fromkeys(x.port for x in m.resets))
    names = list(m.clocks)
    why = f'$fatal(1, "guscio {top}: %s", fnxg_moves_why(fnx_m));'
    # A change of an input and the edges of an instant can run in any order, and Verilator can cut a block in two and move a half over
    # another block: with variables of the module each of the two could read the old state of the other. So what they say to each other
    # is in C++ (Moves in guscio_comune.cpp): the calls of a block stay together. Each change, tick and step has a number, which comes back
    # with a `<=` (fnx_m_*, fnx_mt, fnx_cd): until then it is open. Nothing may wait for the variables that the blocks of the clocks
    # write (`always @(fnx_...)`): Verilator would run those blocks before the ones of the chip run, and a second edge of the same instant
    # would lose the `<=` of the first
    # an input that no register reads at the edges of an instant can change there: for each one a bit for each edge that reads it
    readers, bit = m.readers(), {d: 2 * k + v for k, c in enumerate(names) for v, d in enumerate((c, c + '~'))}
    masks = {n: -1 if n in ports or readers.get(n, ()) is None or len(bit) > 62 else sum(1 << bit[d] for d in readers.get(n, ()))
             for n in watched}
    kinds = ' '.join(('i' if n not in ports else 'r' if all(m.always_reset(x) for x in m.resets if x.port == n) else 'R') + f'{masks[n]}:{n}' for n in watched)
    r = [*(f'  import "DPI-C" function {x};' for x in MOVES),
         '  // The inputs (i; r: an asynchronous reset; R: one that counts at time 0 too; the edges that read it, -1: all) and the calendar of --clock, see Moves in guscio_comune.cpp',
         f'  chandle fnx_m = fnxg_moves("{kinds}", "{" ".join(f"{n}={p}@{f}" for n, (p, f) in m.clocks.items()) if m.calendar else ""}");',
         '  int fnx_mt = 0, fnx_cd = 0, fnx_n = 0, fnx_n_tick = 0;']
    for k, n in enumerate(watched):
        # Verilator runs an `always @(vector)` also when something else that it reads changes: here it only gives an event
        r += [f'  reg [{widths[n] - 1}:0] fnx_s_{n} = 0; int fnx_m_{n} = 0, fnx_n_{n};',
              *([f'  event fnx_e_{n}; always @({n}) -> fnx_e_{n};'] if widths[n] > 1 else []),
              f'  always @({f"fnx_e_{n}" if widths[n] > 1 else f"edge {n}"}) begin',
              f'    fnx_n_{n} = fnxg_moves_change(fnx_m, {k}, 32\'({{$realtime == 0, {n} === fnx_s_{n}}}), fnx_mt);', f'    if (fnx_n_{n} < 0) {why}',
              f'    fnx_m_{n} <= fnx_n_{n};', '  end']
    for k, x in enumerate(m.resets):
        r += [f'  bit fnx_a_{k} = 0;    // {x.edge} seen before the first tick', f'  int fnx_g_{k} = 0, fnx_h_{k};']
    shown_by = {}
    for n, _w, q, variable, op, write in outputs:
        shown_by.setdefault(q, []).append(lambda v, w=_w, n=n, variable=variable, op=op, write=write:
                                          f'{variable} {op} {write(f"{w}{chr(39)}h{v:x}")}; {expected(n)} {op} {w}\'h{v:x};')
    for n, w, q in copies:
        shown_by.setdefault(q, []).append(lambda v, w=w, n=n: f"{n} <= {w}'h{v:x};")
    r += ['  // The registers that an edge of a reset changes at once, the ones that the wrapper shows'] if m.resets else []
    for k, x in enumerate(m.resets):
        # Verilator runs the block after the bench's process: if the reset is gone by then, the chip too woke up but took the other branch
        r += [f'  always @({x.edge}) begin',
              stop('    ', f"{x.port} !== 1'b{0 if x.low else 1}", f'the asynchronous reset {x.port} is given and taken away in the same instant: the chip '
                   f'sees its edge but not its value. Keep it at least one time unit'),
              f"    fnx_h_{k} = fnxg_moves_reset(fnx_m, {k}, {watched.index(x.port)}, 32'(fnx_s_{x.port} === 1'b{0 if x.low else 1}), fnx_mt);",
              f'    if (fnx_h_{k} < 0) {why}', f'    fnx_g_{k} <= fnx_h_{k};',
              f'    if (fnx_edges == 0) fnx_a_{k} = 1;', *(f'    {line(v)}' for q, v in x.registers for line in shown_by.get(q, ()))]
        if backdoor:
            r += [f'    fnx_p_{k} = 1; fnx_f_{k} = 1; fnx_r = fnx_r + 1; fnx_rd <= fnx_r;']
        r += ['  end']
    # the first used edge of an instant
    tick = ['  task fnx_active;', '    if (fnx_edges != fnx_edges_done) begin']
    if m.calendar:
        tick += [stop('      ', f'{n} !== fnx_s_{n} && fnxg_moves_reads(fnx_m, {k}) != 0', f'two edges of the same instant see two values of the input {n}')
                 for k, n in enumerate(watched)]
        # the second edge can come in another step of the simulator before the `<=` are done: Verilator then forgets the first ones
        tick += ['      fnx_edges_done <= fnx_edges; fnx_mt <= fnx_n_tick;', *(f'      {x}' for x in [*shown, *given])]
    else:
        tick += [f'      $fatal(1, "guscio {top}: two edges of {names[0]} in the same time step: the chip reads its registers before the update '
                 f'of the first edge, the wrapper cannot (form not proven)");']
    tick += ['    end else begin', stop('      ', 'fnx_g == null', 'an edge of a clock before the wrapper is open')]
    tick += [f'      if (fnxg_moves_open(fnx_m, {k}, fnx_m_{n}, 32\'($realtime > 0 || fnx_edges > 0)) != 0) {why}' for k, n in enumerate(watched)]
    tick += [f"      if (fnxg_moves_gone(fnx_m, {k}, {watched.index(x.port)}, 32'({x.port} === 1'b{0 if x.low else 1}), fnx_g_{k}) != 0) {why}" for k, x in enumerate(m.resets)]
    tick += ['      fnx_n_tick = fnxg_moves_tick(fnx_m); fnx_mt <= fnx_n_tick;']
    first = []
    for k, x in enumerate(m.resets):
        if m.always_reset(x):
            continue
        # its edge came before the first tick: the engine has the first values, and E does not see that edge (the level at the start is 1, active)
        first += [stop('        ', f"fnx_a_{k} && {x.port} !== 1'b{0 if x.low else 1}", f'the asynchronous reset {x.port} is given and taken away before the first '
                       f'active edge of the clocks: the engine does not see it. Keep it until after that edge, or take it away with `<=`'),
                  f'        if (fnx_a_{k} && fnxg_{top}_reset(fnx_g, {k}) != 0) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));']
    if first:
        tick += ['      if (fnx_edges == 0) begin', *first, '      end']
    if backdoor:
        tick += ['      fnx_put;', stop('      ', 'fnx_was_written && fnx_written == $realtime', 'a register or a memory written by the bench at the same instant as an edge '
                 'of a clock: the chip would mix old and new values there. Write it at another moment, for example one time unit after the edge'),
                 '      fnx_was_written = 0;', *(f'      fnx_f_{k} = 0;' for k in range(len(m.resets)))]
    tick += ['      fnx_edges = fnx_edges + 1; fnx_edges_done <= fnx_edges;', *(f'      {x}' for x in checks),
             *(f'      fnx_s_{n} = {n};' for n in watched),
             # the engine reads fnx_s_, not the port: so Verilator cannot move the write of fnx_s_ after the change of the port
             f'      if ({call} != 0)', f'        $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
             *(f'      {x}' for x in [*shown, *given]), '    end', '  endtask']
    r += tick
    if m.calendar:
        every = ' or '.join(f'edge {c}' for c in names)
        r += ['  task fnx_edge(input int fnx_i, input int fnx_v);',
              '    fnx_n = fnxg_moves_edge(fnx_m, fnx_i, fnx_v, fnx_cd);', f'    if (fnx_n < 0) {why}', '    fnx_cd <= fnx_n;', '  endtask',
              # its own block and variable: see above
              f'  bit fnx_check = 0; always @({every}) fnx_check <= !fnx_check;',
              f'  always @(edge fnx_check) if (fnxg_moves_missing(fnx_m, fnx_cd) != 0) {why}']
    if backdoor:
        r += _backdoor(m, top)
    for k, c in enumerate(names):
        for edge, domain, v in (('posedge', c, 1), ('negedge', c + '~', 0)):
            does = ([f'fnx_edge({k}, {v});'] if m.calendar else []) + (['fnx_active;'] if domain in m.used else [])
            does = ([f'fnx_k_{k} = {v};'] if backdoor else []) + does
            if does:
                r += [f'  always @({edge} {c}) begin {" ".join(does)} end']
    return r


def _backdoor(m, top):
    """The access by name. When the `<=` of a reset edge are done, the reset value goes in the engine too, for every register of
    that reset (fnx_put): the next Vcycle does not change by it, a read gives it, and the copies can be read again from the engine."""
    edges = ' or '.join(dict.fromkeys(x.edge for x in m.resets))
    r = ['  function void fnx_put();', '    if (fnx_r == fnx_rd && fnx_g != null) begin']
    for k in range(len(m.resets)):
        r += [f'      if (fnx_p_{k}) begin', f'        fnx_p_{k} = 0;',
              f'        if (fnxg_{top}_reset(fnx_g, {k}) != 0) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));', '      end']
    r += ['    end', '  endfunction', *([f'  bit fnx_rc = 0; always @({edges}) fnx_rc <= !fnx_rc;', '  always @(edge fnx_rc) fnx_put;'] if m.resets else []),
          # a write that the next Vcycle would cover with the reset value
          f'  function int fnxg_{top}_covered(input int fnx_i);', '    case (fnx_i)']
    for k, x in enumerate(m.resets):
        r += [f'      {k}: return {int(not x.low)} == 1 ? 32\'({x.port} !== 1\'b0) : 32\'(fnx_f_{k});']
    r += ['      default: return 0;', '    endcase', '  endfunction']
    return r


def moment(m, top):
    """The lines of fnxg_TOP_moment (guscio_comune.h): an edge that the chip uses and the wrapper has not seen yet gives 1.
    Before it the variables of the access by name: they are used from here on, and SystemVerilog wants them declared before (P0)"""
    late = ' || '.join([f"({c} === 1'b1 && !fnx_k_{k})" for k, c in enumerate(m.clocks) if c in m.used] +
                       [f"({c} === 1'b0 && fnx_k_{k})" for k, c in enumerate(m.clocks) if c + '~' in m.used])
    return ['  int fnx_r = 0, fnx_rd = 0;',
            *(f'  bit fnx_p_{k} = 0, fnx_f_{k} = 0;' for k in range(len(m.resets))),
            *(f'  bit fnx_k_{k} = 0;' for k in range(len(m.clocks))),
            f'  function int fnxg_{top}_moment();', '    fnx_put;', f'    return fnx_edges != fnx_edges_done ? 2 : {late} ? 1 : 0;', '  endfunction']


def cpp(m, top, registers):
    """The C++ side of the access by name: the registers of each reset, with their value. registers: the engine's."""
    text = [f'static const FnxgReset RESETS[] = {{']
    words = []
    for k, x in enumerate(m.resets):
        for q, v in x.registers:
            d = m.g.regs[q]
            if d['nome'] in registers:
                n = (d['larghezza'] + 15) // 16
                words.append(f'static const uint16_t RESET_{len(words)}[] = {{{", ".join(str(v >> 16 * i & 0xffff) for i in range(n))}}};')
                text.append(f'    {{{k}, "{_c(d["nome"])}", {d["larghezza"]}, RESET_{len(words) - 1}}},')
    return [*words, *text, '    {-1, nullptr, 0, nullptr}};']


def _c(s):
    return ''.join(chr(b) if re.match(r'[A-Za-z0-9_./$:-]', chr(b)) else f'\\{b:03o}' for b in s.encode('utf-8', 'surrogatepass'))
