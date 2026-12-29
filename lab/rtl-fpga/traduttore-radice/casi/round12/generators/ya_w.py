"""wide values that go through functions, tasks, records, temporary variables of processes, signed casts and memories, with several widths together"""
def make(name, r):
    Ws = [r.choice([3, 8, 16, 31, 32, 33]), r.choice([40, 63, 64, 65]), r.choice([66, 96, 100, 128, 130])]; r.shuffle(Ws); names = [("a", Ws[0]), ("b", Ws[1]), ("c", Ws[2]), ("q0", Ws[0]), ("q1", Ws[1]), ("q2", Ws[2])]; sg = {n: r.random() < .5 for n in "abc"}
    fw = r.choice(Ws); gw = r.choice(Ws)
    def leaf():
        k = r.random(); n, w = r.choice(names)
        if k < .5: return n
        if k < .62: hi = r.randrange(w); lo = r.randrange(hi + 1); return f"{n}[{hi}:{lo}]"
        if k < .72: m = r.randrange(1, min(w, 9)); return f"{n}[s +: {m}]" if w - m >= 64 else f"({n} >> s)"
        if k < .8: return f"m[i]"
        if k < .88: return f"rec.{r.choice(['x','y'])}"
        return f"{r.choice([1, 5, 8, 33, 64, 70])}'{r.choice(['h', 'sh'])}{r.choice(['0', '1', '1', '1'])}"
    def e(d):
        k = r.random()
        if d == 0 or k < .12: return leaf()
        if k < .4: return f"({e(d-1)} {r.choice(['+','-','&','|','^','*','+','-'])} {e(d-1)})"
        if k < .5: return f"({e(d-1)} {r.choice(['<<','>>','>>>'])} s)"
        if k < .6: return f"({b(d-1)} ? {e(d-1)} : {e(d-1)})"
        if k < .7: return f"{{{e(d-1)}, {leaf()}}}" if r.random() < .5 else f"{{{leaf()}, {leaf()}}}"
        if k < .78: return f"$signed({leaf()})"
        if k < .84: return f"{r.choice([5, 20, 33, 64, 72, 100])}'({e(d-1)})"
        if k < .92: return f"f({e(d-1)}, {leaf()})"
        return f"{r.choice(['~', '-', '~'])}{leaf()}"
    def b(d): return r.choice([f"({e(d)} {r.choice(['<','<=','==','!=','>','>='])} {e(d)})", f"(^{leaf()})", f"(|{leaf()})", "t", f"({leaf()} == 0)", f"(&{leaf()})"])
    d = lambda n, w: f"{'signed ' if sg.get(n) else ''}[{w-1}:0] {n}"
    t = ["//C clk=2", f"module {name}(input clk, input t, input [1:0] i, input [5:0] s, input {d('a',Ws[0])}, input {d('b',Ws[1])}, input {d('c',Ws[2])}, output reg [{Ws[0]-1}:0] q0, output reg {r.choice(['','signed '])}[{Ws[1]-1}:0] q1, output reg [{Ws[2]-1}:0] q2, output [{Ws[2]-1}:0] y, output reg [{Ws[1]-1}:0] z);"]
    x, yw = r.choice([(7, 60), (33, 40), (64, 5), (1, 100), (30, 34)]); t.append(f"  struct packed {{logic [{x-1}:0] x; logic signed [{yw-1}:0] y;}} rec; reg [{Ws[1]-1}:0] m [0:3];")
    lw = r.choice([w for w in (32, 64, 65, 90, 129)])
    t.append(f"  function automatic {r.choice(['','signed '])}[{fw-1}:0] f(input {r.choice(['','signed '])}[{gw-1}:0] u, input [{lw-1}:0] v); reg [{lw-1}:0] w; begin w = v ^ u; if (u[0]) w = {{w[{lw//2-1}:0], w[{lw-1}:{lw//2}]}} + u; f = {r.choice(['w', 'w - v', '{w, u}', 'w >>> 3', '$signed(w) >>> 5'])}; end endfunction")
    tw = r.choice(Ws)
    t.append(f"  always_comb begin rec = {e(2)}; if ({b(1)}) rec.y = {e(1).replace('rec', 'q2; //') if False else r.choice(['a', 'b ^ q1', '-c'])}; end")
    t.append(f"  always @(posedge clk) begin : p reg {r.choice(['','signed '])}[{tw-1}:0] tmp; tmp = {e(2)}; q0 <= {e(2)}; if ({b(1)}) q1 <= tmp {r.choice('+-^')} {leaf()}; else q1[{Ws[1]-1-r.randrange(2)}:{r.randrange(0, min(8,Ws[1]-2))}] <= tmp; q2 <= {e(3)}; {r.choice(['m[i] <= tmp;', 'if (s < %d) m[i][s] <= t;' % Ws[1], 'm[i][%d:%d] <= tmp;' % (Ws[1]-1, Ws[1]//2)])} end")
    t.append(f"  assign y = {e(3)}; always_comb begin z = {e(2)}; if (t) z[{r.randrange(0, Ws[1]//2)} +: {r.randrange(1, Ws[1]//2+1)}] = {leaf()}; end endmodule\n"); return "\n".join(t)
