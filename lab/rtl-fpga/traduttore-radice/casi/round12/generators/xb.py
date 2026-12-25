"""reader A, eighth pass: chains of wires, most of them used once (the pass `dfg` of Verilator puts one inside the other): concatenations, slices, shifts, extensions of differences, sums, products and negations of plain registers and of elements of small arrays"""


def make(name, r):
    c = r.choice; wires = []; o = []
    base = [("a", 8), ("b", 8), ("e", 32), ("p", 16), ("q", 32)]
    arrays = [("m[i]", 16), ("m[j]", 16), ("m[0]", 16), ("n[i]", 8), ("n[j]", 8), ("w[i]", 32)]

    def leaf(): return c(arrays) if r.random() < .6 else c(base)

    def pick():
        fresh = [x for x in wires if not x[2]]
        if fresh and r.random() < .75: x = c(fresh); x[2] = True; return x[0], x[1]
        return leaf()

    def expr():
        """(text, width)"""
        k = r.randrange(8); x, wx = pick(); y, wy = pick()
        if k == 0: w = c([32, 32, 32, 16, 40, 64]); return f"{w}'({x}) {c('+-*&|^')} {w}'({y})", w
        if k == 1: return f"{{{x}, {y}}}", wx + wy
        if k == 2 and wx > 4: hi = c([wx - 1, r.randrange(2, wx)]); lo = r.randrange(0, hi); return (f"{x}[{hi}:{lo}]" if x.isidentifier() or x.endswith("]") else x), hi - lo + 1
        if k == 3: return f"{x} >> {c([r.randrange(1, min(wx, 20)), 'i', 'a[3:0]'])}", wx
        if k == 4: w = c([32, 40, 64, 72]); return f"{w}'({x})", w
        if k == 5: return f"~{x}", wx
        if k == 6: z, wz = pick(); return f"{{{x}, {y}, {z}}}", wx + wy + wz
        return f"32'({x} {c(['<', '==', '!='])} {y}) - 32'({c(['a', 'n[j]'])} > 8'd9)", 32
    for k in range(r.randrange(8, 14)):
        x, w = expr()
        if w > 120: x, w = f"96'({x})", 96
        wires.append([f"t{k}", w, False]); o.append(f" wire [{w-1}:0] t{k}; assign t{k} = {x};")
    left = [x for x in wires if not x[2]] or wires[-1:]
    ports = ", ".join(f"output logic [{x[1]-1}:0] o{k}" for k, x in enumerate(left))
    o += [f" assign o{k} = {x[0]};" if r.random() < .6 else f" always_ff @(posedge clk) o{k} <= {x[0]};" for k, x in enumerate(left)]
    return f"//C clk=2\nmodule {name}(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, {ports});\n logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;\n always_ff @(posedge clk) begin m[i] <= {{a, b}}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {{a, b, a, b}}; end\n" + "\n".join(o) + "\nendmodule\n"
