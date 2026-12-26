"""trees of single bits as in parity, hamming codes and flags: &, |, ^, ~ on bits of words of every width, masks, reductions, comparisons with numbers, shifts then the lowest bit; and pieces of words put together again (nibble swaps, masks and shifts, sign extensions written by hand)"""
W=[("a",8),("b",16),("c",32),("d",40),("e",64),("g",70),("h",3),("q",8),("u",33),("v",96)]
def make(name,r):
    P=lambda *x:r.choice(x); regs=r.random()<.6; T=[]
    def bit(d=0):
        n,w=P(*W); k=r.randrange(w); x=r.random()
        if x<.45: return f"{n}[{k}]"
        if x<.55: return f"1'({n} >> {k})"
        if x<.63: return f"(({n} >> {k}) & 1'b1)" if 0 else f"({n}[{k}:{max(0,k-r.randrange(4))}] == {P(0,1,3)})"
        if x<.78: m=r.getrandbits(w) if r.random()<.5 else sum(1<<r.randrange(w) for _ in range(r.randint(1,4))); return f"({P('^','|','&','~^','~|','~&')}({n} {P('&','&','|','^')} {w}'h{m:x}))"
        if x<.88: m=sum(1<<r.randrange(w) for _ in range(r.randint(1,3))); return f"(({n} & {w}'h{m:x}) {P('==','!=')} {P(f'{w}'+chr(39)+f'h{m:x}','0',f'{w}'+chr(39)+f'h{m&-m:x}')})"
        if x<.94: return f"{n}[{P(1,2,3)}'(h)]"
        return P("1'b1","1'b0") 
    def tree(d):
        if d==0 or r.random()<.12: return ("~" if r.random()<.25 else "")+bit()
        x=r.random()
        if x<.12: return f"({tree(d-1)} ? {tree(d-1)} : {tree(d-1)})"
        if x<.18: return f"({tree(d-1)} {P('==','!=')} {tree(d-1)})"
        if x<.24: return f"({P('^','|','&')}{{{', '.join(tree(d-1) for _ in range(r.randint(2,5)))}}})"
        o=P("&","|","^"); return f"{P('','','~')}("+f" {o} ".join(tree(d-1) for _ in range(r.randint(2,6)))+")"
    def word(w,d=0):
        n,m=P(*W); x=r.random(); 
        if d>2 or x<.2: return f"{w}'({n})"
        if x<.4: k=r.randrange(m); l=r.randint(0,k); s=r.randrange(w); return f"{w}'({w}'({n}[{k}:{l}]) << {s})"
        if x<.5: s=r.randrange(1,w); return f"(({word(w,d+1)} << {s}) | ({word(w,d+1)} >> {w-s}))"
        if x<.6: return f"({word(w,d+1)} & {w}'h{r.getrandbits(w):x})"
        if x<.72: 
            parts=[]; left=w
            while left: z=r.randint(1,min(left,m if r.random()<.5 else 9)); nn,mm=P(*W); z=min(z,mm); lo=r.randrange(mm-z+1); parts.append(P(f"{nn}[{lo+z-1}:{lo}]",f"~{nn}[{lo+z-1}:{lo}]",f"{{{z}{{{nn}[{lo}]}}}}")); left-=z
            return "{"+", ".join(parts)+"}"
        if x<.8: return f"({{{w}{{{tree(1)}}}}} {P('&','|','^')} {word(w,d+1)})"
        if x<.86: return f"$signed({word(w,d+1)}) >>> {r.randrange(w)}" if d==0 else f"(~{word(w,d+1)})"
        return f"({word(w,d+1)} {P('^','&','|','+','-')} {word(w,d+1)})"
    L=[]; O=[]
    for i in range(r.randint(8,16)):
        if r.random()<.6: e=tree(r.randint(1,3)); w=1
        else: w=P(4,8,16,31,32,33,64,65,80); e=word(w)
        if regs and r.random()<.4: L.append(f"logic [{w-1}:0] y{i}; always_ff @(posedge clk) y{i} <= {e};")
        elif r.random()<.3: L.append(f"logic [{w-1}:0] y{i}; always_comb if ({tree(1)}) y{i} = {e}; else y{i} = {'~'+chr(39)+'0' if 0 else (word(w) if w>1 else tree(2))};")
        else: L.append(f"wire [{w-1}:0] y{i} = {e};")
        O.append((f"y{i}",w))
    L.append("always_ff @(posedge clk) q <= {q[6:0], "+tree(2)+"}; assign u = {b, a, q, h[0]} ^ 33'(c); assign v = {c, e} + 96'(g);")
    return "\n".join(["//C clk=2 rst",f"module {name}(input clk, rst, input [7:0] a, input [15:0] b, input [31:0] c, input [39:0] d, input [63:0] e, input [69:0] g, input [2:0] h, "+", ".join(f"output [{w-1}:0] o_{o}" for o,w in O)+");","logic [7:0] q; wire [32:0] u; wire [95:0] v;",*L,*(f"assign o_{o} = {o};" for o,w in O),"endmodule",""])
