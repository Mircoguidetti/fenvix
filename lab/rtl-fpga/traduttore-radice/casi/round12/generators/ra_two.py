"""loops of every shape that write a register with <= and read it again: the start value near the loop or far from it, for, while, repeat, do, one inside the other"""
def make(n, r):
    W=r.choice([8,8,16,32]); k=[0]; decl=[]
    def ex(i): 
        o=r.choice([1,1,2,W-1,W//2]); return f"q[({i}+{o})%{W}]"+r.choice([f" ^ d[{i}%8]"," & e",f" ^ q[{i}]",f" | d[({i}+3)%8]","", " ^ t[0]"])
    def loop(depth):
        k[0]+=1; i=f"i{k[0]}"; m=r.choice([W,W,W//2]); mid=r.choice(["","","t = d;","x <= d;","t = 8'd5;","if (e) t = d ^ 1;","$display(\"a\");"])
        if depth==0 and r.random()<.25: inner=loop(1)
        else: inner=""
        body=f"q[{i}%{W}] <= {ex(i)};"
        z=r.random()
        if z<.2: body=f"if (d[{i}%8]) "+body
        elif z<.3: body=f"if (d[{i}%8]) begin {body} end else x[{i}%8] <= e;"
        elif z<.4: body=f"t = t + d[{i}%8]; {body}"
        elif z<.5: body=f"{body} q[({i}+1)%{W}] <= e;"
        body+=inner; f=r.random(); decl.append(f"integer {i};" if r.random()<.7 else f"logic [6:0] {i};")
        if f<.25: return f"for ({i} = 0; {i} < {m}; {i} = {i} + 1) begin {body} end"
        if f<.35: return f"for (int {i}_ = 0; {i}_ < {m}; {i}_++) begin : L{i} {'if (e & d[1]) disable L'+i+';' if r.random()<.5 else ''} {body.replace(i,i+'_')} end"
        if f<.65: return f"{i} = 0; {mid} while ({i} < {m}) begin {body} {i} = {i} + 1; end"
        if f<.8: return f"{i} = 0; {mid} repeat ({m}) begin {body} {i} = {i} + 1; end"
        if f<.9: return f"{i} = 0; {mid} do begin {body} {i} = {i} + 1; end while ({i} < {m});"
        return f"{i} = {m-1}; {mid} while ({i} >= 0) begin {body} if ({i} == 0) break; {i} = {i} - 1; end"
    a=loop(0); wrap=r.random()
    if wrap<.3: a=f"if (e) begin {a} end else q <= {{{W//8}{{d}}}};"
    elif wrap<.4: a=f"q[0] <= e; {a}"
    elif wrap<.5: a=f"case (d[1:0]) 0: q <= {W}'(d); 1,2: begin {a} end default: ; endcase"
    return f"module {n}(input clk, e, input [7:0] d, output logic [{W-1}:0] q, output logic [7:0] x);\n  logic [7:0] t;\n  always_ff @(posedge clk) begin : B\n    {' '.join(decl)}\n    {a}\n  end\nendmodule\n"
