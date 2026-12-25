#!/usr/bin/env python3
"""Random test of the outputs that the wrapper computes (G3, cone.py): outputs that depend on logic after the registers
and on inputs of the same cycle.

For each seed: a random chip (registers from 1 to 200 bits, with a first value in the declaration, in an `initial` or none;
memories read by an input, by a register or by logic; a sub-module, a
function, an `always @*`, an enum, a signed port, ranges that do not end at 0; outputs that are a register, a wire from an
input, logic of registers only, logic of both), genera.py once, then VARIANTS benches. A bench changes the inputs at random
times between two edges, more than once in the same instant, at the edge with `<=`, and at time 0 in more ways; it can close
a loop (an input that depends on an output that does not depend on that input), use an output as the clock of its own
register, and force an output. One process prints every output at each change of one of them, another at each edge.

Classes: same; discard (the bench does not run with the chip); genera_stop (genera.py refuses the chip for one of the known
reasons, genera_class); stop_run (the bench has a force, the wrapper stops after it and says so, and the lines are those of the chip until the force
and, if the stop comes later, until a period before the stop; not seen: a defect that begins after the force and ends in
that stop, which the benches without a force, nine of ten, do see); WRONG, WRONG_BUILD, GENERA_ERROR (an error of Python), PROOF_STOP (any other message of genera.py); and
unstable (the lines differ, and the chip alone gives exactly the wrapper's lines when Verilator is given -fno-dfg or
--public-flat-rw: the order of two processes of the bench woken in the same instant, that Verilator chooses), and
one class for the lines that differ and that no option gives, proven on the case itself:
  order     in every instant the chip and the wrapper print the same lines (what is read at the edge too), in another order,
            and the last values of the instant are the same (RISULTATI-g3.md, limit 2)
There is no class for a bench that changes inputs with `=` in the instant of the edge (limit 1): the two ways tried to recognise that
race by itself were wrong or could hide a wrong wrapper (G4, rounds 3 and 4). Such a case is WRONG, and a person looks at it.
The benches have no `#0`: after one, Verilator 5.054 leaves the logic at its old value until the next event, with the chip
alone too (prove/verilator_zero_delay.sv), and the chip is no reference any more (limit 8).
WRONG, WRONG_BUILD, GENERA_ERROR and PROOF_STOP are defects to look at.

Usage: fuzz_comb.py --genera PATH/genera.py --work DIR --seeds FIRST:LAST [--variants 4] [-j 3]
"""
import os
import random
import re
import shutil
import subprocess
import sys
from itertools import groupby, zip_longest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_env as E  # noqa: E402

# no wide shift or product in the chips: the compiler of the engine takes a minute (prova_cone.py has them)
# genera.py, with one number of cores given to the compiler of the engine (argument 2): it tries them all, a minute a chip
GENERA = '''import sys
sys.path.insert(0, sys.argv.pop(1))
import genera
prepare, k = genera.PR.prepara, int(sys.argv.pop(1))
def one(f, folder, name, F=1):
    try:
        return prepare(f, folder, name, F, k)
    except Exception:
        return prepare(f, folder, name, F)
genera.PR.prepara = one
genera.main()
'''
WIDTHS = [1, 1, 1, 2, 3, 4, 7, 8, 8, 16, 31, 32, 33, 64, 65, 128, 200]


