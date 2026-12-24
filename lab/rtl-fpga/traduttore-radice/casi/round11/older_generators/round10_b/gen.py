"""Chip-like random circuits: a netlist of idioms taken from real designs, wired at random."""
import random
class G:
    def __init__(s, r, nclk):
        s.r = r; s.L = []; s.pre = []; s.n = 0; s.cin = [f"ck{i}" for i in range(nclk)]; s.clk = list(s.cin) * 2; s.w = {}; s.b = ["en", "sel"]; s.rs = [("rst_n", 0)] * 3 + [("arst", 1)]; s.outs = []
        s.v = [("d", 8), ("e", 16), ("f", 5), ("g", 32)]; s.dangling = 0
    def N(s, k): s.n += 1; return f"{k}{s.n}"
    def C(s): return s.r.choice(s.clk)
    def E(s): return s.r.choice(["posedge"] * 5 + ["negedge"]) + " " + s.C()
    def bit(s, d=0):
        r = s.r; k = r.random()
        if k < .4: return r.choice(s.b)
        if k < .6: n, w = r.choice(s.v); return f"{n}[{r.randrange(w)}]"
        if k < .7: n, w = r.choice(s.v); return f"({r.choice('^^^|&')}{n})"
        if k < .8: n, w = r.choice(s.v); return f"({n} {r.choice(['==', '!=', '<', '>=', '>'])} {w}'d{r.choice([0, 1, 2, 3, r.randrange(1 << w)])})"
        if k < .88 or d > 2: return f"(!{r.choice(s.b)})"
        return f"({s.bit(d + 1)} {r.choice(['&', '|', '^', '&&', '||'])} {s.bit(d + 1)})"
    def val(s, w, d=0):
        """expression of about w bits"""
        r = s.r; k = r.random(); n, wn = r.choice(s.v)
        if k < .35 or d > 1:
            if wn > w and r.random() < .7: lo = r.randrange(wn - w + 1); return f"{n}[{lo + w - 1}:{lo}]"
            return n
        if k < .45: return f"{w}'d{r.randrange(1 << w)}"
        if k < .7: return f"({s.val(w, d + 1)} {r.choice(['+', '-', '^', '&', '|', '+', '*'])} {s.val(w, d + 1)})"
        if k < .78: return f"({s.bit(d + 1)} ? {s.val(w, d + 1)} : {s.val(w, d + 1)})"
        if k < .83: return f"({s.val(w, d + 1)} {r.choice(['<<', '>>'])} {s.val(3, 2) if r.random() < .5 else r.randrange(w + 1)})"
        if k < .88: return f"($signed({s.val(w, 2)}) >>> {r.randrange(w + 2)})"
        if k < .92: return f"(~{s.val(w, d + 1)})"
        if k < .95: return f"({s.val(w, d + 1)} {r.choice(['/', '%'])} {s.val(w, d + 1)})"
        return "{" + s.val(max(1, w // 2), 2) + ", " + s.val(max(1, w - w // 2), 2) + "}"
    def rst(s): n, a = s.r.choice(s.rs); return ("posedge " + n, n) if a else ("negedge " + n, "!" + n)
    def out(s, n, w, bus=True):
        s.outs.append((n, w))
        if w == 1: s.b.append(n)
        elif bus: s.v.append((n, w))
    def head(s, body, reset, ck=None):
        """an always with one of the styles of reset"""
        r = s.r; ck = ck or s.E(); e, t = s.rst(); k = r.random()
        if k < .55: s.L.append(f"  always @({ck} or {e}) if ({t}) begin {reset} end else begin {body} end")
        elif k < .75: s.L.append(f"  always @({ck}) if ({t}) begin {reset} end else begin {body} end")
        elif k < .9: s.L.append(f"  always_ff @({ck}) begin {body} end")
        else: s.L.append(f"  always @({ck}) begin {body} if ({t}) begin {reset} end end")
    # ---- blocks
    def reg(s):
        q, w = s.N("q"), s.r.choice([1, 1, 4, 8, 8, 13, 16, 32, 33]); s.L.append(f"  reg [{w - 1}:0] {q}{s.r.choice(['', '', ' = 1'])};"); s.head(f"if ({s.bit()}) {q} <= {s.val(w)};" if s.r.random() < .6 else f"{q} <= {s.val(w)};", f"{q} <= {s.r.choice([0, 0, 1, 5])};"); s.out(q, w) if w > 1 else s.outs.append((q, 1)) or s.v.append((q, 1))
    def cnt(s):
        q, w = s.N("c"), s.r.randrange(2, 9); m = s.r.randrange(1, 1 << w); s.L.append(f"  reg [{w - 1}:0] {q}; wire {q}_t = {q} == {m};"); s.head(f"if ({s.bit()}) {q} <= {q}_t ? 0 : {q} + 1;", f"{q} <= 0;"); s.out(q, w); s.b.append(q + "_t")
    def fsm(s):
        q, r = s.N("st"), s.r; n = r.randrange(3, 7); hot = r.random() < .4; w = n if hot else (n - 1).bit_length(); code = lambda k: f"{w}'d{1 << k if hot else k}"
        arms = " ".join(f"{code(k)}: begin " + (f"if ({s.bit()}) {q}_n = {code(r.randrange(n))}; " if r.random() < .8 else f"{q}_n = {code(r.randrange(n))}; ") + (f"{q}_o = {s.bit()};" if r.random() < .5 else "") + " end" for k in range(n) if r.random() < .93)
        s.L.append(f"  reg [{w - 1}:0] {q}, {q}_n; reg {q}_o; always @* begin {q}_n = {q}; {q}_o = 0; {r.choice(['case', 'casez', 'unique case', 'case'])} ({q}) {arms}{r.choice([' default: ' + q + '_n = ' + code(0) + ';', ''])} endcase end")
        s.head(f"{q} <= {q}_n;", f"{q} <= {code(0)};"); s.out(q, w) if w > 1 else s.outs.append((q, 1)); s.out(q + "_o", 1)
    def divclk(s):
        q, c, r = s.N("dv"), s.C(), s.r; k = r.random(); e, t = s.rst()
        if k < .4: s.L.append(f"  reg {q}; always @(posedge {c} or {e}) if ({t}) {q} <= 0; else {q} <= ~{q};")
        elif k < .7: n = r.randrange(2, 6); s.L.append(f"  reg [2:0] {q}_c; reg {q}; always @(posedge {c} or {e}) if ({t}) begin {q}_c <= 0; {q} <= 0; end else if ({q}_c == {n}) begin {q}_c <= 0; {q} <= ~{q}; end else {q}_c <= {q}_c + 1;")
        else: s.L.append(f"  reg [1:0] {q}_p; reg {q}_h; always @(posedge {c} or {e}) if ({t}) {q}_p <= 0; else {q}_p <= {q}_p == 2 ? 0 : {q}_p + 1; always @(negedge {c} or {e}) if ({t}) {q}_h <= 0; else {q}_h <= {q}_p[1]; wire {q} = {q}_p[1] | {q}_h;")
        s.out(q, 1); s.clk.append(q)
    def icg(s):
        q, c, r = s.N("gc"), s.C(), s.r; k = r.random()
        if not any("module ICG" in x for x in s.pre): s.pre.append("module ICG(input CK, input E, input TE, output GCK);\n  reg l; always @* if (!CK) l " + r.choice(["<=", "="]) + " E | TE; assign GCK = CK & l;\nendmodule\nmodule ICGN(input CK, input E, output GCK);\n  reg l; always @(negedge CK) l <= E; assign GCK = CK & l;\nendmodule\nmodule OCG(input CK, input E, output GCK);\n  reg l; always_latch if (CK) l = !E; assign GCK = CK | l;\nendmodule")
        s.L.append(f"  wire {q}; " + (f"ICG u{q}({c}, {s.bit()}, {r.choice(['sel', s.quote0()])}, {q});" if k < .6 else f"ICGN u{q}({c}, {s.bit()}, {q});" if k < .8 else f"OCG u{q}({c}, {s.bit()}, {q});")); s.clk.append(q)
    def quote0(s): return "1'b0"
    def ckmux(s):
        q, a, b, r = s.N("mx"), s.C(), s.C(), s.r; k = r.random(); e, t = s.rst()
        if k < .35: s.L.append(f"  wire {q} = {s.r.choice(s.b)} ? {a} : {b};")
        else: s.L.append(f"  reg {q}_a, {q}_b; always @(negedge {a} or {e}) if ({t}) {q}_a <= 0; else {q}_a <= {s.r.choice(s.b)} & ~{q}_b; always @(negedge {b} or {e}) if ({t}) {q}_b <= 0; else {q}_b <= ~{s.r.choice(s.b)} & ~{q}_a; wire {q} = {a} & {q}_a | {b} & {q}_b;")
        s.clk.append(q)
    def rsync(s):
        q, c = s.N("rs"), s.C(); n, a = s.r.choice(s.rs); k = s.r.random()
        if k < .6: s.L.append(f"  reg [1:0] {q}_s; always @(posedge {c} or {'posedge' if a else 'negedge'} {n}) if ({'' if a else '!'}{n}) {q}_s <= 0; else {q}_s <= {{{q}_s[0], 1'b1}}; wire {q} = {q}_s[1];"); s.rs.append((q, 0))
        elif k < .8: s.L.append(f"  wire {q} = {'~' if a else ''}{n} & {s.bit()};"); s.rs.append((q, 0))
        else: s.L.append(f"  reg {q}; always @(posedge {c} or {'posedge' if a else 'negedge'} {n}) if ({'' if a else '!'}{n}) {q} <= 1; else {q} <= {s.bit()};"); s.rs.append((q, 1))
        s.outs.append((q, 1))
    def sync(s):
        q = s.N("sy"); s.L.append(f"  reg [2:0] {q}; wire {q}_p = {q}[1] & ~{q}[2];"); s.head(f"{q} <= {{{q}[1:0], {s.bit()}}};", f"{q} <= 0;"); s.out(q, 3); s.b.append(q + "_p")
    def latch(s):
        q, w, r = s.N("l"), s.r.choice([1, 4, 8]), s.r; g = r.choice([s.C(), "!" + s.C(), s.bit()]); e, t = s.rst()
        s.L.append(f"  reg [{w - 1}:0] {q}; " + r.choice([f"always_latch if ({g}) {q} = {s.val(w)};", f"always @* if ({g}) {q} = {s.val(w)};", f"always_latch if ({t}) {q} = 0; else if ({g}) {q} = {s.val(w)};", f"always_latch if ({g}) {q} <= {s.val(w)};"])); s.out(q, w)
    def aload(s):
        q, w = s.N("al"), 4; g = s.b[s.r.randrange(len(s.b))]; s.L.append(f"  reg [3:0] {q}; always @(posedge {s.C()} or posedge {g}) if ({g}) {q} <= {s.val(4)}; else {q} <= {s.val(4)};"); s.out(q, 4)
    def srst(s):
        q = s.N("sr"); (e1, t1), (e2, t2) = s.rst(), s.rst(); ev = {e1, e2}
        s.L.append(f"  reg [3:0] {q}; always @(posedge {s.C()} or {' or '.join(sorted(ev))}) if ({t1}) {q} <= 0; else if ({t2}) {q} <= 9; else {q} <= {s.val(4)};"); s.out(q, 4)
    def ram(s):
        m, r = s.N("ram"), s.r; w, n = r.choice([8, 16, 32, 36]), r.choice([4, 6, 8, 16, 24]); a = (n - 1).bit_length(); c = s.C(); L = s.L; lanes = w // 8 if w % 8 == 0 else 1; lw = w // lanes
        L.append(f"  reg [{w - 1}:0] {m} [0:{n - 1}]; reg [{w - 1}:0] {m}_q; wire [{a - 1}:0] {m}_wa = {s.val(a)}, {m}_ra = {s.val(a)}; wire [{w - 1}:0] {m}_d = {s.val(w)}; wire {m}_we = {s.bit()}; wire [{lanes - 1}:0] {m}_be = {s.val(lanes)};")
        k = r.random(); i = m + "_i"
        if k < .3: L.append(f"  always @(posedge {c}) begin if ({m}_we) {m}[{m}_wa] <= {m}_d; {m}_q <= {m}[{m}_ra]; end")
        elif k < .5: L.append(f"  integer {i}; always @(posedge {c}) if ({s.bit()}) begin for ({i} = 0; {i} < {lanes}; {i} = {i} + 1) if ({m}_be[{i}] && {m}_we) {m}[{m}_wa][{i} * {lw} +: {lw}] <= {m}_d[{i} * {lw} +: {lw}]; {m}_q <= {m}[{m}_wa]; end")
        elif k < .7:
            L.append(f"  reg [{a - 1}:0] {m}_r; always @(posedge {c}) begin if ({m}_we) {m}[{m}_wa] <= {m}_d; {m}_r <= {m}_ra; end always @* {m}_q = {m}[{m}_r];")
        elif k < .85: L.append(f"  always @(posedge {c}) if ({m}_we) {m}[{m}_wa] <= {m}_d; always @(posedge {s.C()}) begin if ({s.bit()}) {m}[{m}_ra] <= {s.val(w)}; {m}_q <= {m}[{m}_ra]; end")
        else: L.append(f"  always @(posedge {c}) begin if ({m}_we) {m}[{m}_wa] = {m}_d; {m}_q <= {m}[{m}_ra]; end")
        s.out(m + "_q", w)
    def fifo(s):
        m, r = s.N("ff"), s.r; c = s.C(); e, t = s.rst(); w = 8
        s.L.append(f"  reg [7:0] {m}_m [0:3]; reg [2:0] {m}_w, {m}_r; wire {m}_f = {m}_w[1:0] == {m}_r[1:0] && {m}_w[2] != {m}_r[2], {m}_e = {m}_w == {m}_r; wire {m}_pu = {s.bit()} & ~{m}_f, {m}_po = {s.bit()} & ~{m}_e; wire [7:0] {m}_q = {m}_m[{m}_r[1:0]];")
        s.L.append(f"  always @(posedge {c}) if ({m}_pu) {m}_m[{m}_w[1:0]] <= {s.val(8)};"); s.L.append(f"  always @(posedge {c} or {e}) if ({t}) begin {m}_w <= 0; {m}_r <= 0; end else begin if ({m}_pu) {m}_w <= {m}_w + 1; if ({m}_po) {m}_r <= {m}_r + 1; end"); s.out(m + "_q", 8); s.out(m + "_e", 1); s.out(m + "_f", 1)
    def afifo(s):
        m, r = s.N("af"), s.r; wc, rc = s.C(), s.C(); (e1, t1), (e2, t2) = s.rst(), s.rst()
        s.L.append(f"  reg [7:0] {m}_m [0:3]; reg [2:0] {m}_wb, {m}_wg, {m}_rb, {m}_rg, {m}_w1, {m}_w2, {m}_r1, {m}_r2; reg {m}_f, {m}_e; wire [2:0] {m}_wn = {m}_wb + ({s.bit()} & ~{m}_f), {m}_rn = {m}_rb + ({s.bit()} & ~{m}_e); wire [2:0] {m}_wgn = {m}_wn ^ ({m}_wn >> 1), {m}_rgn = {m}_rn ^ ({m}_rn >> 1); wire [7:0] {m}_q = {m}_m[{m}_rb[1:0]];")
        s.L.append(f"  always @(posedge {wc}) if ({m}_wn != {m}_wb) {m}_m[{m}_wb[1:0]] <= {s.val(8)}; always @(posedge {wc} or {e1}) if ({t1}) {{{m}_wb, {m}_wg, {m}_f, {m}_r1, {m}_r2}} <= 0; else begin {m}_wb <= {m}_wn; {m}_wg <= {m}_wgn; {m}_f <= {m}_wgn == {{~{m}_r2[2:1], {m}_r2[0]}}; {{{m}_r2, {m}_r1}} <= {{{m}_r1, {m}_rg}}; end")
        s.L.append(f"  always @(posedge {rc} or {e2}) if ({t2}) begin {{{m}_rb, {m}_rg, {m}_w1, {m}_w2}} <= 0; {m}_e <= 1; end else begin {m}_rb <= {m}_rn; {m}_rg <= {m}_rgn; {m}_e <= {m}_rgn == {m}_w2; {{{m}_w2, {m}_w1}} <= {{{m}_w1, {m}_wg}}; end"); s.out(m + "_q", 8); s.out(m + "_f", 1); s.out(m + "_e", 1)
    def alu(s):
        q, w, r = s.N("alu"), s.r.choice([8, 16, 32, 33, 64]), s.r; ops = [f"{q}_a + {q}_b", f"{q}_a - {q}_b", f"{q}_a * {q}_b", f"{q}_a >>> {q}_b[4:0]", f"{q}_a <<< {q}_b[3:0]", f"{{{w - 1}'b0, {q}_a < {q}_b}}", f"{q}_a / {q}_b", f"{q}_a % {q}_b", f"$unsigned({q}_a) >> {q}_b[2:0]", f"{q}_a[{w // 2 - 1}:0] * {q}_b[{w // 2 - 1}:0]", f"-{q}_a", f"{q}_a ^ ~{q}_b", f"$countones({q}_a)", f"{{{q}_a[0], {q}_a[{w - 1}:1]}}"]
        r.shuffle(ops); ops = ops[:8]; s.L.append(f"  wire signed [{w - 1}:0] {q}_a = {s.val(w)}, {q}_b = {s.val(w)}; reg signed [{w - 1}:0] {q}; wire [2:0] {q}_o = {s.val(3)}; always @* case ({q}_o) " + " ".join(f"{k}: {q} = {o};" for k, o in enumerate(ops[:7])) + f" default: {q} = {ops[7]}; endcase"); s.out(q, w)
    def prio(s):
        q, r = s.N("pr"), s.r; n = r.choice([4, 6, 8, 11]); i = q + "_i"; d = r.choice([f"for ({i} = 0; {i} < {n}; {i} = {i} + 1)", f"for ({i} = {n - 1}; {i} >= 0; {i} = {i} - 1)"])
        s.L.append(f"  integer {i}; wire [{n - 1}:0] {q}_r = {s.val(n)}; reg [3:0] {q}; reg {q}_v; always @* begin {q} = 0; {q}_v = 0; {d} if ({q}_r[{i}]" + r.choice([f" && !{q}_v", ""]) + f") begin {q} = {i}; {q}_v = 1; end end"); s.out(q, 4); s.out(q + "_v", 1)
    def arb(s):
        q, n = s.N("ar"), s.r.choice([3, 4, 5]); s.L.append(f"  reg [{n - 1}:0] {q}; reg [2:0] {q}_l; wire [{n - 1}:0] {q}_r = {s.val(n)}; integer {q}_i; reg {q}_d;"); s.head(f"{q} <= 0; {q}_d = 0; for ({q}_i = 1; {q}_i <= {n}; {q}_i = {q}_i + 1) if (!{q}_d && {q}_r[({q}_l + {q}_i) % {n}]) begin {q}_d = 1; {q}[({q}_l + {q}_i) % {n}] <= 1; {q}_l <= ({q}_l + {q}_i) % {n}; end", f"{q} <= 0; {q}_l <= 0;"); s.out(q, n)
    def rom(s):
        q, r = s.N("rom"), s.r; n = r.choice([8, 16, 32]); a = (n - 1).bit_length(); w = r.choice([7, 8, 20]); z = ["", f" default: {q} = {r.randrange(1 << w)};"][r.random() < .6]; arms = " ".join(f"{k}: {q} = {w}'d{r.randrange(1 << w)};" for k in range(n) if not z or r.random() < .8)
        s.L.append(f"  reg [{w - 1}:0] {q}; wire [{a - 1}:0] {q}_a = {s.val(a)}; always @* case ({q}_a) {arms}{z} endcase"); s.out(q, w)
    def rom2(s):
        q, r = s.N("rt"), s.r; n = r.choice([5, 8, 12]); a = (n - 1).bit_length(); s.L.append(f"  reg [9:0] {q}_t [0:{n - 1}]; initial begin " + " ".join(f"{q}_t[{k}] = {r.randrange(1024)};" for k in range(n)) + f" end reg [9:0] {q}; wire [{a - 1}:0] {q}_a = {s.val(a)}; always @(posedge {s.C()}) {q} <= {q}_t[{q}_a];"); s.out(q, 10)
    def shifter(s):
        q, r = s.N("sh"), s.r; w = r.choice([8, 24, 40, 72]); a = w.bit_length(); s.L.append(f"  reg [{w - 1}:0] {q}; wire [{a - 1}:0] {q}_a = {s.val(a)}; wire {q}_t = {q}[{q}_a];"); s.head(r.choice([f"{q} <= {{{q}[{w - 2}:0], {s.bit()}}};", f"if ({s.bit()}) {q}[{q}_a +: 4] <= {s.val(4)}; else {q} <= {{{q}[0], {q}[{w - 1}:1]}};", f"{q} <= ({q} << {q}_a) | ({q} >> ({w} - {q}_a)) ^ {s.val(8)};"]), f"{q} <= {r.choice([0, 1])};"); s.out(q, w); s.b.append(q + "_t")
    def csr(s):
        q, r = s.N("cs"), s.r; n = r.choice([3, 4, 5]); pats = [f"8'b{''.join(r.choice('01??') for _ in range(4))}{k:04b}" for k in range(n)]
        s.L.append(f"  wire [7:0] {q}_a = {s.val(8)}; wire [15:0] {q}_d = {s.val(16)}; wire {q}_w = {s.bit()}; reg [15:0] {q} [0:{n - 1}]; reg [15:0] {q}_q; always @* begin {q}_q = 16'hdead; casez ({q}_a) " + " ".join(f"{p}: {q}_q = {q}[{k}];" for k, p in enumerate(pats)) + " default: ; endcase end")
        s.head(f"if ({q}_w) casez ({q}_a) " + " ".join(f"{p}: {q}[{k}] <= " + r.choice([f"{q}_d;", f"{q}[{k}] & ~{q}_d;", f"{{{q}_d[15:8], {q}[{k}][7:0]}};"]) for k, p in enumerate(pats)) + f" default: {q}[0][3] <= {s.bit()}; endcase", " ".join(f"{q}[{k}] <= {r.choice([0, 7])};" for k in range(n))); s.out(q + "_q", 16)
    def crc(s):
        q, r = s.N("crc"), s.r; w = r.choice([5, 8, 16, 32]); p = r.randrange(1 << w) | 1; s.L.append(f"  function automatic [{w - 1}:0] {q}_f(input [{w - 1}:0] c, input [7:0] x); integer i; begin {q}_f = c; for (i = 7; i >= 0; i = i - 1) {q}_f = {{{q}_f[{w - 2}:0], 1'b0}} ^ (({q}_f[{w - 1}] ^ x[i]) ? {w}'d{p} : {w}'d0); end endfunction\n  reg [{w - 1}:0] {q};"); s.head(f"if ({s.bit()}) {q} <= {q}_f({q}, {s.val(8)});", f"{q} <= -1;"); s.out(q, w)
    def bus(s):
        q, r = s.N("bus"), s.r; b = [s.bit() for _ in range(2)]; s.L.append(f"  wire [7:0] {q}; wire {q}_x = {b[0]}, {q}_y = {b[1]}; assign {q} = {q}_x ? {s.val(8)} : 8'bz; assign {q} = (~{q}_x & {q}_y) ? {s.val(8)} : 8'bz;" + r.choice(["", f" assign {q} = (~{q}_x & ~{q}_y) ? 8'h5a : 8'bz;"])); s.out(q, 8)
    def strukt(s):
        q, r = s.N("sx"), s.r; s.pre.append(f"typedef struct packed {{ logic [2:0] op; logic signed [6:0] im; logic [1:0][3:0] n; logic v; }} T{q};"); s.L.append(f"  T{q} {q}_p [0:2]; T{q} {q}_c; always_comb begin {q}_c = {q}_p[0]; if ({s.bit()}) {q}_c.im = {q}_c.im >>> 1; {q}_c.n[{q}_c.v] = {s.val(4)}; if ({q}_c.op inside {{1, [3:5]}}) {q}_c.v = {s.bit()}; end wire [18:0] {q} = {q}_p[2];"); s.head(f"{q}_p[0] <= {s.val(19)}; {q}_p[1] <= {q}_c; if ({s.bit()}) {q}_p[2] <= {q}_p[1];", f"for (int i = 0; i < 3; i++) {q}_p[i] <= '0;"); s.out(q, 19)
    def gen(s):
        q, r = s.N("gn"), s.r; n = r.choice([3, 4, 7]); c = s.C(); e, t = s.rst(); s.L.append(f"  wire [{n}:0] {q}_c; assign {q}_c[0] = {s.bit()}; wire [{n - 1}:0] {q}; wire [{n - 1}:0] {q}_x = {s.val(n)}; genvar {q}_g; generate for ({q}_g = 0; {q}_g < {n}; {q}_g = {q}_g + 1) begin : {q}_b reg f; always @(posedge {c} or {e}) if ({t}) f <= {q}_g & 1; else if ({q}_c[{q}_g]) f <= f ^ {q}_x[{q}_g]; assign {q}[{q}_g] = f; assign {q}_c[{q}_g + 1] = {q}_c[{q}_g] & (f | {q}_x[{q}_g]); end endgenerate"); s.out(q, n); s.b.append(f"{q}_c[{n}]")
    def sub(s):
        q, r = s.N("sm"), s.r; w = r.choice([4, 8, 12]); s.pre.append(f"module M{q}(input ck, input rn, input [{w - 1}:0] x, input l, output reg [{w - 1}:0] y, output ko);" + r.choice([" /* verilator no_inline_module */", "", ""]) + f"\n  reg [1:0] n; reg [{w - 1}:0] z; always @(posedge ck or negedge rn) if (!rn) begin n <= 0; y <= 0; end else begin n <= n + 1; if (l) y <= x + z; end always @(negedge ck) z <= x ^ y; assign ko = n[1];\nendmodule")
        n, a = r.choice(s.rs); s.L.append(f"  wire [{w - 1}:0] {q}; wire {q}_k; M{q} u{q}(.ck({s.C()}), .rn({'~' if a else ''}{n}), .x({s.val(w)}), .l({s.bit()}), .y({q}), .ko({q}_k));"); s.out(q, w); s.b.append(q + "_k")
        if r.random() < .3: s.clk.append(q + "_k")
    def lvl(s): q = s.N("lv"); s.L.append(f"  wire {q} = {s.C()} {s.r.choice('&|^')} {s.r.choice(s.b)};"); s.outs.append((q, 1))
    def arr2(s):
        q, r = s.N("m2"), s.r; s.L.append(f"  reg [3:0][5:0] {q}; reg [2:0] {q}_u [0:2][0:3]; wire [1:0] {q}_i = {s.val(2)}, {q}_j = {s.val(2)}; wire [23:0] {q}_o = {q}; wire [2:0] {q}_v = {q}_u[{q}_i][{q}_j];"); s.head(f"{q}[{q}_i] <= {s.val(6)}; {q}[{q}_j][{r.randrange(6)}] <= {s.bit()}; if ({s.bit()}) {q}_u[{q}_j][{q}_i] <= {s.val(3)};", f"{q} <= 0;"); s.out(q + "_o", 24); s.out(q + "_v", 3)
    def swallow(s):
        q = s.N("bt"); s.L.append(f"  reg [7:0] {q}, {q}_t; always @({s.E()}) begin {q}_t = {s.val(8)}; if ({s.bit()}) {q}_t = {q}_t + {q}; {q} <= {q}_t; end"); s.out(q, 8)
    def bdiv(s):
        q, c, r = s.N("bd"), s.C(), s.r; n = r.choice([1, 2, 3]); e, t = s.rst(); a = r.random()
        if a < .5: s.L.append(f"  reg {q} = 0; reg [2:0] {q}_c = 0; always @(posedge {c}) begin {q}_c = {q}_c + 1; if ({q}_c == {n}) begin {q}_c = 0; {q} = ~{q}; end end")
        else: s.L.append(f"  reg {q}; always @(posedge {c} or {e}) if ({t}) {q} = 0; else {q} = ~{q};")
        s.clk.append(q); s.outs.append((q, 1))
    def cntclk(s):
        q, c, r = s.N("cc"), s.C(), s.r; e, t = s.rst(); w = r.choice([2, 3, 4]); s.L.append(f"  reg [{w - 1}:0] {q}; always @(posedge {c} or {e}) if ({t}) {q} <= 0; else {q} <= {q} + 1; wire {q}_k = {q}[{r.randrange(w)}];"); s.clk.append(q + "_k"); s.out(q, w)
    def strobe(s):
        q, r = s.N("sb"), s.r; n, w = r.choice(s.v); s.L.append(f"  wire {q} = {n} == {w}'d{r.randrange(min(1 << w, 6))};"); (s.clk if r.random() < .5 else s.b).append(q); s.outs.append((q, 1))
    def selfr(s):
        q, c, r = s.N("se"), s.C(), s.r; n, a = r.choice(s.rs); m = r.randrange(3, 15); s.L.append(f"  reg [3:0] {q}; wire {q}_r = {'~' if a else ''}{n} & ({q} != {m}); always @(posedge {c} or negedge {q}_r) if (!{q}_r) {q} <= 0; else {q} <= {q} + 1;"); s.out(q, 4)
        if r.random() < .3: s.rs.append((q + "_r", 0))
    def skid(s):
        q, r = s.N("sk"), s.r; w = r.choice([4, 8, 32]); s.L.append(f"  reg [{w - 1}:0] {q}, {q}_b; reg {q}_v, {q}_f; wire {q}_iv = {s.bit()}, {q}_or = {s.bit()}; wire {q}_ir = !{q}_f;"); s.head(f"if ({q}_or || !{q}_v) begin {q} <= {q}_f ? {q}_b : {s.val(w)}; {q}_v <= {q}_f | {q}_iv; {q}_f <= 0; end else if ({q}_iv && {q}_ir) begin {q}_b <= {s.val(w)}; {q}_f <= 1; end", f"{q}_v <= 0; {q}_f <= 0;"); s.out(q, w); s.out(q + "_v", 1)
    def jk(s): q = s.N("jk"); s.L.append(f"  reg {q};"); s.head(f"case ({{{s.bit()}, {s.bit()}}}) 2'b01: {q} <= 0; 2'b10: {q} <= 1; 2'b11: {q} <= ~{q}; endcase", f"{q} <= {s.r.choice('01')};"); s.out(q, 1)
    def parts(s):
        q, r = s.N("pt"), s.r; s.L.append(f"  reg [11:0] {q}; reg [3:0] {q}_x; always @* begin {q}[3:0] = {s.val(4)}; {q}_x = {s.val(4)}; end always @* {q}[8:4] = {{{q}_x, {q}[1]}} ^ {s.val(5)}; assign {q}_z = {q}[8]; wire {q}_z; always_comb if ({q}[4]) {q}[11:9] = {q}[3:1]; else {q}[11:9] = {{2'b10, {q}[5]}};"); s.out(q, 12)
    def wided(s):
        q, r = s.N("wd"), s.r; w = r.choice([65, 96, 100, 128]); s.L.append(f"  reg [{w - 1}:0] {q}; wire signed [{w - 1}:0] {q}_s = {q}; wire [{w - 1}:0] {q}_n = " + r.choice([f"{q} + {{{s.val(w // 2)}, {s.val(8)}}}", f"{q} * {s.val(16)} + 1", f"({q}_s >>> {s.val(5)}) ^ {s.val(32)}", f"{q}_s < $signed({s.val(16)}) ? ~{q} : {{{q}[{w // 2}:0], {q}[{w - 1}:{w // 2 + 1}]}}", f"{q} - {{{w // 2}{{{s.bit()}}}}}"]) + ";"); s.head(f"if ({s.bit()}) {q} <= {q}_n;", f"{q} <= {r.choice(['0', '1', '-1'])};"); s.L.append(f"  wire [31:0] {q}_h = {q}[{w - 1}:{w - 32}] ^ {q}[31:0];"); s.out(q + "_h", 32)
    def iface(s):
        q, r = s.N("if"), s.r; s.pre.append(f"interface I{q}(input logic c); logic [7:0] d; logic v, k; modport m(output d, v, input k); modport s(input d, v, output k); endinterface\nmodule S{q}(I{q}.m b, input c, input [7:0] x, input g); always_ff @(posedge c) if (b.k || !b.v) begin b.v <= g; b.d <= x; end endmodule\nmodule D{q}(I{q}.s b, input c, input y, output logic [7:0] q); assign b.k = y; always_ff @(posedge c) if (b.v & b.k) q <= q + b.d; endmodule")
        c = s.C(); s.L.append(f"  I{q} {q}_i(.c({c})); S{q} {q}_s({q}_i, {c}, {s.val(8)}, {s.bit()}); wire [7:0] {q}; D{q} {q}_d({q}_i, {c if r.random() < .7 else s.C()}, {s.bit()}, {q});"); s.out(q, 8)
KINDS2 = ["bdiv", "cntclk", "cntclk", "strobe", "selfr", "skid", "jk", "parts", "wided", "wided", "iface"]
KINDS = ["reg"] * 6 + ["cnt"] * 3 + ["fsm"] * 3 + ["divclk"] * 2 + ["icg"] * 3 + ["ckmux"] + ["rsync"] * 3 + ["sync", "latch", "aload", "srst", "ram", "ram", "ram", "fifo", "afifo", "alu", "alu", "prio", "arb", "rom", "rom2", "shifter", "shifter", "csr", "crc", "bus", "strukt", "gen", "sub", "sub", "lvl", "arr2", "swallow"] + KINDS2
def module(name, r, n, nclk=None, kinds=KINDS):
    nclk = nclk or r.choice([1, 1, 1, 2, 2, 3]); g = G(r, nclk)
    for k in r.choices(kinds, k=n): getattr(g, k)()
    g.reg(); tot = sum(w for _, w in g.outs); at = 0; asg = []
    head = f"module {name}(" + ", ".join(f"input {c}" for c in g.cin) + f", input rst_n, input arst, input en, input sel, input [7:0] d, input [15:0] e, input [4:0] f, input [31:0] g" + "".join(f", output {'[%d:0] ' % (w - 1) if w > 1 else ''}o_{n_}" for n_, w in g.outs) + ");"
    text = "\n".join([*g.pre, head, *g.L, *(f"  assign o_{n_} = {n_};" for n_, w in g.outs), "endmodule", ""])
    periods = {}
    for c in g.cin: p = r.choice([2, 4, 6, 8, 10, 14]); periods[c] = (p, r.randrange(p // 2))
    return text, periods
