"""generatore mio G2: codice procedurale come lo scrive un progettista SystemVerilog: funzioni e task (static e automatic, con return, output, inout), cicli con break/continue,
case/casez/inside/unique, variabili locali, struct packed, vettori e array a piu' dimensioni copiati interi, indici dinamici, ++ e op=, = e <= nello stesso processo."""
import random
WS = [1, 3, 4, 5, 7, 8, 8, 12, 16, 17, 31, 32, 33, 48, 64, 65, 70, 96, 128, 130]
def module(name, r):
    P = []; D = []; B = []; F = []; outs = []; cnt = [0]
    def nm(k): cnt[0] += 1; return f"{k}{cnt[0]}"
    ins = {"en": (1, 0), "sel": (3, 0), "a": (r.choice(WS), r.random() < .4), "b": (r.choice(WS), r.random() < .4), "c": (8, 0), "e": (r.choice([4, 32, 40, 64]), r.random() < .3)}
    def num(w): v = r.choice([0, 1, 2, 3, r.getrandbits(w), (1 << w) - 1, 1 << w - 1, r.getrandbits(min(w, 5))]) & (1 << w) - 1; return f"{w}'{r.choice(['h', 'sh'] if w > 1 else ['h'])}{v:x}"
    def expr(env, d):
        """un'espressione qualunque sulle variabili di env {nome: (larghezza, segno)}"""
        if d <= 0 or r.random() < .18:
            if r.random() < .22: return num(r.choice([1, 4, 8, 16, 32, 33])) if r.random() < .8 else str(r.randrange(40))
            return r.choice(list(env))
        k = r.random(); s = lambda q=1: expr(env, d - q)
        if k < .28: return f"({s()} {r.choice(['+', '-', '*', '&', '|', '^', '~^', '+', '-'])} {s()})"
        if k < .36: return f"({s()} {r.choice(['<<', '>>', '>>>', '<<<'])} {small(env, d - 1)})"
        if k < .46: return f"({s()} {r.choice(['<', '<=', '>', '>=', '==', '!=', '===', '&&', '||'])} {s()})"
        if k < .54: return f"({cond(env, d - 1)} ? {s()} : {s()})"
        if k < .60: return f"{r.choice(['~', '-', '!', '&', '|', '^', '~&', '~|', '~^'])}({s()})"
        if k < .66: return "{" + ", ".join(term(env, d - 1) for _ in range(r.randint(2, 4))) + "}"
        if k < .69: return f"{{{r.randint(1, 5)}{{{term(env, d - 1)}}}}}"
        if k < .74: v, (w, _) = r.choice(list(env.items())); return part(v, w, env, d)
        if k < .79: return f"{r.choice(['$signed', '$unsigned'])}({s()})"
        if k < .83: return f"{r.choice([2, 5, 8, 13, 32, 40, 66])}'({s()})"
        if k < .86: return f"$countones({s()})"
        if k < .875: return f"{r.choice(['$onehot', '$onehot0', '^'])}({s()})"
        if k < .895: return f"$clog2({r.choice(list(env))})"
        if k < .93: return f"({s()} {r.choice(['/', '%'])} {r.choice([s(), num(8), str(r.randrange(1, 20))])})"
        if k < .95: v, (w, _) = r.choice(list(env.items())); return f"{w}'({{{r.choice(['<<', '<<', '>>'])}{r.choice(['', '2', '3', '4', '8', 'byte'])}{{{v}}}}})"
        if k < .97: v = r.choice(list(env)); return f"({v} inside {{{num(6)}, [{r.randrange(4)}:{r.randrange(4, 300)}], 5}})"
        if F: f = r.choice(F); return f(env, d - 1)
        return s()
    def term(env, d):   # dentro { } serve una larghezza sicura
        v, (w, sg) = r.choice(list(env.items())); k = r.random()
        if k < .4: return v
        if k < .7: return part(v, w, env, d)
        if k < .85: return num(r.choice([1, 2, 5, 8]))
        return f"{r.choice([1, 4, 9])}'({expr(env, d - 1)})"
    def small(env, d): return r.choice(["sel", "c[4:0]", str(r.randrange(9)), "c", "sel + 1", f"3'({expr(env, d - 1)})", "e" ])
    def cond(env, d): return r.choice(["en", "sel[0]", "c[7]", expr(env, d), f"{expr(env, d - 1)} {r.choice(['==', '<', '>=', '!='])} {expr(env, d - 1)}"])
    def part(v, w, env, d):
        if w == 1: return v
        k = r.random()
        if k < .35: hi = r.randrange(w); lo = r.randrange(hi + 1); return f"{v}[{hi}:{lo}]"
        if k < .55: return f"{v}[{r.randrange(w)}]"
        p = max(j for j in range(8) if 1 << j <= w); size = r.randint(1, max(1, w - (1 << min(p, 5 if p > 5 else p)) + 1)); q = min(p, 5); idx = f"{q}'({r.choice(['c', 'sel', 'e', expr(env, 1)])})" if q else "0"
        return f"{v}[{idx} +: {size}]" if r.random() < .7 or size == 1 else f"{v}[{idx} + {size - 1} -: {size}]"
    def decl(w, s): return f"logic {'signed ' if s else ''}[{w - 1}:0]"
    def lhs(v, w, env):
        if w == 1 or r.random() < .55: return v
        return part(v, w, env, 1)
    def stmts(env, own, how, d, n, loop=False, ret=None):
        """istruzioni; own: {variabile che si puo' scrivere: (w, segno)}; how(v): = o <="""
        out = []
        for _ in range(n):
            k = r.random(); v, (w, _) = r.choice(list(own.items()))
            if k < .4 or d <= 0: out.append(f"{lhs(v, w, env)} {how(v)} {expr(env, 2)};")
            elif k < .55: out.append(f"if ({cond(env, 1)}) begin {stmts(env, own, how, d - 1, r.randint(1, 2), loop, ret)} end" + (f" else begin {stmts(env, own, how, d - 1, r.randint(1, 2), loop, ret)} end" if r.random() < .6 else ""))
            elif k < .68:
                t = r.choice(["case", "casez", "unique case", "unique0 case", "priority case", "case"]); x = r.choice(["sel", "c[2:0]", "{en, sel[1:0]}", "c"]); size = 8 if x == "c" else 3
                items = r.sample(range(8), r.randint(2, 5)); L = [(f"{size}'b" + "".join(r.choice("01?") for _ in range(size))) if t == "casez" and r.random() < .7 else f"{size}'d{i}" + (f", {size}'d{(i + 1) % 8}" if r.random() < .2 and "unique" not in t else "") for i in items]
                out.append(f"{t} ({x}) " + " ".join(f"{l}: begin {stmts(env, own, how, d - 1, 1, loop, ret)} end" for l in L) + (f" default: begin {stmts(env, own, how, d - 1, 1, loop, ret)} end" if r.random() < .7 or "0" not in t and "unique" in t else "") + " endcase")
            elif k < .82:
                i = nm("i"); m = r.choice([3, 4, 5, 8]); e2 = {**env, i: (32, 1)}; form = r.random(); tgt = f"{v}[{i}]" if w >= m else v
                inner = f"{tgt} {how(v)} {cond(env, 1) if w >= m else expr(env, 1)}; " + stmts(e2, own, how, 0, r.randint(0, 1))
                esc = r.choice(["", "", f"if ({cond(env, 0)}) break; ", f"if ({r.choice(['c', 'c'])}[{i}]) continue; ", f"if ({i} == {m - 2} && {cond(env, 0)}) continue; "])
                if form < .7: out.append(f"for (int {i} = 0; {i} < {m}; {i}{r.choice(['++', ' += 1', ' = ' + i + ' + 1'])}) begin {esc}{inner} end")
                elif form < .85: out.append(f"for (int {i} = {m - 1}; {i} >= 0; {i}--) begin {esc}{inner} end")
                else: out.append(f"repeat ({r.choice(['3', '2', '5'])}) begin {v} {how(v)} {expr(env, 1)}; end")
            elif k < .88 and how(v) == "=": out.append(f"{v} {r.choice(['+=', '-=', '^=', '|=', '&=', '<<=', '>>=', '*='])} {expr(env, 1)};")
            elif k < .91 and how(v) == "=": out.append(r.choice([f"{v}++;", f"--{v};"]))
            elif k < .95 and ret and r.random() < .7: out.append(f"if ({cond(env, 1)}) return{'' if ret == 1 else ' ' + expr(env, 1)};")
            elif T: out.append(r.choice(T)(env, own, how))
            else: out.append(f"{v} {how(v)} {expr(env, 2)};")
        return " ".join(out)
    T = []
    for _ in range(r.randint(0, 2)):   # funzioni
        f = nm("fn"); w = r.choice(WS[:14]); args = [(nm("x"), r.choice(WS[:14]), r.random() < .3) for _ in range(r.randint(1, 3))]; env = {x: (wx, s) for x, wx, s in args}; env.update(sel=(3, 0), en=(1, 0), c=(8, 0), e=ins["e"], a=ins["a"], b=ins["b"]); env[f] = (w, 0); auto = r.random() < .7
        B.append(f" function {'automatic ' if auto else ''}[{w - 1}:0] {f}({', '.join(f'input {decl(wx, s)} {x}' for x, wx, s in args)}); logic [{w - 1}:0] loc; loc = {expr({k: v for k, v in env.items() if k != f}, 1)}; {f} = loc; {stmts({**env, 'loc': (w, 0)}, {f: (w, 0), 'loc': (w, 0)}, lambda v: '=', 1, r.randint(1, 3), ret=2)} endfunction")
        F.append(lambda env, d, f=f, n=len(args): f"{f}({', '.join(expr(env, d - 1) for _ in range(n))})")
    env = dict(ins); state = {}
    for _ in range(r.randint(1, 2)):   # task
        t = nm("tk"); w = r.choice(WS[:14]); auto = r.random() < .8; e2 = {**ins, "x": (w, 0), "y": (w, 0), "z": (w, 0)}
        B.append(f" task {'automatic ' if auto else ''}{t}(input [{w - 1}:0] x, output [{w - 1}:0] y, inout [{w - 1}:0] z); y = x; {stmts(e2, {'y': (w, 0), 'z': (w, 0)}, lambda v: '=', 1, r.randint(1, 3), ret=1)} endtask")
        def use(env, own, how, t=t, w=w):
            fit = [v for v, (wv, _) in own.items() if how(v) == "=" and v not in ("",)]
            if len(fit) < 2: v = r.choice(list(own)); return f"{v} {how(v)} {expr(env, 1)};"
            p, q = r.sample(fit, 2); return f"{t}({expr(env, 1)}, {p}, {q});"
        T.append(use)
    if r.random() < .6:   # struct packed
        s = nm("st"); fs = [(f"f{k}", r.choice([1, 3, 8, 17])) for k in range(3)]; tot = sum(x for _, x in fs); q = nm("q"); D.append(f" typedef struct packed {{ {' '.join(f'logic [{x - 1}:0] {n};' for n, x in fs)} }} {s}_t; {s}_t {q};")
        n, x = r.choice(fs); B.append(f" always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q} <= '0; else begin {q} <= {expr(ins, 1)}; {q}.{n} <= {expr(ins, 1)}; if (en) {q}.{fs[0][0]} <= {q}.{fs[2][0]}; end"); env.update({f"{q}.{n}": (x, 0) for n, x in fs}); outs.append((q, tot))
    if r.random() < .5:   # array copiato intero
        m, w, n = nm("arr"), r.choice([4, 8, 33]), r.choice([3, 4, 5]); D.append(f" logic [{w - 1}:0] {m} [{n}], {m}_n [{n}];"); idx = "sel" if n > 4 else "sel[1:0]"
        B.append(f" always_comb begin {m}_n = {m}; if (en) {m}_n[{idx}] = {expr(ins, 1)}; {m}_n[{r.randrange(n)}]{'[2:1]' if r.random() < .5 else ''} = {expr(ins, 1)}; for (int k = 1; k < {n}; k++) if (c[k]) {m}_n[k] = {m}_n[k-1]; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) {m} <= '{{default: {num(w)}}}; else {m} <= {m}_n;")
        env.update({f"{m}[{k}]": (w, 0) for k in range(2)}); outs += [(f"{m}[{k}]", w) for k in range(n)]
    for _ in range(r.randint(1, 3)):   # always_comb
        own = {nm("w"): (r.choice(WS), r.random() < .3) for _ in range(r.randint(1, 2))}
        for v, (w, s) in own.items(): D.append(f" {decl(w, s)} {v};")
        first = " ".join(f"{v} = {expr(env, 1)};" for v in own); new = {**env, **own}; B.append(f" {r.choice(['always_comb', 'always @*'])} begin {first} {stmts(new, own, lambda v: '=', 2, r.randint(1, 3))} end"); env = new; outs += [(v, w) for v, (w, _) in own.items()]
    for _ in range(r.randint(1, 3)):   # registri, con = e <= su variabili diverse dello stesso processo
        own = {nm("q"): (r.choice(WS), r.random() < .3) for _ in range(r.randint(1, 3))}; tmp = {nm("t"): (r.choice(WS), r.random() < .3) for _ in range(r.randint(0, 2))}
        for v, (w, s) in own.items(): D.append(f" {decl(w, s)} {v};")
        how = lambda v, own=own: "<=" if v in own else "="; new = {**env, **own}; inside = {**new, **tmp}; allv = {**own, **tmp}
        loc = "".join(f"{decl(w, s)} {v}; " for v, (w, s) in tmp.items()); label = nm("blk"); init = " ".join(f"{v} = {expr(new, 1)};" for v in tmp); body = f"{init} {stmts(inside, allv, how, 2, r.randint(1, 4))}"
        if r.random() < .6: B.append(f" always_ff @(posedge clk or negedge rst_n) begin : {label} {loc}if (!rst_n) begin {' '.join(f'{v} <= {num(w)};' for v, (w, _) in own.items())} end else begin {body} end end")
        else: B.append(f" always @(posedge clk) begin : {label} {loc}{body} end")
        env = new; outs += [(v, w) for v, (w, _) in own.items()]
    tot = sum(w for _, w in outs); ports = ", ".join(f"input {decl(w, s) if w > 1 else 'logic'} {n}" for n, (w, s) in ins.items())
    r2 = B[:]; return f"//C clk=2\nmodule {name}(input clk, input rst_n, {ports}, output [{tot - 1}:0] o);\n" + "\n".join(D) + "\n" + "\n".join(r2) + f"\n assign o = {{{', '.join(n for n, _ in outs)}}};\nendmodule\n"
