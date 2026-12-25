"""Random circuits around memories, in FNX-IR 0, and their inputs. Nothing here knows how a memory is cut.

    circuit(fnx, images, r, bank) -> Fnx with images

`bank`: the entries of a bank in the proof that uses it: the depths are around it and its multiples. Addresses narrower and wider than the memory needs, from registers
(only those reads can be moved ahead), from inputs and from the word that another memory gives; several reads and writes in a cycle, also of the same entry; writes of
single bytes; memories that are only read, with and without first contents."""
WIDTHS = 1, 8, 15, 16, 17, 31, 32, 33, 39, 48, 76


def circuit(fnx, images, r, bank):
    f = fnx.Fnx()
    f.nome, f.clock = 'random', 'clk'
    x = [f.ingresso(f'i{k}', w) for k, w in enumerate((32, 32, 32))]
    regs = [f.registro(f'r{k}', w, r.getrandbits(w)) for k, w in enumerate(r.choice([4, 9, 16, 24]) for _ in range(4))]
    const = lambda w, v: f.op('const', w, [], [v % (1 << w)])

    def fit(a, w):
        """a value of width w from another"""
        have = f.larghezza(a)
        while have < w:
            a, have = f.op('concat', 2 * have, [a, a]), 2 * have
        return a if have == w else f.op('extract', w, [a], [r.randrange(have - w + 1)])
    mems, got, contents = [], [], {}
    for m in range(r.randint(1, 3)):
        w = r.choice(WIDTHS)
        depth = max(1, r.choice([bank * r.randint(1, 5) + r.randint(-1, 1), r.randint(1, 6 * bank), bank * 2 ** r.randint(0, 2)]))
        mems.append((f.memoria(f'm{m}', w, depth, f'v{m}'), w, depth))
        if r.random() < 0.7:
            words = {i: r.getrandbits(w) for i in range(depth) if r.random() < 0.8}
            contents[f'm{m}'] = images.Image(words, True, 'hex', 0, 0, None, '0' * 64, f'/m{m}.hex').check(f'm{m}', w, depth)

    def address(depth, from_register):
        need = max(1, (depth - 1).bit_length())
        w = max(1, need + r.choice([0, 0, 0, 0, 1, 2, 5, -1, -2]))
        source = r.choice(regs if from_register else regs + x + got)
        a = fit(source, w)
        if not from_register and r.random() < 0.4:                 # around a boundary: the bank is where the mistakes are
            edge = min((1 << w) - 1, bank * r.randint(0, (depth - 1) // bank + 1))
            a = f.op(r.choice(['add', 'sub']), w, [const(w, edge), f.op('extract', w, [f.op('concat', w + 8, [const(8, 0), a])], [0]) if w <= 2 else
                                                   f.op('concat', w, [const(w - 2, 0), fit(a, 2)])])
        return a
    written = []
    for m, w, depth in mems:
        for _ in range(r.randint(1, 3)):
            a = address(depth, r.random() < 0.6)
            got.append(f.op('memr', w, [m, a]))
            written.append((m, w, depth, a, got[-1]))
    for m, w, depth in mems:
        shared = None
        for _ in range(r.choice([0, 1, 1, 2, 3])):
            en = r.choice([const(1, 1), fit(r.choice(x + regs), 1), fit(r.choice(x), 1)])
            data = fit(r.choice(x + got), w)
            a = shared if shared is not None and r.random() < 0.4 else address(depth, r.random() < 0.3)
            same = [(aa, v) for mm, _w, _d, aa, v in written if mm == m]
            if w > 8 and r.random() < 0.5:                         # one byte: the rest is what is there
                a, old = r.choice(same)
                b = 8 * r.randrange(w // 8)
                parts = ([f.op('extract', w - b - 8, [old], [b + 8])] if w > b + 8 else []) + [fit(data, 8)] + ([f.op('extract', b, [old], [0])] if b else [])
                data = f.op('concat', w, parts)
            shared = a
            f.scrivi(m, en, a, data)
    for k, i in enumerate(regs):
        w = f.larghezza(i)
        f.prossimo(i, f.op(r.choice(['xor', 'add']), w, [fit(r.choice(x), w), fit(r.choice(got + x), w)]))
    for k, v in enumerate(got):
        f.uscita(f'o{k}', v)
    f.uscita('regs', f.op('concat', sum(f.larghezza(i) for i in regs), regs))
    return fnx.leggi_testo(f.testo()).with_images(contents)


def inputs(r, cycles):
    return [{f'i{k}': r.choice([r.getrandbits(32), r.getrandbits(32), r.getrandbits(8)]) for k in range(3)} for _ in range(cycles)]


def interpret(interprete, f, xs):
    """[(outputs, registers, memories)] of the interpreter, one for each cycle, memories only at the middle and at the end when they are big"""
    i, g, out = interprete.Interprete(f, 'tabella'), f.take_images()[0], []
    big = sum(d['profondita'] for d in g.mems.values()) > 4096
    for k, x in enumerate(xs):
        i.imposta(x)
        o = i.valuta()
        i.fronte()
        look = not big or k in (len(xs) // 2, len(xs) - 1)
        out.append((dict(o), {d['nome']: i.R[n] for n, d in g.regs.items()}, {d['nome']: list(i.M[n]) for n, d in g.mems.items()} if look else None))
    return out
