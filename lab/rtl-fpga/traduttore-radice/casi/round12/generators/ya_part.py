"""partial writes and reads of packed vectors with rows, in logic and clocked processes"""
def make(name, r):
    R, W = r.choice([(4, 4), (4, 8), (2, 8), (8, 4), (3, 5)]); ib = max(1, (R - 1).bit_length()); wb = max(1, (W - 1).bit_length())
    def e(d=2, rows=(), own="v"):
        k = r.random()
        if d == 0 or k < .2: return r.choice(["a", "b", "q", f"{W}'d{r.randrange(1 << W)}"])
        if rows and k < .5:
            i = r.choice(rows); return r.choice([f"{own}[{i}]", f"{{{W}{{{own}[{i}][p]}}}}", f"{W}'({own}[{i}][p+:2])", f"{W}'({own}[{i}][{r.randrange(W)}])", f"{own}[{i}]"])
        if k < .58: return f"o[{r.choice(['i','j',str(r.randrange(R))])}]"
        if k < .66 and rows: return f"{own}[{r.choice(['i','j'])}]" if r.random() < .3 else f"{W}'(^{own}[{r.choice(rows)}])"
        if k < .8: return f"({e(d-1, rows, own)} {r.choice(['+','-','&','|','^'])} {e(d-1, rows, own)})"
        if k < .9: return f"(c ? {e(d-1, rows, own)} : {e(d-1, rows, own)})"
        return f"({e(d-1, rows, own)} {r.choice(['<<','>>'])} p)"
    def body(rows, own, eq, n, ff=False):
        out = []; have = [] if not ff else list(rows)
        def write(x, d=2):
            k = r.random()
            if k < .5 or x not in have: have.append(x); return f"{own}[{x}] {eq} {e(d, [y for y in have if y != x] if not ff and eq == '=' else have, own)};"
            if k < .7: return f"{own}[{x}][p] {eq} {r.choice(['c','a[0]',f'{own}[{x}][{r.randrange(W)}]',f'^{own}[{r.choice(have)}]'])};"
            if k < .8: return f"{own}[{x}][{r.randrange(W-1)}+:2] {eq} {e(1, have, own)};"
            return f"if ({r.choice(['c','a[1]',f'{own}[{r.choice(have)}][p]','a>b'])}) {own}[{x}] {eq} {e(1, have, own)};" + (f" else {own}[{x}][0] {eq} c;" if r.random() < .4 else "")
        for x in rows: out.append(write(x))
        for _ in range(n): out.append(write(r.choice(rows)))
        if r.random() < .3 and len(rows) > 1 and rows == list(range(rows[0], rows[0] + len(rows))): out.append(f"for (int k = {rows[0] + 1}; k <= {rows[-1]}; k++) {own}[k] {eq} {own}[k-1] {r.choice('^&|+')} {r.choice(['a','b','q'])};")
        return out, have
    rows = list(range(R)); cut = r.randrange(1, R + 1); mine, rest = rows[:cut], rows[cut:]
    if r.random() < .3: mine, rest = rest or mine, mine if rest else []
    kind = r.choice(["always_comb", "always @*", "ff", "ffb"]); ff = kind.startswith("ff")
    b, have = body(mine, "v", "<=" if kind == "ff" else "=", r.randrange(1, 5), ff)
    if not ff and r.random() < .8: b.append(f"y = {e(3, have, 'v')};")
    seen = any(x.startswith("y =") for x in b)
    t = [f"//C clk=2", f"module {name}(input clk, input [{W-1}:0] a, b, input c, input [{wb-1}:0] p, input [{ib-1}:0] i, j, output {'reg' if seen else ''} [{W-1}:0] y, output [{W-1}:0] z, output reg [{W-1}:0] q);",
         f"  {r.choice(['logic','reg'])} [{R-1}:0][{W-1}:0] v; wire [{R-1}:0][{W-1}:0] o; genvar g; generate for (g=0; g<{R}; g=g+1) assign o[g] = a ^ (b + g); endgenerate"]
    t.append(("  always @(posedge clk) begin " if ff else f"  {kind} begin ") + " ".join(b) + " end")
    if rest and ff: t.append("  always @(posedge clk) begin " + " ".join(f"v[{x}] <= {r.choice(['a+b','q','v[%d]' % r.choice(mine),'o[i]','b'])};" for x in rest) + " end")
    elif rest:
        if r.random() < .5: t += [f"  assign v[{x}] = {r.choice(['a+b','q','a&{%d{c}}'%W,'o[i]','b'])};" for x in rest]
        else: t.append("  always_comb begin " + " ".join(f"v[{x}] = {r.choice(['a+b','q','c ? a : b','o[i]','b'])};" for x in rest) + " end")
    if not seen: t.append(f"  assign y = {r.choice([f'v[{r.randrange(R)}]', 'v[i]' if R in (2,4,8) else 'v[0]', f'v[0] ^ v[{R-1}]'])};")
    t.append(f"  assign z = v[{r.choice(['0', str(R-1)])}] ^ v[{r.choice(mine)}]; always @(posedge clk) q <= {r.choice(['z','y ^ z','q + z','v[%d]' % r.randrange(R)])};")
    t.append("endmodule\n"); return "\n".join(t)
