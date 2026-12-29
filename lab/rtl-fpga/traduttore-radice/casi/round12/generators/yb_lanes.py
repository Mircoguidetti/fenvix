"""one vector (or a packed table, a struct, an array) written lane by lane by several processes, and read again inside of them: at places that are numbers, that change, in loops; written again afterwards or not"""
import random
def make(n, r):
    N = r.choice([3, 4, 4, 5]); W = r.choice([1, 2, 4, 8, 8, 9, 16, 20]); L = max(1, (N - 1).bit_length()); T = N * W
    form = r.choice(["flat", "flat", "table", "table", "struct", "array"]); K = lambda w: f"{w}'d{r.getrandbits(min(w, 30))}"
    if form == "struct": W = max(W, 4); T = N * W
    P = max(1, (W - 1).bit_length())
    if form == "flat": lane = lambda i: f"t[{i}*{W} +: {W}]" if r.random() < .6 or not str(i).isdigit() else f"t[{int(i)*W+W-1}:{int(i)*W}]"; bit = lambda i, p: f"t[{i}*{W} + {p}]"; dec = f"logic [{T-1}:0] t;"
    elif form == "table": o = r.choice([f"[{N-1}:0]", f"[0:{N-1}]"]); lane = lambda i: f"t[{i}]"; bit = lambda i, p: f"t[{i}][{p}]"; dec = f"logic {o}[{W-1}:0] t;"
    elif form == "array": lane = lambda i: f"t[{i}]"; bit = lambda i, p: f"t[{i}][{p}]"; dec = f"logic [{W-1}:0] t [{N}];"
    else: lane = lambda i: f"t[{i}].x" if r.random() < 0 else f"t[{i}]"; bit = lambda i, p: f"t[{i}].x.lo[{p}]" if not str(p).isdigit() else f"t[{i}].x.lo[{int(p) % 2}]"; dec = f"typedef struct packed {{logic [{W-3}:0] hi; struct packed {{logic [1:0] lo;}} x;}} s_t; s_t [{N-1}:0] t;"
    lanes = list(range(N)); r.shuffle(lanes); cut = r.choice([1, 2, N, N - 1]); mine, others = lanes[:cut], lanes[cut:]; kind = r.choice(["comb", "comb", "comb", "comb", "ff", "ffb", "latch"]); mine, others = (lanes, []) if kind == "ffb" else (mine, others)
    q = lambda: r.choice(["a", "b", "c", "q0", "q1", f"(a ^ b)", f"(a + c)", "~q0"])
    idx = lambda: r.choice(["i", "j", "i ^ j", "qi"]); pos = lambda: r.choice(["p", f"p ^ {P}'d1", "qp"]) if W > 1 else "0"
    if form == "struct": pos = lambda: "p[0]"
    cond = lambda: r.choice(["e", "f", "a[0]", "(b > c)", "e & f", "(i == j)", "qf"])
    def reads(m, inside=True):
        k = r.choice(m)
        return r.choice([lane(k), f"{{{W}{{{bit(k, pos())}}}}}", f"{W}'({bit(k, pos())})", f"({lane(k)} + {q()})", lane(k)] + ([lane(idx() if N in (2, 4) else f"(i % {N})")] if inside else []))
    def body(m, op, d=0):
        out = []
        for k in m if d == 0 else r.sample(m, r.randint(1, len(m))):
            if r.random() < .75 or d == 0 and op == "=": out.append(f"{lane(k)} {op} {q()};")
        for _ in range(r.randint(1, 4)):
            x = r.random(); k = r.choice(m)
            if x < .25: out.append(f"if ({cond()}) {lane(k)} {op} {reads(m) if op == '=' else q()};" + (f" else {lane(r.choice(m))} {op} {q()};" if r.random() < .4 else ""))
            elif x < .45: out.append(f"{bit(k, pos())} {op} {cond()};")
            elif x < .6 and len(m) == N: out.append(f"for (int k = {r.choice([0,1])}; k < {N}; k++) {r.choice(['', f'if ({cond()}) ', 'if (k != j) '])}{lane('k')} {op} {r.choice([q(), lane('k') + ' ^ a', lane('(k - 1)') if 'k = 1' in out[-1:] else lane('k')])};")
            elif x < .75: out.append(f"{lane(k)} {op} {reads(m)};")
            elif x < .9 and op == "=": out.append(f"v{r.randrange(2)} = {reads(m)};")
            elif d == 0: out.append(f"case (i) {L}'d0: {lane(k)} {op} {q()}; {L}'d1: begin {lane(r.choice(m))} {op} {q()}; end default: {r.choice([';', lane(k) + ' ' + op + ' ' + q() + ';'])} endcase")
        return " ".join(out)
    kinds = []; text = []; vs = "v0 = a; v1 = b;"

    if kind == "comb": text.append(f"  always_comb begin {vs} {body(mine, '=')} end")
    elif kind == "latch": text.append(f"  always_comb begin {vs} v1 = v1 ^ {reads(mine)}; end\n  always_latch if ({r.choice(['!clk', 'e'])}) begin {' '.join(f'{lane(k)} = {q()};' for k in mine)} end")
    elif kind == "ff": text.append(f"  always_ff @(posedge clk) begin {body(mine, '<=')} end\n  always_comb begin {vs} v1 = {reads(mine)}; end")
    else: text.append(f"  always @(posedge clk) begin {vs} {body(mine, '=')} end")
    left = others[:]
    while left:
        k = r.randint(1, len(left)); m, left = left[:k], left[k:]; z = r.choice(["assign", "comb", "ff", "assign"])
        z = r.choice(["assign", "comb"]) if kind in ("comb", "latch") else "ff"
        if z == "assign": text += [f"  assign {lane(x)} = {r.choice([q(), q(), lane(mine[0]) if kind != 'comb' else q()])};" for x in m]
        elif z == "comb": text.append("  always_comb begin " + " ".join(f"{lane(x)} = {q()};" for x in m) + (f" if ({cond()}) {lane(m[0])} = {reads(m, False)};" if r.random() < .6 else "") + " end")
        else: text.append(f"  always_ff @(posedge {r.choice(['clk', 'clk', 'ck2'])}) begin " + " ".join(f"{lane(x)} <= {q()};" for x in m) + (f" if ({cond()}) {lane(m[0])} <= {r.choice([q(), lane(m[-1]) + ' + 1'])};" if r.random() < .6 else "") + " end")
    r.shuffle(text); ck = r.choice(["ck2=6@1", "ck2=4", "ck2=2"]) if any("ck2" in x for x in text) else ""
    whole = " ^ ".join(f"{lane(x)}" for x in range(N))
    return f"""//C clk=2{',' + ck if ck else ''}
module {n}(input logic clk{', ck2' if ck else ''}, input logic e, f, input logic [{W-1}:0] a, b, c, input logic [{L-1}:0] i, j, input logic [{P-1}:0] p, output logic [{W-1}:0] y, z, w, v0, v1);
  {dec} logic [{W-1}:0] q0, q1; logic [{L-1}:0] qi; logic [{P-1}:0] qp; logic qf;
  always_ff @(posedge clk) begin q0 <= a ^ c; q1 <= q0 + 1; qi <= i; qp <= p; qf <= e ^ f; end
""" + "\n".join(text) + f"""
  assign y = {whole}; assign z = {lane('i') if N == 4 else lane(0)}; always_ff @(posedge clk) w <= {lane(r.randrange(N))};
endmodule
"""
if __name__ == "__main__":
    import sys; print(make(f"case_{sys.argv[1]}", random.Random(f"gp{sys.argv[1]}")))
