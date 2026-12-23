"""One run against Verilator that does not stop at the first difference: it lists every register, memory and output that differs, each one judged
on its own. After every clock edge a value that differs is set to Verilator's, so an error never spreads to the registers that read it.
Registers that the converter splits in pieces are compared too, piece by piece."""
import re

PIECE = re.compile(r"(.*)\[(\d+)\+:(\d+)/(\d+)\]$", re.S)


class Piece:
    """some bits of a register, or of one word of a memory, of Verilator"""

    def __init__(self, ident, name, first, width, total, regs, mems, top):
        self.ident, self.name, self.width = ident, name, width
        key = f"TOP.{top}." + name.replace("/", ".")
        self.key, self.word, self.first, self.found = key, None, first, False
        if key in regs:
            self.found = True
        elif key in mems and len(mems[key][2]) and total % len(mems[key][2]) == 0:
            left, right, words = mems[key]
            size = total // len(words); n, self.first = divmod(first, size)
            self.word = right - n if left <= right else right + n
            self.found = self.first + width <= size and self.word in words

    def read(self, regs, mems):
        whole = regs[self.key] if self.word is None else mems[self.key][2][self.word]
        return whole >> self.first & (1 << self.width) - 1


def run(P, B2, p, mode, seed, ticks, reset):
    """(differences, trace, names that nobody compares). A difference: (tick, clock tick, kind, name, ours, theirs). trace[k] = (state before the
    edge, outputs, state after), Verilator's values by name"""
    interp = P.nuovo_interprete(p, mode)
    inner = getattr(interp, "i", interp)
    f = inner.f
    model = B2.ModelloVerilator2(p["so0"], p["top"], p["ingressi"], p["uscite"], p["clock_banco"], 0)
    try:
        bench = B2.BancoCasuale(p["ingressi"], seed, reset, 0.05, None)
        regs_v, mems_v = model.stato_grezzo()
        names = B2.CF.Mappa(p["f2"], p["top"], regs_v, mems_v, "verilog", None, getattr(model, "cifre", None))
        if names.mancanti: raise B2.Differenza(f"copertura dei nomi sotto il 100% (H5): mancano in Verilator {names.mancanti}")
        depth = {d["nome"]: d["profondita"] for d in p["f2"].mems.values()}
        ids = {d["nome"]: i for i, d in f.regs.items() if not d["interno"]}
        mem_ids = {d["nome"]: i for i, d in f.mems.items()}
        pieces, alone = [], []
        for i, d in f.regs.items():
            m = PIECE.match(d["nome"]) if d["interno"] else None
            if m: x = Piece(i, m.group(1), *map(int, m.groups()[1:]), regs_v, mems_v, p["top"]); (pieces if x.found else alone).append(x)
        used, clocks = B2.domini_usati(p["f2"]), dict(p["f2"].clocks)

        def state():
            r, m = model.stato_grezzo(); s = names.da_verilator(r, m, depth)
            for n, v in s.items():
                if isinstance(v, list): s[n] = tuple(v)
            return s, [x.read(r, m) for x in pieces]
        out, trace, last = [], [], -1
        whole, parts = state()
        for k in range(ticks):
            t = interp.tick_reale()
            for u in range(last + 1, t):
                if B2.fronti_banco(clocks, u) & used: raise B2.Differenza(f"tick attivo {k}: il banco vede fronti usati al tick {u}, l'interprete salta a {t}")
                model.livelli(u)
            if not B2.fronti_banco(clocks, t) & used: raise B2.Differenza(f"tick attivo {k}: l'interprete è al tick {t}, dove il banco non vede fronti usati")
            given = bench.ingressi(k)
            interp.imposta(given); model.imposta(given)
            ours, theirs = interp.valuta(), model.valuta()
            out += [(k, t, "uscita", n, v, theirs[n]) for n, v in ours.items() if v != theirs[n]]
            interp.fronte(); model.livelli(t); last = t
            before = whole, parts; whole, parts = state()
            for n, v in whole.items():
                if isinstance(v, tuple):
                    mine = inner.M[mem_ids[n]]
                    bad = [j for j, (a, b) in enumerate(zip(mine, v)) if a != b]
                    if bad: out.append((k, t, "memoria", f"{n}[{bad[0]}]", mine[bad[0]], v[bad[0]])); inner.M[mem_ids[n]] = list(v)
                elif inner.R[ids[n]] != v: out.append((k, t, "registro", n, inner.R[ids[n]], v)); inner.R[ids[n]] = v
            for x, v in zip(pieces, parts):
                if inner.R[x.ident] != v: out.append((k, t, "registro", x.name, inner.R[x.ident], v)); inner.R[x.ident] = v
            values = lambda s: {**s[0], **{(x.name, x.key, x.word, x.first): v for x, v in zip(pieces, s[1])}}   # noqa: E731
            trace.append((values(before), theirs, values((whole, parts))))
        return out, trace, sorted({x.name for x in alone})
    finally:
        model.chiudi()


def plain(name): return re.sub(r"\[\d+\]$", "", name)


def unstable(a, b):
    """names whose value Verilator computes in two ways from the same state and the same inputs: a and b are the traces of two models of the same file"""
    out = set()
    for (state, outputs, after), (state2, outputs2, after2) in zip(a, b):
        if state != state2: continue
        out |= {n if isinstance(n, str) else n[0] for x, y in ((outputs, outputs2), (after, after2)) for n in x if x[n] != y[n]}
    return out


def text(d):
    k, t, kind, name, ours, theirs = d
    return f"DIFFERENZA tick attivo {k} (tick base {t}): {kind} {name} divers{'o' if kind == 'registro' else 'a'}: interprete {ours:#x}, verilator {theirs:#x}"
