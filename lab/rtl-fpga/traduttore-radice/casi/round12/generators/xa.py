"""reader A, eighth pass: values of 32 bits that the C++ of Verilator keeps in an `int`, put on the left, in the middle or on the right of concatenations of 33 to 100 bits, extended, compared, shifted, sliced, in wires, registers and small arrays"""


def make(name, r):
    c = r.choice; W = [r.choice([33, 36, 40, 44, 48, 60, 64, 64, 72, 96]) for _ in range(3)]

    def bit(): return c(["a<b", "a==b", "v", "m[i]==m[j]", "n[i]", "!n[j]", "e[3]", "a>8'd77"])

    def i32(d=2):
        k = r.randrange(9 if d else 4)
        if k == 0: return f"{{32{{{bit()}}}}}"
        if k == 1: return f"32'({bit()})"
        if k == 2: return f"32'({c(['m[i]', 'm[j]', 'm[0]'])})"
        if k == 3: return c(["e", "32'(a)", "32'd1", "32'hffffffff"]) if r.random() < .5 else f"32'(-32'({bit()}))"
        if k == 4: return f"(~{i32(d-1)})"
        if k == 5: return f"32'({i32(d-1)} {c('+-^&|')} {i32(d-1)})"
        if k == 6: return f"32'({bit()} ? {i32(d-1)} : {i32(d-1)})"
        if k == 7: return f"32'({i32(d-1)} << {r.randrange(1, 9)})"
        return f"32'(-{i32(d-1)})"

    def small(n):
        return f"{n}'({c(['a', 'b', 'e', 'm[i]', 'm[j]'])})" if n > 1 else f"1'({bit()})"

    def wide(w):
        """an expression of w bits"""
        k = r.randrange(5)
        if w <= 32: return small(w) if w < 32 else i32()
        if k <= 2:
            rest = w - 32; at = r.random()
            if rest <= 32: return f"{{{i32()}, {small(rest)}}}" if at < .5 else f"{{{small(rest)}, {i32()}}}"
            x = r.randrange(1, rest); return f"{{{wide(x) if x > 32 else small(x)}, {i32()}, {wide(rest - x) if rest - x > 32 else small(rest - x)}}}"
        if k == 3: return f"{w}'({i32()})"
        return f"{w}'({w}'({i32()}) {c('+^|&-')} {w}'({i32()}))"

    def use(w): return c([wide, wide, lambda w: f"({wide(w)} >> {r.randrange(1, 20)})", lambda w: f"{w}'({wide(w)} > {wide(w)})", lambda w: f"{w}'({wide(w)} == {wide(w)})", lambda w: f"({wide(w)} ^ {wide(w)})"])(w)
    o = [f"module {name}(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, " + ", ".join(f"output logic [{w-1}:0] o{k}" for k, w in enumerate(W)) + ");",
         " logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end"]
    for k, w in enumerate(W): o.append(f" assign o{k} = {use(w)};" if r.random() < .6 else f" always_ff @(posedge clk) o{k} <= {use(w)};")
    return "//C clk=2\n" + "\n".join(o) + "\nendmodule\n"
