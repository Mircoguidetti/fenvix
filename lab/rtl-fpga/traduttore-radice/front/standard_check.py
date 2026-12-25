"""Is there a remark wherever Verilator does not do what the standard says? Small circuits at random, in the forms where standard.py has to know it by itself; in each of them the same thing is written twice, the second time in a
way that leaves nothing to be decided (one comparison for each value, a copy of the array, all the elements one by one), so that the right value is known without another simulator, also for what no other simulator reads.
Usage: python3 standard_check.py KIND FIRST LAST: the seeds from FIRST to LAST. KIND: inside, array, list, sign, repeat, index, call, order, or all. Every circuit where the two are not the same must have the remark. Exit 1 if one has not.
"Not needed": a remark where the two were always the same."""
import os
import random
import re
import shutil
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check
import netlist
import standard
import tree

EACH = 100      # circuits in a file
VALUES = 1200   # inputs tried for each file


def literal(w, s, v): return f"{w}'{'s' if s else ''}h{v:x}"


class Inside:
    """`inside` and `case ... inside`: one == for each value, >= and <= for each range"""
    says = ("`inside`", "case ... inside")
    ports = {"x": "signed [3:0]", "y": "[3:0]", "p": "bit signed [2:0]", "q": "bit signed [3:0]", "u": "bit [4:0]", "c": ""}

    @staticmethod
    def one(r, n):
        def item():
            k = r.randrange(8)
            if k < 4: return (str(r.randrange(20)), f"-{r.randrange(1, 10)}", r.choice("pqu"), f"-{r.choice([3, 4, 5, 8])}'sd{r.randrange(1, 4)}")[k]
            w = r.choice([2, 3, 4, 4, 5, 6, 8]); return literal(w, r.random() < 0.5, r.getrandbits(w))
        e = r.choice(["x", "x", "x", "y", "y", "(x | q)", "(x & q)", "(c ? x : q)", "$signed(y)", "{x}", "p", "(x ^ p)"]); items, right = [], []
        for _ in range(r.choice([1, 1, 2, 2, 3])):
            a = item()
            if r.random() < 0.45: b = item(); items.append(f"[{a}:{b}]"); right.append(f"({e} >= {a} && {e} <= {b})")
            else: items.append(a); right.append(f"({e} == {a})")
        text = f"case ({e}) inside {', '.join(items)}: g = 1; default: g = 0; endcase" if r.random() < 0.5 else f"g = {e} inside {{{', '.join(items)}}};"
        return f"always_comb begin {text} end assign h = {' || '.join(right)};"


class Array:
    """an array written with = from its own elements: from a copy of it"""
    says = ("its own elements",)
    ports = {"s": "[15:0]", "a": "[3:0]", "b": "[3:0]", "i": "[1:0]", "c": ""}

    @staticmethod
    def one(r, n):
        up = r.random() < 0.6; size = "[0:3]" if up else "[3:0]"; kind = r.randrange(5); state = r.getstate()

        def read(v): return r.choice([f"{v}[{r.randrange(4)}]", f"{v}[i]", f"{v}[i ^ 2'd1]"]) if r.random() < 0.75 else r.choice(["a", "b", f"({v}[{r.randrange(4)}] ^ a)", f"(c ? {v}[{r.randrange(4)}] : b)"])

        def make(v, t):
            """the statement on the array v that reads the array t"""
            r.setstate(state); every = lambda: f"'{{{', '.join(read(t) for _ in range(4))}}}"   # noqa: E731
            if kind == 0: return f"{v} = {every()};"
            if kind == 1: m = r.choice([1, 2, 3]); x, y = r.randrange(5 - m), r.randrange(5 - m); part = lambda p: f"[{p}:{p + m - 1}]" if up else f"[{p + m - 1}:{p}]"; return f"{v}{part(x)} = {t}{part(y)};"   # noqa: E731
            if kind == 2: return f"{v} = {{{t}[{r.randrange(4)}], {t}{'[0:2]' if up else '[2:0]'}}};" if r.random() < 0.5 else f"{v} = c ? {every()} : {t};"
            if kind == 3: return f"if (c) {v} = {every()}; else {v}[i] = {t}[i ^ 2'd2];"
            return f"for (int k = 0; k < 2; k++) begin {v} = {every()}; {'t = w; ' * (t == 't')}end"
        return f"logic [3:0] v {size}, w {size}, t {size}; always_comb begin for (int k = 0; k < 4; k++) begin v[k] = s[k*4 +: 4]; w[k] = s[k*4 +: 4]; t[k] = s[k*4 +: 4]; end {make('v', 'v')} {make('w', 't')} end assign g = {{v[0], v[1], v[2], v[3]}} != {{w[0], w[1], w[2], w[3]}}; assign h = 0;"


