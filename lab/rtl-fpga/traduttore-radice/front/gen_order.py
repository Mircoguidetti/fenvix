"""Random circuits where the order of the processes counts: clocks, resets and enables written with `=`, variables written with `=` and read by other processes, more
processes on the same variable, memories written in pieces from two clocks, loops of logic that hold a value, modules and interfaces that Verilator keeps apart,
arrays as ports, outputs that follow the level of the clock. The rest comes from gen_clocks."""
from gen_clocks import CONSTANTS, WIDTH, Circuit


class Ordered(Circuit):
    def __init__(self, r, two): super().__init__(r, two); self.before, self.ports = [], []   # modules used by this one; its array ports

    def fast(self): return f"posedge {self.pick(self.clocks)}"

    def early(self):
        """a clock, a reset or an enable written with = """
        r, q, k = self.r, self.name("a"), self.r.random(); reset = self.pick(self.resets)
        if k < .35: self.lines.append(f"  reg {q} = 0; always @({self.fast()}) {q} = ~{q};")
        elif k < .6: self.lines.append(f"  reg [2:0] {q}_n = 0; always @({self.fast()} or negedge {reset}) if (!{reset}) {q}_n = 0; else {q}_n = {q}_n + 1; wire {q} = {q}_n[{r.randrange(3)}];")
        elif k < .85:
            late = self.name("q"); self.lines.append(f"  reg {q} = 0; reg [{WIDTH - 1}:0] {late}; always @({self.fast()}) begin {q} = {self.bit()}; {late} <= {self.word()}; end"); self.words.append(late)
        else: self.lines.append(f"  reg {q} = 0; always @({self.fast()} or negedge {reset}) if (!{reset}) {q} = 0; else if ({self.bit()}) {q} = ~{q};")
        (self.clocks if r.random() < .7 else self.resets).append(q); self.bits.append(q)

    def quick(self):
        """a word written with =, that others may read on the same edge"""
        q, r = self.name("t"), self.r; reset = self.pick(self.resets)
        self.lines.append(f"  reg [{WIDTH - 1}:0] {q}; always @({self.fast()}" + (f" or negedge {reset}) if (!{reset}) {q} = {self.pick(CONSTANTS)}; else" if r.random() < .3 else ")") + f" {q} = {self.word(q)};"); self.words.append(q)

    def together(self):
        """two processes that write the same register"""
        q, r, how = self.name("m"), self.r, self.pick(["=", "<="]); clock = self.fast(); other = clock if r.random() < .7 else self.fast()
        self.lines.append(f"  reg [{WIDTH - 1}:0] {q}; always @({clock}) if ({self.bit()}) {q}{self.pick(['', '[3:0]', '[1]'])} {how} {self.word()}; always @({other}) if ({self.bit()}) {q}{self.pick(['', '[5:2]', '[2]'])} {how} {self.word()};"); self.words.append(q)

    def both_ways(self):
        """a register written with = on a path and with <= on another one"""
        q, r = self.name("z"), self.r
        self.lines.append(f"  reg [{WIDTH - 1}:0] {q}; always @({self.fast()}) if ({self.bit()}) {q} <= {self.word()}; else {q} = {self.word()};"); self.words += [q] * (r.random() < .5)

    def counter_shared(self):
        """the same `integer` for the loops of two processes"""
        i, a, b, clock = self.name("i"), self.name("q"), self.name("q"), self.fast()
        self.lines.append(f"  integer {i}; reg [{WIDTH - 1}:0] {a}, {b}; always @({clock}) for ({i} = 0; {i} < {WIDTH}; {i} = {i} + 1) {a}[{i}] <= {self.pick(self.words)}[{WIDTH - 1} - {i}]; always @({clock}) for ({i} = 0; {i} < 3; {i} = {i} + 1) {b}[2 * {i}] <= {a}[{i}];")
        self.words += [a, b]

    def pieces(self):
        """a memory with two ports that write pieces of a word"""
        r, m, q, n = self.r, self.name("ram"), self.name("rd"), self.pick([4, 8]); one, two = self.fast(), self.fast(); k = r.random()
        self.lines.append(f"  reg [{WIDTH - 1}:0] {m} [0:{n - 1}]; wire [2:0] {m}_a = {self.word()}; wire [2:0] {m}_b = {self.word()}; wire [{WIDTH - 1}:0] {m}_d = {self.word()}; wire [{WIDTH - 1}:0] {m}_e = {self.word()}; reg [{WIDTH - 1}:0] {q};")
        if k < .4:
            for port, d, clock in (("a", "d", one), ("b", "e", two)):
                self.lines.append(f"  integer {m}_i{port}; always @({clock}) begin if ({self.bit()}) for ({m}_i{port} = 0; {m}_i{port} < 3; {m}_i{port} = {m}_i{port} + 1) if ({self.pick(self.words)}[{m}_i{port}]) {m}[{m}_{port}][{m}_i{port} * 2 +: 2] <= {m}_{d}[{m}_i{port} * 2 +: 2];"
                                  + (f" {q} <= {m}[{m}_{port}]; end" if port == "a" else " end"))
        else:
            for port, d, clock in (("a", "d", one), ("b", "e", two)):
                for b in range(3): self.lines.append(f"  always @({clock}) if ({self.bit()}) {m}[{m}_{port}][{2 * b + 1}:{2 * b}] <= {m}_{d}[{2 * b + 1}:{2 * b}];")
            self.lines.append(f"  always @({one}) {q} <= {m}[{m}_b];")
        self.words.append(q)

    def loop(self):
        a, b, r = self.name("h"), self.name("h"), self.r; lines = [f"  assign {a} = {self.bit()} & {b};", f"  assign {b} = {self.bit()} | {a};"]
        r.shuffle(lines); self.lines += [f"  wire {a}, {b};", *lines]; self.bits += [a, b]

    def vector(self):
        """a vector whose bits are made one from the other: not a loop, but it is one for who looks at whole variables"""
        v, r = self.name("k"), self.r; lines = [f"  assign {v}[{b}] = {self.bit()} {self.pick('&|^')} {f'{v}[{b - 1}]' if b else self.bit()};" for b in range(4)]
        r.shuffle(lines); self.lines += [f"  wire [3:0] {v};", *lines]; self.bits += [f"{v}[{b}]" for b in (1, 3)]
        if r.random() < .3: (self.clocks if r.random() < .5 else self.resets).append(f"{v}[{r.randrange(1, 4)}]")

    def apart(self):
        """a module that stays a module, or an interface, with registers inside and perhaps a clock that comes out"""
        n, r = self.name("u"), self.r; how = self.pick(["=", "<="]); inside = f"reg [{WIDTH - 1}:0] q; reg [1:0] n = 0; always @(posedge c) begin n {how} n + 1; if (n[0]) q <= x ^ {self.pick(CONSTANTS)}; end"
        if r.random() < .7: self.before.append(f"module M{n}(input c, input [{WIDTH - 1}:0] x, output [{WIDTH - 1}:0] y, output k);\n  /* verilator no_inline_module */\n  {inside} assign y = q; assign k = n[1];\nendmodule"); self.lines.append(f"  wire [{WIDTH - 1}:0] {n}_y; wire {n}_k; M{n} {n}(.c({self.pick(self.clocks)}), .x({self.pick(self.words)}), .y({n}_y), .k({n}_k));")
        else: self.before.append(f"interface M{n}(input c, input [{WIDTH - 1}:0] x);\n  {inside}\nendinterface"); self.lines.append(f"  M{n} {n}(.c({self.pick(self.clocks)}), .x({self.pick(self.words)})); wire [{WIDTH - 1}:0] {n}_y = {n}.q; wire {n}_k = {n}.n[1];")
        self.words.append(f"{n}_y"); self.bits.append(f"{n}_k"); self.clocks += [f"{n}_k"] if r.random() < .5 else []

    def table(self):
        """an array copied whole, then changed in one place, and seen from outside"""
        t, index = self.name("v"), self.pick(self.words); reset = self.pick(self.resets); o = f"o_{t}"
        self.lines.append(f"  reg [{WIDTH - 1}:0] {t} [0:3], {t}_d [0:3]; always_comb begin {t}_d = {t}; if ({self.bit()}) {t}_d[{index}[1:0]] = {t}_d[{index}[1:0]] + 1; if ({self.bit()}) {t}_d[{self.pick(self.words)}[1:0]] = {self.word()}; end")
        self.lines.append(f"  always_ff @({self.fast()} or negedge {reset}) if (!{reset}) {t} <= '{{default: 0}}; else {t} <= {t}_d; assign {o} = {t};"); self.ports.append(f"output logic [{WIDTH - 1}:0] {o} [0:3]"); self.words.append(f"{t}[{self.r.randrange(4)}]")

    def follow(self): w = self.name("s"); self.lines.append(f"  wire {w} = {self.pick(self.clocks)} {self.pick('&|^')} {self.pick(self.bits)};"); self.bits.append(w)

    KINDS = Circuit.KINDS[:12] + ["divider", "gate", "reset", "latch"] + ["early"] * 5 + ["quick"] * 3 + ["together", "both_ways", "counter_shared", "pieces", "pieces", "loop", "vector", "apart", "apart", "table", "follow"]


def module(name, r, n):
    c = Ordered(r, r.random() < .4)
    for k in r.choices(Ordered.KINDS, k=n + r.randrange(n)): getattr(c, k)()
    c.register(); outs = [x for x in c.words if x not in ("d", "e")]; ports = "".join(", " + p for p in c.ports)
    return ("\n".join(c.before) + f"\nmodule {name}(input clk, input clk2, input rst_n, input en, input sel, input [{WIDTH - 1}:0] d, input [{WIDTH - 1}:0] e, output [{WIDTH * len(outs) - 1}:0] o, output [{len(c.bits) - 1}:0] p{ports});\n"
            + "\n".join(c.lines) + f"\n  assign o = {{{', '.join(outs)}}}; assign p = {{{', '.join(c.bits)}}};\nendmodule\n")
