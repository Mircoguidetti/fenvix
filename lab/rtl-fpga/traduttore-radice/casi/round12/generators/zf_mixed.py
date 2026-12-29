"""one variable written in part by a clocked process and in part by a combinational one: lines of registers, valid bits, grids of cells without a module for each cell, fields of a structure, every other element; with resets, enables,
latches, two clocks, places that move and pieces that overlap (there it has to stop)."""


def make(name, r):
    W = r.choice([1, 2, 4, 8]); N = r.choice([2, 3, 4, 5, 8]); L = []; outs = []; two = r.random() < .2; clk = lambda: r.choice(["clk", "clk2"]) if two else "clk"; w = f"[{W-1}:0]"; op = lambda a, b: r.choice([f"{a} {r.choice('+^&|-')} {b}", f"(en ? {a} : {b})", a, f"({a} > {b} ? {a} : {b})"])

    def clocked(k, assigns, resets):
        """an always_ff with these assignments, with a reset or without"""
        e = r.choice(["posedge", "posedge", "negedge"]); c = r.random(); body = " ".join(assigns); guard = r.choice(["", "", "if (en) ", "if (s[0]) "])
        if c < .35: return f"always_ff @({e} {clk()}) {guard}begin {body} end"
        if c < .6: return f"always_ff @({e} {clk()}) if (!rst_n) begin {' '.join(resets)} end else {guard}begin {body} end"
        return f"always_ff @({e} {clk()} or negedge rst_n) if (!rst_n) begin {' '.join(resets)} end else {guard}begin {body} end"

    def line():
        k = f"h{len(L)}"; pack = r.random() < .4; L.append(f"logic {f'[{N}:0]' if pack else ''}{w} {k}{'' if pack else f' [0:{N}]'};"); L.append(r.choice([f"assign {k}[0] = {op('x', 'z')};", f"always_comb {k}[0] = {op('x', 'z')};", f"always_comb begin {k}[0] = x; if (s[1]) {k}[0] = z; end"]))
        if r.random() < .5: L.append(clocked(k, [f"for (int i=0;i<{N};i++) {r.choice(['', f'if (v[i%4]) '])}{k}[i+1] <= {op(f'{k}[i]', 'z')};"], [f"for (int i=1;i<={N};i++) {k}[i] <= {r.choice(['0', '1', 'i'])};"]))
        else: L.append(f"for (genvar i=0;i<{N};i++) " + clocked(k, [f"{k}[i+1] <= {op(f'{k}[i]', r.choice(['z', f'{k}[i+1]']))};"], [f"{k}[i+1] <= '0;"]))
        outs.append(r.choice([f"{k}[{N}]", f"{k}[s%{N+1}]", f"{k}[{N}] ^ {k}[{r.randrange(N+1)}]"]))

    def other():
        k = f"o{len(L)}"; M = 2 * r.choice([2, 3, 4]); f = r.choice(["i", "8'(i)", "1"]); L.append(f"logic {w} {k} [0:{M-1}]; for (genvar i=0;i<{M//2};i++) begin if (i == 0) assign {k}[0] = x; else assign {k}[2*i] = {op(f'{k}[2*i-1]', 'z')}; {clocked(k, [f'{k}[2*i+1] <= {k}[2*i] + {f};'], [f'{k}[2*i+1] <= 0;'])} end"); outs.append(r.choice([f"{k}[{M-1}]", f"{k}[s%{M}]"]))

    def fields():
        k = f"t{len(L)}"; L.append(f"struct packed {{logic valid; logic {w} data; logic [3:0] id; logic par;}} {k}; assign {k}.par = {r.choice(['^x', f'^{k}.data', f'{k}.valid & en'])};"); L.append(clocked(k, [f"{k}.valid <= {r.choice(['en', f'{k}.par', 'v[0]'])};", f"{k}.data <= {op('x', f'{k}.data')};"], [f"{k}.valid <= 0;", f"{k}.data <= '0;"]))
        L.append(r.choice([f"assign {k}.id = v ^ {k}.valid;", clocked(k, [f"{k}.id <= {k}.id + {k}.par;"], [f"{k}.id <= 4'd{r.randrange(16)};"]), f"always_latch if (en) {k}.id = v;"])); outs.append(r.choice([f"{k}.data ^ {k}.par", f"{W}'({k})", f"{W}'({k}.id) + {k}.valid"]))

    def grid():
        A, B = r.choice([2, 3]), r.choice([2, 3, 4]); k = f"g{len(L)}"; L.append(f"logic {w} {k} [0:{A-1}][0:{B}], {k}d [0:{A}][0:{B-1}]; for (genvar i=0;i<{A};i++) assign {k}[i][0] = i[0] ? x : z; for (genvar j=0;j<{B};j++) assign {k}d[0][j] = v[j] ? x : z;")
        L.append(f"for (genvar i=0;i<{A};i++) for (genvar j=0;j<{B};j++) " + clocked(k, [f"{k}[i][j+1] <= {op(f'{k}[i][j]', f'{k}d[i][j]')};", f"{k}d[i+1][j] <= {op(f'{k}d[i][j]', f'{k}[i][j]')};"], [f"{k}[i][j+1] <= 0; {k}d[i+1][j] <= '1;"])); outs.append(f"{k}[s%{A}][{B}] ^ {k}d[{A}][s%{B}]")

    def bits():
        M = r.choice([5, 9, 12]); k = f"b{len(L)}"; c = r.randrange(1, M - 1); L.append(f"logic [{M-1}:0] {k}; assign {k}[{c-1}:0] = {c}'({{x, v, z}});"); at = r.choice([f"[{M-1}:{c}]", f"[{c} +: {M-c}]", f"[{M-1} -: {M-c-1}]" if M - c > 1 else f"[{M-1}]"]); L.append(clocked(k, [f"{k}{at} <= {r.choice([f'{k}{at} + 1', f'{k}[{c-1}:0]', f'{k} >> 1'])};"], [f"{k}{at} <= '0;"])); outs.append(r.choice([f"{W}'({k})", f"{W}'({k} >> s)", f"{W}'({k}[s])"]))

    def moves():
        k = f"m{len(L)}"; L.append(f"logic {w} {k} [0:7]; assign {k}[{r.choice([0, 7])}] = x;"); L.append(clocked(k, [f"{k}[{r.choice(['s', '{1\'b0, s[1:0]}', '{1\'b1, s[1:0]}'])}] <= z;"], [f"{k}[3] <= 0;"])); outs.append(f"{k}[s]")
    for f in r.choices([line, other, fields, grid, bits, moves], [4, 2, 2, 2, 3, 1], k=r.choice([1, 2, 2, 3])): f()
    clocks = "clk=2@0,clk2=6@1" if two else "clk=2"
    return f"//C {clocks}\n" + "\n".join([f"module {name}(input logic clk,{' clk2,' if two else ''} rst_n, en, input logic {w} x, z, input logic [3:0] v, input logic [2:0] s, {', '.join(f'output logic {w} y{i}' for i in range(len(outs)))});", *L, *(f"assign y{i} = {o};" for i, o in enumerate(outs)), "endmodule"]) + "\n"
