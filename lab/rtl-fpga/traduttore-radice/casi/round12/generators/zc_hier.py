"""inputs with a default, through one or two modules, read in every kind of process"""
def make(name, r):
    W = r.choice([1, 4, 8, 33, 70]); H = r.choice([2, 3]); s = ""
    v = lambda: r.choice([f"{W}'d{r.randrange(1 << min(W, 9))}", "'1", "'0", "D", "~D", f"D + {W}'d1"])
    ps = "input clk, input [3:0] a"
    def body(ins):
        e = lambda: r.choice(ins + [f"{r.choice(ins)} ^ {r.choice(ins)}", f"(a[0] ? {r.choice(ins)} : {r.choice(ins)})", f"{r.choice(ins)} + a", f"{{{r.choice(ins)}, a}}"]); b = lambda: r.choice([f"{r.choice(ins)}[0]", f"(|{r.choice(ins)})", f"({r.choice(ins)} == {r.choice(ins)})", "a[1]"])
        L = []
        for k in range(3):
            t = r.randrange(9)
            L.append([f"assign y{k} = {e()};", f"always_ff @(posedge clk) if ({b()}) y{k} <= {e()};", f"always_latch if ({b()}) y{k} = {e()};", f"initial y{k} = {e()};", f"initial y{k} = {W}'d3; always @(posedge clk) y{k} <= y{k} + {e()};", f"always @({r.choice(ins)}) y{k} = {e()};", f"always @(posedge clk or posedge {r.choice(ins)}[0]) if ({r.choice(ins)}[0]) y{k} <= 0; else y{k} <= a;", f"always_comb begin y{k} = {e()}; if ({b()}) y{k} = a; end", f"always @(posedge {b()[1:-1] if False else r.choice(ins) + '[0]'}) y{k} <= {e()};"][t])
            if t == 6:
                n = r.choice(ins); L[-1] = f"always @(posedge clk or posedge {n}[0]) if ({n}[0]) y{k} <= 0; else y{k} <= a;"
        return "\n ".join(L)
    outs = ", ".join(f"output logic [{W-1}:0] y{k}" for k in range(3)); N = r.choice([1, 2, 3]); ins = [f"p{k}" for k in range(N)]
    s += f"module l{name} #(parameter logic [{W-1}:0] D = 3)({ps}, " + ", ".join(f"input {r.choice(['logic', 'wire'])} [{W-1}:0] {n} = {v()}" for n in ins) + f", {outs});\n {body(ins)}\nendmodule\n"
    s += f"module m{name} #(parameter logic [{W-1}:0] D = 5)({ps}, input logic [{W-1}:0] x = {v()}, {outs});\n logic [{W-1}:0] w; assign w = x; l{name} #({r.choice(['D', '1', '~D'])}) u(.clk, .a, " + "".join(f".{n}({r.choice(['x', 'w', 'x', '~x'])}), " for n in ins if r.random() < .55) + "." + ", .".join(f"y{k}" for k in range(3)) + ");\nendmodule\n"
    C = r.choice([1, 2, 3]); t = f"module {name}(input clk, input [3:0] a, input [{W-1}:0] d, " + ", ".join(f"output [{W-1}:0] o{c}_{k}" for c in range(C) for k in range(3)) + ");\n"
    for c in range(C):
        which = r.choice("mml"); con = r.choice(["", "", ".x(d), ", f".x({W}'d{r.randrange(1 << min(W, 5))}), "]) if which == "m" else "".join(f".{n}({r.choice(['d', chr(39) + '1', chr(39) + '0'])}), " for n in ins if r.random() < .5)
        t += f" {which}{name} #({r.choice(['1', '2', chr(39) + '1'])}) u{c}(.clk, .a, {con}" + ", ".join(f".y{k}(o{c}_{k})" for k in range(3)) + ");\n"
    return "//C clk=2\n" + s + t + "endmodule\n"
