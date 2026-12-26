"""a port with a default, connected to every kind of thing, read by what gives something its first value"""
def make(name, r):
    W = r.choice([1, 4, 8, 70]); D = r.choice([0, 1, 9, 9, 5]); cap = lambda x: x % (1 << min(W, 20))
    src = r.choice(["lit", "wire", "param", "input", "inexpr", "reg", "reg0", "child", "comb", "chain", "none", "gate", "initvar", "xorself", "part"])
    use = lambda: r.choice(["{T} r = a;", "{T} r = a + 1;", "{T} r = f(a);", "{T} r = K ? a : 0;", "{T} r; initial r = a;", "{T} r; initial begin r = 3; if (a == D) r = 1; end", "{T} r = 2;", "{T} r = {W}'(a >> 1) ^ {W}'d3;", "{T} t0 = a; {T} r = t0 + 1;"])
    attr = r.choice(["", "", "", "/*verilator no_inline_module*/", "/*verilator public_module*/"])
    T = f"logic [{W-1}:0]"; u = use().replace("{T}", T).replace("{W}", str(W)).replace("D)", f"{cap(D)})")
    nxt = r.choice(["r <= r + 1;", "r <= r ^ a;", "if (e) r <= r + a;", "r <= {r, r[0]};"]); extra = r.choice(["", "", f"always @(posedge a[0]) k <= ~k;", "always @(a) k = e;", "always_latch if (a[0]) k = e;"])
    m = f"module m{name}(input clk, e, input [{W-1}:0] a = {cap(D)}, output logic [{W-1}:0] q); {attr}\n localparam K = {r.randrange(2)}; logic k;\n function automatic {T} f(input {T} x); return x ^ 3; endfunction\n {u}\n always_ff @(posedge clk) begin {nxt} end {extra}\n assign q = r ^ k;\nendmodule\n"
    c = f"module c{name}(input clk, e, output logic [{W-1}:0] o = {cap(6)}); {r.choice(['', 'always_ff @(posedge clk) if (e) o <= o + 1;'])} endmodule\nmodule h{name}(input clk, e, input [{W-1}:0] a = {cap(4)}, output [{W-1}:0] q); m{name} u(.clk, .e, .a(a), .q); endmodule\n"
    v = cap(2 if r.random() < .7 else D); L = f"{W}'d{v}"; pre, con, inst = "", "", f"m{name}"
    if src == "lit": con = f".a({L})"
    elif src == "wire": pre, con = f"wire [{W-1}:0] w = {L};", ".a(w)"
    elif src == "param": con = ".a(P)"
    elif src == "input": con = ".a(i)"
    elif src == "inexpr": con = ".a(i + 1)"
    elif src == "reg": pre, con = f"{T} w = {L}; always_ff @(posedge clk) w <= w + i;", ".a(w)"
    elif src == "reg0": pre, con = f"{T} w; always_ff @(posedge clk) w <= i;", ".a(w)"
    elif src == "child": pre, con = f"wire [{W-1}:0] w; c{name} cc(clk, e, w);", ".a(w)"
    elif src == "comb": pre, con = f"{T} w; always_comb w = e ? {L} : {L};", ".a(w)"
    elif src == "chain": inst = f"h{name}"; con = r.choice([f".a({L})", "", ".a(i)"])
    elif src == "gate": pre, con = f"wire [{W-1}:0] w; buf b [{W-1}:0] (w, {L});", ".a(w)"
    elif src == "initvar": pre, con = f"{T} w; initial w = {L};", ".a(w)"
    elif src == "xorself": con = f".a(i ^ i ^ {L})"
    elif src == "part": pre, con = f"{T} w; assign w[0] = 0; always_ff @(posedge clk) w2 <= i; logic [{W-1}:0] w2;", ".a(w)"
    n = r.choice([1, 2]); ins = "\n ".join(f"{inst} u{k}(.clk, .e, .q(q{k}){', ' + con if con and (k == 0 or r.random() < .5) else ''});" for k in range(n))
    return f"{m}{c}module {name}(input clk, e, input [{W-1}:0] i, output [{W-1}:0] q0, q1);\n localparam logic [{W-1}:0] P = {L};\n {pre}\n {ins}\n {'assign q1 = 0;' if n == 1 else ''}\nendmodule\n"
