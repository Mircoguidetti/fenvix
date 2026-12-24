"""Random circuits with the forms that the reviewers have found and the other generators did not write: $past and its family, divisions inside an index, blocks that a
parameter turns off, processes that only print, three clocks, two values swapped, names with strange characters, ripple counters. The rest comes from gen_order."""
from gen_clocks import CONSTANTS, WIDTH
from gen_order import Ordered

LAST = WIDTH - 1


class Cornered(Ordered):
    def past(self):
        """what a value was at the edge before, or how it has changed"""
        q, r = self.name("q"), self.r; clock, reset, word, bit = self.fast(), self.pick(self.resets), self.word(), self.bit(); head = f"if (!{reset}) {q} <= {self.pick(CONSTANTS)}; else " if r.random() < .4 else ""
        body = self.pick([f"{q} <= $past({word});", f"{q} <= $past({word}, 2);", f"{q} <= $sampled({word});", f"if ($rose({bit})) {q} <= {q} + 1;", f"if ($fell({bit}) | $stable({word})) {q} <= {word};", f"if ($changed({word})) {q} <= {self.word()};"])
        self.lines.append(f"  reg [{LAST}:0] {q} = 0; always @({clock}" + (f" or negedge {reset}" if head and r.random() < .7 else "") + f") {head}{body}"); self.words.append(q)

    def digits(self):
        """a table, a function, an array of wires or of registers read at a position that comes from a division"""
        t, q, r = self.name("t"), self.name("q"), self.r; at = self.pick([f"({self.word()}) / {r.randrange(2, 12)}", f"(({self.word()}) / {r.randrange(2, 9)}) % {r.randrange(2, 9)}", f"({self.pick(self.words)}) / {self.pick(self.words)}"])
        k = r.random(); self.words.append(q)
        if k < .3: self.lines.append(f"  localparam [{LAST}:0] {t} [0:7] = '{{{', '.join(r.choice(CONSTANTS) for _ in range(8))}}};")
        elif k < .5: self.lines.append(f"  wire [{LAST}:0] {t} [0:7]; " + " ".join(f"assign {t}[{i}] = {self.pick(self.words[:-1])};" for i in range(8)))
        elif k < .75: self.lines.append(f"  reg [{LAST}:0] {t} [0:7]; integer {t}_i; always @({self.fast()} or negedge rst_n) if (!rst_n) for ({t}_i = 0; {t}_i < 8; {t}_i = {t}_i + 1) {t}[{t}_i] <= {t}_i * 9; else {t}[({self.pick(self.words[:-1])} / 9) & 7] <= {self.pick(self.words[:-1])};")
        else:
            self.lines.append(f"  function [{LAST}:0] {t}(input [{LAST}:0] x); case (x) " + " ".join(f"{i}: {t} = {r.choice(CONSTANTS)};" for i in range(6)) + f" default: {t} = 0; endcase endfunction")
            self.lines.append(f"  reg [{LAST}:0] {q}; always @({self.fast()}) {q} <= {t}({at});"); return
        read = f"{t}[({at}) & 7]" if r.random() < .7 else f"{t}[{at}]"
        self.lines.append(f"  wire [{LAST}:0] {q} = {read};" if r.random() < .4 else f"  reg [{LAST}:0] {q}; always @({self.fast()}) {q} <= {read};")

    def off(self):
        """registers and a memory that a parameter keeps still"""
        q, r = self.name("q"), self.r; clock = self.fast(); self.lines.append(f"  localparam {q}_on = {int(r.random() < .3)}; reg [{LAST}:0] {q} = {self.pick(CONSTANTS)};")
        self.lines.append("  " + self.pick([f"always @({clock} iff ({q}_on && {self.bit()})) {q} <= {self.word()};", f"always @({clock}) if ({q}_on) {q} <= {self.word()};",
                                          f"reg [{LAST}:0] {q}_m [0:3]; always @({clock}) if ({q}_on && {self.bit()}) {q}_m[{self.pick(self.words)}[1:0]] <= {self.word()}; always @* {q} = {q}_m[{self.pick(self.words)}[1:0]];",
                                          f"always @({clock} or negedge {self.pick(self.resets)}) if (!rst_n) {q} <= 0; else if ({q}_on) {q} <= {self.word()};"]))
        self.words.append(q)

    def message(self): self.lines.append(f"  always @({self.fast()}) if ({self.bit()}) $display(\"%d\", {self.pick(self.words)});")

    def swap(self):
        a, b, how = self.name("q"), self.name("q"), self.pick(["=", "<="])
        self.lines.append(f"  reg [{LAST}:0] {a} = 5, {b} = 9; always @({self.fast()}) if ({self.bit()}) {{{a}, {b}}} {how} {{{b}, {a}}}; else {{{a}[2:0], {b}}} {how} {{{b}[4:2], {self.word()}}};"); self.words += [a, b]

    def strange(self):
        q = f"\\{self.name('q')}{self.pick(['[1]', '//x', '-a', '.b', '#'])} "; self.lines.append(f"  reg [{LAST}:0] {q}; always @({self.fast()}) {q} <= {self.word()};"); self.words.append(q)

    def ripple(self):
        """a counter where every bit is the clock of the next one"""
        q, reset, n = self.name("rip"), self.pick(self.resets), self.r.randrange(3, 7)
        self.lines.append(f"  reg [{n - 1}:0] {q} = 0; for (genvar i = 0; i < {n}; i = i + 1) begin : {q}_g wire c; if (i == 0) assign c = {self.pick(self.clocks)}; else assign c = ~{q}[i-1]; always @(posedge c or negedge {reset}) if (!{reset}) {q}[i] <= 0; else {q}[i] <= ~{q}[i]; end")
        self.bits += [f"{q}[0]", f"{q}[{n - 1}]"]

    def sliding(self):
        """a few bits written at a position that may be past the end"""
        q = self.name("q"); self.lines.append(f"  reg [{LAST}:0] {q}; always @({self.fast()}) {q}[{self.pick(self.words)}[2:0] +: {self.r.randrange(1, 4)}] <= {self.word()};"); self.words.append(q)

    KINDS = Ordered.KINDS + ["past"] * 5 + ["digits"] * 4 + ["off"] * 3 + ["message", "message", "swap", "swap", "strange", "ripple", "sliding"]


def module(name, r, n):
    c = Cornered(r, r.random() < .4)
    if r.random() < .15: c.clocks += ["clk2", "clk3"]
    for k in r.choices(Cornered.KINDS, k=n + r.randrange(n)): getattr(c, k)()
    c.register(); outs = [x for x in c.words if x not in ("d", "e")]; ports = "".join(", " + p for p in c.ports)
    return ("\n".join(c.before) + f"\nmodule {name}(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [{LAST}:0] d, input [{LAST}:0] e, output [{WIDTH * len(outs) - 1}:0] o, output [{len(c.bits) - 1}:0] p{ports});\n"
            + "\n".join(c.lines) + f"\n  assign o = {{{', '.join(outs)}}}; assign p = {{{', '.join(c.bits)}}};\nendmodule\n")
