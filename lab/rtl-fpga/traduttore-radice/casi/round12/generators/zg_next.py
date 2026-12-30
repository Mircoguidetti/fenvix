"""The next state of a queue or of a table, in an array that is not packed: every path gives a value to every bit, but a field at a time, in the branches of `if` and `case` one inside the other, with more writes over it,
at places that do not change and at places that do. There is never a latch or a loop here: a translator that stops has not seen that all of it is written."""
import re

F = (("v", 1), ("g", 3), ("x", 4), ("d", 8)); ALL = 16


def made(r):
    n = r.choice((2, 3, 4)); plain = r.random() < 0.3; two = r.random() < 0.25; a = [f"{x}[i]" + ("[k]" if two else "") for x in ("n", "q")]; N, Q = a; src = [f"wd[i]"]; m = 2 if two else 1
    size = f"[{n}]" + ("[2]" if two else "")

    def part(o, f):
        if not plain: return f"{o}.{f}"
        lo = {"v": 0, "g": 1, "x": 4, "d": 8}[f]; w = dict(F)[f]; return f"{o}[{lo}]" if w == 1 else f"{o}[{lo + w - 1}:{lo}]"

    def value(f):
        w = dict(F)[f]; return r.choice([part(Q, f), part(Q, f), "'0", f"{w}'(i + {r.randrange(4)})", part("wd[i]", f), f"~{part(Q, f)}", f"{part(Q, f)} + 1'b1"])

    def cond(): return r.choice(["flush", "a[i]", "mode", "!flush && mode", f"{part(Q, 'v')}", f"sel == {r.randrange(4)}", f"wd[i]{'[0]' if plain else '.v'}", f"i == {r.randrange(n)}"])

    def some():   # writes over bits that already have a value
        k = r.random()
        if k < 0.3: return f"if ({cond()}) {part(N, r.choice(F)[0])} = {value('g')};"
        if k < 0.45: return f"if ({cond()}) {N} = wd[i];"
        if k < 0.6: return f"if ({cond()}) {part(N, 'x') if not plain else N}[{'2:0' if not plain else '6:4'}] = {value('g')};"
        if k < 0.75: return f"if ({cond()}) begin if ({cond()}) {part(N, 'd')} = {value('d')}; else {part(N, 'x')} = {value('x')}; end"
        if k < 0.85: return f"{part(N, 'd')} = {part(N, 'd')} ^ {value('d')};"
        return ""

    def whole(deep):   # gives a value to all the bits of N
        k = r.random()
        if deep and k < 0.5: return f"if ({cond()}) begin {whole(deep - 1)} end else begin {whole(deep - 1)} end"
        if deep and k < 0.7: return f"case (sel) " + " ".join(f"{j}: begin {whole(deep - 1)} end" for j in range(r.choice((1, 2, 3)))) + f" default: begin {whole(deep - 1)} end endcase"
        if k < 0.85: names = [f for f, _ in F]; r.shuffle(names); out = " ".join(f"{part(N, f)} = {value(f)};" for f in names)
        else: out = f"{N} = {r.choice([Q, 'wd[i]', chr(39) + '0'])};"
        return out + " " + some()
    after = r.choice(["", "", "if (mode && !flush) n[wi[i]]" + ("[0]" if two else "") + (".v" if not plain else "[0]") + " = 1'b1;", f"if (a[i]) n[wi[i]]" + ("[1]" if two else "") + " = wd[i];"]); inner = "for (int k = 0; k < 2; k++) " if two else ""
    first = f"for (int i = 0; i < {n}; i++) {inner}begin {whole(r.choice((1, 2, 2, 3)))} {some()} end"; second = f"for (int i = 0; i < {n}; i++) begin {after} end" if after else ""
    if r.random() < 0.2: first = first.replace(f"for (int i = 0; i < {n}; i++)", "foreach (wd[i])", 1)
    show = " ^ ".join(f"{x}[{j}]" + (f"[{k}]" if two else "") for x in ("q", "n") for j in range(n) for k in range(m)); w = "$clog2(%d)" % n
    kind = "typedef logic [15:0] e_t;" if plain else "typedef struct packed {" + " ".join(f"logic [{b - 1}:0] {f};" if b > 1 else f"logic {f};" for f, b in reversed(F)) + "} e_t;"
    body = f"{kind} e_t n {size}, q {size}; e_t wd [{n}]; always_comb for (int i = 0; i < {n}; i++) wd[i] = d[i];"
    reset = r.choice([f"always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '{{default:'0}}; else q <= n;", "always_ff @(posedge clk) q <= n;"])
    if two: reset = reset.replace("'{default:'0}", "'{default:'{default:'0}}")
    block = f"always_comb begin {first} {second} end"; form = r.random()
    if form < 0.2: block = "always_comb begin : B e_t l " + size + "; " + re.sub(r"\bn\[", "l[", f"{first} {second}") + " n = l; end"   # through an array of the process
    elif form < 0.35: block = "always_comb begin : B automatic e_t l " + size + " = q; " + re.sub(r"\bn\[", "l[", f"{first} {second}") + " n = l; end"
    elif form < 0.5: body += " e_t p " + size + ";"; reset = "always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '{default:'" + ("{default:'0}" if two else "0") + "}; else begin " + re.sub(r"\bn\[", "p[", f"{first} {second}") + " q <= p; end"; block = "always_comb n = q;"   # with `=` in the process of the registers
    return f"module t(input clk, rst_n, flush, mode, input [{n - 1}:0] a, input [1:0] sel, input [{n - 1}:0][{w}-1:0] wi, input [{n - 1}:0][15:0] d, output logic [15:0] y, output logic [15:0] z); {body} {reset} {block} assign y = {show}; assign z = n[{r.randrange(n)}]{'[1]' if two else ''}; endmodule"


def make(name, r): return re.sub(r"\bmodule t\b", f"module {name}", made(r)) + "\n"
