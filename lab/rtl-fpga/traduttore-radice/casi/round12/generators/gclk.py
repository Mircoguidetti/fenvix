"""orologi e latch in vettori, struct, moduli e array di istanze; clock scelti, divisi, invertiti due volte, porte di clock con reset, dominii che si leggono; asserzioni; tutto con uscite che mostrano i registri"""
def module(name, r):
    n2 = r.random() < .5; clks = ["clk"] + (["ck2"] if n2 else []); W = r.choice([1, 2, 3, 4, 8, 33, 70])
    L = [f"module {name}_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); " + r.choice(["always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d;", "always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d;", "always_ff @(posedge ck iff en or negedge rn) if (!rn) q <= 0; else q <= d;", "always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q;"]) + " endmodule",
         f"module {name}_icg(input ck, input en, input te, output g); " + r.choice(["reg l; always_latch if (!ck) l = en | te; assign g = ck & l;", "reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck;", "reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l);", "wire l; assign l = ck ? l : en; assign g = l & ck;", "reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l);", "logic [1:0] v; always_latch if (!ck) v[0] = en; assign v[1] = ck & v[0]; assign g = v[1];"]) + " endmodule"]
    P = [f"input {c}" for c in clks] + ["input rst_n", f"input [{W-1}:0] a", f"input [{W-1}:0] b", "input [3:0] s"]; body = []; dec = []; C = list(clks); R = ["rst_n"]; D = ["a", "b"]; E = ["s[0]", "s[1]", "s[2]"]; n = 0
    vec = r.random() < .35
    if vec: dec.append("  wire [7:0] cv; wire [7:0] rv;")
    nv = 0
    for _ in range(r.randrange(2, 6)):
        n += 1; k = r.random(); c = r.choice(C); w = f"g{n}"; tgt = w
        if vec and nv < 8 and r.random() < .7: tgt = f"cv[{nv}]"; nv += 1
        else: dec.append(f"  wire {w};")
        if k < .3: body.append(f"  {name}_icg i{n}(.ck({c}), .en({r.choice(E)}), .te({r.choice(['1' + chr(39) + 'b0', 's[3]'])}), .g({tgt}));")
        elif k < .5: dec.append(f"  reg [{r.randrange(1,3)}:0] d{n};"); body += [f"  always @(posedge {c} or negedge {r.choice(R)}) if (!{R[0] if r.random() < 2 else ''}) d{n} <= 0; else d{n} <= d{n} + 1;".replace(f"negedge {R[-1]}", "negedge rst_n"), f"  assign {tgt} = d{n}[{r.choice([0, 1])}];"]
        elif k < .6: body.append(f"  assign {tgt} = ~{c};")
        elif k < .7 and len(C) > 1: body.append(f"  assign {tgt} = s[3] ? {c} : {r.choice(C)};")
        elif k < .8: body.append(f"  assign {tgt} = {c} & {r.choice(E)};")
        elif k < .9: dec.append(f"  reg t{n} = 0;"); body += [f"  always @({r.choice(['posedge', 'negedge'])} {c}) t{n} <= ~t{n} ^ {r.choice(E)};", f"  assign {tgt} = t{n};"]
        else: dec.append(f"  reg [1:0] y{n};"); body += [f"  always @(posedge {c} or negedge rst_n) if (!rst_n) y{n} <= 0; else y{n} <= {{y{n}[0], 1'b1}};", f"  assign {tgt} = y{n}[1];"]; R.append(tgt); continue
        C.append(tgt)
    for _ in range(r.randrange(2, 7)):
        n += 1; k = r.random(); c = r.choice(C); q = f"q{n}"; d = r.choice(D); d2 = r.choice(D); rs = r.choice(R)
        if k < .45: dec.append(f"  wire [{W-1}:0] {q};"); body.append(f"  {name}_ff #(.W({W})) f{n}(.ck({c}), .rn({rs}), .en({r.choice(E + ['1' + chr(39) + 'b1'])}), .d({d} ^ {d2}), .q({q}));")
        elif k < .6: dec.append(f"  reg [{W-1}:0] {q};"); body.append(f"  always_latch if ({r.choice(C + E)}) {q} = {d};")
        elif k < .75: dec.append(f"  reg [{W-1}:0] {q} [0:1];"); body.append(f"  always @(posedge {c}) begin {q}[s[0]] <= {d}; if (s[1]) {q}[1] <= {q}[0]; end"); dec.append(f"  wire [{W-1}:0] v{n} = {q}[s[2]] + {d2};"); q = f"v{n}"
        elif k < .87: dec.append(f"  struct packed {{logic v; logic [{W-1}:0] d;}} {q};"); body.append(f"  always_ff @({r.choice(['posedge', 'negedge'])} {c} or negedge {rs}) if (!{rs}) {q} <= '0; else begin {q}.v <= {r.choice(E)}; if ({q}.v) {q}.d <= {d}; end"); E.append(f"{q}.v"); q = f"{q}.d"
        else: dec.append(f"  reg [{W-1}:0] {q}; reg e{n};"); body.append(f"  always @(posedge {c}) begin e{n} <= {r.choice(E)}; {q} <= e{n} ? {d} : {d2}; end"); E.append(f"e{n}")
        D.append(q)
    r.shuffle(body); L.append(f"module {name}({', '.join(P)}, output [{W*len(D)-1}:0] z, output [3:0] y);")
    return "\n".join(L + dec + body + [f"  assign z = {{{', '.join(D)}}}; assign y = {{{', '.join((E * 4)[-4:])}}};", "endmodule"]) + "\n", "clk=2" + (r.choice([",ck2=6@1", ",ck2=2", ",ck2=4", ",ck2=10@3"]) if n2 else "")
