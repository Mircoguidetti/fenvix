"""my generator 3: two or three clocks (made inside too), async resets from registers, handshakes, clock gates, with values that cross, written so that the standard has one answer (only <= in clocked processes, logic in always_comb)"""
import random
def make(name, r):
    W=r.choice((1,2,4,8,17,32,40)); P=r.choice; b=[]; outs=[]; q=[]; clk=["clk"]; sub=[]
    d=lambda n=1: P(["a","b","a^b","a+b"]+q*2) if n==0 else f"({d(n-1)} {P('+-^&|')} {d(n-1)})"
    k=[0]
    def nw(p): k[0]+=1; return f"{p}{k[0]}"
    def bit(): return P(["e","a[0]","b[0]","!e"]+[f"{x}[0]" for x in q]+([f"^{x}" for x in q]))
    rst=["rn"]
    for _ in range(r.randrange(3,8)):
        c=r.randrange(12); ck=P(clk); ed=P(("posedge","posedge","posedge","negedge"))
        if c<4:
            n=nw("q"); ini=P(("",""," = 1"," = '1"," = 0")); rs=P((None,None,*rst))
            s=f"{n} <= {d(1)};" if r.random()<.6 else f"if ({bit()}) {n} <= {d(1)}; else if ({bit()}) {n} <= {n} + 1;"
            b.append(f"logic [{W-1}:0] {n}{ini}; "+(f"always_ff @({ed} {ck} or negedge {rs}) if (!{rs}) {n} <= {P((0,1))}; else begin {s} end" if rs else f"always_ff @({ed} {ck}) begin {s} end")); q.append(n)
        elif c==4: n=nw("dv"); b.append(f"logic {n} = 0; always_ff @(posedge {ck}{P(('',' or negedge rn'))}) "+(f"if (!rn) {n} <= 0; else {n} <= ~{n};" if "rn" in b[-1:] else f"{n} <= ~{n};")); clk.append(n)
        elif c==5: n=nw("g"); b.append(f"logic l{n}; always_latch if (!{ck}) l{n} = {bit()}; wire {n} = {ck} & l{n};"); clk.append(n)
        elif c==6: n=nw("sr"); b.append(f"logic [1:0] {n}; always_ff @(posedge {ck} or negedge rn) if (!rn) {n} <= 0; else {n} <= {{{n}[0], 1'b1}}; wire {n}r = {n}[1];"); rst.append(n+"r")
        elif c==7: n=nw("w"); b.append(f"logic [{W-1}:0] {n}; always_comb begin {n} = {d(1)}; if ({bit()}) {n} = {n} ^ {d(1)}; end"); q.append(n)
        elif c==8: n=nw("ic"); b.append(f"wire {n} = ~{ck};"); clk.append(n)
        elif c==9: n=nw("m"); b.append(f"logic [{W-1}:0] {n} [0:3]; logic [1:0] p{n}; logic [{W-1}:0] r{n}; always_ff @(posedge {ck}) begin p{n} <= p{n} + 1; if ({bit()}) {n}[p{n}] <= {d(0)}; end always_ff @({ed} {P(clk)}) r{n} <= {n}[{P((f'p{n}','s'))}];"); q.append(f"r{n}")
        elif c==10: n=nw("x"); m=f"{name}_{n}"; sub.append(f"module {m}(input ck, r, en, input [{W-1}:0] d, output logic [{W-1}:0] q); wire cg; logic l; always_latch if (!ck) l = en; assign cg = ck & l; always_ff @(posedge cg or negedge r) if (!r) q <= 0; else q <= d; endmodule"); b.append(f"wire [{W-1}:0] {n}; {m} u{n}(.ck({ck}), .r({P(rst)}), .en({bit()}), .d({d(0)}), .q({n}));"); q.append(n)
        else: n=nw("mx"); b.append(f"logic s{n}; always_ff @(negedge {ck}) s{n} <= {bit()}; wire {n} = {ck} & s{n};"); clk.append(n)
    if not q: return make(name,r)
    return "\n".join(sub+[f"module {name}(input clk, clk2, rn, e, input [1:0] s, input [{W-1}:0] a, b, "+", ".join(f"output [{W-1}:0] o_{x}" for x in q)+");",*[" "+x for x in b],*[f" assign o_{x} = {x};" for x in q],"endmodule"]).replace("clk2, ","",1)+"\n"
