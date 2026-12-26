"""whole rows of an array, always the same one, read and written in every place"""
def make(name, r):
    E = r.choice(["logic [7:0]", "logic [2:0]", "logic signed [11:0]", f"st{name}", "logic [39:0]", "logic [69:0]", "logic [1:0][3:0]", "logic"]); A = r.choice([2, 2, 3, 4]); D = r.choice([257, 4, 8, 16, 5, 8, 6, 260]); da = r.choice([f"[{A}]", f"[{A-1}:0]", f"[0:{A-1}]", f"[{A}:1]", f"[2:{A+1}]"]); dd = r.choice([f"[{D}]", f"[{D-1}:0]", f"[1:{D}]"]); lo = 1 if ":1]" in da else 2 if da.startswith("[2:") else 0; three = r.random() < .3
    dims = f"[2]{da}{dd}" if three else f"{da}{dd}"; w = {"logic [7:0]": 8, "logic [2:0]": 3, "logic signed [11:0]": 12, "logic [39:0]": 40, "logic [69:0]": 70, "logic [1:0][3:0]": 8, "logic": 1}.get(E, 9); dlo = 1 if dd.startswith("[1:") else 0
    def row(m=None):
        k = lo + r.randrange(A); ks = r.choice([str(k), str(k), f"K{k}", f"(K{k} + 0)"]); return f"{m or r.choice(['m', 'm', 'n'])}{'[' + r.choice('01') + ']' if three else ''}[{ks}]"
    two = r.random() < .4; idx = f"[(i % {D}) + {dlo}]" if r.random() < .5 or D < 16 else f"[i[{(D).bit_length()-2}:0] + {dlo}]"; el = lambda m=None: f"{row(m)}{idx}"
    cond = lambda: r.choice(["c", "s[0]", "s == 2", "!c && s[1]", "i < 5", "d[0]"])
    def st(m, a, deep=1):
        k = r.randrange(9)
        if k < 4: return f"{row(m)} {a} {row()};"
        if k == 4: return f"{el(m)} {a} d[{w-1}:0];"
        if k == 5 and deep: return f"if ({cond()}) begin {st(m, a, 0)} {st(m, a, 0)} end else {st(m, a, 0)}"
        if k == 6 and deep: return f"case (s) 0: {st(m, a, 0)} 1: {st(m, a, 0)} default: {st(m, a, 0)} endcase"
        if k == 7: return f"for (int k = 0; k < 3; k++) {row(m)}[k + 1] {a} {row()}[k + {dlo}];"
        return f"{row(m)} {a} '{{default: d[{w-1}:0]}};" if a == "<=" or True else ""
    ps = " ".join(f"localparam int K{lo+k} = {lo+k};" for k in range(A)); ck = lambda: "clk2" if two and r.random() < .5 else "clk"
    a1 = r.choice(["<=", "<=", "="]); blk = lambda m, ck_, a: f"always {'@(posedge ' + ck_ + (' or posedge rst' if False else '') + ')'} begin {' '.join(st(m, a) for _ in range(r.choice([1, 2, 3])))} end"
    s = f"logic {E[6:] if False else ''}" if False else ""
    body = f"{ps}\n{E} m {dims}; {E} n {dims}; {E} o {dd};\n"
    body += f"initial begin for (int k = {dlo}; k < {D + dlo}; k++) begin {''.join((f'm[{z}][{lo+k}][k] = k * {k+1}; n[{z}][{lo+k}][k] = k ^ {k};' for z in '01' for k in range(A)) if three else (f'm[{lo+k}][k] = k * {k+1}; n[{lo+k}][k] = k ^ {k};' for k in range(A)))} end end\n" if r.random() < .5 else ""
    body += blk("m", "clk", a1) + "\n" + blk("n", ck(), "<=" if a1 == "=" else r.choice(["<=", "="])) + "\n"
    body += r.choice([f"always_comb o = {row()};", f"assign o = {row()};", f"always_comb begin o = {row()}; if (c) o = {row()}; end", f"always_ff @(posedge clk) o <= {row()};", f"always_latch if (clk) o = {row()};", f"assign o = c ? {row()} : {row()};", f"always_comb o = s[0] ? {row()} : s[1] ? {row()} : {row()};"]) + "\n"
    body += f"assign y = {el('m')}; assign z = {el('n')}; assign u = o{idx}; assign v = {row()} == {row()};\n"
    pt = f"input clk, clk2, input c, input [1:0] s, input [9:0] i, input [69:0] d, output logic [69:0] y, z, u, output v"
    pre = f"typedef struct packed {{logic [4:0] a; logic [3:0] b;}} st{name};\n"
    cl = "clk=2,clk2=4@1" if two else "clk=2"
    if r.random() < .3: body = f"generate if (1) begin : G\n{body} end endgenerate\n"
    if not two: pt = pt.replace("clk, clk2", "clk"); 
    return f"//C {cl}\n{pre}module {name}({pt});\n{body}endmodule\n"
