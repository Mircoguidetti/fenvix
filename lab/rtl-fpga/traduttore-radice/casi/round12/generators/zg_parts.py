"""random processes that write packed vectors in pieces under nested control"""
import random
def make(name, r):
    N = r.choice([2,3,4,5]); W = r.choice([1,2,4,8]); n = r.choice(["p","s","v","d"]); comb = r.random() < .5
    st = n == "s" and W >= 4
    decl = {"p": f"logic [{N-1}:0][{W-1}:0] %s", "d": f"logic [0:{N-1}][{W-1}:0] %s", "v": f"logic [{N*W-1}:0] %s", "s": (f"typedef struct packed {{logic a; logic [{W-3}:0] b; logic c;}} e_t; " if st else "") + (f"e_t [{N-1}:0] %s" if st else f"logic [{N-1}:0][{W-1}:0] %s")}[n]
    eq = "=" if comb else "<="; lv = []
    def idx(loops):
        k = r.random()
        if loops and k < .75:
            i = r.choice(loops); return r.choice([i, i, i, f"({N-1}-{i})", f"({i}+1)%{N}"])
        if k < .93: return str(r.randrange(N))
        return "k"   # variable address
    def sel(name, loops):
        i = idx(loops)
        if n == "v":
            q = r.random()
            if q < .6: return f"{name}[({i})*{W} +: {W}]", W
            w = r.randint(1, W); o = r.randint(0, W-w); return f"{name}[({i})*{W}+{o} +: {w}]", w
        if st and r.random() < .6: f = r.choice("abc"); return f"{name}[{i}].{f}", {"a":1,"b":W-2,"c":1}[f]
        if r.random() < .3 and W > 1 and not st: w = r.randint(1, W-1); o = r.randint(0, W-w); return f"{name}[{i}][{o+w-1}:{o}]", w
        return f"{name}[{i}]", W
    def expr(loops, w):
        q = r.random()
        if q < .35: return f"{r.choice('ab')}[{r.randrange(8)} +: {min(w,8)}]"
        if q < .5: return "'0" 
        if q < .62: return f"{w}'d{r.randrange(1<<w)}"
        rd, w2 = sel(r.choice(["q","q","z"]) if comb else "q", loops); return f"{rd} ^ {r.choice('ab')}[{r.randrange(8)} +: {w2}]" if r.random() < .6 else rd
    def cond(loops):
        q = r.random()
        if loops and q < .4: return f"e[{r.choice(loops)}]"
        if loops and q < .5: return f"{r.choice(loops)} {r.choice(['==','<','!='])} {r.choice(['k', str(r.randrange(N))])}"
        if q < .6: return f"q[{r.randrange(N)}]" + (" != 0" if not (n=='v') else "") if not st else f"q[{r.randrange(N)}].a"
        return r.choice(["en","c1","c2","a[0]","k==1","e[0]"])
    cnt = [0]
    def stmt(d, loops, infor):
        q = r.random()
        if d <= 0 or q < .34:
            l, w = sel(r.choice(["q","q","q","z"]), loops); return f"{l} {eq} {expr(loops, w)};"
        if q < .62: s = f"if ({cond(loops)}) begin {body(d-1, loops, infor)} end"; return s + (f" else begin {body(d-1, loops, infor)} end" if r.random() < .5 else "")
        if q < .72: return f"case (k) 0: begin {body(d-1, loops, infor)} end 1, 2: begin {body(d-1, loops, infor)} end default: begin {body(d-2, loops, infor)} end endcase"
        if q < .92 and len(loops) < 2:
            i = f"i{cnt[0]}"; cnt[0] += 1; up = r.random() < .7
            return (f"for (int {i} = 0; {i} < {N}; {i}++)" if up else f"for (int {i} = {N-1}; {i} >= 0; {i}--)") + f" begin {body(d-1, loops+[i], True)} end"
        if infor: return f"if ({cond(loops)}) {r.choice(['break','continue'])};"
        return f"q {eq} {'z' if r.random()<.5 else chr(39)+'0'};"
    def body(d, loops, infor): return " ".join(stmt(d, loops, infor) for _ in range(r.randint(1, 3)))
    b = body(4, [], False) + " " + body(3, [], False); dq, dz = decl % "q", (decl.split("; ")[-1]) % "z"
    head = f"//C clk=2\nmodule {name}(input clk, en, c1, c2, input [15:0] a, b, input [{N-1}:0] e, input [1:0] k, output logic [{N*W-1}:0] y, x);\n"
    if comb: proc = f"logic [{N*W-1}:0] h; always_ff @(posedge clk) h <= a ^ q; always_comb begin q = h; z = {{b[7:0], a}}; {b} end"
    else: proc = f"always_ff @(posedge clk) begin {b} end"
    return head + f"{dq}; {dz};\n{proc}\nassign y = q; assign x = z; endmodule\n"
