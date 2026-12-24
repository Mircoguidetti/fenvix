"""memories and arrays written by several processes on ONE clock (or edges of one clock), in submodules through an interface, with functions and tasks, latches on arrays, big casez decoders"""
import random
def module(name, r, n, clocks, known):
    dp, dw = r.choice([2, 3, 4, 5, 8]), r.choice([4, 8, 16, 40, 72]); ab = max(1, (dp - 1).bit_length()); L = []; P = []; outs = []
    dim = r.choice([f"[0:{dp-1}]", f"[{dp-1}:0]", f"[{dp}]", f"[1:{dp}]"]); base = 1 if dim.startswith("[1") else 0
    def ad(): 
        k = r.random()
        if k < .15: return str(base + r.randrange(dp))
        e = r.choice([f"a[{ab-1}:0]", f"b[{ab-1}:0]", f"c[{ab-1}:0]", f"(a[{ab-1}:0] ^ c[{ab-1}:0])", "a[3:0]" if r.random() < .3 else f"k[{ab-1}:0]"])
        return f"{e} + {base}" if base and r.random() < .8 else e
    def data(w): return r.choice([f"{w}'({x})" for x in ("d", "~d", "{d, d}", "d + k", "{9{a, b}}", f"m[{ad()}]", "$signed(b)", "f1(a, d[7:0])")])
    def en(): return r.choice(["we[0]", "we[1]", "we[2]", "we[3]", "we[0] & a[0]", "(b > 7)", "1'b1", "!we[1]"])
    def wr(op="<="):
        k = r.random(); a = ad()
        if k < .45: return f"if ({en()}) m[{a}] {op} {data(dw)};"
        if k < .75: hi = r.randrange(dw); lo = r.randrange(hi + 1); return f"if ({en()}) m[{a}][{hi}:{lo}] {op} {data(hi - lo + 1)};"
        if k < .77: q = dw // 2; b = q.bit_length() - 1; return f"if ({en()}) m[{a}][{'c[%d:0]' % (b - 1) if b else '0'} +: {q}] {op} {data(q)};"
        return f"if ({en()}) begin {wr(op)} {wr(op)} end else {wr(op)}"
    np = r.randrange(1, 5); init = r.random() < .25; rst = r.random() < .3
    P.append(f"  logic [{dw-1}:0] m {dim}" + (f" = '{{default: {dw}'d{r.getrandbits(4)}}}" if init else "") + ";")
    for i in range(np):
        edge = "posedge" if r.random() < .85 else "negedge"; loop = r.random() < .03
        body = " ".join(wr() for _ in range(r.randrange(1, 3)))
        if loop: body = f"for (int i = 0; i < 2; i++) if (we[i]) m[{ad()}][i] <= d[i];"
        if r.random() < .3: q = f"r{i}"; P.append(f"  logic [{dw-1}:0] {q};"); body += f" {q} <= m[{ad()}];"; outs.append(q)
        if rst and i == 0: body = f"if (!rst_n) for (int i = {base}; i < {dp + base}; i++) m[i] <= '0; else begin {body} end"; L.append(f"  always_ff @({edge} ck0{' or negedge rst_n' if r.random() < .6 else ''}) {body}")
        else: L.append(f"  always {'' if r.random() < .5 else ''}@({edge} ck0) begin {body} end")
    # latch array
    if r.random() < .4:
        P.append(f"  logic [7:0] la [0:3]; logic [7:0] lq;"); g = r.choice(["!ck0 & we[2]", "we[3]", "ck0 & we[1]"]); L.append(f"  always_latch if ({g}) la[{r.choice(['a[1:0]', '2'])}] = d[7:0];" if r.random() < .5 else f"  for (genvar g = 0; g < 4; g++) begin : gl always_latch if (({g}) && a[1:0] == g) la[g] = d[7:0]; end"); L.append("  assign lq = la[b[1:0]] ^ la[1];"); outs.append("lq")
    # comb array
    if r.random() < .5: P.append(f"  logic [{dw-1}:0] ca [0:{dp-1}]; logic [{dw-1}:0] cq;"); L.append(f"  always_comb begin for (int i = 0; i < {dp}; i++) ca[i] = m[i + {base}] ^ {dw}'(i * 5); if (we[1]) ca[c[{ab-1}:0]] = {data(dw)}; end\n  assign cq = ca[k[{ab-1}:0]];"); outs.append("cq")
    # decoder
    if r.random() < .6:
        it = []; W = r.choice([8, 12, 16, 32]); X = {8: "d[7:0]", 12: "d[11:0]", 16: "d", 32: "{a, d, b, c, a}"}[W]
        for j in range(r.randrange(3, 14)): it.append("".join(r.choice("01??????" if W > 12 else "01???") for _ in range(W)))
        P.append("  logic [7:0] dq;"); kw = r.choice(["casez", "casez", "casex", "case"]); L.append(f"  always_comb begin {kw} ({X}) " + " ".join(f"{W}'b{x if kw != 'case' else x.replace('?', '1')}: dq = {r.choice([f'8{chr(39)}d{r.getrandbits(8)}', 'd[15:8]', 'a + b'])};" for x in it) + " default: dq = 8'h00; endcase end"); outs.append("dq")
    # small second array with a pointer: FIFO
    if r.random() < .4:
        N = r.choice([3, 4, 6]); P.append(f"  logic [15:0] ff [{N}]; logic [2:0] wp, rp; logic [3:0] cn; wire push = we[0] & cn < {N}, pop = we[1] & cn != 0; logic [15:0] fo;")
        L.append(f"  always_ff @(posedge ck0 or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; cn <= 0; end else begin if (push) begin ff[wp] <= d; wp <= wp == {N-1} ? 0 : wp + 1; end if (pop) rp <= rp == {N-1} ? 0 : rp + 1; cn <= cn + push - pop; end\n  assign fo = pop ? ff[rp] : '1;"); outs += ["fo", "cn"]
    P.append(f"  logic [{dw-1}:0] mo; logic [4:0] k;"); L += [f"  assign mo = m[{ad()}];", "  always_ff @(posedge ck0) k <= k + a;"]; outs += ["mo", "k"]
    P.append("  function automatic logic [15:0] f1(input logic [7:0] x, input logic [7:0] y); logic [15:0] t; t = 1; for (int i = 0; i < 4; i++) begin if (x[i]) t = t * y; else t = t ^ {y, x}; end return t; endfunction")
    first = [p for p in P if "function" in p] + [p for p in P if "function" not in p]; r.shuffle(L)
    return f"module {name}(input ck0, input rst_n, input [3:0] a, input [3:0] b, input [3:0] c, input [15:0] d, input [3:0] we, output logic [{dw+31}:0] o, output logic [{len(outs)-1}:0] p);\n" + "\n".join(first + L) + f"\n  assign p = {{{', '.join('^' + x for x in outs)}}};\n  assign o = " + " ^ ".join(f"{dw+32}'({x})" + (f" << {i}" if i else "") for i, x in enumerate(outs)) + ";\nendmodule\n"
