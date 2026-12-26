"""small designs with hierarchy, two clocks, arrays, packages, functions, written in many styles"""
def module(name, r):
    W=r.choice([4,8,13,33]); D=r.choice([4,5,8]); two=r.random()<.5; ck=["clk","cb"] if two else ["clk"]; C=lambda: r.choice(ck)
    P=f"pk{name}"; L=[]
    if two: L.append(f"//C clk=2,cb={r.choice([2,4,6,10])}@{r.choice([0,1])}")
    L.append(f"package {P}; typedef enum logic [1:0] {{I, R, S, X}} st; typedef struct packed {{logic v; st s; logic [{W-1}:0] d;}} pkt; function automatic logic [{W-1}:0] rot(input logic [{W-1}:0] x, input int n); rot = x; for (int i = 0; i < n; i++) rot = {{rot[{W-2}:0], rot[{W-1}]}}; endfunction localparam int DEP = {D}; endpackage")
    leaf=[]
    k=r.randrange(5)
    if k==0: leaf.append(f"always_ff @(posedge c or negedge rn) if (!rn) o <= '0; else if (i.v) begin o <= i; o.d <= rot(i.d, {r.randrange(4)}); end")
    if k==1: leaf.append(f"pkt m [{D}]; logic [$clog2({D})-1:0] w; always_ff @(posedge c) if (!rn) w <= 0; else if (i.v) begin m[w] <= i; w <= w == {D-1} ? '0 : w + 1'b1; end always_comb begin o = m[w]; o.v = ^i.d; end")
    if k==2: leaf.append(f"st s, n; always_ff @(negedge c or negedge rn) if (~rn) s <= I; else s <= n; always_comb begin n = s; unique case (s) I: if (i.v) n = R; R: n = i.d[0] ? S : X; S: n = st'(i.d[1:0]); default: n = I; endcase end assign o = '{{v: s == S, s: n, d: i.d ^ {{{W}{{s[0]}}}}}};")
    if k==3: leaf.append(f"logic l; always_latch if (!c) l = i.v; wire g = c & l; logic [{W-1}:0] q; always_ff @(posedge g or negedge rn) if (!rn) q <= 0; else q <= q + i.d; assign o = {{l, i.s, q}};")
    if k==4: leaf.append(f"logic [{W-1}:0] p [3]; always_ff @(posedge c) begin for (int j = 2; j > 0; j--) p[j] <= p[j-1]; p[0] <= i.d; if (!rn) p <= '{{default: '1}}; end assign o.d = p[2] {r.choice(['+','-','^','>>'])} p[{r.choice([0,1])}]; assign {{o.v, o.s}} = 3'(p[1]);")
    L.append(f"module lf{name} import {P}::*; #(parameter int N = 0) (input c, input rn, input pkt i, output pkt o); {' '.join(leaf)} endmodule")
    n=r.choice([1,2,3]); prev=lambda k: r.choice(["x"]+[f"t[{j}]" for j in range(k)])
    body=[f"pkt x; assign x = pkt'({{a, b}}); pkt t [{n}]; logic rs; always_ff @(posedge clk) rs <= rn;"]
    for j in range(n): body.append(f"lf{name} #({j}) u{j}(.c({C()}), .rn({r.choice(['rn','rs','rn'])}), .i({prev(j)}), .o(t[{j}]));")
    body.append(f"always_ff @(posedge {C()}) y <= {r.choice([f'rot(t[{n-1}].d, 3)', f't[{n-1}].d + x.d', f't[a[0] % {n}].d'])};")
    body.append(f"always_comb begin z = 0; for (int j = 0; j < {n}; j++) if (t[j].v) z = z ^ t[j].d; end assign w = {{t[0].s, t[{n-1}].v}};")
    L.append(f"module {name} import {P}::*; (input {', '.join(ck)}, input rn, input [{W+2}:0] a, input [3:0] b, output logic [{W-1}:0] y, z, output [2:0] w);\n"+"\n".join(body)+"\nendmodule")
    return "\n".join(L)+"\n"


make = module
