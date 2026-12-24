"""Generatore del revisore 2: circuiti piccoli e densi di clock interni scritti con = o <=, condizioni iff, vettori a catena, anelli, reset fatti da registri, porte di clock, latch, memorie."""
class C: pass
def module(name,r,n=4):
    L=[]; B=['x','sel','e[0]','e[3]']; K=['clk']; W=['e','d']; R=['rst_n']; c=[0]
    def nm(k): c[0]+=1; return f'{k}{c[0]}'
    bit=lambda:(lambda k: r.choice(B) if k<.6 else f'(~{r.choice(B)})' if k<.75 else f'({r.choice(B)} {r.choice("&|^")} {r.choice(B)})')(r.random())
    word=lambda own=None:(lambda k: (own if own and k<.3 else r.choice(W)) if k<.5 else f'({r.choice(W)} {r.choice("+^&|-")} {r.choice(W+["6h15".replace("h","\'h")])})' if k<.9 else f'({bit()} ? {r.choice(W)} : {r.choice(W)})')(r.random())
    edge=lambda:r.choice(['posedge']*3+['negedge'])
    def sens(iff=.5):
        s=f'{edge()} {r.choice(K)}'
        if r.random()<iff: s+=f' iff {bit()}'
        return s
    def div():
        a=nm('a'); op=r.choice(['=','<=']); k=r.random()
        if k<.5: L.append(f'  reg {a} = {r.randrange(2)}; always @({edge()} {r.choice(K)}) {a} {op} ~{a};')
        elif k<.8: L.append(f'  reg {a} = 0; always @({edge()} {r.choice(K)}) {a} {op} {bit()};')
        else: L.append(f'  reg [1:0] {a}_n = 0; always @({sens(.3)}) {a}_n {op} {a}_n + 1; wire {a} = {a}_n[{r.randrange(2)}];')
        K.append(a); B.append(a)
    def two():
        a,b=nm('a'),nm('b'); o1,o2=r.choice(['=','<=']),r.choice(['=','<=']); s=sens(.3)
        if r.random()<.5: L.append(f'  reg {a} = 0, {b} = 0; always @({s}) begin {a} {o1} ~{a}; {b} {o2} {bit()}; end')
        else: L.append(f'  reg {a} = 0, {b} = 0; always @({s}) {a} {o1} ~{a}; always @({s}) {b} {o2} {bit()};')
        K.append(a); B.extend([a,b])
    def flag(): a=nm('f'); L.append(f"  reg {a}; always @({sens()}{f' or negedge {r.choice(R)}) if (!{R[-1]}) {a} <= {r.randrange(2)}; else' if r.random()<.4 else ')'} {a} <= {bit()};"); B.append(a); (R.append(a) if r.random()<.25 else None)
    def reg():
        q=nm('q'); s=sens()
        if r.random()<.4: z=r.choice(R); L.append(f"  reg [5:0] {q}; always @({s} or negedge {z}) if (!{z}) {q} <= {r.choice(['0','6h2a'.replace('h',chr(39)+'h'),'d'])}; else {q} <= {word(q)};")
        else: L.append(f'  reg [5:0] {q}; always @({s}) {q} <= {word(q)};')
        W.append(q); B.append(f'{q}[{r.randrange(6)}]')
    def chain():
        k=nm('k'); m=[f'  assign {k}[{i}] = {(k+f"[{i-1}] "+r.choice("&|^")+" ") if i else ""}{bit()};' for i in range(r.choice([2,3,4]))]; n=len(m)
        if r.random()<.5: r.shuffle(m)
        L.append(f'  wire [{n-1}:0] {k};'); L.extend(m); B.extend([f'{k}[{n-1}]',f'{k}[1]'])
        if r.random()<.15: K.append(f'{k}[{n-1}]')
    def loop(): a,b=nm('h'),nm('h'); L.append(f'  wire {a}, {b}; assign {a} = {bit()} | {b}; assign {b} = {bit()} & {a};'); B.extend([a,b])
    def gate():
        g=nm('g'); k=r.choice(K); L.append(f'  reg {g}_l; always @* if (!{k}) {g}_l = {bit()}; wire {g} = {k} & {g}_l;' if r.random()<.7 else f'  wire {g} = {k} & {bit()};'); K.append(g)
    def latch(): l=nm('l'); L.append(f'  reg [5:0] {l}; always_latch if ({r.choice([bit(),r.choice(K),"!"+r.choice(K)])}) {l} = {word()};'); W.append(l); B.append(l+'[1]')
    def wire(): b=nm('w'); L.append(f'  wire {b} = {bit()};'); B.append(b); (R.append(b) if r.random()<.1 else None)
    def mem(): m,q=nm('m'),nm('q'); L.append(f'  reg [5:0] {m} [0:7]; reg [5:0] {q}; always @({sens()}) begin if ({bit()}) {m}[{r.choice(W)}[2:0]] <= {word()}; {q} <= {m}[{r.choice(W)}[2:0]]; end'); W.append(q)
    def func(): f=nm('fw'); L.append(f'  function {f}(input a, input b); {f} = (a & {r.choice(B)}) {r.choice("|^")} b; endfunction wire {f}_y = {f}({bit()}, {bit()});'); B.append(f+'_y')
    def fsm(): s=nm('s'); L.append(f"  reg [1:0] {s} = 0; always @({sens(.3)}) case ({s}) 0: if ({bit()}) {s} <= 1; 1: {s} <= {bit()} ? 2 : 3; default: {s} <= {{1'b0, {bit()}}}; endcase"); B.extend([f'{s}[0]',f'({s} == 2)'])
    r.choice([div,two])()
    for f in r.choices([div,two,flag,reg,reg,chain,chain,loop,gate,latch,wire,mem,func,fsm],k=n+r.randrange(4)): f()
    reg(); w=[x for x in W if x not in('e','d')]; b=[x for x in B if '(' not in x]
    return f"module {name}(input clk, input rst_n, input x, input sel, input [5:0] d, input [5:0] e, output [{6*len(w)-1}:0] o, output [{len(b)-1}:0] p);\n"+'\n'.join(L)+f"\n  assign o = {{{', '.join(w)}}}; assign p = {{{', '.join(b)}}};\nendmodule\n"
