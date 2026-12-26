"""logic processes where a variable is written on paths that together may cover everything, and read (whole, a bit, a piece) before the end, then perhaps written again"""
def make(name, r):
    W = r.choice([1, 1, 2, 4, 8]); K = r.choice([1, 2, 2, 3]); N = 1 << K
    out = [f"module {name}(input clk, input [{K-1}:0] s, input [7:0] a, b, output logic [7:0] y, z, output logic [7:0] q);"]
    out.append(f"logic [{W-1}:0] c, d; logic [7:0] m;")
    def val(depth=0):
        k = r.randrange(9)
        if k == 0: return f"{r.randrange(1 << W)}"
        if k == 1: return "0"
        if k == 2: return "'1"
        if k == 3: return f"a[{r.randrange(8)}]"
        if k == 4: return "a"
        if k == 5: return "b"
        if k == 6: return "a & b"
        if k == 7: return "a + b"
        return f"(b[{r.randrange(8)}] ? a : b)"
    def cover(v, full=None):
        full = r.random() < .75 if full is None else full; k = r.randrange(6)
        if k <= 2:
            items = list(range(N)); r.shuffle(items)
            if not full: items.pop()
            sz = r.choice(["", f"{K}'d"]); kw = r.choice(["case", "case", "casez", "unique case"]) if full else "case"
            groups = []
            while items: n = r.choice([1, 1, 2]); groups.append(items[:n]); items = items[n:]
            return f"{kw} (s) " + " ".join(f"{', '.join(sz + str(x) for x in g)}: {body(v)}" for g in groups) + " endcase"
        if k == 3: 
            c = cond(); return f"if ({c}) {body(v)} " + (f"else if (!({c})) {body(v)}" if full else f"else if ({cond()}) {body(v)}")
        if k == 4:
            t = r.randrange(1, N) if N > 1 else 1
            return f"if (s < {t}) {body(v)} " + (f"if (s >= {t}) {body(v)}" if full else f"if (s > {t}) {body(v)}")
        return f"if ({cond()}) {body(v)} else {body(v)}"
    def cond(): return r.choice([f"s[{r.randrange(K)}]", f"a[{r.randrange(8)}]", "a == b", f"s == {r.randrange(N)}", "a > b", "^a", "(a[0] & b[1])", "(a[0] | s[0])"])
    def body(v):
        k = r.randrange(8)
        if k == 0 and W > 1: h = r.randrange(1, W); return f"begin {v}[{W-1}:{h}] = {val()}; {v}[{h-1}:0] = {val()}; end"
        if k == 1: return f"if ({cond()}) {v} = {val()}; else {v} = {val()};"
        return f"{v} = {val()};"
    def read():
        v = r.choice("cd"); k = r.randrange(8); t = r.choice("yz")
        if k == 0: return f"if ({v}) {t} = {t} ^ {r.randrange(256)};"
        if k == 1: return f"{t} = {t} + {v};"
        if k == 2: return f"if ({v}[{r.randrange(W)}]) {t} = a; "
        if k == 3: return f"{t}[{r.randrange(8)}] = {v}[0] & b[0];"
        if k == 4: return f"{t} = {{{t}[6:0], ^{v}}};"
        if k == 5: return f"case ({v}) 0: {t} = b; 1: {t} = {t} - 1; default: {t} = ~{t}; endcase"
        if k == 6: return f"for (int i = 0; i < {W}; i++) if ({v}[i]) {t} = {t} + a;"
        return f"{t} = {v} == {r.randrange(1 << W)} ? {t} : {t} ^ a;"
    kw = r.choice(["always_ff @(posedge clk)", "always_ff @(posedge clk)", "always_latch if (s[0])", "always @(posedge clk or negedge a[7]) if (!a[7]) begin y = 0; z = 0; c = 0; end else"])
    st = ["" + r.choice(['y = 0; z = b;', 'y = y + 1; z = b;', '']), cover("c"), cover("d")]
    for _ in range(r.randrange(1, 4)): st.append(read())
    if r.random() < .5: st.append(cover(r.choice("cd"))); st.append(read())
    if r.random() < .3: st.insert(1, r.choice(["c = 0;", "d = a;"]))
    out.append(f"{kw} begin\n  " + "\n  ".join(st) + "\nend")
    out.append(r.choice(["always_ff @(negedge clk) q <= y ^ z;", "assign q = y ^ z ^ {c, 1'b0};", "assign q = {d, c};"]) + "\nendmodule")
    return "\n".join(out) + "\n"
