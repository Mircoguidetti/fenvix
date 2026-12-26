"""Two or three processes that write the same vector or array, each at an index held by a condition written in many ways; the regions may touch, go over the end or overlap."""


def make(name, r):
    P = lambda *x: r.choice(x)
    iw = P(3, 4, 5, 6, 8, 12, 16); sg = P("", "", "signed "); N = P(8, 12, 16, 24, 32, 36, 64, 72, 96); kind = P("ff", "ff", "comb", "latch"); shape = P("flat", "flat", "flat", "arr", "pack", "two")
    procs = P(2, 2, 2, 3); L = []; EW = P(1, 1, 2, 3, 4) if shape == "flat" else P(4, 8, 8, 33); D = max(4, N // EW) if shape == "flat" else P(4, 6, 8, 9)
    if shape == "two": D = P(4, 6)
    decl = {"flat": f"logic [{D * EW - 1}:0] v;", "arr": f"logic [{EW - 1}:0] v [{D}];", "pack": f"logic [{D - 1}:0][{EW - 1}:0] v;", "two": f"logic [{EW - 1}:0] v [2][{D // 2}];"}[shape]
    cut = sorted(r.sample(range(1, D), procs - 1)); cut = [0, *cut, D]; L.append(decl)
    vals = ["d", "d + 8'd1", "~d", "d ^ i", "{d[3:0], d[7:4]}"]
    for k in range(procs):
        lo, hi = cut[k], cut[k + 1]; x = P("i", "i", "j"); s = f"{sg and iw > 1 and chr(39) + 's' or chr(39) + 'd'}"
        if r.random() < .25: hi = min(D + 1, hi + 1)   # goes over
        base = P("", "", "", "n"); pre = ""
        w = max(iw, D.bit_length() + 1 + (sg != ""))
        idx = x
        if base == "n": pre = f"automatic logic {sg}[{w - 1}:0] n = {x}{P('', f' + {lo}', f' - {lo}', ' >> 1')}; "; idx = "n"
        g = [f"{idx} >= {lo}" if lo else P("1", f"{idx} >= 0"), f"{idx} < {hi}"]
        form = r.randrange(8)
        if form == 0: guard = f"if ({g[0]} && {g[1]})"
        elif form == 1: guard = f"if (!({idx} < {lo}) && !({idx} >= {hi}))"
        elif form == 2: guard = f"if ({g[1]}) if ({g[0]})"
        elif form == 3: guard = f"if ({idx} inside {{[{lo}:{hi - 1}]}})"
        elif form == 4: guard = f"if ({idx} < {lo}) ; else if ({idx} > {hi - 1}) ; else"
        elif form == 5: guard = f"if (f && {g[0]} && ({g[1]} || 0))"
        elif form == 6: guard = f"if (({g[0]}) & ({g[1]}) & |d)"
        else: guard = f"case (1'b1) !({g[0]}): ; !({g[1]}): ; default:"
        val = P(*vals); op = "<=" if kind == "ff" else "="; idx2 = P(idx, idx, idx, f"{idx} + 0", f"{idx}[{max(1, (D - 1).bit_length()) - 1}:0]" if (w if base else iw) >= max(1, (D - 1).bit_length()) else idx)
        if shape == "flat": to = f"v[({idx2}) * {EW} +: {EW}]" if EW > 1 else f"v[{idx2}]"
        elif shape == "pack": to = P(f"v[{idx2}]", f"v[{idx2}][{EW // 2 - 1}:0]", f"v[{idx2}][d[1:0]]")
        elif shape == "arr": to = P(f"v[{idx2}]", f"v[{idx2}]", f"v[{idx2}][{EW - 1}:{EW // 2}]", f"v[{idx2}][d[1:0]]")
        else: to = f"v[{idx} / {D // 2}][{idx} % {D // 2}]"
        if r.random() < .15 and base == "n": pre += f"n = n{P(' + 1', ' ^ 1', '')}; "
        st = f"{pre}{guard} {to} {op} {val};" + (" endcase" if form == 7 else "")
        if kind == "comb":
            st0 = " ".join(f"v[{a * EW} +: {EW}] = {EW}'(d);" for a in range(cut[k], cut[k + 1])) if shape == "flat" else " ".join((f"v[{a}] = {EW}'(d + {a});" if shape != "two" else f"v[{a // (D // 2)}][{a % (D // 2)}] = {EW}'(d + {a});") for a in range(cut[k], cut[k + 1]))
            if pre: st = pre + st0 + " " + st[len(pre):]
            else: st = st0 + " " + st
        head = {"ff": f"always_ff @({P('posedge', 'posedge', 'posedge', 'negedge')} {P('clk', 'clk', 'clk', 'ck2') if two(r) else 'clk'})", "comb": "always_comb", "latch": f"always_latch if ({P('f', 'e', '1')})"}[kind]
        L.append(f"{head} begin : p{k} {st} end")
    out = {"flat": "v", "pack": "v"}.get(shape) or "{" + ", ".join(f"v[{a}]" if shape == "arr" else f"v[{a // (D // 2)}][{a % (D // 2)}]" for a in range(D)) + "}"
    W = D * EW
    clocks = "//C clk=2,ck2=6@1\n" if any("ck2" in x for x in L) else ""
    return f"{clocks}module {name}(input clk{', ck2' if clocks else ''}, f, e, input {sg}[{iw - 1}:0] i, j, input [7:0] d, output [{W - 1}:0] o);\n" + "\n".join(L) + f"\nassign o = {out};\nendmodule\n"


def two(r): return r.random() < .3
