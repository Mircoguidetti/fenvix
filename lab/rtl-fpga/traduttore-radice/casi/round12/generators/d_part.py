"""vectors of more than 64 bits written a piece at a time (fields, words, bits, functions, tasks, branches, loops) and then read whole: what Verilator leaves past their width, or never clears, comes out there.
Written after the ninth pass, to try in many forms what one circuit of the twelfth run has shown"""
WIDTHS = [65, 66, 70, 72, 81, 95, 97, 100, 127, 129, 135, 161]


def make(name, r):
    out, body, inside = [], [], [True]   # inside: of a function, that calls no other

    def bit(): return r.choice(["a[0]", "b[3]", "(a<b)", "(&c)", "(^q)", "(a==c)", "v", "(q[7:0]>b)", "c[a[2:0]]"])
    def small(w):
        if not inside[0] and r.random() < .3: return f"{w}'(f{r.randint(0, 1)}({bit()}))"
        return r.choice([f"{w}'(q)", f"{w}'(a)", f"{w}'({{q,a,b,c}})", f"{{{w}{{{bit()}}}}}", f"(~{w}'({bit()}))", f"{w}'(-{w}'({bit()}))", f"({w}'(q)+{w}'(b))", f"({w}'(a)-{w}'(q))", f"{w}'h{r.getrandbits(w):x}"])

    def fields(w):
        """w cut in 2-4 pieces: [(low, width)]"""
        cuts = sorted(r.sample(range(1, w), r.randint(1, 3))); cuts = [0, *cuts, w]
        return [(x, y - x) for x, y in zip(cuts, cuts[1:])]

    def wide(w, names, depth=1):
        k = r.randint(0, 11)
        if k < 3 and names: x = r.choice(names); return f"{x}" if r.random() < .5 else f"({x}{r.choice(['>>1', '<<1', '>>33', '+1', '>>>2', '^' + r.choice(names)])})"
        if k < 6: return "{" + ",".join(small(n) if n < 60 else f"{n}'({small(40)})" for _, n in reversed(fields(w))) + "}"
        if k in (6, 10) and depth: return f"({bit()} ? {wide(w, names, 0)} : {wide(w, names, 0)})"
        if k == 7: return f"~{w}'({bit()})"
        if k == 8: return f"-{w}'({bit()})"
        return f"{w}'h{r.getrandbits(w):x}" if inside[0] else f"f{r.randint(0, 1)}({bit()})"

    def pieces(t, w, whole):
        """statements that write the whole of t, or nearly"""
        fs = fields(w); r.shuffle(fs); fs = fs if whole or len(fs) < 2 else fs[1:]
        return " ".join(f"{t}[{low} +: {n}] = {small(n) if n < 60 else f'{n}' + chr(39) + f'({small(40)})'};" for low, n in fs)

    def fill(t, w, names):
        """statements that give a value to t, sometimes in branches"""
        k = r.randint(0, 6)
        if k == 0: return f"{t} = {wide(w, names)};"
        if k == 1: return pieces(t, w, True)
        if k == 2: return f"if ({bit()}) begin {pieces(t, w, True)} end else {t} = {wide(w, names)};"
        if k == 3: return f"{t} = {wide(w, names)}; if ({bit()}) begin {pieces(t, w, False)} end"
        if k == 4: return f"case (a[1:0]) 0: begin {pieces(t, w, True)} end 1: {t} = {wide(w, names)}; default: {t} = '{r.choice('01')}; endcase"
        if k == 5: s = r.choice([1, 8, 16, 31]); n = w // s; return f"{t} = '0; for (int k=0;k<{n};k++) {t}[k*{s} +: {s}] = {small(s)};"
        return f"{t} = {r.choice([chr(39) + '0', wide(w, names)])}; {t}[{r.choice(['a[5:0]', 'b[4:0]'])} +: {r.choice([1, 2, 7])}] = {small(1)};"

    widths = [r.choice(WIDTHS) for _ in range(2)]
    text = "".join(f"function automatic logic [{w - 1}:0] f{i}(input logic v); logic [{w - 1}:0] t; {fill('t', w, [])} return {r.choice(['t', 't>>1', '~t', 't+1'])}; endfunction\n" for i, w in enumerate(widths))
    inside[0] = False
    for i in range(3):
        w = r.choice(WIDTHS); o = f"o{i}"; out.append(f"output logic [{w - 1}:0] {o}"); k = r.randint(0, 4); t = f"n{i}" if k == 1 else "t"; last = r.choice([t, f"{t}>>1", f"{t}>>33", f"{t}+1", f"~{t}", f"{w}'({t}>{o if k > 1 else 'wa'})", f"{w}'(^{t})", f"{w}'({t}==wa)", f"{{{t}[0],{t}[{w - 1}:1]}}"])
        if k == 0: body.append(f"always_comb begin logic [{w - 1}:0] t; {fill('t', w, ['wa'])} {o} = {last}; end")
        elif k == 1: body.append(f"logic [{w - 1}:0] n{i}; always_comb begin {fill(t, w, ['wa'])} end assign {o} = {last};")
        elif k == 2: body.append(f"always_ff @(posedge clk) begin logic [{w - 1}:0] t; {fill('t', w, ['wa', o])} {o} <= {last}; end")
        elif k == 3: body.append(f"always_ff @(posedge clk) if ({bit()}) {o} <= {wide(w, ['wa', o])}; else {o} <= {o}{r.choice(['>>1', '>>3', '>>32', '', '+1'])};")
        else: body.append(f"always_ff @(posedge clk) begin {' '.join(f'if ({bit()}) ' + x.replace(' = ', ' <= ', 1) + ';' for x in pieces(o, w, True).split(';') if x.strip())} if (c[7]) {o} <= {o}{r.choice(['>>1', '+1', '<<2'])}; end")
    return f"//C clk=2\nmodule {name}(input clk, v, input [7:0] a,b,c, input [31:0] q, input [99:0] wa, {', '.join(out)});\n{text}" + "\n".join(body) + "\nendmodule\n"
