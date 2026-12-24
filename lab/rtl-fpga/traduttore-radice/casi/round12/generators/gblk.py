"""temporanei scritti con = in processi con clock, con lista incompleta e latch; letti in rami diversi, da altri processi e dalla logica; task e funzioni non automatic che lasciano valori; vettori, struct e array piccoli"""
def module(name, r):
    W = r.choice([2, 4, 4, 8, 9]); I = ["a", "b"]; dec = []; body = []; T = list(I); n = 0; two = r.random() < .3
    dec += [f"  reg [{W-1}:0] g; task tk(input [{W-1}:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask", f"  function [{W-1}:0] fn(input [{W-1}:0] p, input q); reg [{W-1}:0] t; begin t = p ^ {W}'d{r.randrange(1<<W)}; if (q) t[0] = p[1]; {'if (p[1]) ' if r.random() < .3 else ''}fn = t + q; end endfunction"]
    usedg = [False]
    def e(av, d=0):
        k = r.random()
        if d > 1 or k < .35: return r.choice(av)
        if k < .7: return f"({e(av, d+1)} {r.choice(['+', '-', '&', '|', '^'])} {e(av, d+1)})"
        if k < .8: return f"({c(av)} ? {e(av, d+1)} : {e(av, d+1)})"
        if k < .88: return f"fn({e(av, d+1)}, {c(av)})"
        if k < .94: return f"{W}'d{r.randrange(1<<W)}"
        return f"(~{e(av, d+1)})"
    def c(av): return r.choice([f"s[{r.randrange(4)}]", f"s[{r.randrange(4)}]", f"{r.choice(av)}[{r.randrange(W)}]", f"({r.choice(av)} {r.choice(['==', '<'])} {r.choice(av)})"])
    for _ in range(r.randrange(2, 5)):
        n += 1; k = r.random(); out = [f"o{n}", f"p{n}"][:r.randrange(1, 3)]; tmp = [f"t{n}"] if r.random() < .8 else []; arr = r.random() < .2
        for x in out + tmp: dec.append(f"  reg [{W-1}:0] {x};")
        if arr: dec.append(f"  reg [{W-1}:0] m{n} [0:1];")
        clocked = k < .6; op = "<=" if clocked else "="
        ck = "posedge clk" if not two or r.random() < .6 else r.choice(["negedge clk", "posedge ck2", "posedge clk or posedge s[3]"])
        head = f"always @({ck})" if clocked else "always @*" if k < .8 else f"always @({' or '.join(r.sample(T + ['s'], min(len(T), r.randrange(1, 4))))})" if k < .95 else "always_latch"
        def st(d):
            s = []
            for _ in range(r.randrange(1, 5 - d)):
                x = r.random(); av = T + tmp + ([] if clocked else out) + ([f"m{n}[s[{r.randrange(4)}]]", f"m{n}[1]"] if arr else []) + (out if clocked else [])
                if x < .28 and tmp: s.append(f"{tmp[0]} = {e(av)};")
                elif x < .33 and tmp: s.append(f"{tmp[0]}[{r.randrange(W)}] = {c(av)};")
                elif x < .4 and arr: s.append(f"m{n}[{r.choice(['s[0]', '0', '1'])}] = {e(av)};")
                elif x < .44 and clocked and not usedg[0] and r.random() < .5: s.append(f"tk({e(av)}); {r.choice(out)} {op} g;"); own.append(1)
                elif x < .72: s.append(f"{r.choice(out)} {op} {e(av)};")
                elif d < 2: s.append(f"if ({c(av)}) begin {st(d+1)} end" + (f" else begin {st(d+1)} end" if r.random() < .6 else ""))
                else: s.append(f"{r.choice(out)}[{r.randrange(W)}] {op} {c(av)};")
            return " ".join(s)
        own = []; pre = "" if clocked or r.random() < .25 else " ".join(f"{x} = {e(T)};" for x in out + tmp) + (f" m{n}[0] = {e(T)}; m{n}[1] = {e(T)};" if arr else "")
        body.append(f"  {head} begin {pre} {st(0)} end"); usedg[0] = usedg[0] or bool(own); T += out + (tmp if r.random() < .25 else [])
        if r.random() < .3: n += 1; dec.append(f"  wire [{W-1}:0] w{n};"); body.append(f"  assign w{n} = {e(T)};"); T.append(f"w{n}")
    r.shuffle(body); return "\n".join([f"module {name}(input clk, input ck2, input [{W-1}:0] a, input [{W-1}:0] b, input [3:0] s, output [{W*len(T)-1}:0] z);", *dec, *body, f"  assign z = {{{', '.join(T)}}};", "endmodule"]) + "\n", "clk=2,ck2=6@1" if two else "clk=2"
