"""an unpacked array, or a memory, whose index says the column of a table: sums and products with constants, joins, wraps, choices; written and read in the same process, in rows, columns and at places that move."""


def make(name, r):
    C = r.choice([2, 3, 4, 4, 5, 6, 8]); R = r.choice([2, 3, 4, 5]); N = R * C + r.choice([0, 0, 0, 1, 2]); W = r.choice([1, 4, 8, 8, 9]); ib = max(1, (N - 1).bit_length())
    L = [f"module {name}(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [2:0] ca, input logic [{W-1}:0] d, e, input logic s, z, output logic [{W-1}:0] o0, o1, o2, output logic [{N*W-1}:0] all);", f"localparam int C={C}, N={N};"]

    def base(j):
        k = r.choice([str(r.randrange(C)), j, str(r.randrange(C))]); x = r.choice(["ra", "rb", "ra", "ca"])
        if r.random() < .08: return r.choice([f"{r.randrange(N)}", f"N-1-{j}", j])
        return r.choice([f"{x}*C+{k}", f"{x}*{C}+{k}", f"{{{x}, 1'b{r.randrange(2)}}}", f"{{{x}, 2'd{r.randrange(4)}}}", f"({x}<<{r.randrange(1, 3)})+{k}", f"{x}*{r.choice([2, 3, 4, 6])}", f"{{{x},1'b0}}+{k}", f"(s ? {x}*C : {r.randrange(N)})", f"{ib}'({x}*C+{k})", f"{x}*C+C-1-{k}",
                         f"({x}*C+{k})%N", f"N-1-{x}*2", f"({x} == 1 ? {k} : {x}*C)", f"{x}*C*2+{k}", f"(ra*2+rb)*{r.choice([2, 3])}+{r.randrange(2)}", f"({x}+1)*C-{r.randrange(1, C+1)}", f"{x}&~1", f"{x}|{r.choice([1, 2, 4])}", f"{ib}'({x}*{r.choice([3, 5, 7, 12])}+{r.randrange(9)})"])

    def at(j):
        x = base(j); return x if r.random() < .75 else f"({x} < N ? {x} : 0)"
    n = [0]

    def value(m, j): return r.choice(["d", "e", f"m{r.choice(m)}[{at(j)}]", f"m{r.choice(m)}[{at(j)}]", f"(m{r.choice(m)}[{at(j)}] {r.choice(['+', '^', '&'])} {r.choice(['d', 'e', f'm{r.choice(m)}[{at(j)}]'])})", f"(z ? d : m{r.choice(m)}[{at(j)}])"])

    def stmts(m, eq, src, j, deep, many):
        out = []
        for _ in range(many):
            c = r.random()
            if c < .4 or not deep: out.append(f"m{m}[{at(j)}]{r.choice(['', '', '', f'[{r.randrange(W)}]' if W > 1 else ''])} {eq} {value(src, j)};")
            elif c < .6: out.append(f"if ({r.choice(['s', 'z', 'd > e', 'ra == rb', 'ca < C', f'm{r.choice(src)}[{at(j)}] == d'])}) begin {' '.join(stmts(m, eq, src, j, deep-1, r.randint(1, 2)))} end" + (f" else begin {' '.join(stmts(m, eq, src, j, deep-1, 1))} end" if r.random() < .4 else ""))
            else: n[0] += 1; i = f"i{n[0]}"; out.append(r.choice([f"for (int {i}=0;{i}<C;{i}++)", f"for (int {i}=C-1;{i}>=0;{i}--)", f"for (int {i}=0;{i}<R;{i}++)".replace("R", str(R))]) + f" begin {' '.join(stmts(m, eq, src, i, deep-1, r.randint(1, 2)))} end")
        return out
    L.append(f"logic [{W-1}:0] m0 [N], m1 [N], m2 [N];")
    L += ["always_comb begin", r.choice(["foreach (m0[i]) m0[i] = d + i;", "foreach (m0[i]) m0[i] = m1[i];", "m0 = '{default:'0};", "for (int i=N-1;i>=0;i--) m0[i] = m1[(i+1)%N] ^ e;"]), *stmts(0, "=", [0, 0, 1, 2], "0", 2, r.randint(2, 4)), "end"]
    L += [r.choice(["always_ff @(posedge clk) if (!rst_n) m1 <= '{default:'0}; else begin", "always_ff @(posedge clk or negedge rst_n) if (!rst_n) foreach (m1[i]) m1[i] <= i; else begin", "always_ff @(posedge clk) begin"]), *stmts(1, "<=", [0, 1, 1, 2], "0", 2, r.randint(1, 3)), "end"]
    if r.random() < .6: L += ["always_ff @(posedge clk) begin", *stmts(2, "=", [1, 2, 2, 0][:3], "0", 2, r.randint(1, 3)), "end"]
    else: L += ["always_ff @(posedge clk) begin", *stmts(2, "<=", [0, 1, 2], "0", 1, r.randint(1, 2)), "end"]
    L += [f"assign o{k} = m{k}[{at('0')}];" for k in range(3)] + [f"for (genvar g=0;g<N;g++) assign all[g*{W} +: {W}] = m{r.randrange(3)}[g];", "endmodule"]
    return "//C clk=2\n" + "\n".join(L) + "\n"