class Chip:
    def __init__(self, seed):
        r = self.r = random.Random(f'chip {seed}')
        self.nets = {}      # {name: width}, what an expression can read
        self.depends = {}   # {name: the inputs it depends on without a register between}
        self.inputs = {f'i{k}': r.choice(WIDTHS) for k in range(r.randint(1, 5))}
        self.regs = {f'r{k}': r.choice(WIDTHS) for k in range(r.randint(1, 5))}
        self.mems = {f'm{k}': (r.choice(WIDTHS), r.choice([1, 2, 3, 4])) for k in range(r.choice([0, 0, 1, 2]))}
        self.port = {n: self.range(w) for n, w in self.inputs.items()}
        self.lines = []
        for n, w in self.inputs.items():        # the logic reads the ports as nets without sign and with [w-1:0], as the
            self.lines.append(f'  wire [{w - 1}:0] u_{n} = {n};')       # converter wants (it stops on a sign extension)
            self.nets[f'u_{n}'], self.depends[f'u_{n}'] = w, {n}
        for n, w in self.regs.items():
            self.nets[n], self.depends[n] = w, set()
        for n, w in self.regs.items():
            first = r.choice(['none', 'declared', 'initial'])
            v = self.constant(w)
            self.lines.append(f'  reg [{w - 1}:0] {n}{f" = {v}" if first == "declared" else ""};')
            if first == 'initial':
                self.lines.append(f'  initial {n} = {v};')
        for n, (w, a) in self.mems.items():
            self.lines.append(f'  reg [{w - 1}:0] {n} [0:{(1 << a) - 1}];')
        for k in range(r.randint(1, 8)):
            self.wire(f'w{k}')
        self.outputs = {}
        for k in range(r.randint(1, 6)):
            self.output(f'o{k}')
        self.edge()
        ports = ['input clk', *(f'input {self.port[n]}{n}' for n in self.inputs),
                 *(f'output {d}{n}' for n, (d, _w) in self.outputs.items())]
        r.shuffle(ports)
        self.text = 'module fz (' + ', '.join(ports) + ');\n' + '\n'.join(self.lines) + '\nendmodule\n' + self.sub()

    def sign(self):
        return self.r.choice(['', '', 'signed '])

    def range(self, w):
        low = self.r.choice([0, 0, 0, 3])
        if w == 1 and not low:
            return ''
        return self.sign() + (f'[{w - 1 + low}:{low}] ' if self.r.random() < 0.8 else f'[{low}:{w - 1 + low}] ')

    def constant(self, w):
        return f"{w}'h{self.r.getrandbits(w) if self.r.random() < 0.7 else self.r.choice([0, 1, (1 << w) - 1]):x}"

    def expression(self, used, w, depth=0):
        """An expression of w bits: each operand is a slice or an extension to its own width."""
        r = self.r

        def of(x):
            return self.expression(used, x, depth + 1)
        if depth > 3 or r.random() < 0.25:
            n = r.choice([*self.nets, None])
            if n is None:
                return self.constant(w)
            used.add(n)
            have = self.nets[n]
            if have == w:
                return n if r.random() < 0.7 else f'$signed({n})' if r.random() < 0.5 else f'(~{n})'
            if have > w:
                low = r.randint(0, have - w)
                return f'{n}[{low + w - 1}:{low}]'
            return f"{{{w - have}'h0, {n}}}" if r.random() < 0.6 else f'{{{{{w - have}{{{n if have == 1 else f"^{n}"}}}}}, {n}}}'
        k = r.choice(['two', 'two', 'two', 'shift', 'compare', 'mux', 'concat', 'memory', 'reduce', 'signed'])
        if k == 'two':
            return f'({of(w)} {r.choice(["+", "-", "*", "&", "|", "^"] if w <= 16 else ["+", "-", "&", "|", "^"])} {of(w)})'
        if k == 'shift' and w <= 33:
            return f'({of(w)} {r.choice(["<<", ">>"])} {of(r.choice([1, 3, 6, 9]))})'
        if k == 'signed' and w <= 33:
            return f'$unsigned($signed({of(w)}) >>> {of(r.choice([2, 5, 8]))})'
        if k == 'compare' and w == 1:
            x = r.choice(WIDTHS)
            a, b = of(x), of(x)
            if r.random() < 0.4:
                a, b = f'$signed({a})', f'$signed({b})'
            return f'({a} {r.choice(["==", "!=", "<", "<=", ">", ">="])} {b})'
        if k == 'mux':
            return f'({of(1)} ? {of(w)} : {of(w)})'
        if k == 'concat' and w > 1:
            x = r.randint(1, w - 1)
            return f'{{{of(x)}, {of(w - x)}}}'
        if k == 'memory' and self.mems:
            m = r.choice(list(self.mems))
            have, a = self.mems[m]
            used.add(m)
            n = f'x{len(self.lines)}_{r.randrange(10 ** 6)}'
            inner = set()
            self.lines.append(f'  wire [{have - 1}:0] {n} = {m}[{self.index(inner, a)}];')
            self.nets[n], self.depends[n] = have, self.inputs_of(inner)
            used.add(n)
            return n if have == w else f'{n}[{w - 1}:0]' if have > w else f"{{{w - have}'h0, {n}}}"
        if k == 'reduce' and w == 1:
            return f'({r.choice(["&", "|", "^"])}{of(r.choice(WIDTHS))})'
        return of(w)

    def index(self, used, a):
        """a net of a bits: Verilator and the converter agree on its width"""
        n = f'a{len(self.lines)}_{self.r.randrange(10 ** 6)}'
        e = self.expression(used, a, 2)
        self.lines.append(f'  wire [{a - 1}:0] {n} = {e};')
        self.nets[n], self.depends[n] = a, self.inputs_of(used)
        return n

    def inputs_of(self, used):
        return set().union(*(self.depends.get(x, set()) for x in used)) if used else set()

    def wire(self, n):
        r, w = self.r, self.r.choice(WIDTHS)
        used = set()
        kind = r.choice(['assign'] * 5 + ['always', 'case', 'sub', 'function', 'priority', 'state'])
        if kind == 'always':
            c, a, b = self.expression(used, 1), self.expression(used, w), self.expression(used, w)
            self.lines.append(f'  reg [{w - 1}:0] {n};\n  always @* begin {n} = {a}; if ({c}) {n} = {b}; end')
        elif kind == 'case':
            c, xs = self.index(used, 2), [self.expression(used, w) for _ in range(4)]
            self.lines.append(f'  reg [{w - 1}:0] {n};\n  always @* case ({c}) 2\'d0: {n} = {xs[0]}; 2\'d1: {n} = {xs[1]}; '
                              f'2\'d2: {n} = {xs[2]}; default: {n} = {xs[3]}; endcase')
        elif kind == 'priority':        # the first request wins: `?:`, `if` or casez
            q, k = f'q_{n}', r.randint(3, 6)
            self.lines.append(f'  wire [{k - 1}:0] {q} = {self.expression(used, k)};')
            xs, form = [self.constant(w) for _ in range(k + 1)], r.randrange(3)
            if form == 0:
                self.lines.append(f'  wire [{w - 1}:0] {n} = ' + ' : '.join(f'{q}[{i}] ? {xs[i]}' for i in range(k)) + f' : {xs[k]};')
            elif form == 1:
                self.lines.append(f'  reg [{w - 1}:0] {n};\n  always @* ' + ' else '.join(f'if ({q}[{i}]) {n} = {xs[i]};' for i in range(k)) +
                                  f' else {n} = {xs[k]};')
            else:
                self.lines.append(f'  reg [{w - 1}:0] {n};\n  always @* casez ({q}) ' + ' '.join(
                    f"{k}'b{'?' * (k - 1 - i)}1{'0' * i}: {n} = {xs[i]};" for i in range(k)) + f' default: {n} = {xs[k]}; endcase')
        elif kind == 'state':           # an output of a state machine: a rest value, then a case on the state
            s, xs = self.index(used, 2), [self.constant(w) for _ in range(3)]
            self.lines.append(f'  reg [{w - 1}:0] {n};\n  always @* begin {n} = {xs[0]}; case ({s}) 2\'d0: {n} = {xs[1]}; '
                              f'2\'d1: if ({self.expression(used, 1)}) {n} = {xs[2]}; default: ; endcase end')
        elif kind == 'sub':
            w, a, b = 8, self.expression(used, 8), self.expression(used, 8)
            self.lines.append(f'  wire [7:0] {n};\n  fz_sub s_{n} (.clk(clk), .a({a}), .b({b}), .y({n}));')
        elif kind == 'function':
            a, b = self.expression(used, w), self.expression(used, w)
            self.lines.append(f'  function [{w - 1}:0] f_{n}(input [{w - 1}:0] a, input [{w - 1}:0] b); f_{n} = a > b ? a - b : a ^ b; '
                              f'endfunction\n  wire [{w - 1}:0] {n} = f_{n}({a}, {b});')
        else:
            self.lines.append(f'  wire [{w - 1}:0] {n} = {self.expression(used, w)};')
        self.nets[n], self.depends[n] = w, self.inputs_of(used)

    def output(self, n):
        r, used = self.r, set()
        kind = r.choice(['logic'] * 4 + ['wire', 'register', 'port register', 'part'])
        w = r.choice(WIDTHS)
        if kind in ('wire', 'register'):
            x = r.choice(list(self.inputs if kind == 'wire' else self.regs))
            w, e = {**self.inputs, **self.regs}[x], x
            used.add(f'u_{x}' if kind == 'wire' else x)
        elif kind == 'part':
            x = r.choice([x for x in self.regs if x[0] == 'r'])
            used.add(x)
            w = self.regs[x] + 1
            e = f'{{{x}, {self.expression(used, 1)}}}'
        elif kind == 'port register':
            self.outputs[n] = 'reg ' + self.range(w), w
            self.regs[n] = w
            self.lines.append(f'  wire [{w - 1}:0] u_{n} = {n};')
            self.nets[f'u_{n}'], self.depends[f'u_{n}'], self.depends[n] = w, set(), set()
            return
        else:
            e = self.expression(used, w)
        self.outputs[n] = self.range(w), w
        self.depends[n] = self.inputs_of(used)
        self.lines.append(f'  assign {n} = {e};')

    def edge(self):
        r = self.r
        body = []
        for n, w in self.regs.items():
            used = set()
            e = self.expression(used, w)
            body.append(f'    {f"if ({self.expression(used, 1)}) " if r.random() < 0.5 else ""}{n} <= {e};')
        for m, (w, a) in self.mems.items():
            for _ in range(r.choice([1, 1, 2])):
                used = set()
                body.append(f'    if ({self.expression(used, 1, 2)}) {m}[{self.index(used, a)}] <= {self.expression(used, w)};')
        self.lines += ['  always @(posedge clk) begin', *body, '  end']

    def sub(self):
        return ('module fz_sub(input clk, input [7:0] a, input [7:0] b, output [7:0] y);\n  reg [7:0] k = 8\'h3;\n'
                '  always @(posedge clk) k <= a ^ k;\n  assign y = (a + k) ^ (b & {{8{{k[0]}}}});\nendmodule\n')


