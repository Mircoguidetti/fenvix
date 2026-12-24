"""zero: what starts at the very first evaluation. Registers and arrays with a value from the declaration, from an `initial` or none; tables; wires over them; processes that start on edges of all these
(and of inputs), and count how many times they have started; latches opened by them; async resets made inside"""
import random


def module(name, r):
    out = []; src = []; cnt = []
    n = r.randint(2, 3)
    for k in range(n):
        N = r.choice([2, 4]); w = r.randint(1, 4); vals = [f"{w}'d{r.getrandbits(w)}" for _ in range(N)]; kind = r.choice(["table", "decl", "init", "loop", "none", "copy"])
        lit = "'{" + ", ".join(vals) + "}"
        if kind == "table": out.append(f" localparam logic [{w-1}:0] a{k} [{N}] = {lit};")
        elif kind == "decl": out.append(f" logic [{w-1}:0] a{k} [{N}] = {lit};")
        elif kind == "none": out.append(f" logic [{w-1}:0] a{k} [{N}];")
        elif kind == "init": out.append(f" logic [{w-1}:0] a{k} [{N}]; initial begin " + " ".join(f"a{k}[{i}] = {v};" for i, v in enumerate(vals) if r.random() < .8) + " end")
        elif kind == "loop": out.append(f" localparam logic [{w-1}:0] t{k} [{N}] = {lit}; logic [{w-1}:0] a{k} [{N}]; initial for (int i=0; i<{N}; i++) a{k}[i] = t{k}[i] {r.choice(['', '+ 1', '^ i'])};")
        else: out.append(f" localparam logic [{w-1}:0] t{k} [{N}] = {lit}; logic [{w-1}:0] a{k} [{N}] = t{k};")
        if kind != "table" and r.random() < .6: out.append(f" always @(posedge clk) if (en[{k}]) a{k}[ad[{0 if N == 2 else '1:0'}]] <= d;")
        out.append(f" logic [1:0] p{k}{r.choice(['', ' = ' + str(r.randrange(4))])};" + (f" initial p{k} = {r.randrange(4)};" if r.random() < .4 else "")); out.append(f" always @(posedge clk) p{k} <= {r.choice([f'p{k} + 1', 'd[1:0]', 'ad'])};")
        ix = lambda: r.choice([f"p{k}{'[0]' if N == 2 else ''}", str(r.randrange(N)), f"ad{'[0]' if N == 2 else ''}"])
        for _ in range(2):
            x = f"a{k}[{ix()}]"; src.append(r.choice([x + f"[{r.randrange(w)}]", f"^{x}", f"({x} > {r.randrange(1 << w)})", f"({x} == {r.randrange(1 << w)})"]))
        src.append(f"p{k}[{r.randrange(2)}]")
    wires = []
    for i in range(3):
        a, b = r.sample(src, 2); e = r.choice([a, f"({a} & {b})", f"({a} ^ {b})", f"!{a}" if a[0] != "^" else f"~({a})", f"({a} | ~({b}))"])
        if r.random() < .5: out.append(f" wire w{i} = {e};")
        else: out.append(f" logic w{i}; always_comb w{i} = {e};")
        wires.append(f"w{i}")
    if r.random() < .5: out.append(f" logic l0{r.choice(['', ' = 1'])}; always_latch if ({r.choice(wires)}) l0 = {r.choice(src)};"); wires.append("l0")
    ports = []
    for i in range(r.randint(2, 4)):
        s = r.choice(wires + [x for x in src if x[0] not in "^("]); ed = r.choice(["posedge", "negedge", "posedge", ""]) if r.random() < .9 else ""; init = r.choice(["", f" = {r.randrange(8)}"]); ev = f"{ed} {s}"
        if r.random() < .3: s2 = r.choice(wires); ev += f" or {r.choice(['posedge', 'negedge'])} {s2}"
        ports.append(f"output logic [2:0] c{i}"); out.append(f" logic [2:0] k{i}{init}; assign c{i} = k{i};")
        if ed and " or " in ev and r.random() < .7: out.append(f" always @({ev}) if ({'!' if 'negedge ' + s2 in ev else ''}{s2}) k{i} <= {r.randrange(8)}; else k{i} <= k{i} + 1;")
        else: out.append(f" always @({ev.strip()}) k{i} <= k{i} + {r.choice(['1', '3', 'd'])};")
    ports.append("output [3:0] y"); out.append(f" assign y = {{{', '.join(r.choice(wires) for _ in range(4))}}};")
    return f"module {name}(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, {', '.join(ports)});\n" + "\n".join(out) + "\nendmodule\n"
