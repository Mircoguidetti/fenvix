"""a piece out of a constant, compared (or put together) with something that is one bit made wider in many ways; twelve of them in a circuit, each one on its line"""
def make(name, r):
    W = r.choice([4, 8, 8, 16, 33, 40, 70])
    def piece(): b = r.choice([1, 2, 3, 7, 7, 20]); k = r.choice([W, W, W + 1, W + 9, W - 1, W - 2]); return r.choice([f"{r.choice(['C', 'C', 'st', 'P', 'C1', 'arr[1]'])}[{k} +: {b}]", f"{r.choice(['C', 'st', 'P'])}[{k + b - 1}:{k}]", f"{r.choice(['C', 'st'])}[S +: {b}]", f"(C >> 1)" , f"C[{k}]"])
    bit = lambda: r.choice(["a[2]", "c", "q[1]", "^a", "&a", "(a == 3)", "a[i]", "q[0]", "!c", "(c && a[0])", "|q"])
    def wide(d=2):
        if not d or r.random() < .3: return bit()
        k = r.randrange(16); x = wide(d - 1); v = r.choice(["st", "z", "P", "C", "z", "zb"])
        return [f"({x} - {v}[0 +: 3])", f"({x} + {v})", f"({v} + {x})", f"({x} | {v})", f"({v} ^ {x})", f"(c ? {x} : {wide(d-1)})", f"(st[0] ? {x} : {v})", f"{{5'd0, {bit()}}}", f"{{z[1:0], {bit()}}}", f"({x} << z)", f"({x} >> z)", f"({x} & {r.choice(['1', '3', 'a', 'st'])})", f"4'({x})", f"$unsigned({x})", f"({x} * 1)", f"({x} | {bit()})"][k]
    def ex():
        k = r.randrange(12); p, x = piece(), wide(); op = r.choice(["==", "!=", "<", "<=", ">", ">=", "===", "!==", "==", "!="])
        return [f"{p} {op} {x}", f"{x} {op} {p}", f"{p} {op} {x}", f"({p} | st[1:0]) {op} {x}", f"({p} + z) {op} {x}", f"{p} {op} {x} ? a : q", f"!({p} {op} {x})", f"({p} {op} {x}) && {bit()}", f"~{p} {op} {x}", f"-{p} {op} {x}", f"({p} & {r.choice(['a', '3', 'P'])}) {op} {x}", f"{p} ^ {x}"][k]
    N = 10; out = []
    for k in range(N):
        t = r.randrange(7); e = ex()
        out.append([f"assign y{k} = {e};", f"always_comb y{k} = {e};", f"always_ff @(posedge clk) y{k} <= {e};", f"always_ff @(posedge clk) if ({e}) y{k} <= a; else y{k} <= q;", f"always_latch if (c) y{k} = {e};", f"function automatic [7:0] f{k}(input logic c, input [7:0] a, q, input [2:0] i, input [{W-1}:0] C1); return {e}; endfunction assign y{k} = f{k}(c, a, q, i, C);", f"always_comb if ({e}) y{k} = i; else y{k} = a;"][t])
    st = r.choice([f"logic [{W-1}:0] st = {W}'d{r.randrange(1 << min(W, 9))};", f"wire [{W-1}:0] st = C;", f"logic [{W-1}:0] st; initial st = '1;", f"wire [{W-1}:0] st = {W}'d5;"])
    body = f" localparam int S = {r.choice([W, W - 1, W + 2])}; {st} wire [2:0] z = 0; logic [2:0] zb = 0; wire [{W-1}:0] C1 = C; logic [7:0] q; always_ff @(posedge clk) q <= a ^ q; localparam logic [{W-1}:0] arr [2] = '{{C, ~C}};\n " + "" + "\n ".join(out) + f"\n"
    ports = f"input clk, c, input [7:0] a, input [2:0] i, input [{W-1}:0] P, " + ", ".join(f"output logic [7:0] y{k}" for k in range(N)); C = lambda: f"{W}'h{r.choice([0, (1 << W) - 1, r.getrandbits(W)]):x}"
    n = r.choice([1, 2]); s = f"module s{name} #(parameter logic [{W-1}:0] C = {C()})({ports});\n{body}endmodule\n"
    return "//C clk=2\n" + s + f"module {name}(input clk, c, input [7:0] a, input [2:0] i, " + ", ".join(f"output [7:0] o{j}_{k}" for j in range(n) for k in range(N)) + ");\n" + "\n".join(f" s{name} #({C()}) u{j}(clk, c, a, i, {r.choice([C(), C(), chr(39)+'0'])}, {', '.join(f'o{j}_{k}' for k in range(N))});" for j in range(n)) + "\nendmodule\n"
