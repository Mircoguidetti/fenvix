"""Is there a remark wherever Verilator does not do what the standard says? Small circuits at random, in the forms where standard.py has to know it by itself; in each of them the same thing is written twice, the second time in a
way that leaves nothing to be decided (one comparison for each value, a copy of the array, all the elements one by one), so that the right value is known without another simulator, also for what no other simulator reads.
Usage: python3 standard_check.py KIND FIRST LAST: the seeds from FIRST to LAST. KIND: inside, array, list, sign, repeat, index, turn, call, order, place, name, path, cast, early, default, twice, truth, or all. Every circuit where the two are not the same must have the remark. Exit 1 if one has not.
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
import past_end
import standard
import tree

EACH = 100      # circuits in a file
VALUES = 1200   # inputs tried for each file


def literal(w, s, v): return f"{w}'{'s' if s else ''}h{v:x}"


class Inside:
    """`inside` and `case ... inside`: one == for each value, >= and <= for each range"""
    says = ("`inside`", "case ... inside", "`!(x inside {q})`")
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
        form = f"{e} inside {{{', '.join(items)}}}"; ok = " || ".join(right)
        text, ok = r.choice([(f"case ({e}) inside {', '.join(items)}: g = 1; default: g = 0; endcase", ok)] * 5 + [(f"g = {form};", ok)] * 2 + [(f"if ({form}) g = 1; else g = 0;", ok), (f"g = ({form}) ? 1 : 0;", ok), (f"g = !({form});", f"!({ok})"), (f"g = c && ({form});", f"c && ({ok})"), (f"g = {{{form}}} >> 0;", ok), (f"case (1'b1) {form}: g = 1; default: g = 0; endcase", ok)])   # also inside of something else
        return f"always_comb begin {text} end assign h = {ok};"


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
    def one(r, n): d, w, p, q = List.made(r); return f"{d} v; logic [{w - 1}:0] w; assign v = {p}; assign w = {q}; assign g = v != w; assign h = 0;"

    @staticmethod
    def made(r, fixed=False):
        """(a type, its bits, a list for it, the same bits in a row). fixed: made of numbers"""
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
            if t[0] == "vector" and not top and (t[1] == 1 or r.random() < 0.6): w = t[1]; m = r.randrange(1, w + 1); e = literal(m, 0, r.getrandbits(m)) if fixed else f"s[{r.randrange(12)} +: {m}]"; return e, f"{{{w - m}'b0, {e}}}" if w > m else e
            inside = [("vector", 1, False)] * t[1] if t[0] == "vector" else [t[3]] * t[1] if t[0] == "array" else t[1]; m = r.random()
            if m < 0.45: all_ = [value(x) for x in inside]; return "'{" + ", ".join(p for p, _ in all_) + "}", "{" + ", ".join(q for _, q in all_) + "}"
            e, w = r.choice([("1'd1" if fixed else f"s[{r.randrange(12)}]", 1), ("2'd1", 2)]); named = {k: value(x) for k, x in enumerate(inside) if m < 0.75 and r.random() < 0.5}
            key = lambda k: f"m{k}" if t[0] == "struct" else k if t[2] else len(inside) - 1 - k   # noqa: E731
            items = [f"{key(k)}: {p}" for k, (p, _) in named.items()]; r.shuffle(items)
            return "'{" + ", ".join([*items, f"default: {e}"]) + "}", "{" + ", ".join(named[k][1] if k in named else full(x, e, w) for k, x in enumerate(inside)) + "}"
        t = kind(3)
        while width(t) > 200 or t[0] == "vector" and t[1] == 1: t = kind(3)
        return declared(t, "").strip(), width(t), *value(t, True)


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
        if r.random() < 0.3:   # a `case` is one expression with its items
            a, s = make(2); b, z = make(2); bare = lambda e: e.replace("@", ""); full = lambda e: re.sub("@(.*?)@", lambda m: m[1] if s and z else f"$unsigned({m[1]})", e)   # noqa: E731
            return f"logic v; always_comb case ({bare(a)}) {bare(b)}: v = 1; default: v = 0; endcase wire w = {full(a)} == {full(b)}; assign g = v != w; assign h = 0;"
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
    says = ("an index with more bits", "past the end", "not all inside", "an index with a sign", "partly outside of it")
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
            if k < 0.6:   # a size, or a type, may have a name
                m = r.choice([2, 3, 4, 5]); kind = r.randrange(8); size = m if kind < 3 else [f"C{m}", f"(C{m} + 0)", f"$clog2({1 << m})", f"tu{m}", f"ts{m}"][kind - 3]; return f"{size}'({a})", m, s if kind < 6 else kind == 7
            if k < 0.68: return f"({a} {r.choice(['>>>', '>>', '<<'])} 1)", w, s
            if k < 0.75: return f"({r.choice('~-')}{a})", w, s
            if k < 0.8: return f"{{{a if a not in ('1',) else 'y'}}}", w if a != "1" else 4, 0
            b, z, d = make(deep - 1); return (f"(c ? {a} : {b})" if k < 0.87 else f"({a} {r.choice('+-+&|^')} {b})"), max(w, z), s and d
        if r.random() < 0.25:   # numbers
            low = r.randrange(4); high = low + r.randrange(2, 8); up = r.random() < 0.5; size = f"[{low}:{high}]" if up else f"[{high}:{low}]"; m = r.randrange(2, 5); a = r.randrange(max(0, low - 3), high + 3); b = a + m - 1; first, last = (a, b) if up else (b, a)
            text = r.choice([f"[{a} +: {m}]", f"[{b} -: {m}]", f"[{first}:{last}]"]); each = " ".join(f"w[{k}] = s[{16 + (b - k if up else k - a)}];" for k in range(a, b + 1) if low <= k <= high)
            return f"logic {size} v, w; always_comb begin v = s[{high - low}:0]; w = v; v{text} = s[16 +: {m}]; {each} end assign g = v != w; assign h = 0;"
        e, w, s = make(r.choice([0, 1, 1, 2])); kind = r.randrange(3); low, high = r.choice([(0, 7), (0, 7), (0, 15), (0, 4), (2, 6), (0, 3)])
        inside = f"n >= {low} && n <= {high}" if s else f"n >= 32'd{low} && n <= 32'd{high}"; at = f"{high.bit_length()}'($unsigned(n))"; head = "".join(f"localparam C{m} = {m}; typedef logic [C{m} - 1:0] tu{m}; typedef logic signed [{m - 1}:0] ts{m}; " for m in (2, 3, 4, 5)) + f"struct packed {{logic signed [3:0] i; logic [3:0] j;}} f; assign f = u; logic signed [2:0] z [2]; assign z[0] = p; assign z[1] = y[2:0]; wire {'signed ' * s}[{w - 1}:0] n = {e}; "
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


class Place:
    """the forms that Verilator changes, in all the places where a value may be given: an assignment, a port, an argument, what a function gives back, an element of a list, a parameter, the condition of a `generate`"""
    says = ("turned round", "a list of values", "default: ", "a power (**)", "`sum()`", "digits x", "less bits than it")
    ports = {"s": "[15:0]", "c": ""}

    @staticmethod
    def one(r, n):
        kind = r.choice(["bits", "list", "power", "sum", "x", "nested", "nested", "narrow", "narrow"]); fixed = kind == "x" or kind != "sum" and r.random() < 0.5; before = ""

        def some(m):
            """(m bits, as an expression; one by one, from the last)"""
            if fixed: v = r.getrandbits(m); return literal(m, 0, v), [f"1'b{v >> k & 1}" for k in range(m)]
            low = r.randrange(16 - m); return f"s[{low} +: {m}]", [f"s[{low + k}]" for k in range(m)]
        if kind == "bits":
            m = r.randrange(2, 7); k = r.choice([1, 1, 2, 3]); w = m + r.choice([0, 1, 4]); e, bits = some(m); parts = [bits[x:x + k] for x in range(0, m, k)]; up = r.random() < 0.8
            size, form = f"[{w - 1}:0]", f"{{{'<<' if up else '>>'}{k if k > 1 else ''}{{{e}}}}}"; right = "{" + ", ".join([*(x for p in (parts if up else parts[::-1]) for x in p[::-1]), *["1'b0"] * (w - m)]) + "}"
        elif kind == "list":
            w = r.randrange(2, 5); size = f"[0:{w - 1}]" if r.random() < 0.7 else f"[{w - 1}:0]"; one_ = [some(1)[1][0] for _ in range(w)]; k = r.randrange(w); right = "{" + ", ".join(one_) + "}"; form = f"'{{{', '.join(one_)}}}"
            if r.random() < 0.3: form = f"'{{{k if size[1] == '0' else w - 1 - k}: {one_[k]}, default: {one_[k - 1]}}}"; right = "{" + ", ".join(one_[k] if x == k else one_[k - 1] for x in range(w)) + "}"
        elif kind == "power":
            w = r.choice([8, 12, 16]); size = f"[{w - 1}:0]"; p = literal(3, 1, r.getrandbits(3)) if fixed else "$signed(s[2:0])"; u, _ = some(8); o = r.choice("+-^|"); q = r.choice(["2", "3"]); form, right = f"({u} {o} {p} ** {q})", f"{w}'({w}'({u}) {o} {w}'($unsigned({p})) ** {q})"
        elif kind == "sum":
            w = r.choice([1, 2, 4]); m = r.choice([w, w + 1, 8]); size = f"[{m - 1}:0]"; o = r.choice(["sum", "product"]); before = f"logic {f'[{w - 1}:0]' if w > 1 else ''} ar [3]; always_comb for (int k = 0; k < 3; k++) ar[k] = s[k*{w} +: {w}]; wire [{w - 1}:0] re = ar[0] {'+*'[o == 'product']} ar[1] {'+*'[o == 'product']} ar[2]; "; form, right = f"ar.{o}()", "re"
        elif kind == "nested": size, w, form, right = List.made(r, fixed)
        elif kind == "narrow":
            w = r.choice([6, 9, 16]); size = f"{r.choice(['', 'signed '])}[{w - 1}:0]"; sign = r.random() < 0.4; one_ = [literal(4, sign, r.getrandbits(4)) if fixed else f"{'$signed' * sign}(s[{r.randrange(12)} +: 4])" for _ in range(3)]; a, b, c = one_; x, y, z = (f"{w}'({q})" for q in one_)
            form = r.choice(["({0} + {1})", "({0} - {1})", "({0} * {1} + {2})", "(~{0})", "(-{0})", "({0} << 2)", "(({0} + {1}) >> 1)", "(({0} | {1}) + {2})", "({0} & ~{1})", "{0}"]); form, right = form.format(a, b, c), form.format(x, y, z)
        else: w = 1; size = "[0:0]"; form, right = f"(4'b1x0{r.randrange(2)} {r.choice(['==', '!='])} 4'b1000)", "1'b0"
        t = size if kind == "nested" else f"logic {size}"; places = ["assign", "port", "function", "task", "return", "element", "member", "choice", "if"] + ["local", "parameter", "position", "defparam", "inner", "generate"] * (2 if fixed else 0); place = r.choice(places); after = ""
        if place == "assign": text = f"assign v = {form};"
        elif place == "port": text = f"k{n} k(.i({form}), .o(v));"; after = f"endmodule module k{n}(input {t} i, output {t} o); assign o = i;"
        elif place == "function": text = f"function automatic {t} f(input {t} x); return x; endfunction always_comb v = f({form});"
        elif place == "task": text = f"task automatic f(input {t} x, output {t} y); y = x; endtask always_comb f({form}, v);"
        elif place == "return": text = f"function automatic {t} f(input x); if (x) return {form}; return {form}; endfunction always_comb v = f(c);"
        elif place == "element": text = f"typedef {t} e_t; e_t a [2]; assign a = '{{{form}, {form}}}; assign v = c ? a[0] : a[1];"
        elif place == "member": text = f"typedef struct packed {{{t} f; logic g;}} m_t; m_t a; assign a = '{{f: {form}, g: 1'b0}}; assign v = a.f;"
        elif place == "choice": text = f"assign v = c ? {form} : {form};"
        elif place == "if": text = f"{t} a; assign a = {form}; always_comb if (a == {right}) v = {right}; else v = ~{right};" if kind != "x" else f"always_comb if {form} v = 1; else v = 0;"
        elif place == "local": text = f"localparam {t} P = {form}; assign v = P;"
        elif place == "inner": text = f"typedef struct packed {{logic g; {t} f;}} m_t; k{n} #('{{1'b0, {form}}}) k(v);"; after = f"endmodule module k{n} #(parameter struct packed {{logic g; {t} f;}} P = 0)(output {t} o); assign o = P.f;"
        elif place == "generate": text = f"localparam {t} P = {form}; if (P == {right}) assign v = {right}; else assign v = ~{right};" if kind != "x" else f"if {form} assign v = 1; else assign v = 0;"
        else: text = f"k{n} k(v); defparam k.P = {form};" if place == "defparam" else f"k{n} #({f'.P({form})' if place == 'parameter' else form}) k(v);"; after = f"endmodule module k{n} #(parameter {t} P = 0)(output {t} o); assign o = P;"
        return f"{before}{t} v; logic [{w - 1}:0] w; {text} assign w = {right}; assign g = v != w; assign h = 0; {after}"


class Name:
    """values that come from a name (a package, a field of a struct, an `enum`, an array, a function, a cast), alone or in a sum, given to a parameter with a type or without, of a module or of an interface. The right value is worked out
    here: with all the bits of a parameter with a type; without a type the parameter has the width and the sign of what it is given"""
    says = ("less bits than it", "a parameter without a type", "a parameter with a type that is given", "a power (**)")
    ports = {"s": "[15:0]", "c": ""}

    @staticmethod
    def one(r, n):
        decl, there = [], []

        def leaf(k):
            """(text, width, sign, value) of a constant"""
            w = r.choice([1, 2, 3, 4, 8, 16]); sign = r.random() < 0.3; v = r.getrandbits(w); how = r.randrange(13); size = f"logic {'signed ' * sign}[{w - 1}:0]"; x = literal(w, sign, v); real = v - (v >> w - 1 << w if sign else 0); name = f"C{k}"
            if how == 0: decl.append(f"localparam {size} {name} = {x};"); return f"p{n}::{name}", w, sign, real
            if how == 1: decl.append(f"localparam {size} I{n}_{k} = {x};"); return f"I{n}_{k}", w, sign, real
            if how == 2: there.append(f"localparam {size} {name} = {x};"); return name, w, sign, real
            if how in (3, 4): (decl if how == 3 else there).append(f"typedef struct packed {{logic [2:0] a; {size} f; logic b;}} s{k}_t; localparam s{k}_t {name} = '{{a: 5, f: {x}, b: 1}};"); return (f"p{n}::" * (how == 3)) + f"{name}.f", w, sign, real
            if how == 5: decl.append(f"typedef enum {size} {{E{n}_{k} = {x}}} e{k}_t;"); return f"E{n}_{k}", w, sign, real
            if how == 6: decl.append(f"localparam logic [1:0][{w - 1}:0] {name} = {{{x}, {w}'d0}};"); return f"p{n}::{name}[1]", w, False, v
            if how == 7: there.append(f"localparam {size} {name} [2] = '{{{x}, {x}}};"); return f"{name}[{r.randrange(2)}]", w, sign, real
            if how == 8: decl.append(f"localparam logic [{w + 3}:0] {name} = {{2'd1, {w}'h{v:x}, 2'd2}};"); return f"p{n}::{name}[{w + 1}:2]", w, False, v
            if how == 9: decl.append(f"function automatic {size} f{k}(input int x); return x; endfunction"); return f"p{n}::f{k}({v})", w, sign, real
            if how == 10: return f"{w}'({real if real < 0 else v})", w, True, v - (v >> w - 1 << w)
            if how == 11: decl.append(f"typedef {size} t{k}_t;"); return f"p{n}::t{k}_t'({v})", w, sign, real
            return f"{{{w}'h{v:x}}}", w, False, v
        parts = [leaf(k) for k in range(r.choice([1, 2, 2]))]
        for k in range(len(parts)):   # another constant with the same name, that only its own block sees
            if any(f" C{k} " in x for x in there) and r.random() < 0.4: there.insert(r.choice([0, len(there)]), f"if (1) begin : other{k} localparam logic [{r.randrange(24)}:0] C{k} = {r.randrange(2)}; wire [31:0] z = C{k}; end")
        form = r.choice(["{0} + {1}", "{0} - {1}", "{0} * {1}", "{0} | {1}", "({0} + {1}) >> 1"] if len(parts) > 1 else ["{0}", "{0}", "{0}", "~{0}", "-{0}", "{0} << 1", "{0} >> 1", "{0} + 1"]); text = form.format(*(p[0] for p in parts))
        w = max(p[1] for p in parts); sign = all(p[2] for p in parts)
        if form == "{0} + 1": w = 32
        x, y = parts[0], parts[-1]; full = r.random() < 0.5; wide = r.choice([8, 16, 24, 32]) if full else w; m = max(w, wide); ones = (1 << m) - 1; a, b = ((p[3] if sign else p[3] & (1 << p[1]) - 1) & ones for p in (x, y))
        v = {"{0} + {1}": a + b, "{0} - {1}": a - b, "{0} * {1}": a * b, "{0} | {1}": a | b, "{0}": a, "~{0}": ~a, "-{0}": -a, "{0} << 1": a << 1, "{0} >> 1": a >> 1, "{0} + 1": a + 1}.get(form, 0) & ones if form[0] != "(" else (a + b & ones) >> 1
        v &= (1 << wide) - 1; default = r.choice([str(v)] * 2 + [str(v & (1 << w) - 1)] * full + ["0", "1", "32'd3"]) if v < 1 << 31 else "0"; kind = f"logic [{wide - 1}:0] " if full else ""; q = [text]; where = r.choice(["name", "place", "defparam", "iface"]); package = f"package p{n}; {' '.join(decl)} localparam int NOTHING{n} = 0; endpackage "
        show = f"{{4'd1, {w}'h{v:x}}}" if not full else f"{wide}'h{v:x}"; out = "{4'd1, P}" if not full else "P"
        given = "" if where == "defparam" else f"#({f'.P({q[0]})' if where != 'place' else q[0]})"; late = f"defparam k.P = {q[0]};" if where == "defparam" else ""
        inside = f"module k{n} #(parameter {kind}P = {default})(output [39:0] o, output m); assign o = {out}; assign m = P * 0 - 1 < 0;" if where != "iface" else f"interface k{n} #(parameter {kind}P = {default})(input c); wire [39:0] o = {out}; wire m = P * 0 - 1 < 0; endinterface module u{n}; "
        use = f"wire [39:0] o; wire m; k{n} {given} k(o, m); {late}" if where != "iface" else f"k{n} {given} k(c); wire [39:0] o = k.o; wire m = k.m;"
        return package, f"import p{n}::*; {' '.join(there)} {use} wire [39:0] e = {show}; assign g = o != e || m != 1'b{int(sign and not full)}; assign h = 0; endmodule {inside}"


class Path:
    """`unique if` with conditions that may be true together: a plain `if`; and an output of a task that some path does not write: the same task with an `inout`"""
    says = ("a `unique if`", "without `automatic`")
    ports = {"s": "[15:0]", "c": ""}

    @staticmethod
    def one(r, n):
        if r.random() < 0.4:
            low = r.randrange(12); x = f"s[{low} +: 2]"; form = [r.choice([*(f"{q} == {r.randrange(4)}" for q in (f"s[{low} +: 3]", f"s[{low} +: 4]", "a.q", "b.q", "one(s)", "two(s)")), "a.q[0]", "!b.q[0]", f"{x} == N1", f"{x} == N2", f"s[{low} +: 3] == N2", "c", f"s[{r.randrange(16)}]", f"!s[{low}]", f"s[{low}]", f"{x} == {r.randrange(4)}", f"{x} == {r.randrange(4)}", f"{x} == {r.randrange(4)}", f"{x} > {r.randrange(4)}", f"({x} == 1 || c)", f"({x} == 2 && c)"]) for _ in range(r.choice([2, 2, 3]))]
            text = " else ".join(f"if ({q}) v = {k + 1};" for k, q in enumerate(form)) + " else v = 7;" * (r.random() < 0.6); return f"module leaf{n}(input [1:0] d); wire [1:0] q = d; endmodule ", f"leaf{n} a(s[{low} +: 2]), b(s[{r.randrange(12)} +: 2]); localparam logic [1:0] N1 = 1, N2 = 2; function automatic [1:0] one(input [15:0] q); return q[{low} +: 2]; endfunction function automatic [1:0] two(input [15:0] q); return q[{low + 1} +: 2]; endfunction logic [2:0] v, w; always_comb begin v = 0; {r.choice(['unique', 'unique0'])} {text} end always_comb begin w = 0; {text.replace('v =', 'w =')} end assign g = v != w; assign h = 0;"
        def some(deep=2):
            k = r.randrange(10); full = r.choice(["y = x;", "y = ~x;", "y = x + 1;", "y = '1;"])
            if k < 2 or not deep: return full
            if k == 2: a = r.randrange(4); return f"y[{a}] = x[{r.randrange(4)}];"
            if k == 3: a = r.randrange(3); return f"y[{a} +: 2] = x[1:0];"
            if k == 4:
                a, b = r.randrange(2), r.randrange(2, 5); up = f"for (int i = {a}; i < {b}; i++)"
                return r.choice([f"{up} y[i] = x[3 - i];", f"for (int i = {a}; i < {b}; i += 2) y[i] = x[i];", f"for (int i = 3; i >= {a}; i--) y[i] = x[i];", f"{up} begin y[i] = 1; if (x[i]) break; end", f"{up} begin if (x[i]) continue; y[i] = 1; end", f"{up} begin y[i] = 0; if (x[i]) continue; y[i] = 1; end",
                    "for (int i = 0; i < x[2:0]; i++) y[i[1:0]] = 1;", f"for (int i = 0; i < 2; i++) for (int j = {a}; j < 2; j++) y[i * 2 + j] = x[j];", "for (int i = 0; i < 2; i++) y[i * 2 +: 2] = x[1:0];", "for (int i = 0; i < 2; i++) y[x[0] * 2 + i] = x[i];", "y[x[1:0]] = 1;", "for (int i = 0; i < 4; i++) if (i < 2) y[i] = 1; else y[i] = x[i];", "for (int i = 0; i < 4; i++) y[3 - i] = x[i];", f"y[3:1] = x[2:0]; y[{r.choice([0, 3])}] = 1;"])
            if k == 5: return f"if (x[{r.randrange(4)}]) begin {some(deep - 1)} end" + (f" else begin {some(deep - 1)} end" if r.random() < 0.6 else "")
            if k == 6: return f"case (x[1:0]) 0: begin {some(deep - 1)} end 1, 2: begin {some(deep - 1)} end {r.choice(['3', 'default', 'default'])}: begin {some(deep - 1)} end endcase" if r.random() < 0.6 else f"case (x[1:0]) 1: begin {some(deep - 1)} end 2: begin {some(deep - 1)} end endcase"
            if k == 7: return f"if (x[{r.randrange(4)}]) return; {some(deep - 1)}"
            if k == 8: return f"y = y ^ x; {some(deep - 1)}"
            return f"{some(deep - 1)} {some(deep - 1)}"
        body = f"if (f) begin y = x; end else begin {some()} end"
        return f"logic [3:0] a, v, w; task k(input f, input [3:0] x, output [3:0] y); {body} endtask task automatic m(input f, input [3:0] x, inout [3:0] y); {body} endtask always_comb begin k(1, s[3:0], a); k(0, s[7:4], v); end always_comb begin w = s[3:0]; m(0, s[7:4], w); end assign g = v != w; assign h = 0;"


class Cast:
    """`8'(...)` and `t'(...)` of something worked out from vectors with more dimensions, structs, values of an `enum`, pieces of them: the standard (6.24.1) says that it is what a variable of that size holds after it is assigned"""
    says = ("a cast to less bits", "a power (**)")
    ports = {"s": "[31:0]", "c": ""}
    TYPES = ("logic [3:0][7:0]", "logic signed [3:0][7:0]", "logic [1:0][3:0]", "logic [0:3][3:0]", "logic [1:0][1:0][7:0]", "struct packed {logic [11:0] h; logic [7:0] l;}", "struct packed signed {logic [3:0][3:0] h; logic l;}", "logic [15:0]", "logic signed [11:0]", "enum logic [15:0] {A = 0, B = 1}", "union packed {logic [1:0][7:0] h; logic [15:0] l;}")
    BITS = (32, 32, 8, 16, 32, 20, 17, 16, 12, 16, 16)

    @staticmethod
    def one(r, n):
        text = []; names = []
        for k in range(2):
            j = r.randrange(len(Cast.TYPES)); w, t = Cast.BITS[j], Cast.TYPES[j]; low = r.randrange(33 - w); sign = "signed" in t; text.append(f"typedef {t} t{k}; t{k} x{k}; assign x{k} = t{k}'(s[{low} +: {w}]); logic {'signed ' * sign}[{w - 1}:0] y{k}; assign y{k} = s[{low} +: {w}];"); names.append((f"x{k}", f"y{k}", sign))
            if t.count("][") == 1 and "{" not in t and r.random() < 0.4: a, b = map(int, t.split("][")[1][:-1].split(":")); m = a - b + 1; at = m if "[0:3]" not in t else 2 * m; names[-1] = f"x{k}[1]", f"y{k}[{at} +: {m}]", False
        size = r.choice([1, 3, 4, 8, 8, 12, 16, 24, 40]); form = r.choice(["{0} >> {n}", "{0} >>> {n}", "{0} / {k}", "{0} % {k}", "{0} + {1}", "{0} - {1}", "({0} + {1}) >> {n}", "({0} >> {n}) + {1}", "c ? {0} >> {n} : {1}", "{0} / ({1} | 1)", "~{0} >> {n}", "-{0}", "{0}", "{0} << {n}", "{0} * {1}", "({0} & {1}) >> {n}"])
        number_, by = r.choice(["2", "4", "9", "s[1:0]", "s[3:0]"]), r.choice(["3", "8'd7", "4'd5"])
        a, b = (form.format(names[0][z], names[1][z], n=number_, k=by) for z in (0, 1)); cast = r.choice([f"{size}'", "b_t'"])
        return f"{' '.join(text)} typedef logic [{size - 1}:0] b_t; b_t w; assign w = {b}; logic [39:0] v; assign v = {{{cast}({a})}}; assign g = v != w; assign h = 0;"


class Early:
    """what is worked out before the circuit is there: a function with a `casez`, writes near the end of something, sums, powers, `inside`, called for a parameter, a width, a `generate`; numbers without a size put side by side; names
    that come from two packages, or that are used before they are declared. The right value is worked out here"""
    says = ("worked out before", "`sum()`", "a power (**)", "`inside`", "case ... inside", "side by side", "imported after", "used before the declaration")
    ports = {"c": ""}

    @staticmethod
    def one(r, n):
        ones = lambda w: (1 << w) - 1; turn = lambda x, w: x - (x >> w - 1 << w); outside = f"package p{n}; localparam int NOTHING{n} = 0; endpackage "; how = r.choice(["casez", "write", "array", "read", "sum", "power", "inside", "joined", "import", "late", "plain"])   # noqa: E731
        if how == "joined":
            size = {f"A{k}": r.choice([None, None, 8, 16]) for k in range(3)}; value = {k: r.randrange(200) for k in size}; there = " ".join(f"{r.choice(['parameter', 'localparam'])} {k} = {value[k] if w is None else literal(w, False, value[k])};" for k, w in size.items())
            items = [r.choice(list(size)) for _ in range(r.choice([1, 2, 3, 4]))]; text = "{" + ", ".join(items) + "}"; v = 0
            for x in items: v = v << (size[x] or 32) | value[x]
            if len(items) == 1 and r.random() < 0.7: k = r.randrange(1, 4); text = f"{{{k}{text}}}"; v = sum(v << (size[items[0]] or 32) * j for j in range(k))
            if r.random() < 0.3: text = f"{{{text}, 8'h5a}}"; v = v << 8 | 0x5a
            return outside, f"{there} localparam T = {text}; wire [159:0] o = T; assign g = o != 160'h{v:x}; assign h = 0;"
        if how == "import":
            a, b, w, z = r.randrange(99), r.randrange(100, 200), r.choice([4, 8, 16]), r.choice([5, 9, 12]); inner = r.random() < 0.3; first, last = (f"import p{n}::*;", f"import q{n}::W;"); order = [first, last] if r.random() < 0.7 else [last, first]; use = "wire [W-1:0] o = '1;"
            return outside.replace("endpackage", f"localparam int W = {w}; localparam int V = {a}; endpackage") + f"package q{n}; localparam int W = {z}; localparam int V = {b}; endpackage ", (f"{order[0]} if (1) begin : k {order[1]} {use} assign g = 32'(o) != 32'd{ones(z if order[1] == last else z if order[0] == last and False else w)}; end" if inner and order[1] == last else f"{' '.join(order)} {use} assign g = 32'(o) != 32'd{ones(z)};") + " assign h = 0;"
        if how == "late": a, b = r.randrange(1, 9), r.randrange(10, 20); early = r.random() < 0.5; mine = r.choice([f"localparam int W{n} = {b};", f"typedef enum int {{W{n} = {b}, V{n}}} e{n}_t;", f"import p{n}::*;", f"import p{n}::W{n};"]); outside = outside.replace("endpackage", f"localparam int W{n} = {b}; endpackage"); use = f"wire [31:0] o = W{n} + 1;"; return outside, f"localparam int W{n} = {a}; if (1) begin : k {use if early else mine} {mine if early else use} assign g = o != {(a if early else b) + 1}; end assign h = 0;"
        w = r.choice([4, 5, 6, 8]); x = r.getrandbits(w); out = 16
        if how == "casez":
            items, v = [], None
            for k in range(r.choice([1, 2, 3, 4])):
                digits = "".join(r.choice("01??") if r.random() < 0.8 else str(x >> w - 1 - j & 1) for j in range(w)) if r.random() < 0.6 else f"{r.choice([x, r.getrandbits(w)]):0{w}b}"
                items.append(f"{w}'b{digits}: f = {k + 1};"); v = k + 1 if v is None and all(d in "?" + str(x >> w - 1 - j & 1) for j, d in enumerate(digits)) else v
            body = f"{r.choice(['casez (x)', 'casez (x)', 'casex (x)', 'case (x) inside', 'case (x) inside'])} {' '.join(items)} default: f = 9; endcase"; v = v or 9
        elif how == "read":
            m = r.choice([3, 4, 5, 8]); start, rounds, k = r.randrange(-1, m + 1), r.randrange(1, m + 1), r.getrandbits(m); w = 8; v = sum(k >> i & 1 for i in range(start, start + rounds) if 0 <= i < m); guard = r.choice(["", "", f"i < {m} && i >= 0 && "])
            body = f"logic [{m - 1}:0] v; v = {k}; f = 0; for (int i = {start}; i < {start + rounds}; i++) if ({guard}v[i]) f = f + 1;"
        elif how in ("write", "array"):
            m = r.choice([3, 4, 5, 8]); start, step, rounds = r.randrange(m + 2), r.choice([1, 1, 1, 2, -1]), r.randrange(1, m + 1); v = [0] * m
            for i in range(rounds):
                if 0 <= start + i * step < m: v[start + i * step] = i + 1 if how == "array" else 1
            to = f"i * {step} + {start}" if step != -1 else f"{start} - i"; guard = r.choice(["", "", f"if ({to} < {m} && {to} >= 0) "]); bound = r.choice([str(rounds), "x"]); x = rounds if bound == "x" else x; w = 8
            if how == "write": body = f"logic [{m - 1}:0] v; v = 0; for (int i = 0; i < {bound}; i++) {guard}v[{to}] = 1; f = v;"; v = sum(b << k for k, b in enumerate(v))
            else: body = f"logic [3:0] v [{m}]; for (int k = 0; k < {m}; k++) v[k] = 0; for (int i = 0; i < {bound}; i++) {guard}v[{to}] = 4'(i + 1); f = 0; for (int k = {m - 1}; k >= 0; k--) f = f << 4 | v[k];"; out = 32; v = sum(b << 4 * k for k, b in enumerate(v))
        elif how == "sum": m = r.choice([2, 3, 4]); values = [r.getrandbits(w) for _ in range(m)]; body = f"logic [{w - 1}:0] v [{m}]; {' '.join(f'v[{k}] = {q};' for k, q in enumerate(values))} f = v.sum();"; v = sum(values) & ones(w)
        elif how == "power": u, sign = r.getrandbits(w), r.random() < 0.7; body = f"logic {'signed ' * sign}[{w - 1}:0] s; logic {'signed ' * r.choice([0, 0, sign])}[{w - 1}:0] u; s = x; u = {u}; f = u + s ** 2;"; both = "logic signed" in body.split(";")[1]; v = ((turn(u, w) if both else u) + (turn(x, w) if sign and both else x) ** 2) & ones(16)
        elif how == "inside":
            sign = r.random() < 0.6; values = [(q := r.choice([w, w + 1, w - 1]), r.choice(["", "s"]), r.choice([x & ones(q), r.getrandbits(q)])) for _ in range(r.choice([1, 2, 3]))]; found = False
            for q, z, k in values: m = max(q, w); found |= ((turn(x, w) if sign and z else x) & ones(m)) == ((turn(k, q) if sign and z else k) & ones(m))
            body = f"logic {'signed ' * sign}[{w - 1}:0] s; s = x; f = s inside {{{', '.join(f'{q}{chr(39)}{z}d{k}' for q, z, k in values)}}};"; v = int(found)
        else: k = r.randrange(1, 6); body = r.choice([f"f = 0; while (x > {k}) begin f = f + 1; x = x >> 1; end", f"f = 0; for (int i = 0; i < {w}; i++) f = f + x[i];"]); v = bin(x).count("1") if "x[i]" in body else next(j for j in range(99) if x >> j <= k)
        name = r.choice([f"p{n}::f", "f"]); named = r.random() < 0.3; text = f"function automatic logic [{out - 1}:0] f({'input logic [7:0] pad, ' * named}input logic [{w - 1}:0] x); {body} endfunction"; call = f"{name}(.x({x}), .pad(1))" if named else f"{name}({x})"; before = outside.replace("endpackage", f"{text} endpackage") if name != "f" else outside; text = "" if name != "f" else text
        there = r.choice([f"localparam logic [31:0] K = {call}; assign g = K != {v};", f"if ({call} == {v}) assign g = 0; else assign g = 1;", f"localparam logic [31:0] K [2] = '{{{call}, 0}}; assign g = K[c] != (c ? 0 : {v});", f"k{n} #(.P({call})) k(g);", *([f"wire [{call}:0] o = '1; assign g = 64'(o) != 64'd{(1 << v + 1) - 1};"] if v < 40 and how != 'array' else [])])
        after = f" endmodule module k{n} #(parameter int P = 7000)(output g); assign g = P != {v};" if there.startswith("k") else ""
        return before, f"{text} {there} assign h = 0;{after}"


class Default:
    """a parameter that is given a value that looks like its default (the same bits on another width, with a sign or without, '1, a number less than 0), in one of two places with another one: it is worth what it is given"""
    says = ("less bits than it", "a parameter without a type", "a parameter with a type that is given", "a parameter with a type and '1")
    ports = {"s": "[15:0]", "c": ""}

    @staticmethod
    def one(r, n):
        wide, signed = r.choice([(4, False), (8, False), (8, True), (16, False), (16, True), (32, False), (32, True), (40, False), (64, False), (64, True)]); full = r.random() < 0.7; top = r.randrange(1, 9); bits = r.choice([1 << top - 1, (1 << top) - 1, r.getrandbits(top)]); there = []

        def write(k):
            """(text, width, sign, value) of a constant with those bits, or with some more"""
            w = r.choice([top, top, top + 1, 8, 16, 32]); v = r.choice([bits & (1 << w) - 1] * 3 + [-1 & (1 << w) - 1]); sign = r.random() < 0.5; how = r.randrange(9); v = v - (v >> w - 1 << w) if sign else v; plain = literal(w, sign, v & (1 << w) - 1)
            if how == 0 and full: return "'1", wide, False, (1 << wide) - 1
            if how == 1 and 0 <= v < 1 << 31: return f"{v}", 32, True, v
            if how == 2 and v < 0: return f"-{-v}", 32, True, v
            if how == 3 and v < 0 and w < 32: return f"-{w}'sd{-v}", w, True, v
            if how == 4 and 0 <= v: return f"'h{v:x}", 32, False, v
            if how == 5: there.append(f"localparam logic {'signed ' * sign}[{w - 1}:0] C{k} = {plain};"); return f"C{k}", w, sign, v
            if how == 6: return f"({plain})", w, sign, v
            if how == 7: return f"{plain} + {w}'{'s' * sign}d0", w, sign, v
            return plain, w, sign, v
        (d, *_), (x, w, sign, v) = write(0), write(1); kind = r.choice([f"logic {'signed ' * signed}[{wide - 1}:0] "] * 2 + [{(32, True): "int ", (8, True): "byte ", (64, True): "longint "}.get((wide, signed), f"bit {'signed ' * signed}[{wide - 1}:0] ")]) if full else ""
        width, less = (wide, signed) if full else (w, sign); e = v & (1 << width) - 1; e |= (1 << 80) - (1 << width) if less and e >> width - 1 else 0; decl = [x for x in there if " C0 " in x]; mine = [x for x in there if " C1 " in x]
        return f"package p{n}; {' '.join(decl)} localparam int NOTHING{n} = 0; endpackage ", f"{' '.join(mine)} wire [79:0] o; k{n} #(.P({x})) k(o); assign g = o != 80'h{e:x}; assign h = 0; endmodule module k{n} import p{n}::*; #(parameter {kind}P = {d})(output [79:0] o); assign o = {{{{80{{P < 0}}}}, P}};"


class Twice:
    """the same function written twice, or the same expression: one of the two is also worked out before the circuit is there (for a parameter, the condition of a `generate`), the other one only while the circuit runs. They have to be the same"""
    says = ("worked out before", "`sum()`", "a power (**)", "`inside`", "case ... inside", "a `repeat`", "a cast to", "less bits than it", "past the end")
    ports = {"x": "[15:0]", "b": "signed [7:0]", "n": "[2:0]"}

    @staticmethod
    def one(r, n):
        def leaf(sign):
            return r.choice(["b", "b", "b", "s", f"-{r.randrange(2, 9)}'sd{r.randrange(1, 9)}" if False else f"-4'sd{r.randrange(1, 8)}", f"8'sd{r.randrange(100)}"] if sign else ["x", "x", "x[7:0]", "x[15:8]", "n", "r", "b[6:0]", f"8'd{r.getrandbits(8)}", f"16'h{r.getrandbits(16):x}"])

        def part(deep, sign):
            """an expression, with a sign or without"""
            k = r.randrange(12) if deep else 0; e = lambda s=sign: part(deep - 1, s)   # noqa: E731
            if k < 3: return leaf(sign)
            if k == 3: return f"({e()} {r.choice(['+', '-', '*', '&', '|', '^'])} {e()})"
            if k == 4: return f"({e()} {r.choice(['>>>', '>>>', '<<', '>>'])} {r.choice(['1', '2', '3', 'n'])})"
            if k == 5: return f"({e()} {r.choice('/%')} {r.choice(['3', '4', '7'])})" if sign else f"({e()} {r.choice('/%')} 8'd{r.choice([3, 7, 10])})"
            if k in (6, 7, 8): return f"{r.choice([8, 12, 16, 16, 16, 32])}'({e()})" if k > 6 or sign else f"{r.choice([8, 16, 16, 32])}'({e(True)})"
            if k == 9: return f"({test(deep - 1)} ? {e()} : {e()})"
            if k == 10: return r.choice(["-", "~"]) + f"({e()})"
            return f"$signed({e(False)})" if sign else r.choice([f"$unsigned({e(True)})", f"{{{e(False)}}}", f"16'({e(True)})"])

        def test(deep):
            k = r.randrange(8); sign = r.random() < 0.5
            if k < 3: return f"({part(deep, sign)} {r.choice(['<', '>', '<=', '>=', '==', '!='])} {part(deep, sign)})"
            if k == 3: return f"({r.choice(['b', 's'])} inside {{[-{r.randrange(1, 40)}:{r.randrange(1, 90)}]}})"
            if k == 4: return f"(x[7:0] inside {{[{r.randrange(100)}:{r.randrange(100, 256)}], 8'h{r.getrandbits(8):x}}})"
            if k == 5: return f"(n inside {{3'd{r.randrange(8)}, 3'b{r.choice('01?')}{r.choice('01')}?}})"
            return r.choice(["x[3]", "b[7]", "(b < 0)", "!(b < 5)", "(&x[2:0])", "(x[1] && b > 3)"])

        def some(deep):
            k = r.randrange(13); e = part(2, r.random() < 0.3)
            if k < 3: return f"r = {part(3, r.random() < 0.2)};"
            if k == 3: return f"r {r.choice(['+=', '-=', '^=', '|='])} {r.choice([e, f'{r.choice([8, 12, 16])}' + chr(39) + f'({part(1, True)})'])};"
            if k == 4: return f"s = {part(2, r.random() < 0.7)};"
            if k == 5: return f"r[{r.choice(['7:0', '11:4', 'n +: 4', 'n + 8'])}] = {e};"
            if k == 6: return f"m[n[0]] = {e}; r = r ^ {r.choice(['m[0]', 'm[1]', '16' + chr(39) + '(m[0] >>> 1)'])};"
            if not deep: return f"r = r + {e};"
            if k == 7: return f"if ({test(1)}) begin {some(deep - 1)} end else begin {some(deep - 1)} end"
            digits = lambda: f"3'b{''.join(r.choice('01?') for _ in range(3))}"   # noqa: E731
            if k == 8: return f"casez (n) {digits()}: begin {some(deep - 1)} end {digits()}: r = r + 1; default: r = ~r; endcase"
            if k == 9: return f"case (n) inside {digits()}: begin {some(deep - 1)} end [3'd{r.randrange(3)}:3'd{r.randrange(3, 8)}]: r = r + 1; default: r = ~r; endcase"
            if k == 10: return f"for (int i = 0; i < {r.choice(['3', 'n', '4'])}; i++) begin {some(deep - 1)} r = r + 16'(i); end"
            if k == 11: return f"repeat ({r.choice(['n', '3', 'n + 3' + chr(39) + 'd1', 'n[1:0]'])}) begin {some(deep - 1)} end"
            return f"case ({r.choice(['b', 's', 'x[1:0]', '1' + chr(39) + 'b1'])}) {r.choice(['0', '1', '-1'])}: begin {some(deep - 1)} end {r.choice(['2', '3'])}: r = r - 1; default: ; endcase" if r.random() < 0.7 else f"if ({test(1)}) return {e}; {some(deep - 1)}"
        a, b, c = r.getrandbits(16), r.getrandbits(8), r.getrandbits(3); package = f"package p{n}; localparam int NOTHING{n} = 0; endpackage "
        if r.random() < 0.25:   # an expression
            e = part(3, r.random() < 0.2).replace("$signed", "signed'").replace("$unsigned", "unsigned'"); t = test(2) if r.random() < 0.5 else f"({e} {r.choice(['<', '>', '=='])} {part(1, False)})"; local = f"localparam logic [15:0] x = 16'h{a:x}; localparam logic signed [7:0] b = 8'sh{b:x}; localparam logic [2:0] n = {c}; localparam logic [15:0] r = 16'h{a ^ 0x5a5a:x}; localparam logic signed [11:0] s = 12'sh{a >> 3 & 0xfff:x};"
            wires = f"wire [15:0] x = 16'h{a:x}; wire signed [7:0] b = 8'sh{b:x}; wire [2:0] n = {c}; wire [15:0] r = 16'h{a ^ 0x5a5a:x}; wire signed [11:0] s = 12'sh{a >> 3 & 0xfff:x};"
            early = r.choice([f"if ({t}) assign v = 1; else assign v = 0;", f"case ({t}) 1: assign v = 1; default: assign v = 0; endcase", f"localparam logic K = {t}; assign v = K;", f"localparam K = {t} ? 5 : 6; assign v = K == 5;"])
            return package, f"wire v, w; if (1) begin : early {local} {early} end if (1) begin : late {wires} assign w = {t}; end assign g = v != w; assign h = 0;"
        body = " ".join(some(2) for _ in range(r.choice([1, 1, 1, 2, 3]))); of = lambda name: f"function automatic logic [15:0] {name}(input logic [15:0] x, input logic signed [7:0] b, input logic [2:0] n); logic [15:0] r; logic signed [11:0] s; logic signed [7:0] m [2]; r = 16'h1234; s = -5; m[0] = 3; m[1] = -3; {body} return r; endfunction"   # noqa: E731
        call = f"{r.choice(['e'])}(16'h{a:x}, 8'sh{b:x}, 3'd{c})"; early = r.choice([f"localparam logic [15:0] K = {call};", f"localparam logic [15:0] K = {call};", f"wire [15:0] K; if ({call} > 16'h8000) assign K = {call}; else assign K = {call};"]); late = f"wire [15:0] y = 16'h{a:x}; wire signed [7:0] z = 8'sh{b:x}; wire [2:0] m = {c};"
        return package, f"{of('e')} {of('l')} {early} {late} assign g = {r.choice(['e(x, b, n) != l(x, b, n)', 'K != l(y, z, m)', 'K != l(y, z, m) || e(x, b, n) != l(x, b, n)'])}; assign h = 0;"


class Truth:
    """something that is true or false (`inside`, ==?, !=?, ===, a comparison, a reduction, $onehot, ->), alone or put together with another one, in every place where the language asks for that. The right value is a wire of its own, written with
    == and >= only"""
    says = ("`inside`", "case ... inside", "`!(x inside {q})`", "=== or !==", "worked out before", "loses its sign", "their sign")
    ports = {"x": "bit [3:0]", "y": "bit signed [3:0]", "p": "bit [3:0]", "q": "bit signed [3:0]", "i": "bit signed [31:0]", "l": "[3:0]", "c": ""}

    @staticmethod
    def one(r, n):
        def form():
            a = r.choice("xxyyl"); sign = a == "y"; b = r.choice("qq" if sign else "pp"); k = r.randrange(16); u = r.randrange(6); v = r.randrange(6, 15); low = r.randrange(1, 7); up = r.randrange(7)
            ranged = (f"[-{low}:{up}]", f"({a} >= -{low} && {a} <= {up})") if sign else (f"[{u}:{v}]", f"({a} >= {u} && {a} <= {v})"); one = (f"{b}", f"({a} == {b})"); two = (f"4'{'s' * sign}d{up}", f"({a} == {up})"); wild = "".join(r.choice("01??") for _ in range(4)); mask = "".join("0" if z == "?" else "1" for z in wild); fits = f"(({'$unsigned(y)' if sign else a} & 4'b{mask}) == 4'b{wild.replace('?', '0')})"
            if k < 6: chosen = r.sample([ranged, one, two] + ([] if sign else [(f"4'b{wild}", fits)]), r.choice([1, 1, 2, 3])); return f"({a} inside {{{', '.join(z for z, _ in chosen)}}})", "(" + " || ".join(z for _, z in chosen) + ")"
            if k == 6: return f"({a} ==? {b})", f"({a} == {b})"
            if k == 7: return f"({a} !=? {b})", f"({a} != {b})"
            if k == 8: o = r.choice(["==?", "!=?"]); return f"({'x' if sign else a} {o} 4'b{wild})", ("!" * (o[0] == "!")) + fits.replace("$unsigned(y)", "x")
            if k == 9: o = r.choice(["===", "!=="]); return f"({a} {o} {b})", f"({a} {o[:2]} {b})"
            if k == 10: o = r.choice(["<", ">=", "<=", ">"]); return f"({a} {o} {b})", f"({a} {o} {b})"
            if k == 11: return f"$onehot({a})", f"(({a}[0] + 32'd0) + {a}[1] + {a}[2] + {a}[3] == 1)"
            if k == 12: return r.choice([(f"(&{a})", f"({a}[0] && {a}[1] && {a}[2] && {a}[3])"), (f"(^{a})", f"({a}[0] != {a}[1] != {a}[2] != {a}[3])"), (f"(~|{a})", f"({a}[3:0] == 4'd0)")])
            if k == 13: o = r.choice(["->", "<->"]); return f"(c {o} ({a} == {b}))", f"(!c || ({a} == {b}))" if o == "->" else f"(c ? {a} == {b} : {a} != {b})"
            if k == 14: return f"$countones({a}) > {r.randrange(1)}", f"({a}[3:0] != 4'd0)"
            return f"$onehot0({a})", f"(({a}[0] + 32'd0) + {a}[1] + {a}[2] + {a}[3] <= 1)"
        e, right = form()
        if r.random() < 0.3: (f, more), o = form(), r.choice(["&&", "||", "&", "|", "^", "!="]); e, right = f"({e}) {o} ({f})", f"({right}) {o.replace('^', '!=')} ({more})"
        place = r.randrange(26); more = ""
        if r.random() < 0.3: e, right = r.choice(["!", "!" if place in (11, 15) else "~"]) + f"({e})", f"({right}) == 0"   # next to a number of 32 bits a ~ is another thing
        text = [f"assign v = {e};", f"always_comb if ({e}) v = 1; else v = 0;", f"always_comb if ({e}) v = 0; else v = 1;", f"always_comb begin v = 0; if ({e}) v = 1; end", f"always_comb begin v = 1; if ({e}) begin end else v = 0; end", f"assign v = ({e}) ? 1 : 0;", f"assign v = ({e}) ? 1'b0 : 1'b1;", f"assign v = ({e}) ? 1'b1 : c;", f"assign v = ({e}) ? c : 1'b1;",
            f"assign v = ({e}) ? c : 1'b0;", f"assign v = ({e}) ? 1'b0 : c;", f"assign v = ({e}) == 0;", f"assign v = ({e}) ^ 1'b1;", f"assign v = ({e}) ^ c;", f"always_comb case (1'b1) {e}: v = 1; default: v = 0; endcase", f"always_comb case ({e}) 0: v = 1; default: v = 0; endcase", f"always_comb begin v = 0; for (int k = 0; k < 1 && ({e}); k++) v = 1; end", f"always_comb begin automatic int k = 0; while (k < 2 && !({e})) k++; v = k == 0; end",
            f"function automatic logic f(input bit z); return {e}; endfunction assign v = f(c);", f"function automatic logic f(input bit z); return z; endfunction assign v = f({e});", f"k{n} k(.a({e}), .b(v));", f"wire [2:0] z = {{1'b1, ({e}), 1'b0}}; assign v = z[1];", f"wire [1:0] z = {{2{{({e})}}}}; assign v = z[1] & z[0];", f"assign v = {{31'd0, ({e})}} + 32'd1 == 32'd2;", f"always_comb unique if ({e}) v = 1; else v = 0;", f"wire [7:0] z = ({e}) ? 8'd0 : 8'd1; assign v = z[0];"][place]
        if place in (2, 6, 11, 12, 15, 25): right = f"!({right})"   # the opposite
        if place in (7, 8, 9, 10, 13): right = [f"({right}) || c", f"!({right}) || c", f"({right}) && c", f"!({right}) && c", f"({right}) != c"][(7, 8, 9, 10, 13).index(place)]
        if place == 20: more = f" endmodule module k{n}(input a, output b); assign b = a;"
        return f"logic v; {text} wire w; assign w = {right}; assign g = v != w; assign h = 0;{more}"


class Turn:
    """a write inside of the loops of a function, at a position that only depends on their rounds: Verilator unrolls them, and the index is already cut in the tree that is translated"""
    says = Index.says
    ports = {"y": "[7:0]", "s": "[15:0]", "c": ""}

    @staticmethod
    def one(r, n):
        many = r.choice([5, 8, 8, 8, 12, 16]); wide = r.choice([1, 1, 2, 4]) if many < 9 else 1; first, last, step = r.choice([(0, many, "i++"), (0, many // 2, "i++"), (0, many + 1, "i++"), (1, many, "i += 2"), (0, many, "i += 2")]); down = r.random() < 0.3
        loop = f"for (int i = {last - 1}; i >= {first}; i--)" if down else f"for (int i = {first}; i < {last}; {step})"; outer = r.choice(["", "", f"for (int j = {many // 2}; j > 0; j {r.choice(['/= 2', '= j >> 1', '-= 3'])}) ", "for (int j = 0; j < 2; j++) "]); j = "j" if outer else "2"
        at = r.choice(["i", "i", "k", f"i + {j}", f"i ^ {j}", f"i | {j}", "2 * i", "2 * i + 1", f"i * {j}", f"i % {j if j == '2' else '3'}", "i / 2", f"{many - 1} - i", "i - 1", "k + 1", "i + k", "$bits(y) - 1 - i", "3'(i)", "4'(i)", "unsigned'(3'(i))"])
        guard = r.choice(["", "", f"if ((i & {j}) == 0) ", "if (y[i % 8]) ", f"if ({at} < {many}) ", "if (i == 3) continue; else ", "if (i > 5) break; else " if not down else ""]); then = r.choice(["k++;", "k++;", "k += 2;", "if (y[0]) k++;", "k = i;", "if (i[0]) k++;"])
        size = f"[{many - 1}:0]" + f"[{wide - 1}:0]" * (wide > 1); form = r.choice([f"logic {size} v, w;", f"logic {size} v, w;", f"logic {f'[{wide - 1}:0] ' * (wide > 1)}v [{many}], w [{many}];"]); value = "s[i % 8 +: " + f"{wide}]"
        clear = f"for (int q = 0; q < {many}; q++) begin v[q] = 0; w[q] = 0; end"; end = f"f = 0; for (int q = 0; q < {many}; q++) if (v[q] != w[q]) f = 1;"
        return f"function automatic logic f(input [7:0] y, input [15:0] s, input c); {form} int k, m; k = 0; {clear} {outer}{loop} begin {guard}begin m = {at}; v[{at}] = {value}; if (m >= 0 && m < {many}) w[m] = {value}; end {then} end {end} endfunction assign g = f(y, s, c); assign h = 0;"


KINDS = {x.__name__.lower(): x for x in (Inside, Array, List, Sign, Repeat, Index, Turn, Call, Order, Place, Name, Path, Cast, Early, Default, Twice, Truth)}


def run(kind, seed):
    """(kind, seed, circuits where the two are not the same, how many have no remark: their text, remarks not needed, circuits that Verilator refuses, or the translator)"""
    refused = set(); k, r, folder = KINDS[kind], random.Random(f"{kind}{seed}"), tempfile.mkdtemp(prefix="standard_"); one = lambda n, d: d if d.startswith("bit") else f"logic {d}"   # noqa: E731
    try:
        ports = ", ".join(f"input {one(n, d)} {n}" for n, d in k.ports.items()); made = [x if isinstance(x := k.one(r, n), tuple) else ("", x) for n in range(EACH)]   # what comes before the module, what is inside of it
        lines = [f"{before}module t{n}({ports}, output logic g, output h); {x} endmodule" for n, (before, x) in enumerate(made)]
        top = f"module top({ports}, output [{EACH - 1}:0] g, h); " + " ".join(f"t{n} i{n}({', '.join(k.ports)}, g[{n}], h[{n}]);" for n in range(EACH)) + " endmodule"; name = f"{folder}/t.sv"
        while True:
            with open(name, "w") as f: f.write("\n".join([*lines, top]) + "\n")
            try: tree.verilator([name], "top", folder); t = tree.load(folder, ([name], "top", ())); _, net = netlist.translate(t, check.periods(netlist.clocks_of(t)[0])[0], lambda: tree.divisions([name], "top"), False, True); break
            except (tree.NoReference, tree.Stop) as e:   # without that circuit, or without all of them if it does not say which one
                bad = int(m[1]) - 1 if (m := re.search(r"(?:/t\.sv:|^line )(\d+):", str(e))) else EACH
                if bad >= EACH: return kind, seed, 0, [], 0, EACH
                refused.add(bad); lines[bad] = f"module t{bad}({ports}, output logic g, output h); assign g = 0; assign h = 0; endmodule"
        noted = {int(x) - 1 for y in standard.against(t, False, EACH) if any(z in y for z in k.says) for x in re.findall(r"line (\d+)", y)}
        noted |= {int(x.partition("line ")[2]) - 1 for p in net.edge + net.comb + net.initial if p.runner for y, where in p.runner.against.items() if any(z in y for z in k.says) for x in where if x.startswith("line ")}
        noted |= {int(x.partition(":")[0][5:]) - 1 for x in net.notes() if x.startswith("line ") and any(z in x for z in k.says)}
        g = net.g; by_name = {n.split(".")[-1]: v for v, n in net.names.items() if v in net.outputs}; both = [net.free.resolve(g.make("ref", EACH, (), (by_name[x], 0))) for x in "gh"]; found = 0
        for _ in range(VALUES):
            values, memo = {}, {}; leaf = lambda i, values=values: values.setdefault(i, r.getrandbits(g.width(i))); found |= g.compute(both[0], memo, leaf) ^ g.compute(both[1], memo, leaf)   # noqa: E731
        bad = {n for n in range(EACH) if found >> n & 1}; return kind, seed, len(bad), [lines[n] for n in sorted(bad - noted)], len(noted - bad), len(refused)
    except tree.NoReference: return kind, seed, 0, [], 0, EACH   # with some positions past the end Verilator, with its usual options, takes all the memory that there is: see past_end.py
    finally: shutil.rmtree(folder, ignore_errors=True)


def main(kind, first, last):
    todo = [(k, s) for k in (KINDS if kind == "all" else [kind]) for s in range(int(first), int(last) + 1)]; total = {}
    with ProcessPoolExecutor(4, initializer=past_end.limited) as pool:
        for k, seed, bad, missed, more, refused in pool.map(run, *zip(*todo)):
            n = total.setdefault(k, [0] * 5); n[0] += EACH; n[4] += refused; n[1] += bad; n[2] += len(missed); n[3] += more
            for x in missed: print(f"WITHOUT A REMARK {k} {seed} | {x}")
    for k, (n, bad, missed, more, refused) in total.items(): print(f"COUNT standard {k} | {n} circuits, {bad} where Verilator does not do what the standard says, without a remark: {missed}; remarks not needed: {more}; refused: {refused}")
    sys.exit(any(x[2] for x in total.values()))


if __name__ == "__main__": main(*sys.argv[1:4])
