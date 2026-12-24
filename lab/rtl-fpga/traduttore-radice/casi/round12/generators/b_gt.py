"""Generator T: several clocked processes that write with = their own bits (or not) of the same vector, array or struct, with readers of all kinds; ripple clocks; two edges"""
import random
def make(name,r):
    kind=r.choice("vvmsp"); n=r.choice([2,3,4])
    decl={"v":f"logic [{4*n-1}:0] g;","m":f"logic [3:0] g [{n}];","s":"struct packed {"+" ".join(f"logic [3:0] f{i};" for i in range(n))+"} g;","p":f"logic [{n-1}:0][3:0] g;"}[kind]
    P=lambda i:{"v":f"g[{4*i+3}:{4*i}]","m":f"g[{i}]","s":f"g.f{i}","p":f"g[{i}]"}[kind]
    bit=lambda i,b:{"v":f"g[{4*i+b}]","m":f"g[{i}][{b}]","s":f"g.f{i}[{b}]","p":f"g[{i}][{b}]"}[kind]
    whole=kind!="m"; body=""; outs=[]
    clocks=["posedge clk"]*4+(["negedge clk"] if r.random()<.3 else [])+(["posedge dv"] if r.random()<.3 else [])+(["posedge clk2"] if r.random()<.15 else [])
    src=lambda:r.choice(["x","y","x+y","~x","x^4'(y)","{y[1:0],x[3:2]}","q0","q1"])
    def item(i,op):
        z=r.random()
        if z<.5: return f"{P(i)} {op} {src()};"
        if z<.7: return f"{bit(i,r.randrange(4))} {op} {r.choice(['x[0]','e','y[2]'])};"
        if z<.85: return f"if ({r.choice(['e','x[1]','y[0]'])}) {P(i)} {op} {src()};"
        return f"{P(i)} {op} {P(i)} {r.choice('+^')} {src()};"
    op=r.choice(["=","=","=","=","<="]); gen=r.random()<.3
    if gen: 
        dyn={"v":"g[4*i+:4]","m":"g[i]","p":"g[i]","s":None}[kind]
        if dyn is None: gen=False
        else: body+=f"  for (genvar i=0;i<{n};i++) always @({r.choice(clocks)}) begin if ({r.choice(['1','e','x[i]'])}) {dyn} {op} {src()} + 4'(i); {r.choice(['',f'if (y[i]) {dyn} {op} {src()};'])} end\n"
    if not gen:
        for i in range(n):
            extra=""
            z=r.random()
            if z<.3: extra=f" l{i} <= {P(i)};"; outs.append(f"l{i}")
            elif z<.4: extra=f" l{i} <= {P(r.randrange(n))};"; outs.append(f"l{i}")
            elif z<.45 and whole: extra=f" l{i} <= g;"; outs.append(f"l{i}")
            its=[item(i,op) for _ in range(r.randint(1,2))]
            if extra: its.insert(r.randrange(len(its)+1),extra)
            if r.random()<.12: its.append(item((i+1)%n,op))
            body+=f"  always @({r.choice(clocks)}) begin {' '.join(its)} end\n"
        for o in outs: decl+=f" logic [3:0] {o};"
    for k in range(2):
        z=r.random(); s=P(r.randrange(n))
        if z<.4: body+=f"  always @({r.choice(clocks)}) q{k} <= {s} + {src()};\n"
        elif z<.6: body+=f"  always @({r.choice(clocks)}) q{k} <= w;\n"
        else: body+=f"  always @({r.choice(clocks)}) q{k} <= x ^ {{3'b0,e}};\n"
    body+=f"  assign w = {P(r.randrange(n))} {r.choice('^&+')} {P(r.randrange(n))};\n"
    outs+=["q0","q1","w"]+[P(i) for i in range(n)]
    if r.random()<.3: body+=f"  always_latch if ({r.choice(['!clk','e'])}) lt = {P(r.randrange(n))};\n"; outs.append("lt"); decl+=" logic [3:0] lt;"
    c2=r.choice(["clk=2,clk2=2","clk=2,clk2=6@1"]) if "clk2" in body else "clk=2"
    return f"""//C {c2}
module {name}(input clk{', clk2' if 'clk2' in body else ''}, e, input [3:0] x, y, output [{4*len(outs)-1}:0] o);
  {decl} logic [3:0] q0, q1, w; logic dv; always @(posedge clk) dv {r.choice(['=','<='])} ~dv;
{body}  assign o = {{{', '.join(outs)}}};
endmodule
"""
if __name__=="__main__":
    import sys; print(make("t",random.Random(int(sys.argv[1]))))
