"""random small circuits about the very first instant: initial with = and <=, declarations, latches, signals made inside that start processes, functions"""
import random
def gen(seed, name):
    r = random.Random(seed); C = r.choice; R = r.randint; p = []; regs = [f"r{k}" for k in range(R(2, 4))]
    p.append(f"module {name}(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);")
    for x in regs: p.append(f" logic [3:0] {x}{C(['', f' = {R(0,15)}'])};")
    val = lambda: C([str(R(0, 15)), str(R(0, 15)), C(regs), f"{C(regs)} + {R(1,3)}", f"~{C(regs)}", "a"] if r.random() < .3 else [str(R(0, 15))])
    lit = lambda: C([str(R(0, 15)), str(R(0,15)), f"f({R(0,15)})", f"{C(regs)} {C('+^')} {R(1,3)}"])
    p.append(" function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction")
    for _ in range(R(1, 3)):
        s = []
        for _ in range(R(1, 3)): x = C(regs); s.append(C([f"{x} = {lit()};", f"{x} = {lit()};", f"{x} <= {lit()};", f"if ({C(regs)}[{R(0,3)}]) {x} = {lit()};", f"for (int i = 0; i < 4; i++) {x}[i] = i[{R(0,1)}];"]))
        p.append(" initial begin " + " ".join(s) + " end")
    p.append(f" wire [3:0] w = {C(regs)} {C('+^&|')} {C([*regs, 'a', '4' + chr(39) + 'd3'])}; wire c0 = {C([f'w[{R(0,3)}]', f'{C(regs)}[0]', f'w == {R(0,15)}', f'|{C(regs)}', f'{C(regs)} < {C(regs)}'])}; wire c1 = {C(['~c0', f'{C(regs)}[{R(0,3)}]', f'c0 ^ {C(regs)}[1]'])};")
    for x in regs[:R(1, len(regs))]: p.append(f" always @({C(['posedge clk', 'posedge clk', 'negedge clk'])}) {x} <= {C([f'{x} + 1', 'a', f'{C(regs)} ^ b', f'b[0] ? {x} : a'])};")
    e = lambda: C([*regs, "a", "w", f"{C(regs)} + b"])
    p.append(C([f" always_latch if ({C(['c0', 'c1', 'a[0] & c0', 'b[1] | c1'])}) y0 = {e()};", f" always_ff @({C(['posedge', 'negedge'])} c0) y0 <= {e()};", f" always_ff @(posedge clk or {C(['posedge', 'negedge'])} c1) if ({C(['', '!'])}c1) y0 <= {R(0,15)}; else y0 <= {e()};"]))
    p.append(C([f" always @({C(['c0', 'w', 'c0 or c1', 'posedge c1'])}) y1 = {C(['y1 + 1', e(), 'w ^ y1'])};", f" always_comb begin y1 = {e()}; if (c1) y1 = y1 + {R(1,3)}; end", f" always_latch if (c1) y1 = y1 ^ y1 ^ {e()};"]))
    p.append(f" assign y2 = y0 ^ y1 ^ w; always_ff @({C(['posedge clk', 'posedge c0', 'posedge c1', 'negedge c0', 'edge c1'])}) y3 <= y3 + {e()};"); p.append("endmodule")
    return "\n".join(p) + "\n", name, "clk=2"
