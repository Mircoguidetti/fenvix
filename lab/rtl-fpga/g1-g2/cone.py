"""G3: the outputs of a chip that are not registers or constants. The wrapper computes them itself, in SystemVerilog, from
the FNX-IR: the logic between the registers, the inputs and those outputs (their cone). The engine keeps all the state and
gives the registers of the cone after each edge, so between two edges the outputs follow the inputs as in the chip, and the
engine never goes back (docs/rtl-fpga/g3-g4/PIANO-g3.md).

A memory that the cone reads has a copy in the wrapper. Its writes come from the engine: with_writes() adds to the FNX-IR
given to the compiler one hidden output for the enable, the address and the data of each write. The engine gives an output
with the values before the edge, which are the ones the edge uses."""
import copy

BINARY = {'and': '&', 'or': '|', 'xor': '^', 'add': '+', 'sub': '-', 'mul': '*', 'eq': '==', 'ne': '!=', 'ult': '<', 'ule': '<=',
          'ugt': '>', 'uge': '>=', 'shl': '<<', 'shru': '>>'}
SIGNED = {'slt': '<', 'sle': '<=', 'sgt': '>', 'sge': '>='}
DIVISION = {'divu': '/', 'modu': '%', 'divs': '/', 'mods': '%'}


class Cone:
    """nodes: {id: (op, width, arguments, integers)} in an order where each one comes after its arguments; registers,
    memories, inputs: sets of ids."""

    def __init__(self, f, values, alias=None):
        """alias: {node: register} for the nodes that are that register in the wrapper (multi_clock.py)"""
        self.f, alias = f, alias or {}
        self.values = [alias.get(x, x) for x in values]
        names = {i: n for i, n, _w in f.ingressi}
        seen, todo = set(), list(self.values)
        self.registers, self.memories, self.inputs = [], [], {}
        while todo:
            x = todo.pop()
            if x in seen:
                continue
            seen.add(x)
            if x in names:
                self.inputs[x] = names[x]
            elif x in f.nodi:
                op, _w, arguments, _k = f.nodi[x]
                arguments = [alias.get(y, y) for y in arguments]
                if op == 'memr':
                    if arguments[0] not in self.memories:
                        self.memories.append(arguments[0])
                    arguments = arguments[1:]
                todo += arguments
            else:
                self.registers.append(x)
        self.registers.sort()
        self.memories.sort()
        self.nodes = {i: (v[0], v[1], [alias.get(y, y) for y in v[2]], v[3]) if alias else v for i, v in f.nodi.items() if i in seen}

    def write_names(self):
        """[(memory, [(enable, address, data): the hidden outputs' (name, width, id)])]"""
        w = self.f.larghezze
        return [(m, [tuple((f'fnx_w_{m}_{k}_{part}', w[x], x) for part, x in zip(('en', 'at', 'data'), write))
                     for k, write in enumerate(self.f.mems[m]['scritture'])]) for m in self.memories]

    def with_writes(self):
        """The FNX-IR for the compiler, with the hidden outputs."""
        writes = [y for _m, xs in self.write_names() for x in xs for y in x]
        if not writes:
            return self.f
        f = copy.copy(self.f)
        f.uscite, f._nomi_uscite = list(f.uscite), set(f._nomi_uscite)
        for name, _w, x in writes:
            f.uscita(name, x)
        return f

    def size(self):
        f = self.f
        real = [x for x, v in self.nodes.items() if v[0] != 'const']
        return (f'{len(real)} operations of {sum(v[0] != "const" for v in f.nodi.values())}, {len(self.registers)} registers of '
                f'{len(f.regs)} ({sum(f.larghezze[r] for r in self.registers)} bits of {sum(d["larghezza"] for d in f.regs.values())}), '
                f'memories {[f.mems[m]["nome"] for m in self.memories]}, inputs {sorted(self.inputs.values())}')

    def zero(self, i):
        """The operand that node i compares with 0, or None."""
        op, _w, arguments, _k = self.nodes.get(i, ('', 0, (), ()))
        a = [x for x in arguments if self.nodes.get(x, ('',))[0] != 'const' or self.nodes[x][3][0] % (1 << self.nodes[x][1])]
        return a[0] if op == 'eq' and len(a) == 1 else None

    def zeros_before(self, i):
        """The comparisons with 0 that node i depends on, itself included."""
        seen, todo = set(), [i]
        while todo:
            x = todo.pop()
            if x in self.nodes and x not in seen:
                seen.add(x)
                op, _w, arguments, _k = self.nodes[x]
                todo += arguments[1:] if op == 'memr' else arguments
        return {x for x in seen if self.zero(x) is not None}

    def expression(self, i, reduced=()):
        """The value of node i in SystemVerilog (reduced: the comparisons `x == 0` to write as `~|x`). Every operand is an unsigned net of its own width, so the only signed
        operands are the ones cast here, each inside $unsigned() or a comparison: a signed operand next to an unsigned one
        would lose its sign (IEEE 1800-2017 11.8.1)."""
        op, w, arguments, k = self.nodes[i]
        a = [net(x) for x in arguments]
        if i in reduced:
            return f'~|{net(self.zero(i))}'
        if op == 'const':
            return f"{w}'h{k[0] % (1 << w):x}"
        if op in BINARY:
            return f'{a[0]} {BINARY[op]} {a[1]}'
        if op in SIGNED:
            return f'$signed({a[0]}) {SIGNED[op]} $signed({a[1]})'
        if op == 'shrs':
            return f'$unsigned($signed({a[0]}) >>> {a[1]})'
        if op in ('divu', 'modu'):      # by zero: 0, as Verilator (fase1/fnxir/ops.py)
            return f"{a[1]} == {w}'h0 ? {w}'h0 : {a[0]} {DIVISION[op]} {a[1]}"
        if op in ('divs', 'mods'):
            return f"{a[1]} == {w}'h0 ? {w}'h0 : $unsigned($signed({a[0]}) {DIVISION[op]} $signed({a[1]}))"
        if op == 'mux':
            return f'{a[0]} ? {a[1]} : {a[2]}'
        if op == 'extract':
            return f'{a[0]}[{k[0] + w - 1}:{k[0]}]'
        if op == 'concat':
            return '{' + ', '.join(a) + '}'
        if op == 'repl':
            return f'{{{w // self.f.larghezze[arguments[0]]}{{{a[0]}}}}}'
        if op == 'memr':
            m, depth = arguments[0], self.f.mems[arguments[0]]['profondita']
            return self.inside(arguments[1], depth, f"fnx_m_{m}[{_index(net(arguments[1]), self.f.larghezze[arguments[1]], depth)}]", f"{w}'h0")
        raise ValueError(f'operation {op} without an expression')

    def inside(self, address, depth, yes, no):
        """yes, or no where the address is after the end of a memory of that depth."""
        w = self.f.larghezze[address]
        return yes if depth >= 1 << w else f"{net(address)} < {w}'d{depth} ? {yes} : {no}"

    def declarations(self, variable, reduced=()):
        """The nets, in order. variable: {register: the wrapper's variable with its value}."""
        f, w = self.f, self.f.larghezze
        r = [f"  reg [{f.mems[m]['larghezza'] - 1}:0] fnx_m_{m} [0:{f.mems[m]['profondita'] - 1}];" for m in self.memories]
        if self.memories:
            r += ['  initial begin', *(f"    for (int fnx_k = 0; fnx_k < {f.mems[m]['profondita']}; fnx_k++) fnx_m_{m}[fnx_k] = '0;"
                                       for m in self.memories), '  end']
        r += [f'  wire [{w[x] - 1}:0] {net(x)} = {value};' for x, value in
              [*sorted(self.inputs.items()), *((x, variable[x]) for x in self.registers)]]
        return r + [f'  wire [{v[1] - 1}:0] {net(i)} = {self.expression(i, reduced)};' for i, v in self.nodes.items()]

    def word(self, name):
        """The function with which a bench writes one word of a copy of a memory (guscio_comune.h, fnxg_memories): memory number fnx_k, 32
        bits at a time, part 0 last. Never at an edge, so `=` cannot meet a `<=` of updates()."""
        f, r = self.f, []
        for k, m in enumerate(self.memories):
            w, depth = f.mems[m]['larghezza'], f.mems[m]['profondita']
            index = f'fnx_at[{max(1, (depth - 1).bit_length()) - 1}:0]'
            if w <= 32:
                r.append(f"      {k}: fnx_m_{m}[{index}] = fnx_v[{w - 1}:0];")
            else:
                parts = -(-w // 32)
                r += [f'      {k}: begin', f"        fnx_d_{m}[fnx_part * 32 +: 32] = fnx_v;", f'        if (fnx_part == 0) fnx_m_{m}[{index}] = fnx_d_{m}[{w - 1}:0];', '      end']
                r.insert(0, f'  bit [{32 * parts - 1}:0] fnx_d_{m};')
        wide = [x for x in r if x.startswith('  bit')]
        return [*wide, f'  function int {name}(input int fnx_k, input int fnx_at, input int fnx_part, input int fnx_v);', '    case (fnx_k)',
                *(x for x in r if x not in wide), '      default: return 1;', '    endcase', '    return 0;', '  endfunction']

    def updates(self):
        """The writes of the memories at the edge, from the values that the engine gave (fnx_t_NAME), in their order.
        With `<=` as the copies of the registers: the converter stops on a variable that the chip writes with `=` at an
        edge and reads anywhere else."""
        r = []
        for m, writes in self.write_names():
            for (en, _w, _x), (at, wa, _y), (data, _wd, _z) in writes:
                depth = self.f.mems[m]['profondita']
                bound = '' if depth >= 1 << wa else f" && fnx_t_{at} < {wa}'d{depth}"
                r.append(f"if (fnx_t_{en}{bound}) fnx_m_{m}[{_index(f'fnx_t_{at}', wa, depth)}] <= fnx_t_{data};")
        return r


def _index(x, w, depth):
    """x, w bits, with the bits that an index of a memory of that depth has (another width is a warning)."""
    bits = max(1, (depth - 1).bit_length())
    return x if w == bits else f'{x}[{bits - 1}:0]' if w > bits else f"{{{bits - w}'h0, {x}}}"


def net(i):
    return f'fnx_n_{i}'
