"""positions made in every way: window / lowest / sub / steady of the new code"""
def make(name, r):
    while True:
        try: return _make(name, r)
        except ValueError: pass


def _make(name, r):
    iw = [r.randint(1, 7) for _ in range(3)]
    ins = [f"input logic [{w-1}:0] i{k}" for k, w in enumerate(iw)]
    W = r.choice([33, 48, 64, 65, 96, 100, 128, 129, 160, 256, 300])
    def ix(depth, lim):
        """expression with integer value in [lo, hi] known, as 32 bit unsigned"""
        if lim < 1: return "0", 0, 0
        c = r.random()
        if depth == 0 or c < .2:
            k = r.randrange(3); m = (1 << iw[k]) - 1
            if m <= lim: return f"32'(i{k})", 0, m
            b = max(1, (lim + 1).bit_length() - 1); return f"32'(i{k}[{b-1}:0])" if b < iw[k] else f"32'(i{k})", 0, (1 << min(b, iw[k])) - 1
        if c < .42:
            e, a, b = ix(depth - 1, lim); s = r.randint(b, max(b, lim)) if r.random() < .8 else b
            return f"({s} - {e})", s - b, s - a
        if c < .6:
            e, a, b = ix(depth - 1, lim); s = r.randint(0, lim - b); return f"({e} + {s})", a + s, b + s
        if c < .72:
            e, a, b = ix(depth - 1, lim // 2); f, x, y = ix(depth - 1, lim - b); return f"({e} + {f})", a + x, b + y
        if c < .84 and lim >= 6:
            m = r.choice([2, 3, 4, 5, 6, 8, 12, 16]); 
            if lim // m >= 1: e, a, b = ix(depth - 1, lim // m); return r.choice([f"({e} * {m})", f"({m} * {e})"]), a * m, b * m
        if c < .92:
            e, a, b = ix(depth - 1, lim); f, x, y = ix(depth - 1, lim); return f"(i{r.randrange(3)}[0] ? {e} : {f})", min(a, x), max(b, y)
        e, a, b = ix(depth - 1, lim); m = r.choice([3, 4, 5, 7, 8])
        return (f"({e} % {m})", 0, min(b, m - 1)) if r.random() < .5 else (f"({e} / {m})", a // m, b // m)
    def pos(w, W):
        """(select text, ) inside of W for a piece of w bits"""
        if W - w < 1: return f"[0 +: {w}]"
        e, a, b = ix(r.randint(1, 4), W - w)
        cast = r.choice(["", "", "8'", "9'", "10'"]); 
        t = f"{cast}({e})" if cast and b < 256 else e
        if r.random() < .3: return f"[{t} + {w-1} -: {w}]" if not cast or b + w < 256 else f"[{t} +: {w}]"
        return f"[{t} +: {w}]"
    out, body, decl = [], [], []
    decl.append(f"logic [{W-1}:0] v0, v1, v2; logic [{W-1}:0] m [0:4];")
    q = r.choice(["always_ff @(posedge clk)"])
    out += [f"output logic [{W-1}:0] o0, o1, o2, o3"]
    w1, w2, w3, w4 = (r.choice([1, 3, 4, 8, 16, 24, 31]) for _ in range(4))
    body.append(f"{q} begin v0{pos(w1, W)} <= d[{w1-1}:0]; if (i0[0]) v0{pos(w2, W)} <= d[{w2+7}:8]; end")
    body.append(f"{q} begin automatic logic [{W-1}:0] t = v1; t{pos(w2, W)} = d[{w2-1}:0]; t{pos(w1, W)} = t{pos(w1, W)} ^ d[{w1-1}:0]; v1 <= t; end")
    body.append(f"{q} m[i1 % 5]{pos(w3, W)} <= d[{w3-1}:0];")
    body.append(f"always_comb begin o0 = v0; o0{pos(w4, W)} = v1{pos(w4, W)}; o0{pos(w1, W)} = '1; end")
    body.append(f"assign o1 = {{v0{pos(w1, W)}, v1{pos(w2, W)}, m[i1 % 5]{pos(w3, W)}}};")
    body.append(f"assign o2 = m[i2 % 5] ^ v1;")
    body.append(f"always_comb begin v2 = '0; for (int k = 0; k < 3; k++) v2{pos(w4, W)} |= d[k +: {w4}]; o3 = v2; end")
    nl = "\n "
    return f"module {name}(input logic clk, {', '.join(ins)}, input logic [39:0] d,{nl}{', '.join(out)});{nl}{nl.join(decl + body)}\nendmodule\n"
