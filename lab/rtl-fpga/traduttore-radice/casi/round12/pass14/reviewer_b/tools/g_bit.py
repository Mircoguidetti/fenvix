"""trees of bit operations as decoders, parity and masks have them: many bits of a few variables joined by & | ^ with constants, comparisons of slices with constants, shifts and masks, conditions that share pieces, on widths
around 8, 16, 32, 64 and more; what V3Const (bit-op tree), V3Dfg and V3Table rewrite"""
def make(name,r):
    c=r.choice; W=[c([1,3,7,8]),c([8,9,15,16]),c([17,31,32]),c([33,40,63,64]),c([65,70,96,100,128,130])]; V=[f"v{i}" for i in range(5)]
    vs=r.sample(range(5),r.randint(2,4)); L=[]; P=[]
    for i in vs:
        k=r.random()
        if k<.45: P.append(f"input {c(['','signed '])}[{W[i]-1}:0] v{i}")
        else: P.append(f"input [{W[i]-1}:0] p{i}"); L.append(f" logic {c(['','signed '])}[{W[i]-1}:0] v{i}; "+(f"always_ff @(posedge clk) v{i} <= p{i};" if k<.75 else f"assign v{i} = p{i} {c(['^ 5','>> 1','+ 1','& ~(p%d >> 3)'%i,'| 9'])};" if k<.9 else f"always_ff @(posedge clk) if (p{i}[0]) v{i} <= {{p{i}[{W[i]-1}:1], ^v{i}}}; else v{i} <= v{i} << 1;" if W[i]>1 else f"assign v{i} = ~p{i};"))
    wires=[]   # (name, width)
    def bit(d=0):
        k=r.random(); i=c(vs); v=f"v{i}"; w=W[i]
        if wires and k<.15:
            n,x=c(wires); return n if x==1 else f"{n}[{r.randrange(x)}]"
        if k<.5 or d>3: return f"{c(['','','~','!'])}{v}[{r.randrange(w)}]"
        if k<.62:
            m=r.getrandbits(w)&r.getrandbits(w)&r.getrandbits(w); q=c([m,m,0,m&r.getrandbits(w),r.getrandbits(w)]); return f"(({v} & {w}'h{m:x}) {c(['==','!='])} {w}'h{q:x})"
        if k<.74:
            lo=r.randrange(w); hi=r.randrange(lo,w); n=hi-lo+1; return f"({v}[{hi}:{lo}] {c(['==','!=','==','!=','>','<='])} {n}'h{r.choice([0,(1<<n)-1,r.getrandbits(n)]):x})"
        if k<.80:
            lo=r.randrange(w); hi=r.randrange(lo,w); return f"({c('&|^')}{c(['','~'])}{v}[{hi}:{lo}])"
        if k<.86:
            m=r.getrandbits(w); return f"({c('|^')}({v} & {w}'h{m:x}))" if r.random()<.6 else f"(&({v} | {w}'h{m:x}))"
        if k<.90: s=r.randrange(w); return f"(({v} >> {s}) & 1'b1) {c(['==','!='])} {r.randrange(2)}" if 0 else f"1'(({v} {c(['>>','>>>'])} {s}) & {c([1,1,3])})"
        op=c("&|^"); n=r.randint(2,6); return "("+f" {op} ".join(bit(d+1) for _ in range(n))+")"
    def word(w,d=0):
        k=r.random()
        if d>2 or k<.25:
            i=c(vs); x=f"v{i}"; return f"{w}'({x})" if r.random()<.5 else f"{w}'({x} >> {r.randrange(W[i])})"
        if k<.4: return f"{{{w}{{{bit()}}}}}"
        if k<.6: return f"({word(w,d+1)} {c('&|^')} {word(w,d+1)})"
        if k<.7: return f"({word(w,d+1)} {c('&|^')} {w}'h{r.getrandbits(w):x})"
        if k<.8 and w>2: a=r.randint(1,w-1); return f"{{{word(w-a,d+1)}, {word(a,d+1)}}}"
        if k<.88: return f"({bit(1)} ? {word(w,d+1)} : {word(w,d+1)})"
        if k<.93: return f"~({word(w,d+1)})"
        return f"({word(w,d+1)} {c(['<<','>>'])} {r.randrange(w)})"
    for k in range(r.randint(3,6)):
        w=1 if r.random()<.55 else c([2,5,8,17,32,33,64,66]); L.append(f" wire [{w-1}:0] t{k} = {bit() if w==1 else word(w)};"); wires.append((f"t{k}",w))
    o=[]
    for k in range(r.randint(3,6)):
        w=1 if r.random()<.5 else c([2,8,31,32,40,64,70]); e=(lambda: bit()) if w==1 else (lambda: word(w)); o.append(f"output logic [{w-1}:0] o{k}"); q=r.random()
        if q<.4: L.append(f" assign o{k} = {e()};")
        elif q<.65: L.append(f" always_ff @(posedge clk) o{k} <= {e()};")
        elif q<.8: L.append(f" always_ff @(posedge clk) if ({bit()}) o{k} <= {e()}; else if ({bit()}) o{k} <= {e()};")
        else: L.append(f" always_comb if ({bit()}) o{k} = {e()}; else if ({bit()}) o{k} = {e()}; else o{k} = {e()};")
    return f"//C clk=2\nmodule {name}(input clk, {', '.join(P+o)});\n"+"\n".join(L)+"\nendmodule\n"
