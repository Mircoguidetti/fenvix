"""functions, tasks and blocks whose variables are written one piece at a time, in every place where they can be"""
def fn(r, n, W, kind):
    auto = "automatic " if r.random() < .25 else ""
    x = "x"; f = n if kind != "task" else "o"; loc = r.random() < .35; res = f
    if loc: res = "z"
    out = []
    m = r.randrange(9); h = r.randrange(1, W) if W > 1 else 1
    if m == 0: out = [f"for (k = 0; k < {W}; k = k + 1) {res}[k] = ^(x >> k);"]
    elif m == 1: out = [f"for (k = 0; k < {W}; k = k + 1) {res}[k] = x[{W-1} - k];"]
    elif m == 2: out = [f"{res}[{W-1}:{h}] = x[{W-1}:{h}] + p;", f"{res}[{h-1}:0] = x[{h-1}:0] ^ p;"]
    elif m == 3: out = [f"{res}[{W-1}] = x[{W-1}];", f"for (k = {W-2}; k >= 0; k = k - 1) {res}[k] = {res}[k+1] ^ x[k];"] if W > 1 else [f"{res}[0] = x[0];"]
    elif m == 4: out = [f"if (p[0]) begin {res}[{h-1}:0] = x[{W-1}:{W-h}]; {res}[{W-1}:{h}] = x[{W-h-1}:0]; end else {res} = x;"]
    elif m == 5: out = [f"case (p[1:0]) 0: {res} = x; 1: begin {res}[0] = p[2]; {res}[{W-1}:1] = x; end default: for (k = 0; k < {W}; k = k + 1) {res}[k] = x[k] & p[k%4]; endcase"] if W > 1 else [f"{res} = x;"]
    elif m == 6: out = [f"{res}[{W-1}:{h}] = 0;", f"{res}[{h-1}:0] = x;"]
    elif m == 7: out = [f"for (k = 0; k < {W}; k = k + 1) begin {res}[k] = x[k] ^ c; c = c & x[k]; end"]
    else: out = [f"for (k = 0; k < {W}; k = k + 1) if (k < p) {res}[k] = x[k]; else {res}[k] = p[k%4];"]
    if r.random() < .3: r.shuffle(out) if m in (2, 6) else None
    if loc: out.append(r.choice([f"{f} = z;", f"{f} = ~z;", f"{f} = z + p;", f"{f} = z >> 1;", f"{f} = z == x ? p : z;"]))
    sg = r.choice(["", "", "signed "])
    decl = f"integer k; reg c;" + (f" reg {sg}[{W-1}:0] z;" if loc else "")
    if kind == "task": return f"task {auto}{n}(input [{W-1}:0] x, input [3:0] p, output {sg}[{W-1}:0] o); {decl} begin c = p[3]; " + " ".join(out) + " end endtask\n"
    return f"function {auto}{sg}[{W-1}:0] {n}(input [{W-1}:0] x, input [3:0] p); {decl} begin c = p[3]; " + " ".join(out) + " end endfunction\n"
def make(name, r):
    W = r.choice([2, 3, 5, 7, 9, 12, 15, 17, 24, 31, 33, 40, 48, 63, 65, 70, 90, 8, 16, 32]); place = r.choice(["module", "module", "module", "package", "iface", "class", "gen", "unit"]); O = r.choice([W, W + 1, W + 7, 32, 64, 80, 8]); kind = "task" if r.random() < .25 and place != "class" else "function"
    pre = ""; inside = ""; ref = "f"; ws = "W"; t = fn(r, "f", W, kind); t2 = fn(r, "g", W, "function")
    if place == "package": pre = f"package p{name};\n{t}{t2}endpackage\n"; ref = f"p{name}::"
    elif place == "class": pre = f"class k{name};\n{t.replace('function ', 'static function ').replace('integer k', 'integer k')}{t2.replace('function ', 'static function ')}endclass\n"; ref = f"k{name}::"
    elif place == "unit": pre = t + t2; ref = ""
    elif place == "iface": pre = f"interface i{name}(input clk);\n{t}{t2}endinterface\n"; inside = f"i{name} bb(clk);\n"; ref = "bb."
    else: inside = t + t2; ref = ""
    def call(a=None): a = a or r.choice(["a", "b", "a ^ b", "q"]); return f"{ref}{'f' if kind == 'function' and r.random() < .6 else 'g'}({a}, {r.choice(['p', 'p', 'a[3:0]' if W > 3 else 'p', '3'])})"
    def ex(d=0):
        c = call(); k = r.randrange(16)
        return [c, f"{c} + b", f"({c} == b)", f"({c} < {call()})", f"~{c}", f"{{{c}, p}}", f"({c} >> p)", f"(^{c})", f"({c} ? a : b)", f"$signed({c}) >>> 1", f"({c} - a)", f"({c} * b)", f"-{c}", f"(&{c})", f"{c} | {call()}", f"m[{c}]"][k]
    y = f"output logic [{O-1}:0] y, output logic [{O-1}:0] z, output logic [{O-1}:0] u"; body = f"logic [{W-1}:0] q, t; logic [7:0] m [4]; initial begin m[0] = 1; m[1] = 7; m[2] = 200; m[3] = 99; end\n"
    if kind == "task": body += f"always_comb {ref}f(a, p, t);\n"
    else: body += f"always_comb t = {ex()};\n"
    body += f"assign y = {ex()};\n" + r.choice([f"always_ff @(posedge clk) z <= {ex()};\n", f"always_ff @(posedge clk) if ({ex()}) z <= {ex()}; else z <= t;\n", f"always_latch if (p[0]) z = {ex()};\n", f"always @(posedge clk) begin q2 = {ex()}; z <= q2 ^ t; end logic [{O-1}:0] q2;\n", f"always_ff @(posedge clk) case ({ex()}) 0: z <= t; b: z <= {ex()}; default: z <= a; endcase\n"])
    body += f"always_ff @(posedge clk) q <= {ex()};\nalways_comb u = {ex()} ^ t;\n"
    if r.random() < .2: body += f"initial q = {call(str(r.randrange(99)))};\n".replace("p)", "3)") if W >= 7 else ""
    if place == "gen": inside, body = "", f"generate if (1) begin : G\n{t}{t2}{body} end endgenerate\n"
    n = r.choice([1, 1, 2])
    if n == 1: return f"//C clk=2\n{pre}module {name}(input clk, input [{W-1}:0] a, b, input [3:0] p, {y});\n{inside}{body}endmodule\n"
    s = f"{pre}module s{name} #(parameter K = 0)(input clk, input [{W-1}:0] a, b, input [3:0] p, {y});\n{inside}{body}endmodule\n"
    return f"//C clk=2\n{s}module {name}(input clk, input [{W-1}:0] a, b, input [3:0] p, {y}, output logic [{O-1}:0] y2, z2, u2);\n s{name} i(.*); s{name} #(1) j(clk, b, a, 4'd{r.randrange(16)}, y2, z2, u2);\nendmodule\n"
