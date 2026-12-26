"""small circuits where given clocks are data of latches, opens, conditions, and starts are made of latches"""
def make(name, r):
    n=r.choice([1,2,2,3]); ck=["c0","c1","c2"][:n]; per=[r.choice(["2","4","6@1","6","10@3","4@1"]) for _ in ck]
    L=["//C "+",".join(f"{c}={p}" for c,p in zip(ck,per)),f"module {name}(input {', '.join(ck)}, input e, f, input [1:0] d, output logic [3:0] o0, o1, output o2);","wire unused = 0;"]
    S=[*ck,*ck,"e","f","d[0]"]
    def lit(): return r.choice(["","!"])+r.choice(S)
    def ex(k=2):
        q=r.random()
        if k==0 or q<.35: return lit()
        if q<.8: return f"({ex(k-1)} {r.choice('&&|^')} {ex(k-1)})"
        return f"({lit()} ? {ex(k-1)} : {ex(k-1)})"
    for i in range(r.randint(1,3)):
        q=r.random(); v=f"l{i}"; o=r.choice([lit(),lit(),f"{lit()} & {lit()}",f"{lit()} | {lit()}"])
        if q<.6: L.append(f"logic {v}{r.choice(['','',' = 1'])}; always_latch if ({o}) {v} = {ex(1)};")
        elif q<.75: L.append(f"logic [1:0] {v}_; always_latch if ({o}) {v}_ = {{{ex(1)}, {ex(0)}}}; wire {v} = {v}_[{r.choice([0,1,'d[1]'])}];")
        else: L.append(f"logic {v}; always_ff @({r.choice(['posedge','negedge'])} {r.choice(S[:n]+S[n*2:-3]+ck)}) {v} <= {ex(1)};")
        S+=[v,v]
        if r.random()<.6: L.append(f"wire w{i} = {r.choice([v,'!'+v])} {r.choice('&&|')} {lit()};"); S.append(f"w{i}")
    ed=lambda:r.choice(["posedge","negedge"])
    st=lambda:r.choice([x for x in S if x[0] in "lw"]+ck[:1]); iff=lambda:r.choice(["","","",f" iff {ex(1)}"])
    L.append(f"always_ff @({ed()} {st()}{iff()}) o0 <= o0 + {r.choice(['1','1','{3{'+lit()+'}}','o1'])};")
    L.append(f"always_ff @({ed()} {st()}{iff()}{r.choice(['','',f' or {ed()} {st()}'])}) {r.choice(['',f'if ({lit()}) '])}o1 <= {r.choice(['o1 + 1','o0','d','~o1'])};")
    L.append(f"assign o2 = {r.choice(['0','0','0',ex(1)])};")
    return "\n".join([*L,"endmodule"])+"\n"
