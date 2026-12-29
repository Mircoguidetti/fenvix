"""arrays of wires with more than 64 elements, as they are written in a chip for AI: chains, trees, prefix sums, barrels, arbiters, grids of cells, tables read at a place that moves. (The judge once stopped on all of them.)"""


def make(name, r):
    W = r.choice([1, 2, 4, 8]); K = r.choice([32, 64, 64, 65, 70, 100, 128]); L = []; out = []
    op = r.choice(["+", "^", "&", "|", "+"]); reg = r.random() < .6; ab = K.bit_length()

    def chain():
        L.append(f"logic [{W-1}:0] c [0:{K}]; assign c[0] = seed;"); step = r.choice([f"c[i] {op} x[i]", f"(x[i] > c[i] ? x[i] : c[i])", f"(v[i] ? x[i] : c[i])", f"c[i] {op} (v[i] ? x[i] : '0)"])
        L.append(r.choice([f"for (genvar i=0;i<{K};i++) assign c[i+1] = {step};", f"for (genvar i=0;i<{K};i++) begin : g always_comb c[i+1] = {step}; end"])); out.append(r.choice([f"c[{K}]", "c[a]", f"c[a] ^ c[{K}]"]))

    def tree():
        N = 1 << (K - 1).bit_length(); D = N.bit_length() - 1; step = lambda p, q: r_[0].format(p=p, q=q); r_ = [r.choice([f"{{p}} {op} {{q}}", "({p} > {q} ? {p} : {q})"])]
        if r.random() < .5: L.append(f"logic [{W-1}:0] h [1:{2*N-1}]; for (genvar i=0;i<{N};i++) assign h[{N}+i] = {f'i < {K} ? x[i%{K}] : 0' if N != K else 'x[i]'}; for (genvar i=1;i<{N};i++) assign h[i] = {step('h[2*i]', 'h[2*i+1]')};"); out.append(r.choice(["h[1]", "h[1] ^ h[a|1]"]))
        else: L.append(f"logic [{W-1}:0] t [0:{D}][0:{N-1}]; for (genvar i=0;i<{N};i++) assign t[0][i] = {f'i < {K} ? x[i%{K}] : 0' if N != K else 'x[i]'}; for (genvar l=0;l<{D};l++) for (genvar i=0;i<({N//2}>>l);i++) assign t[l+1][i] = {step('t[l][2*i]', 't[l][2*i+1]')};"); out.append(f"t[{D}][0]")

    def prefix():
        D = (K - 1).bit_length(); L.append(f"logic [{W-1}:0] p [0:{D}][0:{K-1}]; for (genvar i=0;i<{K};i++) assign p[0][i] = x[i]; for (genvar l=0;l<{D};l++) for (genvar i=0;i<{K};i++) if (i >= (1<<l)) assign p[l+1][i] = p[l][i] {op} p[l][i-(1<<l)]; else assign p[l+1][i] = p[l][i];"); out.append(r.choice([f"p[{D}][{K-1}]", f"p[{D}][a%{K}]"]))

    def barrel():
        D = r.choice([3, 4]); N = r.choice([16, 20, 32]); L.append(f"logic [{W-1}:0] b [0:{D}][0:{N-1}]; always_comb for (int i=0;i<{N};i++) b[0][i] = x[i]; for (genvar l=0;l<{D};l++) always_comb for (int i=0;i<{N};i++) b[l+1][i] = a[l] ? b[l][(i+(1<<l))%{N}] : b[l][i];"); out.append(f"b[{D}][{r.randrange(N)}] ^ b[{D}][a%{N}]")

    def arbiter():
        L.append(f"logic n [0:{K}]; logic [{ab-1}:0] w [0:{K}]; assign n[0] = 0; assign w[0] = 0; for (genvar i=0;i<{K};i++) begin assign n[i+1] = n[i] | v[i]; assign w[i+1] = !n[i] && v[i] ? {ab}'(i) : w[i]; end"); out.append(f"{W}'(w[{K}]) ^ {W}'(n[{K}])")

    def grid():
        A = r.choice([4, 6, 8]); B = r.choice([9, 10, 12]); f = r.choice(["h[i][j] ^ d[i][j]", "h[i][j] + d[i][j]", "(en ? d[i][j] : h[i][j])"]); e = r.choice(["posedge clk", "posedge clk or negedge rst_n"])
        L.append(f"logic [{W-1}:0] h [0:{A-1}][0:{B}], d [0:{A}][0:{B-1}]; for (genvar i=0;i<{A};i++) assign h[i][0] = x[i]; for (genvar j=0;j<{B};j++) assign d[0][j] = x[j+8]; for (genvar i=0;i<{A};i++) for (genvar j=0;j<{B};j++) begin : pe always_ff @({e}) if (!rst_n) h[i][j+1] <= '0; else if (en) h[i][j+1] <= {f}; assign d[i+1][j] = {r.choice(['d[i][j]', 'd[i][j] ^ h[i][j+1]', 'h[i][j+1]'])}; end"); out.append(f"h[a%{A}][{B}] ^ d[{A}][a%{B}]")
    for f in r.sample([chain, tree, prefix, barrel, arbiter, grid], r.choice([1, 1, 2])): f()
    ports = f"input logic clk, rst_n, en, input logic [{K-1}:0][{W-1}:0] x, input logic [{K-1}:0] v, input logic [{W-1}:0] seed, input logic [5:0] a"
    end = [f"assign y{k} = {o};" if not reg or r.random() < .3 else f"always_ff @(posedge clk{r.choice(['', ' or negedge rst_n'])}) if (!rst_n) y{k} <= '0; else {r.choice(['', 'if (en) '])}y{k} <= {o};" for k, o in enumerate(out)]
    return "//C clk=2\n" + "\n".join([f"module {name}({ports}, {', '.join(f'output logic [{W-1}:0] y{k}' for k in range(len(out)))});", *L, *end, "endmodule"]) + "\n"
