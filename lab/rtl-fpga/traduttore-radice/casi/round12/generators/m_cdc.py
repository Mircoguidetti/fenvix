"""clocks made and used as in real chips, each behind a module: gates with a latch, dividers, muxes, a reset with an asynchronous entry and a synchronous exit, toggles that go to the other clock and come back, registers with a value loaded by the reset, enables in vectors, memories with a port for each clock"""
def make(name,r):
    P=lambda *x:r.choice(x); i=name; w=P(1,2,4,8); L=[]; D=P(4,8); ab=2 if D==4 else 3; per=P("clk=2,ck=4@1","clk=2,ck=6@1","clk=2,ck=10@3","clk=4,ck=6@1","clk=2,ck=2@0","clk=6,ck=4@1","clk=2,ck=4@0")
    pre=f"""module cg_{i} (input c, en, te, output g); logic l; {P('always_latch if (!c) l = en | te;','always @(c or en or te) if (!c) l <= en | te;','always_ff @(negedge c) l <= en | te;')} assign g = {P('c & l','l && c','l ? c : 1\'b0')}; endmodule
module dv_{i} #(parameter N = 2) (input c, rn, output logic q); logic [2:0] n; always_ff @(posedge c or negedge rn) if (!rn) begin n <= 0; q <= 0; end else if (n == N-1) begin n <= 0; q <= ~q; end else n <= n + 1; endmodule
module rs_{i} #(parameter N = 2) (input c, rn, output ro); logic [N-1:0] s; always_ff @(posedge c or negedge rn) if (!rn) s <= '0; else s <= {{s[N-2:0], 1'b1}}; assign ro = s[N-1]; endmodule
module sy_{i} #(parameter W = 1, N = 2, R = 0) (input c, rn, input [W-1:0] d, output [W-1:0] q); logic [N-1:0][W-1:0] s; always_ff @(posedge c{P(' or negedge rn','')}) if (!rn) s <= {{N{{W'(R)}}}}; else s <= {{s[N-2:0], d}}; assign q = s[N-1]; endmodule
module hs_{i} #(parameter W = 4) (input ca, ra, cb, rb, input v, input [W-1:0] d, output logic rdy, output logic vo, output logic [W-1:0] q); logic t, u; wire ts, us; logic tq; logic [W-1:0] h; sy_{i} s1(cb, rb, t, ts); sy_{i} #(.N({P(2,3)})) s2(ca, ra, u, us);
always_ff @(posedge ca or negedge ra) if (!ra) t <= 0; else if (v && rdy) begin t <= ~t; h <= d; end assign rdy = t == us; always_ff @(posedge cb or negedge rb) if (!rb) begin u <= 0; vo <= 0; q <= '1; end else begin vo <= ts != u; if (ts != u) begin q <= h; u <= ts; end end endmodule
"""
    cks=["clk","ck"]; rsts=["rn"]
    def newck(k):
        c=P(*cks[:4]); z=P("cg","cg","dv","mux","inv","or")
        L.append({"cg":f"wire g{k}; cg_{i} cg{k}(.c({c}), .en({bit()}), .te({P('1\'b0','t')}), .g(g{k}));","dv":f"wire g{k}; dv_{i} #({P(1,2,3)}) dv{k}({c}, {P(*rsts)}, g{k});","mux":f"wire g{k} = {P('t','sel')} ? {c} : {P(*cks[:4])};","inv":f"wire g{k} = ~{c};","or":f"wire g{k} = {c} | {P('t','sel')};"}[z]); cks.append(f"g{k}")
    regs=[]; 
    def bit(): return P("a[0]","e","t",*[f"{x}[0]" for x in regs[-3:]],"e & a[0]")
    def val(): return P("a","b",*regs[-4:],f"a + {P('b',*regs[-2:])}",f"{P('b',*regs[-2:])} ^ a")
    L.append("logic sel; always_ff @(negedge clk) sel <= e;" if r.random()<.6 else "wire sel = t;")
    for k in range(P(1,2,3)): newck(k)
    L.append(f"wire ro; rs_{i} #({P(2,3)}) rs({P(*cks)}, {P('rn','rn & ~t','rn')}, ro);"); rsts.append("ro")
    for k in range(P(3,4,6)):
        c=P(*cks); x=f"q{k}"; z=P("ff","ff","ar","lat","load","sync","en"); W=f"[{w-1}:0]"; v=val(); b=bit(); R=P(*rsts); e_=P("posedge","posedge","negedge")
        L.append(f"logic {W} {x}{P('','',' = 1')if z in('ff','en') else ''}; "+{"ff":f"always_ff @({e_} {c}) {x} <= {v};","en":f"always_ff @({e_} {c}) if ({b}) {x} <= {v};","ar":f"always_ff @({e_} {c} or negedge {R}) if (!{R}) {x} <= {P('0','1','\'1')}; else {x} <= {v};","lat":f"always_latch if ({P('!','')}{c}) {x} = {v};","load":f"always_ff @({e_} {c} or negedge {R}) if (!{R}) {x} <= {P('0','b')}; else if ({b}) {x} <= {v};" ,"sync":f"sy_{i} #(.W({w}), .N({P(2,3)}), .R({P(0,1)})) sy{k}({c}, {R}, {v}, {x});"}[z]); regs.append(x)
    L.append(f"wire [7:0] hq; wire rdy, vo; hs_{i} #(8) hs({P(*cks[:3])}, rn, {P(*cks[:3])}, ro, e, 8'(a) ^ 8'({regs[0]}), rdy, vo, hq);")
    L.append(f"logic [7:0] m [{D}]; logic [7:0] rd; always_ff @(posedge {P(*cks)}) if (e) m[{ab}'(b)] <= hq; always_ff @(posedge {P(*cks)}) rd <= m[{ab}'({regs[-1]})];")
    return f"//C {per} rn\n{pre}module {name}(input clk, ck, rn, e, t, input [{w-1}:0] a, b, output [{w*len(regs)-1}:0] y, output [17:0] z);\n"+"\n".join(L)+f"\nassign y = {{{', '.join(regs)}}}; assign z = {{rdy, vo, hq, rd}};\nendmodule\n"
