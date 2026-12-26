"""Very small circuits with 2 or 3 clocks and signals that read a clock and do not follow it, follow it only sometimes, or never move: written in ways that hide it (muxes, sums, comparisons, functions, elements, ports of modules, latches,
registers that never change), used as events, `iff`, resets, enables of latches, addresses and data."""


def make(name, r):
    P = lambda *x: r.choice(x)
    cks = P(["clk", "ck"], ["clk", "ck"], ["clk", "ck", "c3"]); per = {"clk": P("2@0", "2@0", "4@0"), "ck": P("2@0", "4@1", "6@1", "6@2", "4@0"), "c3": P("2@0", "10@3", "8@1")}
    L, mods, bits, words, n = [], [], ["f", "a[0]", "a[1]"], ["a"], [0]
    def id(k): n[0] += 1; return f"{k}{n[0]}"
    def sig(d=2):
        """one bit, that may read a clock"""
        k = r.randrange(16); c = P(*cks); x = P(*bits) if d < 2 or r.random() < .7 else sig(d - 1); y = P(*bits)
        return [c, c, f"({c} & {x})", f"({c} | {x})", f"({c} ^ {x})", f"({x} | ({c} & {x}))", f"({c} ? {x} : {x})", f"(({c} & {x}) | (~{c} & {x}))", f"({c} ? {x} : {y})", f"({{{c}, {x}}} == 2'b1{P(0, 1)})", f"({{{c}, {x}}} > 2'd{P(0, 1, 2)})",
                f"(({c} + {x} + {y}) >> 1 != 0)", f"^{{{c}, {x}, {c}}}", f"({c} & !{c})", f"({x} & ({c} | {y} | !{c}))", x][k]
    def name_(e):
        """the same, given a name in one of several ways"""
        v = id("w"); k = r.randrange(8)
        if k < 3: L.append(f"wire {v} = {e};"); return v
        if k == 3: L.append(f"logic {v}; always_comb begin {v} = {P(0, 1)}; if ({e}) {v} = 1; else {v} = 0; end"); return v
        if k == 4: L.append(f"wire [2:0] {v}; assign {v} = {{{P(*bits)}, {e}, {P(*bits)}}};"); return f"{v}[1]"
        if k == 5: m = id("M"); mods.append(f"module {m}(input x, input y, output z); assign z = {P('x', 'x & y', 'y ? x : 0', 'x | (x & y)')}; endmodule"); L.append(f"wire {v}; {m} {v}_i({e}, {P(P(*bits), chr(49) + chr(39) + 'b1', P(*cks))}, {v});"); return v
        if k == 6: L.append(f"function automatic logic {v}f(input logic x); return x{P('', ' & f', ' | !f & x')}; endfunction wire {v} = {v}f({e});"); return v
        L.append(f"logic {v}; always_latch if ({P(*cks, sig())}) {v} = {e};"); return v
    for _ in range(r.randint(0, 2)): bits.append(name_(sig()))
    if r.random() < .3: q = id("k"); L.append(f"logic {q}{P('', ' = 1')}; always_ff @(posedge {P(*cks)}) {q} <= {q}{P('', ' & 1' + chr(39) + 'b1', ' | (' + q + ' & f)')};"); bits.append(q)
    for _ in range(r.randint(2, 4)):
        q = id("q"); s = name_(sig()) if r.random() < .6 else P(*cks); e = f"{P('posedge', 'posedge', 'negedge')} {s}"; k = r.randrange(10); w = lambda: P(f"{q} + 1", f"{q} + a", *words, f"{P(*words)} ^ {P(*words)}", f"{{{q}[2:0], {P(*bits, sig())}}}")
        if k < 2: L.append(f"logic [3:0] {q}; always_ff @({e}) {P('', f'if ({sig()}) ')}{q} <= {w()};")
        elif k < 4: L.append(f"logic [3:0] {q}; always_ff @({e} iff {sig()}) {q} <= {w()};")
        elif k < 6: x = name_(sig()); L.append(f"logic [3:0] {q}; always_ff @({e} or {P('negedge', 'negedge', 'posedge')} {x}) if ({x} == {P(0, 0, 1)}) {q} <= {P(0, 9, 'a')}; else {q} <= {w()};")
        elif k == 6: L.append(f"logic [3:0] {q}; always_latch if ({s}{P('', ' & ' + sig())}) {q} = {P(*words)};")
        elif k == 7: L.append(f"logic [3:0] {q}m [0:1]; logic [3:0] {q}; always_ff @({e}) {q}m[{sig()}] <= {P(*words)}; {P(f'assign {q} = {q}m[{P(*bits)}];', f'always_ff @(posedge {P(*cks)}) {q} <= {q}m[{sig()}];')}")
        elif k == 8: L.append(f"logic [3:0] {q}; always @({s}{P('', ' or ' + P(*bits))}) {q} {P('=', '<=')} {P(q + ' + 1', *words)};")
        else: L.append(f"logic {q}b; always_ff @({e}) {q}b <= {P('~' + q + 'b', sig())}; logic [3:0] {q}; always_ff @({P('posedge', 'negedge')} {q}b) {q} <= {w()};"); bits.append(q + "b")
        words.append(q)
    out = [x for x in words if x != "a"]; k = P(len(out), len(out), 1); out = r.sample(out, k)
    return f"//C {','.join(f'{c}={per[c]}' for c in cks)}\n" + "\n".join(mods) + f"\nmodule {name}({''.join(f'input {c}, ' for c in cks)}input f, input [3:0] a, output [{4 * len(out) - 1}:0] o{P(', output p', '')});\n".replace(", output p", ", output p") + "\n".join(L) + f"\nassign o = {{{', '.join(out)}}};\nendmodule\n"
