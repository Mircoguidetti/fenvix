"""instances: ports of other widths, with signs, joined, arrays of instances, outputs into pieces, values by default, .*, names from other instances, clocks and resets that go through ports"""
import random
def make(n, r):
    M = r.randint(2, 3); subs = []; info = []
    for q in range(M):
        w = r.choice([3, 4, 6, 8]); w2 = r.choice([2, 4, 5, 9]); s1, s2, s3 = (r.choice(["", "", "signed "]) for _ in range(3)); D = r.choice(["", f" = {w2}'d{r.randrange(1 << w2)}"]); reg = r.random() < .65; edge = r.choice(["posedge ck", "negedge ck", "posedge ck or negedge rn"])
        f = r.choice([f"x + z", "x - z", f"x * z", "(x > z) ? x : z", "x ^ {z, 1'b1}", "$signed(x) >>> z[1:0]", "{x, z} >> 1", "z - ID"]); h = r.choice(["^x", "x == z", "x < z", "&z", "z[0]"])
        body = f"always_ff @({edge}) " + ("if (!rn) y <= INI; else " if "rn" in edge else "") + (f"if (e) " if r.random() < .5 else "") + f"y <= {f};" if reg else f"assign y = e ? {f} : {r.choice(['x', '~z', 'ID'])};"
        subs.append(f"module s{q}_{n} #(parameter int ID = {r.randrange(9)}, parameter logic [{w-1}:0] INI = {r.randrange(1 << w)})(input logic ck, rn, input logic {s1}[{w-1}:0] x, input logic {s2}[{w2-1}:0] z{D}, input logic e = 1'b1, output logic {s3}[{w-1}:0] y, output logic v, inout wire [1:0] b); logic [2:0] hid; {body} assign v = {h}; assign b[0] = {r.choice(['v', 'x[0]', 'e'])}; always_ff @(posedge ck) hid <= hid + {{b[1], v}}; endmodule")
        info.append((w, w2, bool(D)))
    sig = [("a", 8, 0), ("b", 8, 0), ("s", 6, 1), ("t", 10, 1)]; wires, body, outs = [], [], []; ex = lambda: (lambda x, y: r.choice([x[0], x[0], x[0], f"{x[0]} + {y[0]}", f"{x[0]} - 1", f"~{x[0]}", f"{{{x[0]}[1:0], {y[0]}}}", f"$signed({x[0]}[2:0])", f"(e ? {x[0]} : {y[0]})", f"-{x[0]}", f"{x[0]} >>> 1", "4'sb1010", f"{x[0]}[{r.randrange(2)}]"]))(r.choice(sig), r.choice(sig))
    ck = lambda: r.choice(["clk", "clk", "clk", "~clk", "ck2", "gck", "dv[0]"])
    for k in range(r.randint(3, 5)):
        q = r.randrange(M); w, w2, D = info[q]; u = f"u{k}"; y, v, b = f"y{k}", f"v{k}", f"b{k}"; par = r.choice(["", "", f" #(.ID({r.randrange(-3, 12)}))", f" #({r.randrange(9)}, {r.randrange(1 << w)})"])
        x = r.random()
        if x < .3:   # an array of instances
            N = r.choice([2, 3]); ws = r.choice([w * N, w * N, w]); src = " ^ ".join(f"{ws}'({r.choice(sig)[0]})" for _ in range(2)); wires.append(f"wire [{w*N-1}:0] {y}; wire [{N-1}:0] {v}; wire [{2*N-1}:0] {b}; wire [{ws-1}:0] i{k} = {src};")
            for j in range(N): body.append(f"assign {b}[{2*j+1}] = {r.choice(['e', 'f', f'{v}[{(j+1)%N}] & 0', 'a[2]'])};")
            body.append(f"s{q}_{n}{par} {u}{r.choice([f'[{N-1}:0]', f'[0:{N-1}]', f'[{N}]'])}(.ck({ck()}), .rn(rst_n), .x(i{k}), .z({w2}'({ex()})), .e({r.choice(['e', f'{{{N}{{f}}}}', '1'])}), .y({y}), .v({v}), .b({b}));"); outs.append((y, w * N)); sig.append((y, w * N, 0))
        else:
            wy = r.choice([w, w, w + 3, max(2, w - 1)]); sg = r.choice(["", "signed "]); wires.append(f"wire {sg}[{wy-1}:0] {y}; wire {v}; wire [1:0] {b};"); body.append(f"assign {b}[1] = {r.choice(['e', 'f', 'b[1]'])};")
            tgt = y
            if wy == w and r.random() < .4: tgt = f"{{{y}[{w-1}:1], {y}[0]}}"
            z = "" if D and r.random() < .5 else f", .z({ex()})"; e = "" if r.random() < .4 else f", .e({r.choice(['e', 'f', 'a[0]', '!rst_n'])})"
            hid = r.random() < .3
            body.append(f"s{q}_{n}{par} {u}(.ck({ck()}), .rn(rst_n), .x({ex()}){z}{e}, .y({tgt}), .v({v}), .b({b}));"); outs.append((y, wy)); outs.append((v, 1)); sig.append((y, wy, sg != "")); outs += [(f"{u}.hid", 3)] if hid else []
    used = " ".join(body); T = sum(w for _, w in outs)
    return f"//C clk=2{',ck2=' + r.choice(['6@1', '4', '2']) if 'ck2' in used else ''} rst_n\n" + "\n".join(subs) + f"""
module {n}(input logic clk{', ck2' if 'ck2' in used else ''}, rst_n, e, f, input logic [7:0] a, b, input logic signed [5:0] s, input logic signed [9:0] t, output logic [{T-1}:0] q, output logic [15:0] w);
  logic gl; always_latch if (!clk) gl = e; wire gck = clk & gl; logic [1:0] dv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv + 1;
  """ + "\n  ".join(wires + body) + f"""
  assign q = {{{', '.join(x for x, _ in outs)}}}; always_ff @(posedge clk) w <= {ex()};
endmodule
"""
if __name__ == "__main__":
    import sys; print(make(f"case_{sys.argv[1]}", random.Random(f"gh{sys.argv[1]}")))
