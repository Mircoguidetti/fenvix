"""Generator S: loops that Verilator keeps (pragma, or many rounds), wires between processes, blocking writes read through wires, partial writes, jumps, functions with outputs. Small circuits"""
import random
def make(name,r):
    n=[0]
    regs=[("v","logic [7:0]",8),("w","logic [7:0]",8),("h","logic [15:0]",16),("m","logic [7:0]",0)]
    def ix(sz,loops):
        c=[str(r.randrange(sz))]+[f"{r.choice('xy')}[{(sz-1).bit_length()-1}:0]"]*2
        for l in loops: c+= [f"{(sz-1).bit_length()}'({l})"]*3+[f"{(sz-1).bit_length()}'({sz-1}-{l})"]*2+[f"{(sz-1).bit_length()}'({l}+{r.randint(1,3)})"]
        return r.choice(c)
    def part(v,sz,loops):
        if sz==0:
            a=f"{v}[{ix(4,loops)}]"; return a+r.choice(["","",f"[{ix(8,loops)}]","[3:0]"])
        z=r.random()
        if z<.3: return v
        if z<.7: return f"{v}[{ix(sz,loops)}]"
        if z<.85: return f"{v}[{sz//2}*1'({ix(2,loops)}) +: {sz//2}]"
        a=r.randrange(sz//2); return f"{v}[{r.randrange(a+1,sz)}:{a}]"
    def ex(env,loops,d=0):
        z=r.random()
        if d>1 or z<.5: return part(*r.choice(env),loops) if env and r.random()<.75 else r.choice(["x","y","e","x[3:0]"]+[f"8'({l})" for l in loops]+[f"x[{l}[2:0]]" for l in loops])
        if z<.9: return f"({ex(env,loops,d+1)} {r.choice('^+&|-')} {ex(env,loops,d+1)})"
        return f"({co(env,loops,d+1)} ? {ex(env,loops,d+1)} : {ex(env,loops,d+1)})"
    def co(env,loops,d=0): return r.choice(["e","x[1]","y[2]",f"|{part(*r.choice(env),loops)}" if env else "x[4]",f"({ex(env,loops,d+1)}) < 8'({ex(env,loops,d+1)})"]+[f"y[{l}[2:0]]" for l in loops]*2)
    def st(mine,env,op,loops,d=0,tag=""):
        z=r.random(); 
        def L(): return f"{part(*r.choice(mine),loops)} {op(r)} {ex(env,loops)};"
        if d>2 or z<.45: return L()
        S=lambda k=1: " ".join(st(mine,env,op,loops,d+1,tag) for _ in range(r.randint(k,2)))
        if z<.68: return f"if ({co(env,loops)}) begin {S(0)} {r.choice(['break;','continue;']) if loops and r.random()<.25 else ''} end"+(f" else begin {S()} end" if r.random()<.4 else "")
        if z<.74: return f"case ({r.choice(['x[1:0]','y[3:2]'])}) 0: begin {S()} end 1,2: begin {S()} end default:; endcase"
        if len(loops)>1: return L()
        n[0]+=1; i=f"k{n[0]}"; pr=r.choice(["/*verilator unroll_disable*/ ","","/*verilator unroll_disable*/ "]); N=r.choice([2,3,4,8]) if pr or r.random()<.7 else 70
        b=" ".join(st(mine,env,op,loops+[i],d+1,tag) for _ in range(r.randint(1,3)))
        return f"begin int {i}; {pr}for ({i}=0; {i}<{N}; {i}={i}+1) begin {b} end end"
    decl,body,pool,outs="","",[],[]
    for q in range(r.randint(1,4)):
        ks=r.sample(regs,r.randint(1,2)); mine=[(a+str(q),s) for a,_,s in ks]
        for a,t,s in ks: decl+=f"  {t} {a}{q}{' [4]' if s==0 else ''};\n"; outs+=[f"{a}{q}"] if s else [f"{a}{q}[{j}]" for j in range(4)]
        k=r.choice("CCFFFB"); env=pool+mine
        if k=="C":
            i="" if r.random()<.5 else " ".join(f"{v} = '{{default:x}};" if s==0 else f"{v} = {r.choice(['x','y','0'])};" for v,s in mine)
            body+=f"  always_comb begin {i} "+" ".join(st(mine,env,lambda r:'=',[]) for _ in range(r.randint(1,4)))+" end\n"
        else:
            how={v:r.choice(["<=","<=","="]) if k=="B" else "<=" for v,_ in mine}
            wr=""; ws=[]
            if r.random()<.6:   # wires made from what the process writes
                v,s=r.choice(mine); 
                if s: nm=f"z{q}"; ws=[(nm,8)]; decl+=f"  logic [7:0] {nm};\n"; wr=f"  assign {nm} = {r.choice([f'{v}[7:0] ^ x',f'{v}[7:0]',f'{{{v}[0],{v}[7:1]}}',f'~{v}[7:0]'])};\n"
            sts=[]
            for _ in range(r.randint(1,4)):
                v=r.choice(mine); sts.append(st([v],env+ws*3,lambda r,o=how[v[0]]:o,[]))
            body+=f"  always @(posedge clk) begin {' '.join(sts)} end\n{wr}"; 
        if k!="B": pool+=mine
    return f"""//C clk=2
module {name}(input clk, e, input [7:0] x, y, output logic [{16*len(outs)-1}:0] o);
{decl}{body}  assign o = {{{', '.join(f"16'({v})" for v in outs)}}};
endmodule
"""
if __name__=="__main__":
    import sys; print(make("t",random.Random(int(sys.argv[1]))))
