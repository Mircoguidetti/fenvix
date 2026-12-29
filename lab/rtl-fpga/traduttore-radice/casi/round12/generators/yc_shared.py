"""gen1.py FIRST LAST DIR: vectors shared by processes, written in pieces, read at changing places after and before other writes, through functions, loops, tasks and copies of a module with other numbers"""
import random, sys, pathlib
def circuit(seed):
    r = random.Random(seed); W = r.choice((8, 12, 16)); two = r.random() < .5; h = W // 2
    pick = lambda *x: r.choice(x)
    ins = "a b".split()
    def leaf(): return pick("a", "b", "p", "s", "u", "a", "b")
    def e(d=2):
        if not d: return leaf()
        return pick(leaf(), f"({e(d-1)} {pick('+','^','&','|','-')} {e(d-1)})", f"({pick('a[0]','p[0]','s[1]','u < 3')} ? {e(d-1)} : {e(d-1)})", f"~{e(d-1)}")
    def place(lo, n):   # a place in lo..lo+n-1 : (text, width)
        k = r.random()
        if k < .3: w = r.randint(1, n); at = r.randint(0, n - w); return f"[{lo+at} +: {w}]"
        if k < .45: return f"[{lo + r.randrange(n)}]"
        if k < .7: return f"[{lo} + p[{(n.bit_length()-2) if n>2 else 0}:0]]" if n > 1 else f"[{lo}]"
        if k < .85 and n >= 4: return f"[{lo} + p[0] +: 2]"
        return f"[{lo} +: {n}]"
    def body(v, lo, n, own, blocking, depth=0):
        out = []; asg = "=" if blocking else "<="
        for _ in range(r.randint(2, 4)):
            k = r.random()
            if k < .35: out.append(f"{v}{place(lo, n)} {asg} {e(1)};")
            elif k < .6: out.append(f"{own}[{r.randrange(4)}] {asg} {v}{place(lo, n)} ^ {pick('a[0]','s[0]','u[0]')};")
            elif k < .7 and depth < 2: out.append(f"if ({pick('a[1]','p[0]','s[0]','b == 3','u[1]')}) begin {body(v, lo, n, own, blocking, depth+1)} end" + (f" else begin {body(v, lo, n, own, blocking, depth+1)} end" if r.random() < .5 else ""))
            elif k < .8: out.append(f"for (int i=0; i<{n}; i++) " + pick(f"{v}[{lo}+i] {asg} {pick('a','b','s')}[i%4];", f"if (p[1:0] == i) {v}[{lo}+i] {asg} a[0];", f"{own}[i%4] {asg} {v}[{lo} + ((i + p) % {n})];" if blocking else f"{v}[{lo}+i] {asg} {v}[{lo}+(i+1)%{n}];"))
            elif k < .9 and blocking: out.append(f"{own}[1:0] {asg} f({v}{place(lo, n)});")
            else: out.append(f"{own} {asg} {own} ^ {e(1)};" if not blocking else f"{own}[3:2] {asg} {e(1)};")
        return " ".join(out)
    kinds = r.choice((["comb", pick("comb", "assign")], [pick("latch"), pick("comb", "assign", "latch")], ["ff", "ff"], ["comb", "comb"])); parts = []
    for k, (kind, lo) in enumerate(zip(kinds, (0, h))):
        o = f"y{k}"; v = "v"
        if kind == "comb": parts.append(f"always_comb begin v[{lo} +: {h}] = {e(1)}; {o} = {e(1)}; {body(v, lo, h, o, True)} end")
        elif kind == "ff": parts.append(f"always_ff @(posedge clk) begin {body(v, lo, h, o, False)} end")
        elif kind == "ffb": parts.append(f"always @(posedge clk) begin {o} = {e(1)}; {body(v, lo, h, o, True)} end")
        elif kind == "latch": parts.append(f"always_latch if ({pick('a[0]','clk','!clk','s[0]')}) begin v[{lo} +: {h}] = {e(1)}; {o} = 0; {body(v, lo, h, o, True)} end")
        else: parts.append(f"assign v[{lo} +: {h}] = {e(2)}; assign {o} = {e(1)};")
    r.shuffle(parts)
    m = f"""module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [{W-1}:0] o);
 logic [{W-1}:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= {pick('b','p ^ K','s','u + 1')}; end
 {(chr(10)+' ').join(parts)}
 assign o = {pick('v','v','{v['+str(h-1)+':0], v['+str(W-1)+':'+str(h)+']}')};
endmodule
"""
    if two: return m + f"module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [{W-1}:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule\n"
    return m.replace("module m", "module t")
def make(name, r): return circuit(r.getrandbits(40)).replace("module t(", f"module {name}(")


if __name__ == "__main__":
    a, b, d = int(sys.argv[1]), int(sys.argv[2]), pathlib.Path(sys.argv[3]); d.mkdir(parents=True, exist_ok=True)
    for s in range(a, b): (d / f"g{s}.sv").write_text(circuit(s))
