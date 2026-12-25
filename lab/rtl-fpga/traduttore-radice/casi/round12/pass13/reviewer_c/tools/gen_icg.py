"""icg: a flat netlist, as a synthesis tool writes it: K registers of 8 bits with a clock gate each (latch + and), enables made of G two-input gates in L levels from 64 flip-flops"""
import random,sys
K,G,L,name=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]; r=random.Random(7)
s=f"module {name}(input clk, input [63:0] a, input [7:0] d, output logic [{8*K-1}:0] q);\n logic [63:0] s; always_ff @(posedge clk) s <= a;\n"
levels=[[f"s[{i}]" for i in range(64)]]; n=0
for l in range(L):
    now=[]
    for _ in range(G//L): x,y=r.choice(levels[-1]),r.choice(levels[-1] if l<1 else levels[-1]+levels[-2]); s+=f" wire n{n} = {r.choice(['~({} & {})','~({} | {})','{} ^ {}','({} & ~{})']).format(x,y)};\n"; now.append(f"n{n}"); n+=1
    levels.append(now)
for k in range(K):
    s+=f" logic l{k}; always_latch if (!clk) l{k} = {r.choice(levels[-1])}; wire g{k} = clk & l{k}; always_ff @(posedge g{k}) q[{8*k}+:8] <= d + 8'd{k%200};\n"
open(name+".sv","w").write(s+"endmodule\n")
