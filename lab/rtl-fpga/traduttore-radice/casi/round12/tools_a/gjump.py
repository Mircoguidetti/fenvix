"""jump-heavy procedural code: functions with early return, continue/break/disable, tasks with outputs, static locals; comb, ff and latch-free"""
import random
class G:
    def __init__(s,r): s.r=r; s.n=0; s.W=r.choice([2,4,8])
    def nm(s,p): s.n+=1; return f"{p}{s.n}"
    def bit(s,v): 
        r=s.r; w=r.choice(v)
        return r.choice([f"{w}[{r.randrange(s.W)}]",f"{w}[{r.randrange(s.W)}]",f"!{w}[{r.randrange(s.W)}]",f"({w} == {r.randrange(1<<s.W)})",f"({w} < {r.choice(v)})",f"(^{w})"])
    def ex(s,v,d=0):
        r=s.r; k=r.random()
        if k<.35: return r.choice(v)
        if k<.5: return f"{s.W}'d{r.choice([0,(1<<s.W)-1,r.randrange(1<<s.W)])}"
        if d>1: return r.choice(v)
        if k<.62: return f"({s.bit(v)} ? {s.ex(v,d+1)} : {s.ex(v,d+1)})"
        if k<.7: return f"{{{s.W}{{{s.bit(v)}}}}}"
        return f"({s.ex(v,d+1)} {r.choice('+-&|^')} {s.ex(v,d+1)})"
    def body(s,v,t,d,jumps,ff=False,loop=None):
        """statements; v readable, t writable (list), jumps list of allowed jump statements"""
        r=s.r; out=[]
        for _ in range(r.randint(1,3 if d else 4)):
            k=r.random(); a="<=" if ff else "="
            if k<.34 or d>3:
                x=r.choice(t); j=r.random()
                if j<.5: out.append(f"{x} {a} {s.ex(v)};")
                elif loop and j<.8: out.append(f"{x}[{loop} % {s.W}] {a} {s.bit(v)};")
                else: out.append(f"{x}[{r.randrange(s.W)}] {a} {s.bit(v)};")
            elif k<.6:
                e=f"if ({s.bit(v)}) begin {s.body(v,t,d+1,jumps,ff,loop)} end"
                if r.random()<.4: e+=f" else begin {s.body(v,t,d+1,jumps,ff,loop)} end"
                out.append(e)
            elif k<.72 and jumps: out.append(f"if ({s.bit(v)}) {r.choice(jumps)}")
            elif k<.82 and jumps: x=r.choice(t); out.append(f"if ({s.bit(v)}) begin {x} {a} {s.ex(v)}; {r.choice(jumps)} end")
            elif k<.92 and d<2:
                i=s.nm("i"); n=r.choice([2,3,4]); out.append(f"for (int {i} = 0; {i} < {n}; {i}++) begin {s.body(v,t,d+1,jumps+['continue;','break;'],ff,i)} end")
            elif d<3:
                b=s.nm("blk"); out.append(f"begin : {b} {s.body(v,t,d+1,jumps+[f'disable {b};'],ff,loop)} end")
            elif d<3:
                out.append(f"case ({r.choice(v)}[1:0]) 0: begin {s.body(v,t,d+1,jumps,ff,loop)} end 1: begin {s.body(v,t,d+1,jumps,ff,loop)} end default: begin {s.body(v,t,d+1,jumps,ff,loop)} end endcase")
        return " ".join(out)
def module(name,r):
    s=G(r); W=s.W; L=[]; v=["a","b","c"]; R=f"[{W-1}:0]"; funcs=[]; outs=[]
    for k in range(r.randint(1,3)):
        kind=r.randrange(5)
        if kind<=1:
            f=s.nm("f"); L.append(f"function automatic {R} {f}(input {R} x, input {R} y); logic {R} t; t = {s.ex(['x','y'])}; {f} = {s.ex(['x','y'])}; {s.body(['x','y','t',f],['t',f],0,[f'return {s.ex(chr(120)+chr(121))};','return x;','return t;'])} endfunction")
            q=s.nm("q")
            if kind==0: L.append(f"logic {R} {q}; assign {q} = {f}({s.ex(v)}, {s.ex(v)});")
            else: L.append(f"logic {R} {q}; always_ff @(posedge clk) {q} <= {f}({s.ex(v+[q])}, {s.ex(v)});")
            v.append(q); outs.append(q)
        elif kind==2:
            q,t=s.nm("q"),s.nm("t"); L.append(f"logic {R} {q}, {t}; always_comb begin {q} = {s.ex(v)}; {t} = {s.ex(v)}; {s.body(v+[q,t],[q,t],0,[])} end"); v+=[q,t]; outs+=[q,t]
        elif kind==3:
            q,t=s.nm("q"),s.nm("t"); L.append(f"logic {R} {q}, {t}; always_ff @(posedge clk) begin {s.body(v+[q,t],[q,t],0,[],True)} end"); v+=[q,t]; outs+=[q,t]
        else:
            q,t,k2=s.nm("q"),s.nm("t"),s.nm("tk"); L.append(f"task automatic {k2}(input {R} x, output {R} y, inout {R} z); y = x; {s.body(['x','y','z'],['y','z'],0,['return;'])} endtask logic {R} {q}, {t}; always_ff @(posedge clk) begin {k2}({s.ex(v)}, {q}, {t}); end"); v+=[q,t]; outs+=[q,t]
    return f"module {name}(input clk, input {R} a, b, c, output [{W*len(outs)-1}:0] o);\n "+"\n ".join(L)+f"\n assign o = {{{', '.join(outs)}}};\nendmodule\n", "clk=2"
