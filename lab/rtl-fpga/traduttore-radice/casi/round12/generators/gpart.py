"""un processo combinatorio con un vettore (o struct) scritto a pezzi, letto intero, e riscritto a pezzi; gli altri bit non li scrive nessuno, o un assign, o un altro processo, o un latch"""
def module(name, r):
    W = r.choice([4, 6, 8, 33]); m = r.randrange(2, W); L = []; rest = r.choice(["none", "none", "assign", "proc", "full", "latch"])
    d = lambda w: r.choice([f"a[{w-1}:0]", f"b[{w-1}:0]", f"(a[{w-1}:0] ^ b[{w-1}:0])", f"{{{w}{{s[{r.randrange(4)}]}}}}"])
    if rest == "assign": L.append(f"  assign t[{W-1}:{m}] = {d(W-m)};")
    if rest == "proc": L.append(f"  always @* begin t[{W-1}:{m}] = {d(W-m)}; if (s[0]) t[{W-1}] = b[0]; end")
    if rest == "latch": L.append(f"  always_latch if (s[1]) t[{W-1}:{m}] = {d(W-m)};")
    def rd(): return r.choice(["t", "~t", "|t", "^t", "t + a", "t & b", "(t == b)", "(s[2] ? t : a)", "{t, t} >> s[1:0]", "t[s[1:0]]", f"t[{m-1}:0]"])
    def wr():
        lo = r.randrange(m); hi = r.randrange(lo, m); x = f"t[{hi}:{lo}] = {d(hi-lo+1)};"; return x if r.random() < .6 else f"if (s[{r.randrange(4)}]) {x}" if r.random() < .5 else f"for (i = 0; i < {m}; i = i + 1) t[i] = {r.choice(['a[i]', 'b[i]', 't[0]', 't[i] ^ a[0]'])};"
    s = [f"t = {W}'d0;" if rest == "full" else f"t[{m-1}:0] = {d(m)};"]; n = r.randrange(1, 4); w = r.choice([1, W, W + 3])
    for k in range(n): s += [wr() for _ in range(r.randrange(0, 2))] + [f"q{k} = {rd()};" if r.random() < .7 else f"if (s[{r.randrange(4)}]) q{k} = {rd()}; else q{k} = {rd()};"]
    s += [wr() for _ in range(r.randrange(0, 3))]; L.append(f"  always @* begin {' '.join(s)} end"); r.shuffle(L)
    return "\n".join([f"module {name}(input clk, input [{W-1}:0] a, input [{W-1}:0] b, input [3:0] s, " + ", ".join(f"output reg [{w-1}:0] q{k}" for k in range(n)) + f", output [{m-1}:0] z);", f"  reg [{W-1}:0] t; integer i; assign z = t[{m-1}:0];", *L, "endmodule"]) + "\n", "clk=2"
