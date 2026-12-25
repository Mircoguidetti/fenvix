"""my generator 4: kept loops (more than 64 rounds, while, break), whose bodies call functions/tasks, write memories, vectors, blocking and non-blocking, shared module integers and static locals; initial of every kind; several processes"""
import random
def make(name, r):
    P=r.choice; W=P((8,12,16,33,70)); N=P((66,80,100,130)); b=[]; o=[]; k=0
    b.append("integer i, j; reg [7:0] tmp;")
    fn=P((f"function [7:0] f(input [7:0] x); integer n; reg [7:0] t; begin t = x; for (n=0;n<{P((3,70))};n=n+1) if (t[0]) t = (t>>1) ^ 8'h8c; else t = t >> 1; f = t; end endfunction",
          "function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[7]) begin t = ~x; f = t + 1; end else f = x; end endfunction",
          "function automatic [7:0] f(input [7:0] x); for (int n=0;n<8;n++) if (x[n]) return n; return 9; endfunction"))
    b.append(fn)
    for _ in range(P((1,2,3))):
        q=f"q{k}"; k+=1; c=r.randrange(9); ini=P(("",f"initial {q} = 5;","",f"initial begin {q} = 0; {q}[1] = 1; end")); v=P(("i","j")); brk=P(("","",f"if (a[{v}%8] && {v} > 60) {P(('disable L'+str(k),))};"))
        L=f"begin : L{k} for ({v}=0;{v}<{N};{v}={v}+1) begin {brk} "; E=" end end"; cond=P(("",f"if (b[{v}%8]) ",f"if ({v}[0] ^ e) "))
        if c==0: s=f"logic [{W-1}:0] {q}; {ini} always @(posedge clk) {L}{cond}{q}[{v}%{W}] <= a[{v}%8] ^ {q}[({v}+3)%{W}];{E}"
        elif c==1: s=f"logic [{W-1}:0] {q}; {ini} always @(posedge clk) {L}{cond}{q}[{v}%{W}] = a[{v}%8] ^ {q}[({v}+3)%{W}];{E}"
        elif c==2: s=f"logic [{W-1}:0] {q}; always @* begin {q} = b; {L}{cond}{q}[{v}%{W}] = a[{v}%8] ^ {q}[({v}+3)%{W}];{E} end"
        elif c==3: s=f"logic [{W-1}:0] {q}, m{q} [0:{N-1}]; always @(posedge clk) begin {L}{cond}m{q}[{v}] <= a + {v};{E} {q} <= m{q}[b%{N}]; end"
        elif c==4: s=f"logic [{W-1}:0] {q}, m{q} [0:7]; always @(posedge clk) begin {L}{cond}m{q}[{v}%8][{v}%{W}] <= a[{v}%8] ^ m{q}[({v}+1)%8][{v}%{W}];{E} {q} <= m{q}[b[2:0]]; end"
        elif c==5: s=f"logic [{W-1}:0] {q}; {ini} always @(posedge clk) begin tmp = a; {L}{cond}tmp = f(tmp + {v});{E} {q} <= tmp; end"
        elif c==6: s=f"logic [{W-1}:0] {q}; always @* begin {q} = f(a); {L}{cond}{q} = {q} + {v};{E} end"
        elif c==7: s=f"logic [{W-1}:0] {q}, c{q}; {ini} always @(posedge clk) begin c{q} = 0; {L}{cond}c{q} = c{q} + (a[{v}%8] ? 1 : 2);{E} if (c{q} > {N}) {q} <= {q} + c{q}; end"
        else: s=f"logic [{W-1}:0] {q}, m{q} [0:{N-1}]; initial for (i=0;i<{N};i=i+1) m{q}[i] = f(i); always @(posedge clk) begin if (e) m{q}[a%{N}] <= b; {q} <= m{q}[b%{N}] ^ f(a); end"
        b.append(s); o.append(q)
    return f"module {name}(input clk, e, input [7:0] a, b, "+", ".join(f"output [{W-1}:0] o{q}" for q in o)+");\n "+"\n ".join(b+[f"assign o{q} = {q};" for q in o])+"\nendmodule\n"
