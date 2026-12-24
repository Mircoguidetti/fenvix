"""Random circuits with the forms found in round 11, which the other generators did not write: assertions whose action writes a register, more than one writer of a register or of
a memory (also with `iff`), clocks that open latches, latches in arrays, registers that start a process and read a loop of logic, clocks made inside that are 1 from the
beginning, clock gates behind deep logic, functions that leave without a value. The first line, `//C clock=period@phase,...`, gives the clocks as a customer would: a
clock that opens only latches cannot be told from an enable by looking at the circuit."""
W = 6
PERIODS = {"clk": [(2, 0), (4, 0)], "clk2": [(6, 1), (2, 0), (4, 1), (10, 3)]}


class Rare:
    def __init__(self, r): self.r, self.lines, self.words, self.bits, self.n, self.clocks = r, [], ["d", "e"], ["en", "sel"], 0, ["clk"] if r.random() < .5 else ["clk", "clk2"]

    def name(self, x): self.n += 1; return f"{x}{self.n}"

    def pick(self, x): return self.r.choice(x)

    def word(self): return self.pick([self.pick(self.words), f"({self.pick(self.words)} {self.pick('+-^&|')} {self.pick(self.words)})", f"({self.bit()} ? {self.pick(self.words)} : {self.pick(self.words)})", f"({self.pick(self.words)} + 1)"])

    def bit(self): return self.pick([self.pick(self.bits), f"({self.pick(self.bits)} {self.pick('&|^')} {self.pick(self.bits)})", f"{self.pick(self.words)}[{self.r.randrange(W)}]", f"~{self.pick(self.bits)}", f"({self.pick(self.words)} < {self.pick(self.words)})"])

    def edge(self): return f"{self.pick(['posedge', 'posedge', 'negedge'])} {self.pick(self.clocks)}"

    def add(self, *lines): self.lines += ["  " + x for x in lines]

    def register(self):
        q = self.name("q"); kind = self.pick(["", " or negedge rst_n", " or negedge rst_n"])
        self.add(f"reg [{W-1}:0] {q}{self.pick(['', ' = 0', ' = 9'])}; always @({self.edge()}{kind}) " + (f"if (!rst_n) {q} <= {self.r.randrange(1 << W)}; else " if kind else "") + self.pick([f"{q} <= {self.word()};", f"if ({self.bit()}) {q} <= {self.word()};", f"{q} <= {q} + {self.word()};"])); self.words.append(q)

    def assertion(self):
        q, e = self.name("q"), self.edge(); act, ok = (self.pick([f"{q} <= {q} + 1;", f"{q} <= {self.word()};", f"begin {q} <= {self.word()}; $display(\"x\"); end"]) for _ in range(2)); a, b = self.bit(), self.bit(); word = self.pick(["assert", "assert", "assume"])
        kind = self.r.randrange(6); self.add(f"reg [{W-1}:0] {q} = 0;")
        if kind == 0: self.add(f"always @({e}) {word} ({a}) {self.pick(['', ok])} else {act}")
        elif kind == 1: self.add(f"{word} property (@({e}) {self.pick(['', 'disable iff (!rst_n) '])}{a} {self.pick(['|->', '|=>'])} {b}) else {act}")
        elif kind == 2: self.add(f"{word} property (@({e}) {a}) {self.pick(['', ok])} else {act}")
        elif kind == 3: self.add(f"always @({e}) begin if ({a}) {q} <= {self.word()}; assert ({b}); end")
        elif kind == 4: self.add(f"cover property (@({e}) {a}) {act}")
        else: self.add(f"reg [{W-1}:0] {q}_c; always_comb begin {q}_c = {self.word()}; assert ({a}) else {q}_c = {self.word()}; end always @({e}) {q} <= {q}_c;")
        self.words.append(q)

    def silent(self):
        """assertions that only print: nothing may change"""
        a, b, e = self.bit(), self.bit(), self.edge(); self.add(self.pick([f"assert property (@({e}) {a} |-> ##1 {b});", f"assert property (@({e}) {a} |=> {b});", f"always @({e}) assert ({a}) else $error(\"no\");", f"assert property (@({e}) {a}[*2] |=> {b});", f"always_comb unique case ({self.pick(self.words)}[1:0]) 0: ; 1: ; endcase"]))

    def writers(self):
        """two or three processes that write the same register or the same memory"""
        q, same = self.name("q"), self.edge(); memory = self.r.random() < .5; guard = lambda: f" iff {self.bit()}" if self.r.random() < .2 else ""   # noqa: E731
        edges = [(same if self.r.random() < .75 else self.edge()) + guard() for _ in range(self.pick([2, 2, 3]))]
        if memory:
            self.add(f"reg [{W-1}:0] {q}_m [0:3]; wire [{W-1}:0] {q} = {q}_m[{self.pick(self.words)}[1:0]];")
            for e in edges: self.add(f"always @({e}) if ({self.bit()}) {q}_m[{self.pick(self.words)}[1:0]] <= {self.word()};")
        else:
            self.add(f"reg [{W-1}:0] {q};"); parts = self.r.random() < .5
            for k, e in enumerate(edges): self.add(f"always @({e}) if ({self.bit()}) {q}" + (f"[{2 * k + 1}:{2 * k}]" if parts else "") + f" <= {self.word()};")
        self.words.append(q)

    def latch(self):
        """latches opened by the level of a clock"""
        q, c = self.name("q"), self.pick(self.clocks); level = self.pick([c, f"~{c}", f"({c} & {self.bit()})", f"(~{c} & {self.bit()})", self.bit()]); kind = self.r.randrange(4)
        if kind == 0: self.add(f"reg [{W-1}:0] {q}; always_latch if ({level}) {q} = {self.word()};")
        elif kind == 1: self.add(f"reg [{W-1}:0] {q}_m, {q}; always_latch if (~{c}) {q}_m = {self.word()}; always_latch if ({c}) {q} = {q}_m;")
        elif kind == 2: at = self.pick(self.words); self.add(f"reg [{W-1}:0] {q}_a [0:3]; always_latch if ({level}) {q}_a[{at}[1:0]] = {self.word()}; wire [{W-1}:0] {q} = {q}_a[{self.pick(self.words)}[1:0]];")
        else: self.add(f"reg {q}_e; always_latch if (~{c}) {q}_e = {self.bit()}; wire {q}_g = {c} & {q}_e; reg [{W-1}:0] {q} = 0; always @(posedge {q}_g) {q} <= {self.word()};")
        self.words.append(q)

    def loop(self):
        """bits of a vector that go around for Verilator, read by a process that starts others, on a clock from outside or made inside"""
        q, r = self.name("q"), self.r; order = r.sample(range(1, 4), 3); logic = {1: f"assign {q}_k[1] = {self.bit()};", 2: f"assign {q}_k[2] = {q}_k[1] {self.pick('|&^')} {self.bit()};", 3: f"assign {q}_k[3] = {q}_k[2] {self.pick('|&^')} {self.bit()};"}
        gate = self.gate(); how = self.pick(["=", "="]) if r.random() < .8 else "<="
        self.add(f"wire [3:1] {q}_k; " + " ".join(logic[x] for x in order), f"reg {q}_s = 0; always @({self.pick(['posedge', 'negedge'])} {gate}) {q}_s {how} {q}_k[{r.randint(1, 3)}];", f"reg [{W-1}:0] {q} = 0; always @(posedge {q}_s) {q} <= {self.pick([q + ' + 1', self.word()])};"); self.words.append(q); self.bits.append(q + "_s")

    def gate(self):
        """a clock made inside; some of them are 1 from the beginning"""
        g, c = self.name("g"), self.pick(self.clocks); k = self.r.randrange(6)
        if k == 0: return c
        if k == 1: self.add(f"wire {g} = ~{c};")
        elif k == 2: self.add(f"reg {g} = {self.r.randrange(2)}; always @({self.edge()}) {g} <= ~{g};")
        elif k == 3: self.add(f"reg {g}_r = {self.r.randrange(2)}; always @({self.edge()}) {g}_r <= ~{g}_r; wire {g} = ~{g}_r;")
        elif k == 4: self.add(f"reg {g}_o = 0; always @(negedge {c}) {g}_o <= {self.bit()}; wire {g} = {c} & {g}_o;")
        else: self.add(f"reg {g}_o = 0; always @(negedge {c}) {g}_o <= {self.bit()}; wire {g} = {c} | ~{g}_o;")
        return g

    def derived(self):
        q, g = self.name("q"), self.gate(); low = self.r.random() < .5; reset = self.pick(["", " or negedge rst_n", " or posedge rst"]); active = "!rst_n" if "neg" in reset else "rst"
        self.add(f"reg [{W-1}:0] {q}{self.pick(['', ' = 0'])}; always @({'negedge' if low else 'posedge'} {g}{reset}) " + (f"if ({active}) {q} <= {self.r.randrange(1 << W)}; else " if reset else "") + f"{q} <= {self.pick([q + ' + 1', self.word()])};"); self.words.append(q)

    def deep(self):
        """a clock gate that opens on the carry of a long sum, on an arbiter or on a comparison: the time to translate it must not explode"""
        q, n = self.name("q"), self.pick([8, 16, 32, 64]); c = self.pick(self.clocks); x, y = (f"{{{n}{{{self.pick(self.words)}}}}}" for _ in range(2)); self.add(f"reg [{n-1}:0] {q}_x = 0, {q}_y = 1; always @({self.edge()}) begin {q}_x <= {q}_x + {x}; {q}_y <= {y} ^ {q}_x; end")
        if self.r.random() < .5: self.add(f"wire [{n}:0] {q}_c; assign {q}_c[0] = {self.bit()}; genvar {q}_i; generate for ({q}_i = 0; {q}_i < {n}; {q}_i = {q}_i + 1) begin : {q}_b assign {q}_c[{q}_i + 1] = {q}_x[{q}_i] & {q}_y[{q}_i] | {q}_c[{q}_i] & ({q}_x[{q}_i] ^ {q}_y[{q}_i]); end endgenerate wire {q}_t = {q}_c[{n}];")
        else: self.add(f"reg {q}_t; integer {q}_i; always @* begin {q}_t = 0; for ({q}_i = 0; {q}_i < {n}; {q}_i = {q}_i + 1) if ({q}_x[{q}_i]) {q}_t = {q}_t ^ {q}_y[{q}_i]; end")
        self.add(f"reg {q}_o; always_latch if (~{c}) {q}_o = {q}_t; wire {q}_g = {c} & {q}_o; reg [{W-1}:0] {q} = 0; always @(posedge {q}_g) {q} <= {q} + 1;"); self.words.append(q)

    def leaves(self):
        """a function that on some path gives no value, and one that keeps what it had"""
        q, f = self.name("q"), self.name("f"); kind = self.r.randrange(2)
        if kind: self.add(f"function [{W-1}:0] {f}(input [{W-1}:0] x); if (x[0]) {f} = x + 1; endfunction")
        else: self.add(f"function [{W-1}:0] {f}(input [{W-1}:0] x); reg [{W-1}:0] t; begin if (x[0]) t = x; {f} = t ^ 6'd15; end endfunction")
        if self.r.random() < .5: self.add(f"wire [{W-1}:0] {q} = {f}({self.word()});")
        else: self.add(f"reg [{W-1}:0] {q}; always @({self.edge()}) {q} <= {f}({self.word()});")
        self.words.append(q)

    def tables(self):
        """what an `initial` takes from a table, and a process that starts on a bit of a table"""
        t, r = self.name("t"), self.r; self.add(f"localparam [{W-1}:0] {t}_T [0:3] = '{{{', '.join(str(r.randrange(1 << W)) for _ in range(4))}}}; reg [1:0] {t}_p = {r.randrange(4)}; always @({self.edge()}) {t}_p <= {self.pick(self.words)}[1:0];")
        if r.random() < .5: self.add(f"reg [{W-1}:0] {t}_m [0:3]; integer {t}_i; initial for ({t}_i = 0; {t}_i < 4; {t}_i = {t}_i + 1) {t}_m[{t}_i] = {t}_T[{self.pick([t + '_i', '3 - ' + t + '_i'])}]; wire [{W-1}:0] {t} = {t}_m[{t}_p]; always @({self.edge()}) if ({self.bit()}) {t}_m[{t}_p] <= {self.word()};")
        else: self.add(f"reg [{W-1}:0] {t} = 0; always @(posedge {t}_T[{t}_p][{r.randrange(W)}]) {t} <= {t} + 1;")
        self.words.append(t)

    KINDS = ["register"] * 5 + ["assertion"] * 4 + ["silent"] * 2 + ["writers"] * 2 + ["latch"] * 4 + ["loop"] * 3 + ["derived"] * 3 + ["deep", "leaves", "tables", "tables"]


def module(name, r, n):
    c = Rare(r); clocks = ",".join(f"{x}={p}@{f}" for x in c.clocks for p, f in (r.choice(PERIODS[x]),))
    for k in r.choices(Rare.KINDS, k=1 + r.randrange(n)): getattr(c, k)()
    outs = c.words[2:] or ["d"]
    return (f"//C {clocks}\nmodule {name}(input clk, input clk2, input rst_n, input en, input sel, input [{W-1}:0] d, input [{W-1}:0] e, output [{W * len(outs) - 1}:0] o, output [{len(c.bits) - 1}:0] p);\n  wire rst = ~rst_n;\n"
            + "\n".join(c.lines) + f"\n  assign o = {{{', '.join(outs)}}}; assign p = {{{', '.join(c.bits)}}};\nendmodule\n")