def bench(c, seed, v):
    r = random.Random(f'bench {seed} {v}')
    loop = [(i, o) for i, wi in c.inputs.items() for o, (_d, wo) in c.outputs.items() if i not in c.depends[o] and wo == wi]
    loop = r.choice(loop) if loop and r.random() < 0.5 else None
    d = ['module tb;', '  reg clk = 0; integer k, seed = %d;' % r.randrange(1 << 30)]
    free = []
    for n, w in c.inputs.items():
        if loop and n == loop[0]:
            d.append(f'  wire {c.port[n]}{n};\n  assign {n} = {loop[1]} ^ {c.constant(w)};')
            continue
        free.append((n, w))
        d.append(f"  reg {c.port[n]}{n}{r.choice(['', f' = {c.constant(w)}'])};")
        if r.random() < 0.3:
            d.append(f'  initial {n} = {c.constant(w)};')
    for n, (p, w) in c.outputs.items():
        d.append(f"  wire {p.replace('reg ', '')}{n};")
    d.append('  fz dut (.*);' if r.random() < 0.7 else f"  fz dut ({', '.join(f'.{n}({n})' for n in ['clk', *c.inputs, *c.outputs])});")
    fmt, args = ' '.join('%h' for _ in c.outputs), ', '.join(c.outputs)
    d += ['  always #5 clk = ~clk;', f'  always @({" or ".join(c.outputs)}) $display("%0t change {fmt}", $time, {args});',
          f'  always @(posedge clk) $display("%0t edge {fmt}", $time, {args});']
    o, (_p, w) = r.choice(list(c.outputs.items()))
    if r.random() < 0.3:
        d.append(f'  integer n = 0; always @(posedge {o}) begin n = n + 1; $display("%0t clock %0d", $time, n); end')
    if r.random() < 0.3:        # inputs that follow an output at the edge
        i, w = r.choice(free) if free else (None, 0)
        if i:
            free.remove((i, w))
            d.append(f'  always @(posedge clk) {i} <= {i} + {o};')

    def value(w):
        return '{' + ', '.join(['$random(seed)'] * ((w + 31) // 32)) + '}' if w > 32 else '$random(seed)'
    steps = []
    for _ in range(r.randint(1, 5)):
        some = r.sample(free, r.randint(0, len(free)))
        wait = r.choice([0, 1, 1, 2, 3, 5])     # 0: a second change in the same instant, without `#0` (see the top)
        steps.append((f'#{wait} ' if wait else '') + ' '.join(f'{n} = {value(w)};' for n, w in some) + ';')
    if r.random() < 0.4 and free:
        steps.append('@(posedge clk) ' + ' '.join(f'{n} <= {value(w)};' for n, w in r.sample(free, r.randint(1, len(free)))))
    steps.append('#1;')
    force = ''
    if r.random() < 0.1:
        o, (_p, w) = r.choice(list(c.outputs.items()))
        force = f' if (k == 9) begin $display("%0t force", $time); force dut.{o} = {c.constant(w)}; end if (k == 11) release dut.{o};'
    d += ['  initial begin', '    for (k = 0; k < 60; k = k + 1) begin', *(f'      {x}' for x in steps), force, '    end',
          '    $finish;', '  end', 'endmodule']
    return '\n'.join(d) + '\n'


def instants(text):
    """the lines of each instant (the number at the start of a line), sorted; the lines without one stay in their place"""
    return [sorted(g) for _t, g in groupby(text.splitlines(), lambda x: x.split(' ', 1)[0])]


def last_values(text):
    """[(instant, the values at its end)] from the `change` lines, without the instants that end as they began"""
    out = []
    for t, g in groupby((x.split(' ', 2) for x in text.splitlines() if x.split(' ', 2)[1:2] == ['change']), lambda x: x[0]):
        value = list(g)[-1][2]
        if not out or out[-1][1] != value:
            out.append((t, value))
    return out


def genera_class(code, err):
    """the class of a chip that genera.py refuses. The stops that need no look are those seen and read in the first
    runs: three constructs that the converter names, and a constant output that changes at time 0 in the chip, which the
    wrapper cannot do. A Python error, or any other message (one of its own proofs found another value, an internal error of
    the converter), is to be looked at"""
    first = (err.strip().splitlines() or ['?'])[0]
    if code != 1 or not first.startswith('genera.py:') or 'Traceback' in err or \
            re.search(r'genera\.py: .*?\b(?!ErroreConversione)\w+(?:Error|Exception|Interrupt): ', err):
        return 'GENERA_ERROR'
    known = r"genera\.py: (convertitore o FNX-IR: ErroreConversione: (costrutto che circt-verilog |operazione sconosciuta llhd\.|resta llhd\.process )|" \
            r"output \w+ is \w+ in Verilator before the chip's `initial` blocks too, )"
    return 'genera_stop' if re.match(known, first) else 'PROOF_STOP'


def classify(d, v, chip, kind, wrap):
    """the class of a run of the wrapper: `kind` and `wrap` are its end and its text, `chip` the lines of the chip"""
    if kind == 'run' and 'guscio fz: ' in wrap:
        # right only for the reason that the bench gives (a force). The wrapper sees the force when the forced value is not its
        # own, and stops at the next edge at the latest (a period is 10): that can be long after the force, if this gives the
        # value that the output has. So every instant until a period before the stop must be that of the chip
        m = re.search(r'(?m)^(\d+) force$', wrap)
        at = re.search(r'(?m)^\[(\d+)\] %Fatal: ', wrap)
        said = m and at and re.search(r'guscio fz: [^\n]*(?:written by the bench \(force\)|scritta da fuori \(scrittura gerarchica o force\))', wrap)
        if said:
            end = max(int(m[1]), int(at[1]) - 10)
            a, b = ('\n'.join(x for x in t.splitlines() if re.match(r'\d+ ', x) and int(x.split(' ', 1)[0]) < end) for t in (chip, wrap))
            if a == b or explained(d, v, a, b, end) != 'WRONG':
                return 'stop_run'
        return 'WRONG'
    if kind != 'ok':
        return 'WRONG_BUILD'
    return 'same' if wrap == chip else explained(d, v, chip, wrap)


def explained(d, v, chip, wrap, end=None):
    """why the lines differ: 'unstable', 'order' (see the classes at the top) or WRONG; with `end`, those before that instant"""
    for o in (['-fno-dfg'], ['--public-flat-rw'], ['-fno-dfg', '--public-flat-rw']):
        text = E.build_run(d, f'chip{v}{"".join(o)}', ['fz.v', f'tb{v}.sv'], o)[1]
        if wrap == (text if end is None else '\n'.join(x for x in text.splitlines() if re.match(r'\d+ ', x) and int(x.split(' ', 1)[0]) < end)):
            return 'unstable'
    if instants(chip) == instants(wrap) and last_values(chip) == last_values(wrap):
        return 'order'
    return 'WRONG'


def one_seed(seed, genera, work, variants, lib):
    d = os.path.join(work, f's{seed}')
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(d)
    c = Chip(seed)
    open(os.path.join(d, 'fz.v'), 'w').write(c.text)
    g = subprocess.run([E.PYTHON, '-I', '-c', GENERA, os.path.dirname(genera), str(1 << seed % 3), '--top', 'fz', '--verilog', 'fz.v', '-o', 'gen', '--cicli-confronto', '1000'],
                       capture_output=True, text=True, cwd=d)
    open(os.path.join(d, 'genera.log'), 'w').write(g.stdout + g.stderr)
    res = []
    for v in range(variants):
        tb = f'tb{v}.sv'
        open(os.path.join(d, tb), 'w').write(bench(c, seed, v))
        kind, chip = E.build_run(d, f'chip{v}', ['fz.v', tb], [])
        if kind != 'ok':
            res.append((seed, v, 'discard', f'{kind} {(re.findall("%Error.*", chip) or [""])[0]}'[:160]))
            continue
        if g.returncode:
            res.append((seed, v, genera_class(g.returncode, g.stderr), ' '.join(g.stderr.split())[:300]))
            continue
        gs = ['gen/guscio_fz.sv', 'gen/guscio_fz.cpp', *(os.path.join(E.HERE, x) for x in ('guscio_comune.cpp', 'nomi.cpp'))]
        wrapper = ['-CFLAGS', f'-I{E.HERE}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{lib}', '-LDFLAGS', '-lmotore', '-LDFLAGS', f'-Wl,-rpath,{lib}']
        kind, wrap = E.build_run(d, f'wrap{v}', [*gs, tb], [], wrapper)
        cls, note = classify(d, v, chip, kind, wrap), f'{len(chip.splitlines())} lines'
        if kind != 'ok':
            note = (re.search(r'guscio fz: [^\n]*', wrap) or re.search('(?s).*', wrap.strip().replace('\n', ' ')))[0][:200]
        elif cls != 'same':
            a, b = next(((x, y) for x, y in zip_longest(chip.splitlines(), wrap.splitlines(), fillvalue='no line') if x != y), ('', ''))
            note = f'chip: {a} wrapper: {b}'[:300]
        res.append((seed, v, cls, note))
    return res


if __name__ == '__main__':
    E.one_seed = one_seed
    sys.exit(E.main())
