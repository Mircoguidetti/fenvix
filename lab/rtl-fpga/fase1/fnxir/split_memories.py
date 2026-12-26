"""Memories bigger than the 32,768 words of a core: one memory of the chip in many cores (docs/rtl-fpga/big-memories/PIANO.md).

This module is the only place that knows
- how a memory is cut (`split`): slices of 16 bits, then banks of BANK entries; a piece is one slice of one bank, an ordinary memory with one word for each entry;
- the form of the cut memory in the compiled program (`join`, `flat`): ISA.md and ISA-v4.md, `pezzi`;
- where a word of an entry is (`place`, `whole`), for whoever reads or writes a program by name.

The compiler cuts right before the circuit becomes words, only when it is asked to: who asks must put the pieces back together with `join`. Everything in
between sees ordinary memories."""
import re

import fnx

WORDS = 32768                       # words of the memory of a core: a memory with more is cut
BANK = 32768                        # entries of a bank, a power of 2, not over WORDS. The proofs make both small
FIELDS = {'w', 'parole_per_voce', 'profondita', 'banco', 'pezzi'}
MARK = '#'                          # NAME#BANK.SLICE


class SplitError(Exception):
    pass


def slices(w):
    return -(-w // 16)


def banks(depth, bank):
    return -(-depth // bank)


def piece(name, b, s):
    return f'{name}{MARK}{b}.{s}'


def big(f):
    """{name: (width, depth, bank)} of the memories of the circuit that must be cut"""
    if BANK < 1 or BANK & BANK - 1 or BANK > WORDS:
        raise SplitError(f'banks of {BANK} entries: a power of 2, at most {WORDS}')
    return {d['nome']: (d['larghezza'], d['profondita'], BANK) for d in f.mems.values() if d['profondita'] * slices(d['larghezza']) > WORDS}


# ---- the circuit

def split(f):
    """The same circuit with every big memory cut in pieces. A circuit without big memories comes back as it is. `f` has no first contents: they stay outside
    (`take_images`), and go back to the whole memory."""
    cut = big(f)
    if not cut:
        return f
    low = BANK.bit_length() - 1
    g = fnx.Fnx()
    g.nome, g.clock = f.nome, f.clock
    new, parts = {}, {}
    for i, n, w in f.ingressi:
        new[i] = g.ingresso(n, w)
    for i, r in f.regs.items():
        new[i] = g.registro(r['nome'], r['larghezza'], r['init'], r['interno'])
    for i, d in f.mems.items():
        if d['nome'] in cut:
            w, depth = d['larghezza'], d['profondita']
            parts[i] = [[g.memoria(piece(d['nome'], b, s), min(16, w - 16 * s), min(BANK, depth - b * BANK), d['vnome']) for s in range(slices(w))]
                        for b in range(banks(depth, BANK))]
        else:
            new[i] = g.memoria(d['nome'], d['larghezza'], d['profondita'], d['vnome'])
    constant = lambda w, v: g.op('const', w, [], [v])
    halves = {}

    def address(a):
        """-> (the part inside a bank, the number of the bank with ALL the bits that are left, or None when the address has none)"""
        if a not in halves:
            w = f.larghezza(a)
            inside = g.op('extract', low, [new[a]], [0]) if w > low > 0 else constant(1, 0) if low == 0 else new[a]
            halves[a] = inside, g.op('extract', w - low, [new[a]], [low]) if w > low else None
        return halves[a]

    def read(memory, a):
        rows, (inside, bank) = parts[memory], address(a)
        w = f.mems[memory]['larghezza']
        words = [min(16, w - 16 * s) for s in range(slices(w))]
        if bank is None:
            rows = rows[:1]
        choices = (len(rows) - 1).bit_length()
        if bank is not None:                                    # a choice for each bit of the address, no more
            choices = min(choices, g.larghezze[bank])
            rows = rows[:1 << choices]
        bits = [g.op('extract', 1, [bank], [k]) for k in range(choices)]
        above = None                                            # is every bit over the last choice 0? If not the address is out of the memory
        if bank is not None and g.larghezze[bank] > choices:
            left = g.larghezze[bank] - choices
            above = g.op('eq', 1, [g.op('extract', left, [bank], [choices]), constant(left, 0)])
        out = []
        for s, ws in enumerate(words):
            values = [g.op('memr', ws, [row[s], inside]) for row in rows]
            zero = constant(ws, 0) if choices or above is not None else None
            for bit in bits:
                values += [zero] * (len(values) % 2)            # a bank that is not there is worth 0
                values = [g.op('mux', ws, [bit, odd, even]) for even, odd in zip(values[::2], values[1::2])]
            out.append(values[0] if above is None else g.op('mux', ws, [above, values[0], zero]))
        return out[0] if len(out) == 1 else g.op('concat', w, out[::-1])

    for i, (op, w, args, numbers) in f.nodi.items():
        if op == 'memr' and args[0] in parts:
            new[i] = read(*args)
        else:
            new[i] = g.op(op, w, [new[a] for a in args], numbers)
    for i, r in f.regs.items():
        g.prossimo(new[i], new[r['next']])
    for i, d in f.mems.items():
        for en, a, data in d['scritture']:                      # in the order of the text: two writes of the same entry are in the same piece
            if i not in parts:
                g.scrivi(new[i], new[en], new[a], new[data])
                continue
            w, (inside, bank) = d['larghezza'], address(a)
            words = [new[data] if w <= 16 else g.op('extract', min(16, w - 16 * s), [new[data]], [16 * s]) for s in range(slices(w))]
            for b, row in enumerate(parts[i]):
                if bank is None:
                    enable = new[en] if b == 0 else None
                elif b >> g.larghezze[bank]:
                    enable = None                               # the address does not reach this bank
                else:
                    enable = g.op('and', 1, [new[en], g.op('eq', 1, [bank, constant(g.larghezze[bank], b)])])
                if enable is not None:
                    for m, x in zip(row, words):
                        g.scrivi(m, enable, inside, x)
    for n, v in f.uscite:
        g.uscita(n, new[v])
    return fnx.leggi_testo(g.testo())


# ---- the compiled program

def check(name, d):
    """the form of a cut memory, or SplitError. What does not depend on the pieces only is of who reads the program: cores that exist, words of others"""
    def want(ok, what):
        if not ok:
            raise SplitError(f'memory {name}: {what}')
    whole = lambda x, least: type(x) is int and x >= least
    want(type(d) is dict and set(d) == FIELDS, 'a cut memory has w, parole_per_voce, profondita, banco, pezzi and nothing else')
    want(whole(d['w'], 1) and whole(d['profondita'], 1) and whole(d['banco'], 1) and d['banco'] & d['banco'] - 1 == 0 and d['banco'] <= 32768,
         'width, depth, or a bank that is not a power of 2 up to 32768')
    want(type(d['parole_per_voce']) is int and d['parole_per_voce'] == slices(d['w']), 'words of an entry')
    want(type(d['pezzi']) is list and len(d['pezzi']) == slices(d['w']) * banks(d['profondita'], d['banco']) > 1, 'number of pieces')
    want(all(type(x) is dict and set(x) == {'fpga', 'core', 'base'} and all(whole(v, 0) for v in x.values()) for x in d['pezzi']), 'a piece has fpga, core, base')


def is_cut(d):
    return type(d) is dict and 'pezzi' in d


def flat(memories):
    """The memories of a program with the pieces of the cut ones as memories of their own, named by their place in the list. The same object when none is cut."""
    if type(memories) is not dict or not any(is_cut(d) for d in memories.values()):
        return memories
    out = {}
    for n, d in memories.items():
        for m, x in (_pieces(n, d) if is_cut(d) else {n: d}).items():
            if m in out or m != n and m in memories:
                raise SplitError(f'memory {n}: {m} is the name of another memory')
            out[m] = x
    return out


def _pieces(n, d):
    check(n, d)
    words = d['parole_per_voce']
    return {piece(n, k // words, k % words): dict(x, parole_per_voce=1, profondita=min(d['banco'], d['profondita'] - k // words * d['banco']), w=min(16, d['w'] - 16 * (k % words)))
            for k, x in enumerate(d['pezzi'])}


def join(memories, cut):
    """The memories of a program, compiled from the circuit that `split` has made, with one entry for each memory of the chip. cut: what `big` says of the
    circuit before the split. A piece that is missing, or that has another size, is an error."""
    if not cut:
        return memories
    out, of = {}, {}
    for n, (w, depth, bank) in cut.items():
        names = [piece(n, b, s) for b in range(banks(depth, bank)) for s in range(slices(w))]
        missing = [m for m in names if m not in memories]
        if missing or n in memories:
            raise SplitError(f'memory {n}: ' + (f'pieces {missing[:3]} are not in the program' if missing else 'whole and in pieces'))
        of.update(dict.fromkeys(names, n))
        out[n] = {'w': w, 'parole_per_voce': slices(w), 'profondita': depth, 'banco': bank, 'pezzi': [{k: memories[m][k] for k in ('fpga', 'core', 'base')} for m in names]}
    joined = {of.get(m, m): out.get(of.get(m, m), d) for m, d in memories.items()}
    again = flat(joined)
    if again != memories:
        raise SplitError(f'the pieces are not those of the circuit: {[m for m in memories if again.get(m) != memories[m]][:3]}')
    return joined


def loose(memories, name):
    """are there pieces of this memory that nobody has put back together?"""
    return name not in memories and any(re.fullmatch(re.escape(name + MARK) + r'\d+\.\d+', m) for m in memories)


class Cut(dict):
    """A cut memory as the models keep it: it has `pezzi` and no place of its own. Who looks for one does not know the pieces, and is told so."""

    def __missing__(self, key):
        raise SplitError(f'a memory cut in {len(self["pezzi"])} pieces ({self["profondita"]} x {self["w"]} bits) has no {key!r} of its own: here it is not supported')


def regroup(memories, pieces):
    """The memories as a model keeps them: `memories` those of the program, `pieces` what the model has made of `flat(memories)`, by name"""
    if memories is None or pieces is None or not any(is_cut(d) for d in memories.values()):
        return pieces
    return {n: Cut({k: v for k, v in d.items() if k != 'pezzi'}, pezzi=[pieces[m] for m in _pieces(n, d)]) if is_cut(d) else pieces[n] for n, d in memories.items()}


def place(d, i, j):
    """-> (who has `core` and `base`, address): where word j of entry i is. d: an entry of a program or of a model"""
    if 'pezzi' in d:
        x = d['pezzi'][i // d['banco'] * d['parole_per_voce'] + j]
        return x, x['base'] + i % d['banco']
    return d, d['base'] + i * d['parole_per_voce'] + j


def whole(d, words):
    """All the entries of a cut memory. words(piece, first, how many) -> the words of its core from that address on"""
    out, n = [], d['parole_per_voce']
    for b in range(0, len(d['pezzi']), n):
        many = min(d['banco'], d['profondita'] - len(out))
        columns = [words(x, x['base'], many) for x in d['pezzi'][b:b + n]]
        out += [sum(v << 16 * j for j, v in enumerate(row)) for row in zip(*columns)]
    return out
