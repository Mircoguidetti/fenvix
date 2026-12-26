"""random wide arithmetic, signed and not, constants mixed in, tables (case) and functions. Changed: no exponent of more than 32 bits, where every model of Verilator is wrong (pq1 of pass26)"""
def make(name, r):
    P=[("a",r.choice([8,31,32,33,63,64,65,95,96,100]),r.random()<.5),("b",r.choice([1,8,16,32,33,64,65,128]),r.random()<.5),("c",r.choice([1,3,5,7,8,32,64]),r.random()<.4)]
    L=["//C clk=2",f"module {name}(input clk, "+", ".join(f"input {'signed ' if s else ''}[{w-1}:0] {n}" for n,w,s in P)+", output logic [63:0] o0, o1, o2, output logic [99:0] o3);"]
    V=list(P)
    def k(): 
        w=r.choice([1,2,8,16,31,32,33,64,65,70]); x=r.choice([0,1,(1<<w)-1,1<<w-1,r.getrandbits(w),w]) & (1<<w)-1; return f"{w}'{r.choice(['','s'])}h{x:x}"
    def e(d):
        if d<=0 or r.random()<.12:
            if r.random()<.25: return k()
            n,w,s=r.choice(V); q=r.random()
            if w>4 and q<.15: lo=r.randrange(w-2); return f"{n}[{r.randrange(lo,w)}:{lo}]"
            if w>4 and q<.3: return f"{n}[{r.choice(['c','c','a[2:0]','3','(c + 1)','(c * 3)'])} {r.choice(['+:','-:'])} {r.choice([1,2,8,min(w,33)])}]" if w>40 or True else n
            if q<.4: return f"{n}[{r.choice(['c','b[1:0]','0',str(w-1)])}]"
            return n
        q=r.random(); x=e(d-1); 
        if q<.12: return f"{r.choice(['~','-','!','&','|','^','~^','~&'])}({x})"
        if q<.2: return f"{r.choice(['$signed','$unsigned'])}({x})"
        if q<.28: return f"{r.choice([1,4,8,31,33,64,65,90])}'({x})"
        if q<.34: return f"{{{r.randint(1,4)}{{{x}}}}}"
        y=e(d-1)
        if q<.42: return f"{{{x}, {y}}}"
        if q<.52: return f"({e(d-2)} ? {x} : {y})"
        if q<.64: return f"({x} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(['c',y,'c[1:0]' if P[2][1]>1 else 'c',str(r.choice([1,31,32,33,63,64,65,100]))])})"
        if q<.74: return f"({x} {r.choice(['<','>','<=','>=','==','!=','===','&&','||'])} {y})"
        if q<.8: return f"({x} {r.choice(['/','%'])} {r.choice([y,k(),x])})"
        if q<.83: return f"({r.choice(['2',x])} ** {r.choice(['c' if P[2][1]<33 else 'c[4:0]','2','3','0'])})"
        return f"({x} {r.choice(['+','-','*','&','|','^','~^','+','-'])} {y})"
    for i in range(r.randint(1,4)):
        w=r.choice([1,8,32,33,64,65,120]); s=r.random()<.5; L.append(f"{'logic' if r.random()<.5 else 'wire'} {'signed ' if s else ''}[{w-1}:0] v{i}; "); 
        if L[-1].startswith("wire"): L.append(f"assign v{i} = {e(3)};")
        elif r.random()<.5: L.append(f"always_ff @(posedge clk) v{i} <= {e(3)};")
        else: L.append(f"always_comb case ({r.choice(['c','b','a'])}) " + " ".join(f"{x}: v{i} = {e(2)};" for x in range(0 if P[2][1]<3 else r.randint(1,6))) + f" default: v{i} = {e(3)}; endcase")
        V.append((f"v{i}",w,s))
    for i in range(4): L.append(f"assign o{i} = {e(4)};" if i!=1 else f"always_ff @(posedge clk) o1 <= {e(4)};")
    return "\n".join(L+["endmodule"])+"\n"
