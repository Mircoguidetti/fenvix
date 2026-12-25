import fam,random
F=fam.F; M=fam.M; J="\n".join
CELLS="""module ND2(input A,B,output Z); assign Z=~(A&B); endmodule
module XR2(input A,B,output Z); xor(Z,A,B); endmodule
module MX2(input A,B,S,output Z); assign Z=S?B:A; endmodule
module DFR(input D,CP,CDN,output reg Q,output QN); always @(posedge CP or negedge CDN) if(!CDN) Q<=1'b0; else Q<=D; assign QN=~Q; endmodule
module LAT(input D,G,output reg Q); always @(*) if (G) Q=D; endmodule
"""
def gates(n,lat=0,gated=0):
    r=random.Random(5); L=[]; nets=[f"d[{i}]" for i in range(32)]; k=n//4
    nets+= [f"q{i}" for i in range(k)]; ck="CK"
    for i in range(n):
        a,b,c=(r.choice(nets[-400:] if r.random()<.7 else nets) for _ in range(3)); t=r.choice(["ND2","ND2","XR2","MX2"]); L.append(f"wire n{i}; {t} u{i}(.A({a}),.B({b}),{f'.S({c}),' if t=='MX2' else ''}.Z(n{i}));"); nets.append(f"n{i}")
    G=[]
    if gated:
        for g in range(max(1,k//16)): G.append(f"wire e{g},c{g}; LAT l{g}(.D({r.choice(nets)}),.G(~CK),.Q(e{g})); assign c{g}=CK&e{g};")
    for i in range(k): G.append(f"wire q{i}; DFR f{i}(.D(n{r.randrange(n)}),.CP({f'c{i//16}' if gated and i//16<max(1,k//16) else 'CK'}),.CDN(RN),.Q(q{i}),.QN());")
    return CELLS+M("input CK,RN,input [31:0] d,output [31:0] o",J([f"wire q{i};" for i in range(0)])+J(G)+"\n"+J(L)+"\nassign o={"+",".join(f"q{i%k}" for i in range(32))+"};")
F["gate netlist"]=(1000,lambda n:gates(n)); F["gate netlist gated"]=(1000,lambda n:gates(n,gated=1))
F["scan mux gates"]=(500,lambda n:CELLS+M("input CK,RN,SE,SI,input [31:0] d,output SO",J(f"wire q{i},m{i},x{i}; XR2 a{i}(.A({f'q{(i*7+3)%n}'}),.B(d[{i%32}]),.Z(x{i})); MX2 s{i}(.A(x{i}),.B({f'q{i-1}' if i else 'SI'}),.S(SE),.Z(m{i})); DFR f{i}(.D(m{i}),.CP(CK),.CDN(RN),.Q(q{i}),.QN());" for i in range(n))+f"assign SO=q{n-1};"))
F["clock tree"]=(200,lambda n:CELLS+M("input CK,RN,input [31:0] d,output [31:0] o","wire b0=CK; "+J(f"wire b{i}; buf(b{i},b{(i-1)//2}); wire q{i}; DFR f{i}(.D({'d[%d]'%(i%32) if i<2 else f'q{i-1}'}),.CP(b{i}),.CDN(RN),.Q(q{i}),.QN());" for i in range(1,n))+"assign o={"+",".join(f"q{n-1-i}" for i in range(32))+"};"))
F["inst arrays noc"]=(4,lambda n:"module rt(input clk,rst,input [4:0][33:0] i,output logic [4:0][33:0] o); logic [33:0] m[5][4]; logic [4:0][2:0] w,r; always_ff @(posedge clk) if (rst) begin w<=0;r<=0;o<=0; end else for(int p=0;p<5;p++) begin if (i[p][33]) begin m[p][w[p][1:0]]<=i[p]; w[p]<=w[p]+1; end o[p]<=0; for(int s=0;s<5;s++) if (w[s]!=r[s] && m[s][r[s][1:0]][2:0]==p) begin o[p]<=m[s][r[s][1:0]]; r[s]<=r[s]+1; end end endmodule\n"+M(f"input clk,rst,input [33:0] a,output [33:0] z",f"wire [4:0][33:0] l[{n}][{n}],k[{n}][{n}]; for(genvar x=0;x<{n};x++) for(genvar y=0;y<{n};y++) begin rt u(clk,rst,l[x][y],k[x][y]); assign l[x][y][0]=x?k[x-1+(x==0)][y][1]:a; assign l[x][y][1]=x<{n-1}?k[(x+1)%{n}][y][0]:0; assign l[x][y][2]=y?k[x][y-1+(y==0)][3]:0; assign l[x][y][3]=y<{n-1}?k[x][(y+1)%{n}][2]:0; assign l[x][y][4]=a^x; end assign z=k[{n-1}][{n-1}][4];"))