class List:
    """`'{...}` for vectors, vectors of vectors and packed structs, by position, by name and with `default`: all the bits in a row"""
    says = ("a list of values", "default: ")
    ports = {"s": "[15:0]"}

    @staticmethod
    def one(r, n):
        def kind(deep):
            k = r.random()
            if not deep or k < 0.3: n = r.choice([1, 2, 3, 4]); return "vector", n, n > 1 and r.random() < 0.4
            return ("array", r.choice([2, 3]), r.random() < 0.4, kind(deep - 1)) if k < 0.7 else ("struct", [kind(deep - 1) for _ in range(r.choice([2, 3]))])

        def width(t): return t[1] if t[0] == "vector" else t[1] * width(t[3]) if t[0] == "array" else sum(map(width, t[1]))

        def declared(t, name):
            sizes = ""; size = lambda t: f"[0:{t[1] - 1}]" if t[2] else f"[{t[1] - 1}:0]"   # noqa: E731
            while t[0] == "array": sizes += size(t); t = t[3]
            if t[0] == "struct": return "struct packed { " + " ".join(declared(x, f"m{k}") + ";" for k, x in enumerate(t[1])) + f" }} {sizes} {name}"
            return f"logic {sizes}{size(t) if t[1] > 1 or sizes else ''} {name}"

        def full(x, e, w):
            """the value e of `default`, w bits, in each of the smallest vectors"""
            if x[0] == "vector": return f"{{{x[1] - w}'b0, {e}}}" if x[1] > w else e if x[1] == w else "1'd1"
            return "{" + ", ".join(full(y, e, w) for y in ([x[3]] * x[1] if x[0] == "array" else x[1])) + "}"

        def value(t, top=False):
            """(a value for t, as a list or not; the same bits in a row)"""
            if t[0] == "vector" and not top and (t[1] == 1 or r.random() < 0.6): w = t[1]; m = r.randrange(1, w + 1); e = f"s[{r.randrange(12)} +: {m}]"; return e, f"{{{w - m}'b0, {e}}}" if w > m else e
            inside = [("vector", 1, False)] * t[1] if t[0] == "vector" else [t[3]] * t[1] if t[0] == "array" else t[1]; m = r.random()
            if m < 0.45: all_ = [value(x) for x in inside]; return "'{" + ", ".join(p for p, _ in all_) + "}", "{" + ", ".join(q for _, q in all_) + "}"
            e, w = r.choice([(f"s[{r.randrange(12)}]", 1), ("2'd1", 2)]); named = {k: value(x) for k, x in enumerate(inside) if m < 0.75 and r.random() < 0.5}
            key = lambda k: f"m{k}" if t[0] == "struct" else k if t[2] else len(inside) - 1 - k   # noqa: E731
            items = [f"{key(k)}: {p}" for k, (p, _) in named.items()]; r.shuffle(items)
            return "'{" + ", ".join([*items, f"default: {e}"]) + "}", "{" + ", ".join(named[k][1] if k in named else full(x, e, w) for k, x in enumerate(inside)) + "}"
        t = kind(3)
        while width(t) > 200 or t[0] == "vector" and t[1] == 1: t = kind(3)
        p, q = value(t, True); return f"{declared(t, 'v')}; logic [{width(t) - 1}:0] w; assign v = {p}; assign w = {q}; assign g = v != w; assign h = 0;"


class Sign:
    """expressions where one operand without a sign takes it away from all of them: with $unsigned around each one"""
    says = ("a power (**)",)
    ports = {"x": "signed [3:0]", "p": "signed [2:0]", "u": "[7:0]", "y": "[3:0]", "c": ""}

    @staticmethod
    def one(r, n):
        def make(deep):
            """(an expression with @ around each operand that has a sign, if all of them have one)"""
            k = r.random()
            if not deep or k < 0.15: v = r.choice(["x", "p", "x", "u", "y", "3", "8'd9"]); return (f"@{v}@" if v in "xp3" else v), v in "xp3"
            a, s = make(deep - 1)
            if k < 0.35: return f"({a} ** {r.choice(['2', '3', 'y[0]', '2'])})", s
            if k < 0.5: return f"({r.choice(['~', '-'])}{a})", s
            if k < 0.6: return f"({a} {r.choice(['<<<', '>>>', '>>'])} {r.randrange(1, 4)})", s
            b, z = make(deep - 1)
            return (f"(c ? {a} : {b})" if k < 0.7 else f"({a} {r.choice('+-*&|^')} {b})"), s and z
        w = r.choice([4, 8, 12, 20]); a, s = make(3); return f"wire [{w - 1}:0] v = {a.replace('@', '')}; wire [{w - 1}:0] w = {re.sub('@(.*?)@', lambda m: m[1] if s else f'$unsigned({m[1]})', a)}; assign g = v != w; assign h = 0;"


