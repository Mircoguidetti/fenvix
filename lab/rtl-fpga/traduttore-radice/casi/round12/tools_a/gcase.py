"""case / casez / casex / case inside with many items and wide selectors, tables, in comb, ff, functions; missing defaults with full_case, duplicated items, ranges, x digits"""
import random
def module(name,r):
    L=[]; outs=[]; SW=r.choice([3,4,6,7,9,16,31,32,33,40,64,65,70]); W=r.choice([1,4,8,17,32,33,64,65,90])
    low=r.randint(2,min(SW,7)); at=r.randrange(SW-low+1)
    # selector built so that hits happen
    L.append(f"wire [{SW-1}:0] s; assign s = {{{SW}{{1'b0}}}} | ({SW}'(k) << {at}) | (hi ? {SW}'h{r.getrandbits(SW):x} & ~({SW}'d{(1<<low)-1} << {at}) : {SW}'d0);")
    def pat(z):
        base=[*format(((r.getrandbits(low))<<at)|(0 if r.random()<.75 else r.getrandbits(SW)&~(((1<<low)-1)<<at)),f"0{SW}b")]
        if z:
            for i in range(SW):
                if r.random()<r.choice([.1,.5]): base[i]=r.choice("?z" if z=="casez" else "?xz")
        return f"{SW}'b"+"".join(base)
    def val(): return r.choice([f"{W}'h{r.getrandbits(W):x}",f"{W}'h{r.getrandbits(W):x}",f"{W}'h{r.getrandbits(W):x}","a","~a",f"(a + {W}'d{r.randrange(8) if W>3 else 1})","'0","'1"]) if r.random()<P else f"{W}'h{r.getrandbits(W):x}"
    for i in range(r.randint(1,2)):
        P=r.choice([0,0,.5]); z=r.choice(["","casez","casex","inside","",""]); n=r.choice([2,5,9,17,33,60]); q=f"q{i}"; seen=[]; items=[]
        for _ in range(n):
            ps=[pat(z if z!="inside" else ("casez" if r.random()<.5 else "")) for _ in range(r.choice([1,1,1,2,3]))]
            if z=="inside" and r.random()<.3: a,b=sorted((r.getrandbits(low)<<at,r.getrandbits(low)<<at)); ps.append(f"[{SW}'d{a}:{SW}'d{b}]")
            items.append(f"{', '.join(ps)}: {q}{{A}} {val()};" if r.random()<.93 else f"{ps[0]}: ;")
        d=r.random()<.6; items2=" ".join(items)+(f" default: {q}{{A}} {val()};" if d else "")
        head=(r.choice(["","","unique ","priority ","unique0 "]) if d else r.choice(["","unique0 ","priority "]))+(z if z.startswith("case") else "case")+" (s)"+(" inside" if z=="inside" else "")
        prag=r.choice(["","","// synopsys full_case\n","// synopsys parallel_case\n"]); k=r.randrange(3)
        L.append(f"logic [{W-1}:0] {q};")
        if k==0: L.append(f"always_comb begin {q} = a; {head} {prag} {items2.replace('{A}','=')} endcase end")
        elif k==1: L.append(f"always_ff @(posedge clk) {head} {prag} {items2.replace('{A}','<=')} endcase")
        else: L.append(f"function automatic [{W-1}:0] f{i}(input [{SW-1}:0] s, input [{W-1}:0] a); f{i} = '0; {head} {prag} {items2.replace('{A}','=').replace(q+' =',f'f{i} =')} endcase endfunction assign {q} = f{i}(s, a);")
        outs.append(q)
    return f"module {name}(input clk, input hi, input [{low-1}:0] k, input [{W-1}:0] a, output [{W*len(outs)-1}:0] o);\n  "+"\n  ".join(L)+f"\n  assign o = {{{', '.join(outs)}}};\nendmodule\n","clk=2"
