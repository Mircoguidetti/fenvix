"""Random circuits for the part of the translator that follows the clocks: clock gates, dividers and multiplexers made inside, both edges, two clocks, resets that
are synchronized, combined or made by registers, set and reset together, latches, lists of signals that miss some, memories on all of these clocks."""

WIDTH = 6
CONSTANTS = ["6'd0", "6'd63", "6'd5", "6'h2a"]


class Circuit:
    def __init__(self, r, two):
        self.r, self.lines, self.count = r, [], 0
        self.clocks = ["clk", "clk", "clk"] + (["clk2", "clk2"] if two else [])   # signals of one bit used as clocks
        self.bits, self.words, self.resets = ["en", "sel"], ["d", "e"], ["rst_n", "rst_n"]   # signals that can be read; all the resets are active low

    def name(self, kind): self.count += 1; return f"{kind}{self.count}"

    def pick(self, pool): return self.r.choice(pool)

    def bit(self):
        r = self.r; k = r.random()
        if k < .5: return self.pick(self.bits)
        if k < .75: return f"{self.pick(self.words)}[{r.randrange(WIDTH)}]"
        return f"({self.bit()} {self.pick('&|^')} {self.bit()})" if k < .9 else f"(~{self.pick(self.bits)})"

    def word(self, own=None):
        r = self.r; a = own if own and r.random() < .4 else self.pick(self.words); k = r.random()
        if k < .3: return a
        if k < .8: return f"({a} {self.pick(['+', '-', '^', '&', '|'])} {self.pick([*self.words, *CONSTANTS])})"
        return f"({self.bit()} ? {a} : {self.pick(self.words)})"

    def edge(self): return self.pick(["posedge"] * 4 + ["negedge"])

    # ---------- blocks
    def register(self):
        r, q = self.r, self.name("q"); clock, body = f"{self.edge()} {self.pick(self.clocks)}", f"{q} <= {self.word(q)};"
        if r.random() < .5: body = f"if ({self.bit()}) {body}" + (f" else {q} <= {self.word(q)};" if r.random() < .3 else "")
        k = r.random(); first = f" = {self.pick(CONSTANTS)}" if r.random() < .3 else ""
        self.lines.append(f"  reg [{WIDTH - 1}:0] {q}{first};")
        if k < .35: self.lines.append(f"  always @({clock}) {body}")
        elif k < .75:
            reset = self.pick(self.resets); value = self.pick(CONSTANTS) if r.random() < .85 else self.pick(self.words)
            self.lines.append(f"  always @({clock} or negedge {reset}) if (!{reset}) {q} <= {value}; else {body}")
        elif k < .85:
            a, b = self.pick(self.resets), self.pick(self.resets)
            self.lines.append(f"  always @({clock} or negedge {a}" + (f" or negedge {b}" if a != b else "") + f") if (!{a}) {q} <= {self.pick(CONSTANTS)}; else if (!{b}) {q} <= {self.pick(CONSTANTS)}; else {body}")
        elif k < .93: self.lines.append(f"  always_ff @({clock} iff {self.bit()}) {body}")
        else: self.lines.append(f"  always @({clock}) if (!{self.pick(self.resets)}) {q} <= {self.pick(CONSTANTS)}; else {body}")
        self.words.append(q)

    def flag(self):
        """a register of one bit, good as an enable, a clock or a reset"""
        q, reset = self.name("f"), self.pick(self.resets); clock = f"{self.edge()} {self.pick(self.clocks)}"
        self.lines.append(f"  reg {q}{self.pick(['', ' = 0', ' = 1'])}; always @({clock}" + (f" or negedge {reset}) if (!{reset}) {q} <= {self.pick('01')}; else" if self.r.random() < .6 else ")") + f" {q} <= {self.bit()};")
        self.bits.append(q)
        if self.r.random() < .15: self.clocks.append(q)
        if self.r.random() < .15: self.resets.append(q)

    def divider(self):
        q, clock = self.name("div"), self.pick(self.clocks); reset = self.pick(self.resets)
        self.lines.append(f"  reg {q}{self.pick(['', ' = 0'])}; always @(posedge {clock} or negedge {reset}) if (!{reset}) {q} <= 0; else {q} <= ~{q};")
        self.clocks.append(q); self.bits.append(q)

    def gate(self):
        """a clock gate: with its latch, without it, or with a negative edge register"""
        g, l, clock, enable, k = self.name("gclk"), self.name("hold"), self.pick(self.clocks), self.bit(), self.r.random()
        if k < .6: self.lines.append(f"  reg {l}; always @* if (!{clock}) {l} = {enable}; wire {g} = {clock} & {l};")
        elif k < .75: self.lines.append(f"  reg {l}; always @(negedge {clock}) {l} <= {enable}; wire {g} = {clock} & {l};")
        elif k < .85: self.lines.append(f"  reg {l}; always_latch if ({clock}) {l} = {enable}; wire {g} = {clock} | {l};")
        else: self.lines.append(f"  wire {g} = {clock} & {self.pick(self.bits)};")
        self.clocks.append(g)

    def choose(self):
        m, a, b = self.name("mclk"), self.pick(self.clocks), self.pick(self.clocks)
        self.lines.append(f"  wire {m} = {self.pick(self.bits)} ? {a} : {self.pick(['', '~'])}{b};"); self.clocks.append(m)

    def reset(self):
        n, base, clock, k = self.name("r"), self.pick(self.resets), self.pick(self.clocks), self.r.random()
        if k < .5: self.lines.append(f"  reg [1:0] {n}_s; always @(posedge {clock} or negedge {base}) if (!{base}) {n}_s <= 0; else {n}_s <= {{{n}_s[0], 1'b1}}; wire {n} = {n}_s[1];")
        elif k < .75: self.lines.append(f"  wire {n} = {base} & {self.bit()};")
        else: self.lines.append(f"  wire {n} = {base} | {self.pick(self.bits)};")
        self.resets.append(n)

    def latch(self):
        q, gate = self.name("l"), self.pick([*self.clocks, *self.bits]); body = f"{q} = {self.word()};"
        test = self.pick([gate, f"!{gate}"]) if self.r.random() < .8 else f"{gate} & {self.bit()}"
        if self.r.random() < .3: body = f"if (!{self.pick(self.resets)}) {q} = {self.pick(CONSTANTS)}; else if ({test}) {body}"
        else: body = f"if ({test}) {body}"
        self.lines.append(f"  reg [{WIDTH - 1}:0] {q}; {self.pick(['always @*', 'always_latch'])} {body}"); self.words.append(q)

    def short_list(self):
        q, a, b = self.name("s"), self.pick(self.words), self.pick(self.words)
        self.lines.append(f"  reg [{WIDTH - 1}:0] {q}; always @({a}) {q} = {a} {self.pick('+^&')} {b};"); self.words.append(q)

    def wire(self):
        if self.r.random() < .5: w = self.name("w"); self.lines.append(f"  wire [{WIDTH - 1}:0] {w} = {self.word()};"); self.words.append(w)
        else: w = self.name("b"); self.lines.append(f"  wire {w} = {self.bit()};"); self.bits.append(w)

    def memory(self):
        r, m, q, n = self.r, self.name("mem"), self.name("rd"), self.pick([4, 5, 8, 16]); clock = self.pick(self.clocks)
        self.lines.append(f"  reg [{WIDTH - 1}:0] {m} [0:{n - 1}]; wire [3:0] {m}_a = {self.word()}; wire [3:0] {m}_b = {self.word()};")
        self.lines.append(f"  always @(posedge {clock}) if ({self.bit()}) {m}[{m}_a] <= {self.word()};")
        if r.random() < .3: self.lines.append(f"  always @(posedge {self.pick(self.clocks)}) if ({self.bit()}) {m}[{m}_b]{self.pick(['', '[2:0]'])} <= {self.word()};")
        if r.random() < .5: self.lines.append(f"  wire [{WIDTH - 1}:0] {q} = {m}[{m}_b];")
        else: self.lines.append(f"  reg [{WIDTH - 1}:0] {q}; always @(posedge {self.pick(self.clocks)}) {q} <= {m}[{m}_b];")
        self.words.append(q)

    KINDS = ["register"] * 7 + ["flag"] * 3 + ["wire"] * 2 + ["divider", "gate", "gate", "choose", "reset", "reset", "latch", "latch", "short_list", "memory"]


def module(name, r, n):
    c = Circuit(r, r.random() < .3)
    for k in r.choices(Circuit.KINDS, k=n + r.randrange(n)): getattr(c, k)()
    c.register()
    outs = [x for x in c.words if x not in ("d", "e")]
    return (f"module {name}(input clk, input clk2, input rst_n, input en, input sel, input [{WIDTH - 1}:0] d, input [{WIDTH - 1}:0] e, output [{WIDTH * len(outs) - 1}:0] o, output [{len(c.bits) - 1}:0] p);\n"
            + "\n".join(c.lines) + f"\n  assign o = {{{', '.join(outs)}}}; assign p = {{{', '.join(c.bits)}}};\nendmodule\n")