class Repeat:
    """`repeat` with a number that is worked out on the spot: with a variable of the same bits"""
    says = ("a `repeat`",)
    ports = {"a": "[1:0]", "b": "[1:0]", "d": "[2:0]", "c": ""}

    @staticmethod
    def one(r, n):
        wide = {"a": 2, "b": 2, "d": 3, "2'd3": 2, "3'd5": 3}

        def make(deep):
            """(expression, the bits that it has by itself)"""
            if not deep: v = r.choice([*wide]); return v, wide[v]
            a, w = make(deep - 1); k = r.random()
            if k < 0.15: return f"({a} >> {r.randrange(1, 3)})", w
            if k < 0.25: return f"({a} << 1)", w
            if k < 0.35: return f"({a} {r.choice('/%')} 2'd3)", max(w, 2)
            b, z = make(deep - 1); return (f"(c ? {a} : {b})" if k < 0.45 else f"({a} {r.choice('+++&|^')} {b})"), max(w, z)
        e, w = make(r.choice([1, 2])); return f"wire [{w - 1}:0] n = {e}; logic [7:0] v, w; always_comb begin v = 0; w = 0; repeat ({e}) v = v + 1; repeat (n) w = w + 1; end assign g = v != w; assign h = 0;"


class Index:
    """a write at a position that may be past the end, or less than 0: only if the number, kept in a variable of its own with the same bits and the same sign, is one of the positions"""
    says = ("an index with more bits", "past the end")
    ports = {"x": "signed [3:0]", "p": "signed [2:0]", "u": "[7:0]", "y": "[3:0]", "s": "[31:0]", "c": ""}

    @staticmethod
    def one(r, n):
        wide = {"x": (4, 1), "p": (3, 1), "u": (8, 0), "y": (4, 0), "u[3:0]": (4, 0), "u[2:0]": (3, 0), "f.i": (4, 1), "f.j": (4, 0), "z[c]": (3, 1), "1": (32, 1), "3'd1": (3, 0), "4'sd2": (4, 1)}

        def make(deep):
            """(expression, its bits, its sign)"""
            k = r.random()
            if not deep or k < 0.25: v = r.choice([*wide][:9] if deep or k < 0.8 else [*wide]); return (v, *wide[v])
            a, w, s = make(deep - 1)
            if k < 0.4: return f"$signed({a})", w, 1
            if k < 0.5: return f"$unsigned({a})", w, 0
            if k < 0.6: m = r.choice([2, 3, 4, 5]); return f"{m}'({a})", m, s
            if k < 0.68: return f"({a} {r.choice(['>>>', '>>', '<<'])} 1)", w, s
            if k < 0.75: return f"({r.choice('~-')}{a})", w, s
            if k < 0.8: return f"{{{a if a not in ('1',) else 'y'}}}", w if a != "1" else 4, 0
            b, z, d = make(deep - 1); return (f"(c ? {a} : {b})" if k < 0.87 else f"({a} {r.choice('+-+&|^')} {b})"), max(w, z), s and d
        e, w, s = make(r.choice([0, 1, 1, 2])); kind = r.randrange(3); low, high = r.choice([(0, 7), (0, 7), (0, 15), (0, 4), (2, 6), (0, 3)])
        inside = f"n >= {low} && n <= {high}" if s else f"n >= 32'd{low} && n <= 32'd{high}"; at = f"{high.bit_length()}'($unsigned(n))"; head = f"struct packed {{logic signed [3:0] i; logic [3:0] j;}} f; assign f = u; logic signed [2:0] z [2]; assign z[0] = p; assign z[1] = y[2:0]; wire {'signed ' * s}[{w - 1}:0] n = {e}; "
        if kind == 0: return head + f"logic [{high}:{low}] v, w; always_comb begin v = s[{high}:{low}]; w = v; v[{e}] = c; if ({inside}) w[{at}] = c; end assign g = v != w; assign h = 0;"
        if kind == 1: return head + f"logic [{high}:{low}] v, w; always_comb begin v = s[{high}:{low}]; w = v; v[{e} +: 2] = y[1:0]; for (int k = {low}; k <= {high}; k++) begin if (k == 64'(n)) w[k] = y[0]; if (k == 64'(n) + 64'sd1) w[k] = y[1]; end end assign g = v != w; assign h = 0;"
        return head + f"logic [1:0] v [{low}:{high}], w [{low}:{high}]; logic [{high}:{low}] o; always_comb begin for (int k = {low}; k <= {high}; k++) begin v[k] = s[k*2 +: 2]; w[k] = s[k*2 +: 2]; end v[{e}] = y[1:0]; if ({inside}) w[{at}] = y[1:0]; for (int k = {low}; k <= {high}; k++) o[k] = v[k] != w[k]; end assign g = |o; assign h = 0;"


