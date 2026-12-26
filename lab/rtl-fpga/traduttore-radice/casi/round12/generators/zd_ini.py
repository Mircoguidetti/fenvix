"""values in the declarations, ports with a default, `initial` blocks that read them, vectors driven in part by instances"""
def make(n,r):
    v=lambda w: f"{w}'h{r.getrandbits(w):x}"
    d=lambda p,w: f" = {v(w)}" if r.random()<p else ""
    leaf=f"""module lf_{n} #(parameter K=1)(input clk, input logic [3:0] a{d(.7,4)}, input logic e{d(.7,1)}, output logic [3:0] q{d(.5,4)}, output logic [3:0] c{d(.3,4)}, output logic [3:0] r{d(.4,4)});
  logic [3:0] t{d(.5,4)}; {r.choice([f"initial t = a;",f"initial t = {v(4)};","",f"initial t = t + a;",f"initial if (e) t = {v(4)};"])}
  {r.choice(["assign c = a ^ t;","always_comb c = a + K;","always_latch if (e) c = a;","always_comb begin c = 0; if (e) c = a; end"])}
  always_ff @({r.choice(['posedge','negedge'])} clk) begin {r.choice(['if (e) ',''])}q <= q {r.choice('+^')} a; t <= t + c; end
  {r.choice([f"initial r = q;",f"initial r = t;",f"initial r = {v(4)};","initial begin r = 1; r = r + a; end",""])} always_ff @(posedge clk) r <= r + t;
endmodule
"""
    dec="";body="";outs=[]
    regs=[]
    for i in range(r.randint(2,3)): dec+=f" logic [3:0] g{i}{d(.7,4)}; logic f{i}{d(.7,1)};"; body+=f" always_ff @(posedge clk) begin g{i} <= g{i} + x; f{i} <= {r.choice([f'~f{i}',f'x[{i}]',f'f{i} ^ g{i}[0]'])}; end\n"; regs.append(i)
    for i in range(r.randint(2,3)):
        W=r.choice([4,4,8,12]); lo=r.choice([0]+([4] if W>4 else [])+([8] if W>8 else []))
        dec+=f" logic [{W-1}:0] w{i}{d(.5,W)}; logic [3:0] c{i}{d(.4,4)}, r{i}{d(.4,4)};"
        con=[f".q(w{i}[{lo+3}:{lo}])" if W>4 else f".q(w{i})",f".c(c{i})",f".r(r{i})"]
        if r.random()<.7: con.append(f".a({r.choice(['x','g0','g1','x^g0',v(4)]+([f'c{i-1}',f'r{i-1}'] if i else []))})")
        if r.random()<.6: con.append(f".e({r.choice(['x[0]','f0','f1','~f0','&g0',v(1)]+([f'c{i-1}[0]'] if i else []))})")
        body+=f" lf_{n} #({r.randint(0,5)}) u{i}(.clk, {', '.join(con)});\n"; outs+=[(f"w{i}",W),(f"c{i}",4),(f"r{i}",4)]
        if W>4 and r.random()<.5: hi=[k for k in range(0,W,4) if k!=lo][0]; body+=f" assign w{i}[{hi+3}:{hi}] = {r.choice(['x','g0',v(4)])};\n"
    dec+=" logic [3:0] z;"; body+=f" initial z = {r.choice(['g0','g1',v(4),'g0 + {3'+chr(39)+'b0,f0}'])}; always_ff @(posedge clk) z <= z + g1;\n"; outs+=[("z",4),("g0",4),("g1",4)]
    return f"//C clk=2\n{leaf}module {n}(input clk, input [3:0] x, "+", ".join(f"output [{w-1}:0] o{k}" for k,(_,w) in enumerate(outs))+");\n"+dec+"\n"+body+"".join(f" assign o{k} = {s};\n" for k,(s,_) in enumerate(outs))+"endmodule\n"
