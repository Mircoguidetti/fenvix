"""Circuits where a division by a number 0, or a number with digits x, written in the source, stands beside wires that are always worth the same: Verilator may work out the whole expression or only a part of it, in one way for each set of options."""


def module(name, r):
    """the text of a circuit with eight results"""
    wires = {}; w = r.choice((4, 8, 16, 32, 40, 70))
    ones = lambda n: (1 << n) - 1   # noqa: E731

    def number(n): return f"{n}'h{r.choice((0, 1, ones(n), 1 << n - 1, r.getrandbits(n), r.getrandbits(n))):x}"

    def still(n):
        """a wire of n bits that never changes"""
        k = f"k{len(wires)}"; wires[k] = f" wire {r.choice(('', 'signed '))}[{n - 1}:0] {k}; assign {k} = {number(n)};"; return k

    def moving(n): return r.choice(("a", "b", "a ^ b", "a + b")) if r.random() < 0.3 else f"{r.choice('ab')}[{n - 1}:0]"

    def unknown(n):
        k = r.random()
        if k < 0.7: return f"({number(n)} {r.choice('//%')} {r.choice((n, n, 4))}'h0)"
        if k < 0.85: return f"({moving(n)} {r.choice('/%')} {n}'h0)"
        return f"{n}'b{''.join(r.choice('01x') for _ in range(min(n, 8)))}"

    def side(n, deep=2):
        k = r.randrange(12 if deep else 3)
        if k < 1: return number(n)
        if k < 2: return still(n)
        if k < 3: return moving(n)
        if k < 7 and n > 1: m = r.randrange(1, n); return f"{{{part(n - m, deep - 1)}, {part(m, deep - 1)}}}"
        if k < 8: return f"({still(1)} ? {side(n, deep - 1)} : {side(n, deep - 1)})"
        if k < 9: return f"({side(n, deep - 1)} {r.choice(('<<', '>>'))} {still(3)})"
        return f"({side(n, deep - 1)} {r.choice(('&', '|', '^', '+', '-', '*'))} {side(n, deep - 1)})"

    def part(n, deep): return r.choice((number(n), still(n), still(n), f"a[{n - 1}:0]", f"b[{n - 1}:0]", f"{n}'({side(n, deep)})"))

    def whole(n):
        pair = [unknown(n), side(n)]; pair = pair if r.random() < 0.6 else pair[::-1]; op = r.choice(("^", "|", "&", "+", "-", "*", "<", "<=", ">", "==", "!=", "&&", "||", "<<", ">>", "?", "{}"))
        if op == "?": return f"({pair[0]} ? {pair[1]} : {side(n)})"
        return f"{{{pair[0]}, {pair[1]}}}" if op == "{}" else f"({pair[0]} {op} {pair[1]})"
    out = []
    for k in range(8):
        e = whole(w) if r.random() < 0.7 else f"({whole(w)} {r.choice(('^', '+', '&', '|', '<', '=='))} {side(w)})"
        out.append(f" assign o{k} = {e};" if r.random() < 0.7 else f" always_ff @(posedge clk) o{k} <= {e};")
    return "\n".join([f"module {name}(input clk, input [{w - 1}:0] a, b, " + ", ".join(f"output logic [{w - 1}:0] o{k}" for k in range(8)) + ");", *wires.values(), *out, "endmodule\n"])