class Call:
    """calls of a function that counts how many times it runs, inside of an expression: they are as many as in the text"""
    says = ("does not count",)
    ports = {"a": "[7:0]", "b": "[3:0]", "c": ""}

    @staticmethod
    def one(r, n):
        calls = []

        def make(deep):
            """(expression, its bits); no operator that may leave an operand out for the standard too"""
            k = r.random()
            if not deep or k < 0.15:
                if r.random() < 0.6: calls.append(1); return r.choice([("f(a)", 8), ("g4(b)", 4), ("g4(a[3:0])", 4)])
                return r.choice([("a", 8), ("b", 4), ("8'hf0", 8), ("8'h0f", 8), ("4'h0", 4), ("16'h0100", 16), ("8'd3", 8), ("16'h0", 16), ("8'hff", 8)])
            a, w = make(deep - 1)
            if k < 0.3: return f"({a} {r.choice(['<<', '>>'])} {r.randrange(1, 9)})", w
            if k < 0.4: m = r.choice([4, 8, 12, 16]); return f"{m}'({a})", m
            if k < 0.45: return f"(~{a})", w
            if k < 0.5: return f"({r.choice('&|^')}{a})", 1
            b, z = make(deep - 1)
            if k < 0.7: return f"({a} {r.choice(['==', '!=', '<', '>', '<=', '>='])} {b})", 1
            if k < 0.75: return f"{{{a}, {b}}}", w + z
            return f"({a} {r.choice('&|&|&|^+-*')} {b})", max(w, z)
        e = make(3)[0]
        while not calls: e = make(3)[0]
        return f"logic [7:0] t; logic [15:0] v; function automatic [7:0] f(input [7:0] x); t = t + 1; return x; endfunction function automatic [3:0] g4(input [3:0] x); t = t + 1; return x; endfunction always_comb begin t = a; v = 16'({e}); g = t != a + 8'd{e.count('f(') + e.count('g4(')}; end assign h = 0;"


class Order:
    """a variable that the same statement reads and changes: written again with one piece at a time, from the left to the right"""
    says = ("what comes first", "does not count")
    ports = {"a": "[3:0]", "b": "[3:0]", "c": ""}

    @staticmethod
    def one(r, n):
        steps, count = [], [0]

        def keep(e): count[0] += 1; steps.append(f"k{count[0]} = {e};"); return f"k{count[0]}"

        def leaf():
            """(as it is written, the name of its value)"""
            k = r.randrange(9)
            if k < 3: return "t", keep("t")
            if k == 3: return "t++", (keep("t"), steps.append("t = t + 4'd1;"))[0]
            if k == 4: steps.append("t = t + 4'd1;"); return "++t", keep("t")
            if k == 5: x, v = leaf(); steps.append(f"t = {v};"); return f"put({x})", keep(f"{v} ^ 4'd5")
            if k == 6: return "get(1'b0)", keep("t + 4'd3")
            return r.choice([("a", "a"), ("b", "b"), ("4'd2", "4'd2")])

        def make(deep):
            if not deep or r.random() < 0.15: return leaf()
            k = r.randrange(4); (x, v), (y, w) = make(deep - 1), make(deep - 1)
            if k == 0: return f"two({x}, {y})", keep(f"{v} * 4'd3 + {w}")
            o = r.choice(["+", "-", "^", "&", "|"]); return f"({x} {o} {y})", keep(f"{v} {o} {w}")
        kind = r.randrange(6); x, v = make(r.choice([0, 1, 2])); first = "u = 0; m = 0;"
        if kind == 0: text, last = f"u = {x};", f"u = {v};"
        elif kind == 1: y, w = make(1); text, last = f"if ({x} < {y}) u = 1; else u = 2;", f"u = {v} < {w} ? 1 : 2;"
        elif kind == 2: y, w = make(1); text, last = f"give({x}, {y}, u);", f"u = {v} * 4'd3 - {w};"
        elif kind == 3:
            y, w = make(0); one = steps[:]; z, q = make(0); two = steps[len(one):]
            text = f"case ({x}) {y}: u = 1; {z}: u = 2; default: u = 3; endcase"; steps[:] = one; last = f"if ({v} == {w}) u = 1; else begin {' '.join(two)} if ({v} == {q}) u = 2; else u = 3; end"
        elif kind == 4: text, last = f"m[2'({x})] = b;", f"m[2'({v})] = b;"
        else: text, last = f"{{u, m[0]}} = {{{x}, a}};", f"u = {v}; m[0] = a;"
        temps = "".join(f"logic [3:0] k{k + 1}; " for k in range(count[0])); same = " ".join(steps)
        return ("logic [3:0] t, u, t1, u1; logic [3:0][3:0] m, m1; function [3:0] put(input [3:0] x); t = x; put = x ^ 4'd5; endfunction function [3:0] get(input x); get = t + 4'd3; endfunction "
                "function [3:0] two(input [3:0] x, input [3:0] y); two = x * 4'd3 + y; endfunction task give(input [3:0] x, input [3:0] y, output [3:0] z); z = x * 4'd3 - y; endtask "
                f"{temps}always @(a or b or c) begin t = a; {first} {text} t1 = t; u1 = u; m1 = m; t = a; {first} {same} {last} g = t != t1 || u != u1 || m != m1; end assign h = 0;")


