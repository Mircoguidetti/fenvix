"""generatore mio G5 (piu fitto: ogni segnale puo far partire ogni processo): circuiti piccolissimi e fitti: 3-8 segnali da 1 a 3 bit, ognuno scritto da un processo di un tipo a caso, fronti su qualunque segnale."""
import random
def module(name, r):
    n = r.randint(3, 9); two = r.random() < .35; sig = [f"s{i}" for i in range(n)]; w = {s: r.choice([1, 1, 1, 2, 3]) for s in sig}; ins = ["a", "b", "rst_n"]; w.update(a=1, b=1, rst_n=1, d=3); clks = ["clk"] * 4 + (["clk2"] * 3 if two else [])
    L, kinds = [], []; edgeable = list(sig)   # segnali che possono fare da clock
    def bit(pool):
        s = r.choice(pool); x = s if w[s] == 1 else f"{s}[{r.randrange(w[s])}]"; return ("~" if r.random() < .25 else "") + x
    def cond(pool): return bit(pool) if r.random() < .6 else f"({bit(pool)} {r.choice(['&', '|', '^', '&&', '=='])} {bit(pool)})"
    def val(pool, k):
        x = r.random()
        if k == 1: return cond(pool)
        if x < .35: return f"{r.choice([p for p in pool if w[p] > 1] or ['d'])}"
        if x < .7: return f"{r.choice(pool)} {r.choice(['+', '-', '^', '|'])} {r.choice(pool)}"
        return "{" + ", ".join(bit(pool) for _ in range(k)) + "}"
    def event():
        if r.random() < .4: s = r.choice(edgeable); return r.choice(["posedge", "posedge", "negedge"]) + " " + (s if w[s] == 1 else f"{s}[{r.randrange(w[s])}]")
        if r.random() < .06: return f"{r.choice(['posedge', 'negedge'])} {r.choice(['a', 'b'])}"
        return r.choice(["posedge"] * 4 + ["negedge"]) + " " + r.choice(clks)
    order = []
    for i, s in enumerate(sig):
        k = r.random(); pool = ins + ["d"] + sig; prev = ins + ["d"] + sig[:i]; k1 = w[s]; decl = "reg" + (f" [{k1 - 1}:0]" if k1 > 1 else "") + f" {s}"
        if k < .5 or i == 0:   # registro
            how = "=" if r.random() < .42 else "<="; ev = event(); own = r.random() < .45; v = f"~{s}" if own and k1 == 1 else f"{s} + 1" if own else val(pool, k1); t = f"{s} {how} {v};"
            if r.random() < .4: t = f"if ({cond(pool)}) {t}" + (f" else {s} {how} {val(pool, k1)};" if r.random() < .3 else "")
            q = r.random()
            if q < .35:
                rs = r.choice(["rst_n", "rst_n", "rst_n"] + [x for x in edgeable if w[x] == 1]); hi = r.random() < .3 and rs != "rst_n"; t = f"always @({ev} or {'posedge' if hi else 'negedge'} {rs}) if ({'' if hi else '!'}{rs}) {s} {how} {r.randrange(1 << k1) if r.random() < .8 else val(pool, k1)}; else {t}"
            elif q < .45: t = f"always @({ev}) if (!{r.choice(['rst_n'] + [x for x in edgeable if w[x] == 1])}) {s} {how} 0; else {t}"
            elif q < .52: t = f"always @({ev} iff {cond(pool)}) {t}"
            elif q < .6: t = f"always @({ev}) begin {t} {s} {how} {val(pool, k1)}; end"
            else: t = f"always @({ev}) {t}"
            if r.random() < .1: t += f" always @({ev if r.random() < .6 else event()}) if ({cond(pool)}) {s} {how} {val(pool, k1)};"
            L.append((decl + (f" = {r.randrange(1 << k1)}" if r.random() < .5 else "") + ";", t))
        elif k < .74: L.append((f"wire{f' [{k1 - 1}:0]' if k1 > 1 else ''} {s};", f"assign {s} = {val(prev + (['clk'] if r.random() < .3 else []), k1) if w.setdefault('clk', 1) else 0};"))
        elif k < .86: g = r.choice(["clk", "~clk", "clk", "~clk", cond(prev), f"~clk & {bit(prev)}", f"clk & {bit(prev)}"]); L.append((decl + ";", f"always @* if ({g}) {s} = {val(prev, k1)};"))
        elif k < .93: x = r.choice(clks); L.append((f"wire{f' [{k1 - 1}:0]' if k1 > 1 else ''} {s};", f"assign {s} = {{{k1}{{{x} {r.choice('&|^')} {bit(prev)}}}}};"))
        else: ps = r.sample(prev, min(2, len(prev))); L.append((decl + ";", f"always @({' or '.join(ps[:r.randint(1, 2)])}) {s} = {val(ps, k1)};"))
    body = [t for _, t in L]; r.shuffle(body); tot = sum(w[s] for s in sig)
    clk = "clk=2" + (("," + r.choice(["clk2=2", "clk2=4", "clk2=6@1", "clk2=6@2", "clk2=10@3", "clk2=4@1"])) if two else "")
    return f"//C {clk}\nmodule {name}(input clk{', input clk2' if two else ''}, input rst_n, input a, input b, input [2:0] d, output [{tot - 1}:0] o);\n " + "\n ".join(d for d, _ in L) + "\n " + "\n ".join(body) + f"\n assign o = {{{', '.join(sig)}}};\nendmodule\n"
