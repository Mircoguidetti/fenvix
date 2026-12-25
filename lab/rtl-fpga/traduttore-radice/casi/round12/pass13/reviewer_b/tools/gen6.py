"""my generator 6: what happens before the first edge. initial/declaration values of all kinds, signals made of them that start processes, latches, combinational always with and without lists, instances; no races wanted between initial blocks"""
import random
def make(name, r):
    P=r.choice; W=P((1,2,4,8,33)); b=[]; sub=[]; o=[]; S=[]; D=["a","b"]
    for k in range(P((2,3,4,5))):
        c=r.randrange(12); s=f"s{k}"; q=f"q{k}"; v=r.randrange(2); sig=lambda: P(S+["e"] if S else ["e"]); d=lambda: P(D+[f"({P(D)} + {P(D)})",f"~{P(D)}"])
        if c==0: b.append(f"logic {s} = {v}; always_ff @(posedge clk) {s} <= {P((f'~{s}','a[0]',sig()))};"); S.append(s)
        elif c==1: b.append(f"logic {s}; initial {s} = {v}; always_ff @(negedge clk) {s} <= {P((f'~{s}','b[0]',sig()))};"); S.append(s)
        elif c==2: b.append(f"wire {s} = {P(('~','','1 ^ '))}{sig()};"); S.append(s)
        elif c==3: b.append(f"logic [1:0] c{k} = {r.randrange(4)}; always_ff @(posedge clk) c{k} <= c{k} + 1; wire {s} = c{k}[{r.randrange(2)}];"); S.append(s)
        elif c==4: b.append(f"localparam K{k} = {v}; wire {s} = K{k} {P('&|^')} {sig()};"); S.append(s)
        elif c<8:
            ini=P(("",f"initial {q} = {r.randrange(1<<min(W,3))};")); e=P(("posedge","negedge")); x=sig(); y=sig()
            t=P((f"always_ff @({e} {x}) {q} <= {d()};",f"always_ff @(posedge clk or {e} {x}) if ({'!' if e=='negedge' else ''}{x}) {q} <= {r.randrange(2)}; else {q} <= {d()};",f"always_ff @({e} {x}) if ({y}) {q} <= {q} + 1;"))
            b.append(f"logic [{W-1}:0] {q}; {ini} {t}"); o.append(q); D.append(q)
        elif c==8: b.append(f"logic [{W-1}:0] {q}; always_latch if ({sig()}) {q} = {d()};"); o.append(q); D.append(q)
        elif c==9: b.append(f"logic [{W-1}:0] {q}; always_comb begin {q} = {d()}; if ({sig()}) {q} = {d()}; end"); o.append(q); D.append(q)
        elif c==10: x=P(D); b.append(f"logic [{W-1}:0] {q}; always @({x}) {q} = {x} + {r.randrange(2)};"); o.append(q); D.append(q)
        else:
            m=f"{name}_m{k}"; sub.append(f"module {m}(input c, r, input [{W-1}:0] d, output logic [{W-1}:0] q, output n); logic i = {v}; always_ff @(posedge c or negedge r) if (!r) q <= 1; else q <= d ^ {{{W}{{i}}}}; always_ff @(posedge c) i <= ~i; assign n = i; endmodule")
            b.append(f"wire [{W-1}:0] {q}; wire {s}; {m} u{k}(.c({P(('clk',sig()))}), .r({sig()}), .d({d()}), .q({q}), .n({s}));"); o.append(q); D.append(q); S.append(s)
    if not o: return make(name,r)
    return "\n".join(sub+[f"module {name}(input clk, e, input [{W-1}:0] a, b, "+", ".join(f"output [{W-1}:0] o{q}" for q in o)+");\n "+"\n ".join(b+[f"assign o{q} = {q};" for q in o])+"\nendmodule\n"])
