def gen(name,r):
    B=[];O=[]
    for k in range(6):
        W=r.choice([8,31,33,40,64,65,70,100,130]); w=r.choice([1,3,8,33,40]); 
        p=r.choice([W-1,W-2,W-w+1,W,W+1,W-w,max(W-w-1,0),W//32*32, W-w//2]); p=max(p,0)
        src=r.choice([f"wire [{W-1}:0] v{k} = {{{W}{{1'b1}}}};",f"wire [{W-1}:0] v{k} = {{4{{a}}}};",f"logic [{W-1}:0] v{k}; always_ff @(posedge clk) v{k} <= {{v{k}, a[7:0]}};",f"wire [{W-1}:0] v{k} = {W}'h5a5a5a5a5;",f"logic [{W-1}:0] v{k}; always_comb begin v{k} = '1; v{k}[7:0] = a[7:0]; end"])
        pos=r.choice([f"P{k}",f"P{k}",f"z{k}",f"{p}",f"g{k}({p})",f"(P{k} + zero)"])
        rd=f"v{k}[{pos} +: {w}]"
        if w==1: rd=f"v{k}[{pos}]"
        pre=f"localparam int P{k} = {p}; wire [7:0] z{k} = {p}; function automatic int g{k}(int x); return x; endfunction"
        how=r.randrange(6)
        if how==0: use=f"function automatic logic [39:0] f{k}(input logic [{W-1}:0] x, input [7:0] q); return x[q +: {w}]; endfunction assign o{k} = f{k}(v{k}, {pos});"
        elif how==1: use=f"assign o{k} = {rd};"
        elif how==2: use=f"always_ff @(posedge clk) o{k} <= c ? {rd} : a;"
        elif how==3: use=f"always_comb begin o{k} = 0; for (int j = 0; j < 3; j++) o{k} = o{k} ^ (v{k}[{pos} + j +: {w}] << j); end"
        elif how==4: use=f"assign o{k} = {{{rd}, a[2:0]}} >> 1;"
        else: use=f"always_comb begin automatic logic [7:0] q = {pos}; o{k} = v{k}[q +: {w}]; if (c) begin q = q - 1; o{k} = v{k}[q +: {w}] + 1; end end"
        B.append(pre+" "+src+" "+use); O.append(f"output logic [39:0] o{k}")
    return f"module {name}(input clk, input c, input [31:0] a, {', '.join(O)}); wire zero = 0;\n "+"\n ".join(B)+"\nendmodule\n"
def make(name,r): return "//C " + "clk=2" + "\n" + gen(name,r)
