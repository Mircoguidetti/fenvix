"""reviewer's own generator: chip-like modules (structs, functions, tasks, memories with byte enables, FSM, several clocks with edges that may coincide)."""
import random

class G:
    def __init__(s, r, known=False):
        s.r, s.L, s.n, s.sig, s.arr, s.fn, s.pre = r, [], 0, [], [], [], []
        s.known = known      # True: also the two known bad classes
        s.clocks = ["ck0"]; s.gated = []; s.outs = []; s.local = []; s.depth = 0
        for n, w, sg in (("a", 8, 0), ("b", 8, 0), ("c", 16, 1), ("d", 5, 0), ("e", 33, 0), ("f", 70, 0), ("en", 1, 0), ("we", 4, 0), ("sx", 6, 1)): s.sig.append((n, w, sg))
    def nm(s, k): s.n += 1; return f"{k}{s.n}"
    def p(s, x): return s.r.random() < x
    def ch(s, x): return s.r.choice(x)
    # expressions
    def leaf(s):
        r = s.r; k = r.random()
        if k < .12: w = s.ch([1, 3, 4, 8, 16, 32]); v = r.getrandbits(w); return s.ch([f"{w}'d{v}", f"{w}'h{v:x}", f"{w}'sd{v & (1 << w - 1) - 1}" if w > 1 else "1'b1", str(r.randrange(40)), "'1", "'0"][:4]) if k < .11 else f"{w}'h{v:x}"
        n, w, sg = s.ch(s.local + s.sig if s.local and s.p(.5) else s.sig)
        if w > 2 and k < .3: a = r.randrange(w); b = r.randrange(a + 1); return f"{n}[{a}:{b}]"
        if w > 2 and k < .38: return f"{n}[{s.idx(w)}]"
        if w > 4 and k < .44: x = r.randrange(1, w // 2 + 1); q = (w - x + 1).bit_length() - 1; return f"{n}[{s.ch(['a', 'b'])}[{q - 1}:0] +: {x}]" if q else n
        if s.arr and k < .5: m, dw, dp, _ = s.ch(s.arr); return f"{m}[{s.idx(dp)}]"
        return n
    def idx(s, w):
        c = [x for x, xw, sg in s.sig if xw <= 8 and not sg]
        n = s.ch(c); b = max(1, (w - 1).bit_length()); xw = dict((x, y) for x, y, _ in s.sig)[n]
        if xw <= b or s.p(.15): return n
        return f"{n}[{b - 1}:0]"
    def ex(s, d=2):
        r = s.r; k = r.random()
        if d <= 0 or k < .15: return s.leaf()
        if k < .45: return f"({s.ex(d - 1)} {s.ch(['+', '-', '&', '|', '^', '*', '~^', '+', '-', '^'])} {s.ex(d - 1)})"
        if k < .52: return f"({s.ex(d - 1)} {s.ch(['<<', '>>', '<<<', '>>>'])} {s.ch([s.leaf(), str(r.randrange(12))])})"
        if k < .60: return f"({s.cond(d - 1)} ? {s.ex(d - 1)} : {s.ex(d - 1)})"
        if k < .66: return f"{{{s.ex(d - 1)}, {s.leaf()}}}" if s.p(.7) else f"{{{r.randrange(1, 4)}{{{s.leaf()}}}}}"
        if k < .72: return f"$signed({s.ex(d - 1)})" if s.p(.6) else f"$unsigned({s.ex(d - 1)})"
        if k < .77: return f"{s.ch(['~', '-', '~', '!', '&', '|', '^'])}({s.ex(d - 1)})"
        if k < .81: return f"{r.choice([3, 7, 12, 20, 40])}'({s.ex(d - 1)})"
        if k < .84: return f"({s.ex(d - 1)} {s.ch(['/', '%'])} {s.leaf()})"
        if k < .87: return s.ch([f"$countones({s.leaf()})", f"$onehot({s.leaf()})", f"$onehot0({s.leaf()})", f"$bits({s.leaf()})"])
        if s.fn and k < .95: f, na = s.ch(s.fn); return f"{f}({', '.join(s.ex(d - 2) for _ in range(na))})"
        return s.cond(d - 1)
    def cond(s, d=1):
        k = s.r.random()
        if k < .3: return s.ch(["en", f"we[{s.r.randrange(4)}]", f"a[{s.r.randrange(8)}]", "|b[1:0]", "d[0]"])
        if k < .75: return f"({s.ex(d - 1)} {s.ch(['==', '!=', '<', '>', '<=', '>=', '==='])} {s.ex(d - 1)})"
        if k < .85: return f"({s.cond(d - 1)} {s.ch(['&&', '||'])} {s.cond(d - 1)})" if d > 0 else "en"
        if k < .92: x = s.r.randrange(30); return f"({s.leaf()} inside {{{x}, [{x + 2}:{x + 9}]}})"
        return f"!({s.ex(d - 1)})"
    # statements writing `tg` = list of (name,width) with op
    def lhs(s, n, w):
        k = s.r.random()
        if w <= 2 or k < .6: return n
        if k < .75: a = s.r.randrange(w); b = s.r.randrange(a + 1); return f"{n}[{a}:{b}]"
        if k < .85: return f"{n}[{s.idx(w)}]"
        return f"{n}[{s.idx(w)} +: {s.r.randrange(1, max(2, w // 2))}]"
    def st(s, tg, op, d=2, loop=False):
        r = s.r; k = r.random(); n, w = s.ch(tg)
        if d <= 0 or k < .4: return f"{s.lhs(n, w)} {op} {s.ex(2)};"
        if k < .6: return f"if ({s.cond()}) begin {s.body(tg, op, d - 1)} end" + (f" else begin {s.body(tg, op, d - 1)} end" if s.p(.6) else "")
        if k < .75:
            kw = s.ch(["case", "casez", "unique case", "priority case", "case"]); x, bw = f"{s.ch(['a', 'b'])}[2:0]", 3
            items = r.sample(range(8), r.randrange(2, 7)); t = ""
            for it in items: t += (f"3'b{it:03b}" if kw != "casez" or s.p(.5) else f"3'b{''.join(s.ch('01??') for _ in range(3))}") + (f", 3'd{r.randrange(8)}" if s.p(.15) and kw != "unique case" else "") + f": begin {s.body(tg, op, d - 1)} end "
            if s.p(.6) or kw != "case": t += f"default: begin {s.body(tg, op, d - 1)} end "
            return f"{kw} ({x}) {t}endcase"
        if k < .87 and not loop:
            i = s.nm("i"); m = r.randrange(2, 5); v = [x for x in tg if x[1] >= m]
            if not v: return f"{n} {op} {s.ex(1)};"
            q, qw = s.ch(v); t = f"{q}[{i}] {op} {s.leaf()}[0] ^ a[{i}];" if False else f"{q}[{i}] {op} a[{i}] ^ b[{r.randrange(4)}] ^ {s.cond(0)};"
            j = s.ch(["", f"if (d[{i}]) continue; ", f"if (b[{i}]) break; "]); return f"for (int {i} = 0; {i} < {m}; {i}++) begin {j}{t} end"
        return f"{s.lhs(n, w)} {op} {s.ex(2)};"
    def body(s, tg, op, d): return " ".join(s.st(tg, op, d) for _ in range(s.r.randrange(1, 3)))
    # blocks
    def ck(s, edge=True): c = s.ch(s.clocks); return ("negedge " if s.p(.12) else "posedge ") + c
    def new(s, k, wmax=40): w = s.ch([1, 4, 8, 8, 12, 16, 32, 33, 64, 65]); n = s.nm(k); sg = int(s.p(.3)); return n, w, sg
    def decl(s, n, w, sg, init=""): return f"  logic {'signed ' if sg else ''}[{w - 1}:0] {n}{init};" if w > 1 else f"  logic {n}{init};"
    def ff(s):
        k = s.r.randrange(1, 4); tg = [s.new("q") for _ in range(k)]
        for n, w, sg in tg: s.L.append(s.decl(n, w, 0 if w == 1 else sg, f" = {s.r.getrandbits(min(w, 20))}" if s.p(.25) else ""))
        old = list(s.sig); s.sig += [(n, w, 0 if w == 1 else sg) for n, w, sg in tg]; T = [(n, w) for n, w, _ in tg]; k = s.r.random(); rs = " ".join(f"{n} <= {s.r.getrandbits(min(w, 12))};" for n, w in T); c = s.ck()
        tmp = ""; s.local = []
        if s.p(.35):   # a blocking temporary
            t, tw = s.nm("t"), s.ch([8, 9, 16, 34]); s.L.append(s.decl(t, tw, 0)); tmp = f"{t} = {s.ex(2)}; " + (f"if ({s.cond()}) {t}[3:0] = {s.ex(1)}; " if s.p(.4) else ""); s.local = [(t, tw, 0)]
        b = tmp + s.body(T, "<=", 3)
        if k < .4: s.L.append(f"  always_ff @({c} or negedge rst_n) if (!rst_n) begin {rs} end else begin {b} end")
        elif k < .7: s.L.append(f"  always @({c}) begin {b} if (!rst_n) begin {rs} end end")
        else: s.L.append(f"  always @({c}) begin {b} end")
        s.local = []; s.outs += [n for n, _, _ in tg]
    def blockff(s):
        n, w, sg = s.new("k"); s.L.append(s.decl(n, w, 0)); c = s.ck(); q, qw, _ = s.new("q"); s.L.append(s.decl(q, qw, 0)); s.local = [(n, w, 0)]
        s.L.append(f"  always @({c}) begin {s.body([(n, w)], '=', 2)} {q} <= {s.ex(2)}; {s.body([(n, w)], '=', 1)} end"); s.local = []; s.sig.append((q, qw, 0)); s.outs.append(q)
    def comb(s):
        n, w, sg = s.new("w"); sg = 0 if w == 1 else sg; s.L.append(s.decl(n, w, sg)); s.local = []
        if s.p(.4): s.L.append(f"  assign {n} = {s.ex(3)};")
        else:
            b = s.body([(n, w)], "=", 3); s.L.append(f"  always_comb begin {n} = {s.ex(1)}; {b} end")
        s.sig.append((n, w, sg)); s.outs.append(n)
    def latch(s):
        n, w, _ = s.new("l"); s.L.append(s.decl(n, w, 0)); g = s.ch([s.cond(0), "!" + s.ch(s.clocks), s.ch(s.clocks), "en"]); s.L.append(f"  always_latch if ({g}) {n} = {s.ex(1)};"); s.sig.append((n, w, 0)); s.outs.append(n)
    def mem(s):
        m, q = s.nm("m"), s.nm("rd"); dw = s.ch([8, 16, 32, 36, 72]); dp = s.ch([4, 5, 8, 16, 12]); s.L.append(f"  logic [{dw - 1}:0] {m} [{s.ch([f'0:{dp - 1}', f'{dp - 1}:0', str(dp)])}];"); c = s.ck(); by = max(1, dw // 4); i = s.nm("i")
        k = s.r.random(); A = s.idx(dp)
        if k < .4: w = f"for (int {i} = 0; {i} < 4; {i}++) if (we[{i}]) {m}[{A}][{i}*{by} +: {by}] <= {s.ex(1)};"
        elif k < .6: w = "".join(f"if (we[{j}]) {m}[{A}][{(j + 1) * by - 1}:{j * by}] <= {s.ex(1)}; " for j in range(4))
        else: w = f"if ({s.cond()}) {m}[{A}] <= {s.ex(2)};"
        s.L.append(f"  logic [{dw - 1}:0] {q};"); s.arr.append((m, dw, dp, c))
        if s.p(.5): s.L.append(f"  always @({c}) begin {w} {q} <= {m}[{s.idx(dp)}]; end")
        else: s.L.append(f"  always @({c}) begin {w} end\n  assign {q} = {m}[{s.idx(dp)}];")
        if s.p(.5):
            c2 = c if s.p(.6) or not s.known else s.ck(); s.L.append(f"  always @({c2}) if ({s.cond()}) {m}[{s.idx(dp)}]{s.ch(['', f'[{by - 1}:0]', f'[{dw - 1}:{by}]'])} <= {s.ex(1)};")
        s.sig.append((q, dw, 0)); s.outs.append(q)
    def rf(s):
        """register file with reset"""
        m, q = s.nm("rf"), s.nm("rd"); dw, dp = s.ch([4, 8, 32]), s.ch([3, 4, 8]); s.L.append(f"  logic [{dw - 1}:0] {m} [0:{dp - 1}]; logic [{dw - 1}:0] {q};"); i = s.nm("i")
        s.L.append(f"  always_ff @({s.ck()} or negedge rst_n) if (!rst_n) for (int {i} = 0; {i} < {dp}; {i}++) {m}[{i}] <= {s.ch(['0', i, f'{i} * 3'])}; else begin if (en) {m}[{s.idx(dp)}] <= {s.ex(2)}; {'if (we[1]) ' + m + '[' + s.idx(dp) + '][2:0] <= ' + s.ex(1) + ';' if s.p(.4) else ''} end")
        s.L.append(f"  assign {q} = {m}[{s.idx(dp)}];"); s.arr.append((m, dw, dp, None)); s.sig.append((q, dw, 0)); s.outs.append(q)
    def struct(s):
        t, v, x = s.nm("st_t"), s.nm("s"), s.nm("s"); f = [(f"f{i}", s.ch([1, 3, 8, 16])) for i in range(s.r.randrange(2, 5))]; w = sum(a for _, a in f)
        s.L.append(f"  typedef struct packed {{ {' '.join(f'logic [{a - 1}:0] {n};' for n, a in f)} }} {t}; {t} {v}, {x};")
        s.L.append(f"  always_comb begin {x} = '0; " + " ".join(f"{x}.{n} = {s.ex(2)};" for n, _ in f if s.p(.8)) + " end")
        s.L.append(f"  always_ff @({s.ck()} or negedge rst_n) if (!rst_n) {v} <= '{{default: '0}}; else if ({s.cond()}) begin {v} <= {x}; " + (f"{v}.{f[0][0]} <= {s.ex(1)};" if s.p(.5) else "") + " end")
        for n, a in f: s.sig.append((f"{v}.{n}", a, 0)) if a > 1 else None
        s.sig.append((v, w, 0)) if w > 2 else None; s.outs.append(v)
    def func(s):
        f = s.nm("fn"); na = s.r.randrange(1, 4); w = s.ch([4, 8, 16, 33]); args = [(f"x{i}", s.ch([4, 8, 16]), int(s.p(.3))) for i in range(na)]; old = s.sig, s.arr, s.fn, s.local
        s.sig = [("x0", 8, 0)] + [(n, a, g) for n, a, g in args[1:]]; args[0] = ("x0", 8, 0); s.arr = []; s.fn = []; s.local = []
        body = f"{f} = {s.ex(2)}; "
        def cnd(): return f"x0[{s.r.randrange(8)}]"
        body += f"if ({cnd()}) {f} = {s.ex(1)}; " + (f"if ({cnd()}) return {s.ex(1)}; " if s.p(.4) else "") + (f"for (int i = 0; i < 4; i++) if (x0[i]) {f} = {f} + x0[7:4]; " if s.p(.4) else "")
        s.sig, s.arr, s.fn, s.local = old
        s.L.append(f"  function {s.ch(['automatic', 'automatic', ''])} logic {'signed' if s.p(.3) else ''} [{w - 1}:0] {f}({', '.join(f'input logic {chr(32) if not g else chr(32) + chr(115) + chr(105) + chr(103) + chr(110) + chr(101) + chr(100)} [{a - 1}:0] {n}' for n, a, g in args)}); {body} endfunction"); s.fn.append((f, na))
    def fsm(s):
        t, q, n, o = s.nm("e_t"), s.nm("fs"), s.nm("nx"), s.nm("o"); k = s.r.randrange(3, 6); S = [f"S{t}_{i}" for i in range(k)]
        s.L.append(f"  typedef enum logic [2:0] {{ {', '.join(S)} }} {t}; {t} {q}, {n}; logic [3:0] {o};")
        s.L.append(f"  always_ff @({s.ck()} or negedge rst_n) if (!rst_n) {q} <= {S[0]}; else {q} <= {n};")
        s.L.append(f"  always_comb begin {n} = {q}; {o} = 0; case ({q}) " + " ".join(f"{x}: begin if ({s.cond()}) {n} = {s.ch(S)}; else if ({s.cond()}) {n} = {s.ch(S)}; {o} = {s.leaf()}; end" for x in S) + f" default: {n} = {S[0]}; endcase end"); s.outs += [q, o]; s.sig.append((o, 4, 0))
    def inst(s):
        m = s.nm(s.name + "_sub"); W = s.r.randrange(2, 20); x = s.r.randrange(4)
        s.pre.append(f"module {m} #(parameter W = 4, parameter D = 2) (input ck, input rst_n, input en, input [W-1:0] i, output [W-1:0] o);\n  logic [W-1:0] p [D:0]; assign p[0] = i;\n  for (genvar g = 0; g < D; g++) begin : st logic [W-1:0] r; always_ff @(posedge ck or negedge rst_n) if (!rst_n) r <= W'(g + 1); else if (en) r <= p[g] {s.ch(['+', '^', '-'])} W'({s.ch(['g', '1', '5'])}); assign p[g+1] = r; end\n  assign o = p[D];\nendmodule")
        o = s.nm("io"); s.L.append(f"  logic [{W - 1}:0] {o}; {m} #(.W({W}), .D({s.r.randrange(1, 4)})) u{o} (.ck({s.ch(s.clocks)}), .rst_n, .en({s.cond(0)}), .i({W}'({s.ex(1)})), .o({o}));"); s.sig.append((o, W, 0)); s.outs.append(o)
    def gate(s):
        l, g = s.nm("h"), s.nm("gck"); c = s.ch(s.clocks[:3]); s.L.append(f"  logic {l}; always_latch if (!{c}) {l} = {s.cond(0)}; wire {g} = {c} & {l};" if s.p(.7) else f"  logic {l}; always @(negedge {c}) {l} <= {s.cond(0)}; wire {g} = {c} & {l};"); s.clocks.append(g)
    def div(s):
        q = s.nm("dv"); c = s.ch(s.clocks[:3]); op = "=" if s.known and s.p(.4) else "<="; s.L.append(f"  logic [1:0] {q} = 0; always @(posedge {c} or negedge rst_n) if (!rst_n) {q} {op} 0; else {q} {op} {q} + 1;"); s.clocks.append(f"{q}[{s.r.randrange(2)}]")
    def ripple(s):
        a, b = s.nm("rp"), s.nm("rp"); c = s.ch(s.clocks[:3]); s.L.append(f"  logic {a} = 0, {b} = 0; always @(negedge {c}) {a} <= ~{a}; always @(negedge {a}) {b} <= ~{b};"); s.clocks.append(b)
    def task(s):
        t, q, w = s.nm("tk"), s.nm("q"), s.ch([8, 12]); s.L.append(f"  task {s.ch(['automatic', ''])} {t}(input logic [7:0] x, input logic y, output logic [{w - 1}:0] z); logic [7:0] u; u = x ^ 8'h5a; if (y) u = u + x; z = {{u, x}} >> 3; endtask")
        v = s.nm("v"); s.L.append(f"  logic [{w - 1}:0] {q}, {v}; always @({s.ck()}) begin {t}({s.ex(1)}, {s.cond()}, {v}); {q} <= {v} + {q}; end"); s.sig.append((q, w, 0)); s.outs.append(q)

KINDS = ["ff"] * 6 + ["comb"] * 5 + ["mem"] * 3 + ["rf", "struct", "struct", "func", "func", "fsm", "inst", "task", "latch", "blockff", "blockff"]
def module(name, r, n=5, clocks=1, known=False, derived=.4):
    s = G(r, known); s.name = name; s.clocks = [f"ck{i}" for i in range(clocks)]
    if r.random() < derived: getattr(s, r.choice(["gate", "div", "ripple"]))()
    if r.random() < .5: s.func()
    for k in r.choices(KINDS, k=n + r.randrange(n)): getattr(s, k)()
    s.ff(); outs = s.outs
    return "\n".join(s.pre) + f"\nmodule {name}(input {', '.join(f'ck{i}' for i in range(clocks))}, input rst_n, input en, input [7:0] a, input [7:0] b, input signed [15:0] c, input [4:0] d, input [32:0] e, input [69:0] f, input [3:0] we, input signed [5:0] sx, output logic [{len(outs) - 1}:0] o, output logic [63:0] h);\n" + "\n".join(s.L) + "\n  assign o = {" + ", ".join(f"^{x}" for x in outs) + "};\n  assign h = " + " ^ ".join(f"64'({x})" for x in outs[-6:]) + ";\nendmodule\n"
