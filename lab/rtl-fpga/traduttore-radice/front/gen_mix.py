"""One or two processes where every way of writing meets every way of leaving a statement: whole variables, bits, slices, elements, fields and concatenations, at constant and at
changing positions, with = and <=, inside if, case, loops (also with a changing limit), break, continue, disable, return, functions and tasks. The generators before this one each
take only some of them, and what the reviewers of round 12 found was always where two of them meet"""

SHAPES = {"v": ("logic [7:0] {}", 8, 0), "w": ("logic [15:0] {}", 16, 0), "p": ("logic [3:0][3:0] {}", 16, 0), "s": ("pair_t {}", 12, 0), "m": ("logic [7:0] {} [0:3]", 8, 4), "k": ("logic [3:0] {} [0:1][0:2]", 4, 6), "b": ("logic {}", 1, 0)}


class Process:

    def __init__(self, r, n, later, others):
        self.r, self.n, self.later, self.others, self.depth, self.loops, self.blocks, self.size = r, n, later, others, 0, [], [], 0
        self.mine = [(f"{x}{n}{i}", x) for i, x in enumerate(r.sample("vwpsmkb", r.randint(1, 3)))]
        self.how = {v: "<=" if later and r.random() < .7 else "=" for v, _ in self.mine}; self.both = later and r.random() < .08; self.jumps = r.random() < .6

    def index(self, size, inside=False):
        """a position below `size`, or now and then a little further; not further if `inside`: what Verilator does with bits written past the end is a known mistake of its own"""
        r = self.r; k = r.random()
        if k < .35: return str(r.randrange(size))
        if inside: return f"{self.r.choice('xyz')}[{size.bit_length() - 2}:0]" if size > 1 else "0"
        if k < .7 and self.loops: return r.choice(self.loops)
        bits = max(1, (size - 1).bit_length()); return f"{r.choice('xyz')}[{bits - 1}:0]" if r.random() < .8 else f"{bits}'({r.choice('xyz')} + {r.choice(self.loops or ['1'])})"

    def part(self, v, x, written=False):
        """a variable, or a piece of it"""
        r, (_, w, n) = self.r, SHAPES[x]; k = r.random()
        if x == "m": v += f"[{self.index(4)}]"
        if x == "k": v += f"[{self.index(2)}][{self.index(3)}]"
        if x == "s" and k < .6: return v + r.choice([".hi", ".lo", ".hi[1]", ".lo[3:2]", f".lo[{self.index(8)}]"])
        if x == "p" and k < .6: return f"{v}[{self.index(4)}]" + r.choice(["", "", f"[{self.index(4)}]"])
        if x == "b" or k < .4: return v
        if k < .55: return f"{v}[{self.index(w)}]"
        if k < .75: a = r.randrange(w); return f"{v}[{r.randrange(a, w)}:{a}]"
        n = r.randint(1, 4)
        if written: return f"{v}[{self.index(w - n + 1, True)} +: {n}]"
        return f"{v}[{self.index(w)} {r.choice(['+:', '+:', '-:'])} {n}]"

    def value(self, deep=0):
        r = self.r; k = r.random()
        if k < .35 or deep > 1: return r.choice(["x", "y", "z", "e", "x[3:0]", "~y", f"8'd{r.randrange(256)}"])
        if k < .7: return self.part(*r.choice(self.mine + self.others if r.random() < .3 else self.mine))
        if k < .75: return f"f(({self.value(2)}), {self.r.choice('xyz')})"
        if k < .8: return f"({self.test()} ? {self.value(deep + 1)} : {self.value(deep + 1)})"
        return f"({self.value(deep + 1)} {r.choice(['^', '+', '&', '|', '-'])} {self.value(deep + 1)})"

    def test(self):
        r = self.r; return r.choice(["e", "x[0]", "y[1]", "z[2]", "x[1:0] == y[1:0]", "z < y", f"|({self.value(2)})", f"({self.value(1)}) == ({self.value(2)})", *(f"{x}[{i}]" for i in self.loops for x in "xy")])

    def write(self):
        r = self.r; v, x = r.choice(self.mine); how = r.choice(["=", "<="]) if self.both else self.how[v]
        same = [(a, b) for a, b in self.mine if self.how[a] == self.how[v] and a != v]
        if same and r.random() < .1: return f"{{{self.part(v, x, True)}, {self.part(*r.choice(same), True)}}} {how} {{{self.value()}, {self.value()}}};"
        return f"{self.part(v, x, True)} {how} {self.value()};"

    def leave(self):
        r = self.r; ways = [f"disable {b};" for b in self.blocks] + (["break;", "continue;"] * 2 if self.loops else [])
        return r.choice(ways) if ways and self.jumps else self.write()

    def some(self, least=1):
        return " ".join(self.statement() for _ in range(self.r.randint(least, 3)))

    def statement(self):
        r = self.r; self.size += 1; k = r.random()
        if self.depth > 2 or self.size > 28 or k < .42: return self.write()
        self.depth += 1
        try:
            if k < .55: return f"if ({self.test()}) begin {self.some(0)} {self.leave()} end"
            if k < .68: return f"if ({self.test()}) begin {self.some()} end else begin {self.some()} end"
            if k < .76: return f"{r.choice(['', '', 'unique0 ', 'priority '])}case ({r.choice(['x[1:0]', 'y[2:1]'])}) 2'd0: begin {self.some()} end 2'd{r.randint(1, 2)}: begin {self.some(0)} {self.leave()} end default: {self.write() if r.random() < .6 else ';'} endcase"
            if k < .86:
                b = f"B{self.n}_{self.size}"; self.blocks.append(b); text = self.some(2); self.blocks.pop(); return f"begin : {b} {text} end"
            if len(self.loops) > 1: return self.write()
            i = f"i{self.n}{len(self.loops)}"; self.loops.append(i); text = self.some(); self.loops.pop();
            stop = r.choice(["2", "3", "4", "4", "x[1:0]", "3'(y[1:0]) + 1"]); return f"for (int {i} = 0; {i} < {stop}; {i}++) begin {text} end"
        finally: self.depth -= 1

    def text(self):
        r, start = self.r, ""
        if not self.later and r.random() < .75:
            for v, x in self.mine:
                if x == "m": start += "".join(f"{v}[{i}] = {r.choice('xyz')}; " for i in range(4))
                elif x == "k": start += f"for (int i = 0; i < 2; i++) for (int j = 0; j < 3; j++) {v}[i][j] = x[3:0] + 4'(j); "
                else: start += f"{v} = {r.choice(['x', 'y', '0', chr(39) + '1'])}; "
        head = "always @(posedge clk)" if self.later else r.choice(["always_comb", "always_comb", "always @*"])
        return f"  {head} begin\n    {start}\n    " + "\n    ".join(self.statement() for _ in range(r.randint(2, 6))) + "\n  end"

    def shown(self):
        return [y for v, x in self.mine for y in ([f"{v}[{i}]" for i in range(4)] if x == "m" else [f"{v}[{i}][{j}]" for i in range(2) for j in range(3)] if x == "k" else [v])]


def module(name, r):
    first = Process(r, 0, r.random() < .5, []); every = [first]
    if r.random() < .4: every.append(Process(r, 1, r.random() < .5, first.mine if r.random() < .7 else []))
    texts = [p.text() for p in every]; out = [y for p in every for y in p.shown()]
    names = "\n".join(f"  {SHAPES[x][0].format(v)};" for p in every for v, x in p.mine)
    early = r.choice(["if (b[0]) return a ^ 8'h5a; ", "for (int i = 0; i < 8; i++) if (a[i] & b[i]) return 8'(i); ", ""])
    return f"""module {name}(input clk, e, input [7:0] x, y, z, output logic [{16 * len(out) - 1}:0] o);
  typedef struct packed {{ logic [3:0] hi; logic [7:0] lo; }} pair_t;
  function automatic [7:0] f(input [7:0] a, b); f = a + b; {early}f[3:0] = b[7:4]; endfunction
{names}
""" + "\n".join(texts) + f"\n  assign o = {{{', '.join(f'16{chr(39)}({y})' for y in out)}}};\nendmodule\n"
