"""array scritti da piu' processi: byte, campi, indici fissi e che cambiano, = e <=, reset, cicli, due dimensioni, letture incrociate, latch e fili"""
def module(name, r):
    W = r.choice([4, 8, 8, 12, 16, 24, 40]); D = r.choice([2, 3, 4, 5, 8]); A = max(1, (D - 1).bit_length()) + (r.random() < .2)
    L = [f"module {name}(input clk, input rst, input [3:0] we, input [{A-1}:0] a, input [{A-1}:0] b, input [{W-1}:0] d, input [{W-1}:0] e, output [{W-1}:0] q, output [{W-1}:0] p, output reg [{W-1}:0] t, output [{W-1}:0] x);"]
    arr = []
    def cutsof():
        n = r.choice([1, 2, 2, 3, 4]); pts = sorted({0, W, *(r.randrange(1, W) for _ in range(n - 1))}); return list(zip(pts, pts[1:]))
    def idx(): return r.choice(["a", "b", "a", str(r.randrange(D)), str(r.randrange(D)), "a^b", f"(a+{A}'d1)"])
    def data(lo, hi, names):
        c = [f"d[{hi-1}:{lo}]", f"e[{hi-1}:{lo}]", f"(d[{hi-1}:{lo}]^e[{hi-1}:{lo}])", f"~e[{hi-1}:{lo}]"] + [f"{n}[{idx()}][{hi-1}:{lo}]" for n in names]
        return r.choice(c)
    na = r.choice([1, 2, 2]); names = [f"m{k}" for k in range(na)]
    for nm in names:
        init = f" = '{{{', '.join(str(W)+chr(39)+'d'+str(r.randrange(1<<min(W,16))) for _ in range(D))}}}" if r.random() < .15 else ""
        L.append(f"  reg [{W-1}:0] {nm} [0:{D-1}]{init};")
    L.append("  integer i, j;")
    asg = []
    for nm in names:
        kind = r.random(); c = cutsof(); op = "=" if r.random() < .2 else "<="
        if kind < .12:     # fili a pezzi
            for k in range(D):
                for lo, hi in cutsof():
                    L.append(f"  assign {nm}[{k}][{hi-1}:{lo}] = {r.choice([f'd[{hi-1}:{lo}]', f'e[{hi-1}:{lo}]', f'd[{hi-1}:{lo}] & {{{hi-lo}{{we[{k%4}]}}}}'])};")
            continue
        if kind < .17:     # latch
            for lo, hi in c: L.append(f"  always @* if (we[{r.randrange(4)}]) {nm}[{idx()}][{hi-1}:{lo}] = {data(lo, hi, [])};")
            continue
        reset = r.random() < .35; asy = r.random() < .5; over = r.random() < .25
        if over: c = c + [r.choice(c)] if r.random() < .5 else c + cutsof()
        for lo, hi in c:
            sens = f"posedge clk or posedge rst" if reset and asy else "posedge clk" if r.random() < .9 else "negedge clk"
            body = []
            for _ in range(r.choice([1, 1, 2, 3])):
                f = r.random()
                if f < .55: body.append(f"if (we[{r.randrange(4)}]) {nm}[{idx()}][{hi-1}:{lo}] {op} {data(lo, hi, names)};")
                elif f < .7: body.append(f"for (i = 0; i < {D}; i = i + 1) if (we[i%4]) {nm}[i][{hi-1}:{lo}] {op} {data(lo, hi, names)};")
                elif f < .8 and hi - lo > 2: q = r.randrange(1, hi - lo); body.append(f"if (we[{r.randrange(4)}]) {nm}[{idx()}][{lo} +: {q}] {op} {data(lo, lo + q, names)};")
                elif f < .9: body.append(f"if (d[0]) begin {nm}[{idx()}][{hi-1}:{lo}] {op} {data(lo, hi, names)}; {nm}[{idx()}][{hi-1}:{lo}] {op} {data(lo, hi, names)}; end")
                else: body.append(f"case (we[1:0]) 0: {nm}[{idx()}][{hi-1}:{lo}] {op} {data(lo, hi, names)}; 1, 2: {nm}[{idx()}][{hi-1}:{lo}] {op} {data(lo, hi, names)}; default: ; endcase")
            s = " ".join(body)
            if reset: s = f"if (rst) for (j = 0; j < {D}; j = j + 1) {nm}[j][{hi-1}:{lo}] {op} {r.choice(['0', '0', 'j', chr(39) + '1'])}; else begin {s} end"
            L.append(f"  always @({sens}) begin {s} end")
    o = lambda: f"{r.choice(names)}[{idx()}]"
    L.append(f"  assign q = {o()}; assign p = {o()} ^ {o()};")
    L.append(f"  always @(posedge clk) t <= {o()};")
    L.append(f"  assign x = {' ^ '.join(f'({nm}[{k}] << {k})' for nm in names for k in range(D))};")
    L.append("endmodule"); return "\n".join(L) + "\n", "clk=2"
