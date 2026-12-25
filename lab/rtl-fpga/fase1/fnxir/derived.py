"""The values that the compiler works out from the first contents of the memories: the registers of the early reads (fase2/compilatore/anticipa.py).

`derivati` of the program (ISA-v4.md §8): a list of {registro, memoria, nodi, indirizzo}, in an order such that an address only reads registers that come before it.
`nodi` is the cone of the address: [FNX-IR operation, width, arguments, integers]; an argument, and `indirizzo`, is ["r", register], ["k", constant] or ["n", index].
The constants are written as nodes, so each of them carries its width; "k" is accepted only as the address."""
from ops import OPS, maschera


class DerivedError(Exception):
    pass


def cones(f, reads):
    """`derivati` of a circuit. f: the circuit BEFORE anticipa; reads: {read moved ahead: name of its register}, what anticipa has returned"""
    out = []
    for i in (i for i in f.nodi if i in reads):                 # the order of the circuit: a read in the cone of another comes first
        nodes, where = [], {}
        memory, address = f.nodi[i][2]

        def argument(x):
            return ['r', f.regs[x]['nome']] if x in f.regs else ['r', reads[x]] if x in reads else ['n', where[x]]
        stack = [address]
        while stack:
            x = stack[-1]
            if x in f.regs or x in reads or x in where:
                stack.pop()
                continue
            if x not in f.nodi or f.nodi[x][0] == 'memr':
                raise DerivedError(f'the address of %{i} depends on %{x}, that is not known before the run')
            op, w, args, numbers = f.nodi[x]
            missing = [a for a in args if not (a in f.regs or a in reads or a in where)]
            if missing:
                stack += missing
                continue
            where[x] = len(nodes)
            nodes.append([op, w, [argument(a) for a in args], list(numbers)])
            stack.pop()
        out.append({'registro': reads[i], 'memoria': f.mems[memory]['nome'], 'nodi': nodes, 'indirizzo': argument(address)})
    return out


def check(derived, registers, memories, parts={}):
    """registers: {name: width}; memories: {name: (width, depth)}; parts: {name: {registro, bit, w}}, pieces of a register (ISA v4 `pacchi`), which an
    address may read. Whatever `values` could trip on is an error here"""
    def want(ok, what):
        if not ok:
            raise DerivedError(f'derivati: {what}')
    want(type(derived) is list, 'a list is needed')
    want(all(type(d) is dict and set(d) == {'registro', 'memoria', 'nodi', 'indirizzo'} for d in derived), 'fields missing or unknown')
    names = [d['registro'] for d in derived]
    want(all(type(n) is str and n in registers for n in names) and len(set(names)) == len(names), 'a register that does not exist, or is there twice')
    late = set(names)
    for d in derived:
        n, m = d['registro'], d['memoria']
        want(type(m) is str and m in memories and memories[m][0] == registers[n], f'{n}: memory {m!r}')
        widths = []

        def width(a, where):
            want(type(a) in (list, tuple) and len(a) == 2, f'{n}: argument {a!r}')
            if a[0] == 'n':
                want(type(a[1]) is int and 0 <= a[1] < len(widths), f'{n}: argument {a!r}')
                return widths[a[1]]
            if a[0] == 'k':
                want(where == 'address' and type(a[1]) is int and a[1] >= 0, f'{n}: argument {a!r}')
                return a[1].bit_length()
            whole = parts[a[1]]['registro'] if a[0] == 'r' and type(a[1]) is str and a[1] in parts else a[1]
            want(a[0] == 'r' and type(whole) is str and whole in registers and whole not in late, f'{n}: argument {a!r}, which is not a register or comes later')
            return parts[a[1]]['w'] if a[1] in parts else registers[whole]
        want(type(d['nodi']) is list, f'{n}: nodi')
        for z in d['nodi']:
            want(type(z) in (list, tuple) and len(z) == 4 and z[0] in OPS and z[0] != 'memr' and type(z[1]) is int and z[1] > 0 and type(z[2]) in (list, tuple) and
                 type(z[3]) in (list, tuple) and all(type(x) is int and x >= 0 for x in z[3]), f'{n}: node {z!r}')
            op, w, args, numbers = z
            count, integers = OPS[op][:2]
            want((len(args) == count if count >= 0 else args) and len(numbers) == integers, f'{n}: node {z!r}')
            ws = [width(a, 'node') for a in args]
            if op in ('and', 'or', 'xor', 'add', 'sub', 'mul', 'divu', 'divs', 'modu', 'mods'):
                ok = ws == [w, w]
            elif op in ('eq', 'ne', 'ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge'):
                ok = w == 1 and ws[0] == ws[1]
            else:
                ok = {'shl': lambda: ws[0] == w, 'shru': lambda: ws[0] == w, 'shrs': lambda: ws[0] == w, 'mux': lambda: ws == [1, w, w], 'const': lambda: numbers[0] >> w == 0,
                      'extract': lambda: numbers[0] + w <= ws[0], 'concat': lambda: sum(ws) == w, 'repl': lambda: w % ws[0] == 0}[op]()
            want(ok, f'{n}: widths of {z!r}')
            widths.append(w)
        width(d['indirizzo'], 'address')
        late.discard(n)


def values(derived, registers, widths, word, parts={}):
    """{register: value} of the derived registers. registers: {name: value now} of the others; widths: {name: width}; word(memory, address): the
    word, 0 out of the memory; parts: as in `check`, for those whose register is one of the derived ones"""
    known, out = dict(registers), {}
    for d in derived:
        calculated = []

        def get(a):
            return calculated[a[1]] if a[0] == 'n' else (known[a[1]], widths[a[1]]) if a[0] == 'r' else (a[1], a[1].bit_length())
        for op, w, args, numbers in d['nodi']:
            got = [get(a) for a in args]
            calculated.append((OPS[op][2](w, [x[1] for x in got], [x[0] for x in got], list(numbers)) & maschera(w), w))
        n = d['registro']
        out[n] = known[n] = word(d['memoria'], get(d['indirizzo'])[0])
        known.update({k: known[n] >> x['bit'] & maschera(x['w']) for k, x in parts.items() if x['registro'] == n})
    return out