KINDS = {x.__name__.lower(): x for x in (Inside, Array, List, Sign, Repeat, Index, Call, Order)}


def run(kind, seed):
    """(kind, seed, circuits where the two are not the same, how many have no remark: their text, remarks not needed)"""
    k, r, folder = KINDS[kind], random.Random(f"{kind}{seed}"), tempfile.mkdtemp(prefix="standard_"); one = lambda n, d: d if d.startswith("bit") else f"logic {d}"   # noqa: E731
    try:
        ports = ", ".join(f"input {one(n, d)} {n}" for n, d in k.ports.items()); lines = [f"module t{n}({ports}, output logic g, output h); {k.one(r, n)} endmodule" for n in range(EACH)]
        top = f"module top({ports}, output [{EACH - 1}:0] g, h); " + " ".join(f"t{n} i{n}({', '.join(k.ports)}, g[{n}], h[{n}]);" for n in range(EACH)) + " endmodule"; name = f"{folder}/t.sv"
        with open(name, "w") as f: f.write("\n".join([*lines, top]) + "\n")
        tree.verilator([name], "top", folder); t = tree.load(folder, ([name], "top", ()))
        noted = {int(x) - 1 for y in standard.against(t, False, EACH) if any(z in y for z in k.says) for x in re.findall(r"line (\d+)", y)}
        _, net = netlist.translate(t, check.periods(netlist.clocks_of(t)[0])[0], lambda: tree.divisions([name], "top"), False, True)
        noted |= {int(x.partition("line ")[2]) - 1 for p in net.edge + net.comb + net.initial if p.runner for y, where in p.runner.against.items() if any(z in y for z in k.says) for x in where if x.startswith("line ")}
        noted |= {int(x.partition(":")[0][5:]) - 1 for x in net.notes() if x.startswith("line ") and any(z in x for z in k.says)}
        g = net.g; by_name = {n.split(".")[-1]: v for v, n in net.names.items() if v in net.outputs}; both = [net.free.resolve(g.make("ref", EACH, (), (by_name[x], 0))) for x in "gh"]; found = 0
        for _ in range(VALUES):
            values, memo = {}, {}; leaf = lambda i, values=values: values.setdefault(i, r.getrandbits(g.width(i))); found |= g.compute(both[0], memo, leaf) ^ g.compute(both[1], memo, leaf)   # noqa: E731
        bad = {n for n in range(EACH) if found >> n & 1}; return kind, seed, len(bad), [lines[n] for n in sorted(bad - noted)], len(noted - bad)
    finally: shutil.rmtree(folder, ignore_errors=True)


def main(kind, first, last):
    todo = [(k, s) for k in (KINDS if kind == "all" else [kind]) for s in range(int(first), int(last) + 1)]; total = {}
    with ProcessPoolExecutor(4) as pool:
        for k, seed, bad, missed, more in pool.map(run, *zip(*todo)):
            n = total.setdefault(k, [0, 0, 0, 0]); n[0] += EACH; n[1] += bad; n[2] += len(missed); n[3] += more
            for x in missed: print(f"WITHOUT A REMARK {k} {seed} | {x}")
    for k, (n, bad, missed, more) in total.items(): print(f"COUNT standard {k} | {n} circuits, {bad} where Verilator does not do what the standard says, without a remark: {missed}; remarks not needed: {more}")
    sys.exit(any(x[2] for x in total.values()))


if __name__ == "__main__": main(*sys.argv[1:4])
