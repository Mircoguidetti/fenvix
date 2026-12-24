"""arrays and static function variables in combinational processes and latches, read and written in many orders; also from registers, with derived clocks"""
import random
def module(name,r):
    W=r.choice([1,2,4]); N=r.choice([2,3,4]); L=[]; w=["d","e"]; b=["x","y","z"]; outs=[]; R=f"[{W-1}:0]"; n=[0]
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    ck=["clk"]
    def bit(): return r.choice([r.choice(b),r.choice(b),f"{r.choice(w)}[{r.randrange(W)}]",f"!{r.choice(b)}",f"({r.choice(b)} & {r.choice(b)})",f"({r.choice(b)} ^ {r.choice(b)})","clk","!clk"][:r.choice([6,6,8])])
    def ex(): return r.choice([r.choice(w),r.choice(w),f"({r.choice(w)} ^ {r.choice(w)})",f"({r.choice(w)} + 1)",f"({bit()} ? {r.choice(w)} : {r.choice(w)})"])
    def idx(): return r.choice([str(r.randrange(N)),str(r.randrange(N)),r.choice(b),"i2" ,f"{{{r.choice(b)},{r.choice(b)}}}"])
    def regs():
        q=nm("r"); c=r.choice(ck); L.append(f"logic {R} {q}; always @({r.choice(['posedge','posedge','negedge'])} {c}) {q} <= {ex()};"); w.append(q); outs.append(q)
        if r.random()<.6: g=nm("b"); L.append(f"logic {g}; always @(posedge {c}) {g} <= {bit()};"); b.append(g)
    def arr():
        m,q,t=nm("m"),nm("q"),nm("t"); kind=r.choice(["always_latch","always_latch","always @*","always_comb"]); S=[]; cond=lambda: r.choice([f"if ({bit()}) ",f"if ({bit()}) ",""])
        mem=lambda: f"{m}[{idx()}]"+(f"[{r.randrange(W)}]" if r.random()<.15 else "")
        for _ in range(r.randint(1,4)):
            k=r.randrange(6)
            if k<=2: S.append(f"{cond()}{m}[{idx()}] = {ex()};")
            elif k==3: S.append(f"{cond()}{t} = {m}[{idx()}] ^ {ex()};")
            elif k==4 and W>1: S.append(f"{cond()}{m}[{idx()}][{r.randrange(W)}] = {bit()};")
            else: S.append(f"{cond()}{m}[{idx()}] = {r.choice([t,m+'['+idx()+']'])};" if r.random()<.35 else f"for (int i = 0; i < {N}; i++) if ({r.choice(w)}[i % {W}]) {m}[i] = {ex()};")
        if kind=="always_comb": S=[f"for (int i = 0; i < {N}; i++) {m}[i] = {ex()}; {t} = {ex()};"]+S
        L.append(f"logic {R} {m} [0:{N-1}]"+(f" = '{{default: {r.randrange(1<<W)}}}" if r.random()<.3 and kind!='always_comb' else "")+f"; logic {R} {t}; {kind} begin {' '.join(S)} end wire {R} {q} = {m}[{idx()}] ^ {t};"); w.extend([q,t]); outs.append(q)
        if r.random()<.25: c=nm("c"); L.append(f"wire {c} = {m}[{r.randrange(N)}][0];"); ck.append(c)
    def two():
        m,q=nm("m"),nm("q"); L.append(f"logic {R} {m} [0:{N-1}]; for (genvar g = 0; g < {N}; g++) begin always_latch if ({bit()} && {r.choice(w)}[g % {W}]) {m}[g] = {ex()}; end wire {R} {q} = {m}[{idx()}];"); w.append(q); outs.append(q)
    def fun():
        f,q=nm("f"),nm("q"); arrs=r.random()<.6
        if arrs: L.append(f"function {R} {f}(input {R} a, input c); logic {R} s [0:1]; begin if (c) s[{r.choice(['0','a[0]'])}] = a; {f} = s[{r.choice(['0','c','a[0]'])}]; {r.choice(['','s[1] = a;','s[0] = s[1];'])} end endfunction")
        else: L.append(f"function {R} {f}(input {R} a, input c); logic {R} s; begin if (c) s = a; {f} = s; {r.choice(['','s = ~a;'])} end endfunction")
        call=lambda: f"{f}({ex()}, {bit()})"
        L.append(r.choice([f"wire {R} {q} = {call()};",f"logic {R} {q}; always @(posedge clk) {q} <= {call()};",f"wire {R} {q} = {call()} ^ {call()};",f"logic {R} {q}; always_comb begin {q} = {call()}; if ({bit()}) {q} = {call()}; end"])); w.append(q); outs.append(q)
    def past():
        q=nm("q"); m=nm("m"); L.append(f"logic {R} {q}; logic {R} {m} [0:{N-1}]; always_latch if ({bit()}) {m}[{idx()}] = {ex()}; always @(posedge {r.choice(ck)}) {q} <= {r.choice([f'$past({m}[{r.randrange(N)}])',f'{m}[{idx()}]',f'$sampled({r.choice(w)})'])};"); w.append(q); outs.append(q)
    for f in [r.choice([arr,fun,regs])]+r.choices([regs,arr,two,fun,past],weights=[3,4,2,2,1],k=r.randint(1,4)): f()
    return f"module {name}(input clk, input x, y, z, input [1:0] i2, input {R} d, e, output [{W*len(outs)-1}:0] o);\n  "+"\n  ".join(L)+f"\n  assign o = {{{', '.join(outs)}}};\nendmodule\n","clk=2"
