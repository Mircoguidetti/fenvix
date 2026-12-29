"""copies of modules with parameters, arrays of instances, ports tied to pieces of vectors, arrays and records, tasks with outputs, functions"""
def make(name, r):
    W = r.choice([4, 5, 8]); K = r.choice([2, 3, 4]); two = r.random() < .3
    sub = r.choice([
        f"always @(posedge c or negedge r_n) if (!r_n) o <= P; else if (en) o <= {r.choice(['a + P', 'o ^ a', 'f1(a, o)', 'a * P[1:0]'])};",
        f"reg [W-1:0] z; always @(posedge c) begin z = a ^ P; if (en) z = f1(z, o); o <= z; end",
        "always_comb o = en ? f1(a,P) : a ^ P;",
        f"always_comb begin o = a; case (a[1:0]) P[1:0]: o = ~a; 2'd1: o = f1(a, 3); default: if (en) o = P; endcase end",
        f"reg [W-1:0] h [0:1]; always @(posedge c) begin h[0] <= a; h[1] <= h[0]; end always_comb o = en ? h[P[0]] : f1(h[1], a);",
        f"always @(posedge c) begin tk(a, o, en); end"])
    t = [f"//C clk=2{',ck2=6@1' if two else ''}", f"module {name}_s #(parameter W = {W}, parameter [W-1:0] P = {r.randrange(1 << W)}, parameter Q = {r.randrange(3)}) (input c, r_n, en, input [W-1:0] a, output reg [W-1:0] o);",
         f"  function automatic [W-1:0] f1(input [W-1:0] x, y); reg [W-1:0] u; begin u = x; for (int k = 0; k < Q + 1; k++) u = {{u[W-2:0], ^(u & y)}}; f1 = {r.choice(['u', 'u + y', 'u - x'])}; end endfunction",
         f"  task automatic tk(input [W-1:0] x, inout [W-1:0] y, input g); reg [W-1:0] u; begin u = y + x; if (g) y = u ^ P; else y = {{u[0], u[W-1:1]}}; end endtask",
         f"  {sub.replace('tk(a, o, en)', 'tk(a, o, en)')}", "endmodule"]
    c = lambda: r.choice(["clk", "ck2"]) if two else "clk"
    con = r.choice(["packed", "array", "vector"]); decl, at = {"packed": (f"wire [{K}:0][{W-1}:0] w;", lambda k: f"w[{k}]"), "array": (f"wire [{W-1}:0] w [0:{K}];", lambda k: f"w[{k}]"), "vector": (f"wire [{(K+1)*W-1}:0] w;", lambda k: f"w[{k}*{W} +: {W}]")}[con]
    t += [f"module {name}(input clk, {'input ck2, ' if two else ''}input rst_n, input [{W-1}:0] a, b, input [{K-1}:0] en, output [{W-1}:0] y, output reg [{W-1}:0] q, output [{K-1}:0] z);", f"  {decl}", f"  assign {at(0)} = {r.choice(['a', 'a ^ b', 'q', 'a + q'])};"]
    form = r.random(); pr = lambda k: r.choice(["", f"#(.P({k} + {r.randrange(4)}))", f"#({W}, {r.randrange(1 << W)}, {r.randrange(3)})", f"#(.Q({r.randrange(3)}))"])
    if form < .5:
        p = r.choice(["", "#(.P(g + 1))", "#(.P(g * 3), .Q(g % 3))", "#(.Q(g))"]); t.append(f"  genvar g; generate for (g = 0; g < {K}; g = g + 1) begin : u {name}_s {p} s ({c()}, rst_n, en[g], {at('g')}{r.choice(['', ' ^ b'])}, {at('g+1')}); end endgenerate")
    else: t += [f"  {name}_s {pr(k)} s{k} (.c({c()}), .r_n({r.choice(['rst_n', 'rst_n', '1`b1'.replace('`', chr(39))])}), .en({r.choice([f'en[{k}]', f'en[{k}] & ^b', '1`b1'.replace('`', chr(39)), f'q[0]'])}), .a({r.choice([at(k), at(k) + ' + b', at(0)])}), .o({at(k+1)}));" for k in range(K)]
    t += [f"  assign y = {at(K)} ^ {at(1)}; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 1; else q <= {r.choice(['y', 'q + b', at(1) + ' - q'])};"]
    t.append("  " + r.choice([f"assign z = {{{K}{{^y}}}};", f"generate for (genvar h = 0; h < {K}; h++) assign z[h] = ^u[h].s.o; endgenerate" if form < .5 else "assign z = s0.o;", f"always_comb for (int k = 0; k < {K}; k++) z[k] = ^w[{'k*%d +: %d' % (W, W) if con == 'vector' else 'k'}];".replace("always_comb", f"reg [{K-1}:0] zz; assign z = zz; always_comb").replace(" z[k]", " zz[k]")]) + " endmodule\n")
    return "\n".join(t)
