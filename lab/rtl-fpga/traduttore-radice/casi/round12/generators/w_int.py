"""expressions whose C++ has the type int: comparisons and small elements, negated, shifted, compared, extended, near 32 and 64 bits"""
def make(name, r):
    W = [1,2,7,8,9,15,16,17,24,31,32,33,40,48,63,64,65,96]
    ins = [(f"a{k}", r.choice(W), r.random()<.4) for k in range(4)]+[("c",1,False),("d",1,False),("i",2,False)]
    ew = r.choice([1,3,8,16,17]); es=r.random()<.5
    vec = ins[:4]
    def var(): 
        n,w,s=r.choice(vec); return n,w
    def small(d):
        k=r.randrange(9)
        if k<3:
            n,w=var(); x=r.choice([n, n, f"{w}'d{r.choice([0,1,3])%(1<<w)}"]); m,_=var(); return f"({m} {r.choice(['==','!=','<','>','<=','>='])} {x})"
        if k<5: return f"m[{r.choice(['i','0','1','c'])}]"
        if k==5: return r.choice(["c","d","(c&&d)","(!c)","(c||d)"])
        if k==6: n,_=var(); return f"({r.choice('&|^')}{n})"
        if k==7 and d: return f"(~{small(d-1)})"
        return r.choice(["$countones(%s)","$onehot(%s)","$clog2(%s)"])%var()[0] if d else "c"
    def e(d):
        if d<=0: return small(0) if r.random()<.7 else var()[0]
        k=r.randrange(15)
        if k<3: return small(d)
        if k<5: return f"({r.choice(['~','-','~','-','!'])}{e(d-1)})"
        if k<7: return f"({e(d-1)} {r.choice(['+','-','*','&','|','^','^~'])} {e(d-1)})"
        if k<9: return f"({e(d-1)} {r.choice(['<<','>>','>>>'])} {r.choice(['i','c',str(r.choice([1,4,8,15,16,24,31,32,33])),'a0[4:0]' if ins[0][1]>5 else 'i'])})"
        if k==9: return f"({e(d-1)} {r.choice(['<','>','<=','>=','==','!='])} {e(d-1)})"
        if k==10: return f"({r.choice(['c','d',small(1)])} ? {e(d-1)} : {e(d-1)})"
        if k==11: return f"{r.choice(['32','64','16','8','40','signed','unsigned','33'])}'({e(d-1)})"
        if k==12: return "{"+f"{r.choice(['c','2\x27d1',small(0)])}, {r.choice(['32','16','8','31'])}'({e(d-1)})"+"}"
        if k==13: return "{"+r.choice(['2','3','32'])+"{"+f"1'({e(d-1)})"+"}}"
        return f"({e(d-1)} {r.choice(['/','%'])} {r.choice(['3','16\x27d7','32\x27d5','-3','8\x27sd5'])})"
    outs=[(f"y{k}", r.choice([1,8,16,31,32,32,33,40,64,64,65,96]), r.random()<.4) for k in range(6)]
    t="//C clk=2\n"+f"module {name}(input clk"+"".join(f", input {'signed ' if s else ''}[{w-1}:0] {n}" for n,w,s in ins)+"".join(f", output logic {'signed ' if s else ''}[{w-1}:0] {n}" for n,w,s in outs)+");\n"
    t+=f" logic {'signed ' if es else ''}[{ew-1}:0] m [4]; always_ff @(posedge clk) m[i] <= {ew}'(a1);\n"
    for n,w,s in outs: t+=f" {r.choice(['assign','always_comb','always_ff @(posedge clk)'])} {n} {'<' if False else ''}= {e(3)};\n"
    return t+"endmodule\n"
