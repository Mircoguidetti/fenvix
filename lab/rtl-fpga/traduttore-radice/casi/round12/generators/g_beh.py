"""behavioural code as a designer writes it inside always blocks: locals, blocking then non-blocking, loops with break/continue, functions with early return, tasks, structs, arrays, enums, casez/inside, part selects on both sides, ++ += , signed, casts, streams"""
import random
def make(r,top):
    n=r.randint
    P=[1,2,3,4,5,7,8,9,12,16,17,24,31,32,33,40,48,63,64,65,70,96,100,128]
    w=lambda: r.choice(P)
    ins=[(f"i{k}",w(),r.random()<.35) for k in range(n(2,5))]; idx=("ix",n(2,6),False)
    ins.append(idx)
    regs=[(f"r{k}",w(),r.random()<.35) for k in range(n(2,5))]; tmp=[(f"t{k}",w(),r.random()<.3) for k in range(n(1,3))]; wires=[(f"w{k}",w(),r.random()<.3) for k in range(n(1,3))]
    IW=idx[2-1]; AW=r.choice([4,8,13,32,40]); AD=r.choice([2,3,4,5,8]); PW=r.choice([4,8,9]); PD=r.choice([2,3,4])
    fw,fr,fa=w(),w(),w()
    T=[]
    sg=lambda s:"signed " if s else ""
    T.append(f"typedef struct packed {{logic signed [{PW-1}:0] a; logic [{PD-1}:0][2:0] b; logic v;}} st_t;\ntypedef enum logic [1:0] {{E0,E1=2,E2=3}} en_t;")
    inloop=[]
    def atom(sc):
        c=r.random()
        if c<.68: return r.choice(sc)
        if c<.76: q=n(1,40); return f"{q}'{r.choice(['h','sh'])}{r.getrandbits(q):x}"
        if c<.8: return str(n(0,40)) if r.random()<.7 else f"-{n(1,9)}"
        if c<.84: return r.choice(["'0","'1"]) if False else "8'hff"
        if inloop and c<.9: return inloop[-1]
        return r.choice([f"arr[{small(sc)}]",f"sr.a","sr.v",f"sr.b[{small(sc)}]","sr","int'(sr.a)"])
    def ixs(m):
        "an index that never goes past m elements"
        b=0
        while (2<<b)<=m and b<IW: b+=1
        return f"ix[{r.randrange(b)}:0]" if b else "0"
    def small(sc): return r.choice([str(n(0,AD-1)),ixs(AD),ixs(AD),"ix[0]"])
    def vec(sc): return r.choice(sc)
    def E(sc,d):
        if d<=0: return atom(sc)
        c=n(0,27); e=lambda k=1:E(sc,d-k)
        if c<3: return f"({e()} {r.choice('+-')} {e()})"
        if c<5: return f"({e()} {r.choice('&|^')} {e()})"
        if c==5: return f"({e()} * {e()})"
        if c==6: return f"({e()} {r.choice(['<','<=','>','>=','==','!='])} {e()})"
        if c==7: return f"({e()} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(['ix','ix[1:0]',str(n(0,40))])})"
        if c==8: return f"({e()} ? {e()} : {e()})"
        if c==9: return f"{{{e()},{e()}}}" if r.random()<.5 else f"{{{n(1,3)}{{{atomsized(sc)}}}}}"
        if c==10: return f"{r.choice(['~','-','!','&','|','^','~^'])}({e()})"
        if c==11: return f"{r.choice(['$signed','$unsigned'])}({e()})"
        if c==12: return f"{n(1,40)}'({e()})"
        if c==13: return f"fn({e()},{e()})"
        if c==14: return f"({e()} && {e()})" if r.random()<.5 else f"({e()} || {e()})"
        if c==15: return f"({e()} inside {{{n(0,9)},[{n(1,5)}:{n(6,200)}],8'd{n(0,200)}}})"
        if c==16: return f"$countones({e()})" if r.random()<.6 else f"$clog2({e()})"
        if c==17: x=r.choice(ins+regs); return f"{x[0]}[{r.choice([ixs(x[1]),str(n(0,x[1]-1))])}]" if x[1]>1 else x[0]
        if c==18:
            x=r.choice(ins+regs)
            if x[1]<4: return x[0]
            q=n(1,x[1]//2); return f"{x[0]}[{ixs(x[1]-q+1)}{r.choice(['+:',f'+{q-1}-:'])}{q}]" if r.random()<.5 else (lambda lo:f"{x[0]}[{lo+q-1}:{lo}]")(n(0,x[1]-q))
        if c==19: return f"{{<<{r.choice([1,2,4,8])}{{{atomsized(sc)}}}}}" if False else e()
        if c==20: return f"(sr.a {r.choice('+-*')} {e()})"
        if c==21: return f"(ix {r.choice(['/','%'])} {n(1,9)})"
        if c==22: return f"signed'({e()})"
        if c==23: return f"$signed({{1'b0,{atomsized(sc)}}})"
        return e()
    def atomsized(sc): return r.choice([x[0] for x in ins+regs])
    def lhs(kind):
        x=r.choice(kind); c=r.random()
        if x[1]<3 or c<.55: return x[0]
        if c<.7: return f"{x[0]}[{r.choice([ixs(x[1]),str(n(0,x[1]-1))])}]"
        q=n(1,x[1]//2)
        if c<.85: return f"{x[0]}[{ixs(x[1]-q+1)}{r.choice(['+:','+:',f'+{q-1}-:'])}{q}]"
        if c<.95: lo=n(0,x[1]-q); return f"{x[0]}[{lo+q-1}:{lo}]"
        y=r.choice([y for y in kind if y is not x] or [x]); return f"{{{x[0]},{y[0]}}}" if y is not x else x[0]
    lk=[0]
    def S(sc,d,op,kind,ind):
        c=n(0,17); pad=" "*ind
        if d<=0 or c<5:
            if c==0 and op=="<=" : return pad+r.choice([f"arr[{small(sc)}] <= {E(sc,2)};",f"arr[{small(sc)}][{r.choice(['0','1:0','ix[0]'])}] <= {E(sc,1)};",f"sr.a <= {E(sc,2)};",f"sr.b[ix[0]] <= {E(sc,1)};",f"sr <= '{{a:{E(sc,1)},b:{atomsized(sc)},v:{E(sc,1)}}};" if False else f"sr.v <= !sr.v;"])
            return pad+f"{lhs(kind)} {op} {E(sc,2)};"
        if c<9: return pad+f"if ({E(sc,1)}) begin\n"+B(sc,d-1,op,kind,ind+1)+pad+"end"+(f" else begin\n{B(sc,d-1,op,kind,ind+1)}{pad}end" if r.random()<.5 else "")
        if c<11:
            sel=r.choice(["ix[1:0]","sr.a","ix"]); m=r.choice(["case","casez","unique case","priority case","case"])
            items="".join(f"{pad} {k}: begin\n{B(sc,d-1,op,kind,ind+2)}{pad} end\n" for k in sorted(r.sample(range(4),n(1,4))))
            if m=="casez": items=items.replace("0: b","4'b?1?0: b",1)
            return pad+f"{m} ({sel})\n{items}"+(f"{pad} default: {S(sc,0,op,kind,0)}\n" if r.random()<.6 or m.startswith(("u","p")) else "")+pad+"endcase"
        if c<13 and len(inloop)<2:
            lk[0]+=1; i=f"k{lk[0]}"; m=n(2,6); inloop.append(i); body=B(sc,d-1,op,kind,ind+1)
            if r.random()<.4: body+=pad+f" if ({E(sc,1)}) {r.choice(['break','continue'])};\n"+S(sc,0,op,kind,ind+1)+"\n"
            inloop.pop(); return pad+(f"for (int {i}=0; {i}<{m}; {i}++) begin\n" if r.random()<.7 else f"for (int {i}={m}; {i}>0; {i}--) begin\n")+body+pad+"end"
        if op=="<=" and c<15: return pad+f"{r.choice(tmp)[0]} {r.choice(['=','+=','^='])} {E(sc,2)};"
        if op=="<=" and c==15: return pad+f"tk({E(sc,1)}, {r.choice(tmp)[0]});"
        return S(sc,0,op,kind,ind)
    def B(sc,d,op,kind,ind): return "".join(S(sc,d,op,kind,ind)+"\n" for _ in range(n(1,3)))
    ports=["input clk","input rst"]+[f"input {sg(s)}[{a-1}:0] {x}" for x,a,s in ins]+[f"output logic {sg(s)}[{a-1}:0] o{x}" for x,a,s in regs]+[f"output logic [{AW-1}:0] oa","output logic [31:0] os"]+[f"output logic [{a-1}:0] o{x}" for x,a,s in wires]
    base=[x for x,_,_ in ins]; rs=[x for x,_,_ in regs]; ts=[x for x,_,_ in tmp]; ws=[x for x,_,_ in wires]
    T.append(f"module {top}({', '.join(ports)});")
    for x,a,s in regs+tmp+wires: T.append(f" logic {sg(s)}[{a-1}:0] {x};")
    T.append(f" logic {sg(r.random()<.3)}[{AW-1}:0] arr[{AD}]; st_t sr;")
    fs=["a","b"]
    T.append(f" function automatic logic {sg(r.random()<.4)}[{fr-1}:0] fn(input {sg(r.random()<.4)}[{fa-1}:0] a, input [{fw-1}:0] b);\n  logic [{fr-1}:0] x; x = a {r.choice('+^-')} b;\n  if (b[0]) return x {r.choice('&|')} {n(1,99)};\n  for (int q=0;q<{n(2,5)};q++) begin x = {{x, x[{fr-1}]}}; if (x[0]) {r.choice(['x += a','return x','break','continue'])}; x = x ^ q; end\n  {r.choice(['return x;','fn = x; if (a[0]) fn = ~x;'])}\n endfunction")
    T.append(f" task automatic tk(input [{fa-1}:0] a, output [{fw-1}:0] b); b = ~a; if (a[0]) b = a >> 1; endtask")
    # combinational wires in order
    have=base+rs
    for x in wires:
        if r.random()<.5: T.append(f" assign {x[0]} = {E(have,3)};")
        else: T.append(f" always_comb begin\n  {x[0]} = {E(have,1)};\n{B(have,2,'=',[x],2)} end")
        have=have+[x[0]]
    ed=r.choice(["posedge clk","posedge clk","negedge clk"])
    # split registers in two processes sometimes (disjoint)
    k=n(1,len(regs)); groups=[regs[:k],regs[k:]] if regs[k:] else [regs]
    for gi,gr in enumerate(groups):
        own=gi==0; sc=have+(ts if own else [])
        ar=r.random()<.3
        body=(("".join(f"  {x} = {E(have,2)};\n" for x in ts)) if own else "")
        rst="".join(f" {x[0]} <= {n(0,9)};" for x in gr)+(f" sr <= '0; for(int z=0;z<{AD};z++) arr[z] <= z;" if own and r.random()<.7 else "")
        main=body+(B(sc,3,"<=",gr,3) if own else "".join(f"   {lhs([x])} <= {E(sc,3)};\n" for x in gr for _ in range(n(1,2))))
        if own: main+=f"   arr[{small(sc)}] <= {E(sc,2)};\n   if ({E(sc,1)}) sr.a <= {E(sc,2)};\n   sr.b <= {E(sc,1)};\n   sr.v <= {E(sc,1)};\n"
        T.append(f" always_ff @({ed}{' or posedge rst' if ar else ''}) begin\n  if (rst) begin{rst} end else begin\n{main}  end\n end")
    for x,_,_ in regs+wires: T.append(f" assign o{x} = {x};")
    T.append(f" assign oa = arr[{small([])}]; assign os = sr;")
    T.append("endmodule\n"); return "\n".join(T),{"clk":(2,0)}
