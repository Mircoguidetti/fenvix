"""full-case / complementary-if forms in every place"""
import re
def expr(r,w,names):
    k=r.randrange(9); n=r.choice(names)
    if k==0: return f"{w}'d{r.randrange(1<<w)}"
    if k==1: return f"({n} + {w}'d{r.randrange(1<<w)})"
    if k==2: return f"~{n}"
    if k==3: return f"({n} ^ {r.choice(names)})"
    if k==4: return f"{w}'(s)"
    if k==5: return "'0"
    if k==6: return f"({n} & {r.choice(names)})"
    return n
def lit(r,v,sw):
    return r.choice([f"{v}",f"{sw}'d{v}",f"{sw}'b{v:0{sw}b}",f"3'd{v}" if sw<3 else f"{sw}'d{v}",f"{sw}'h{v:x}"])
def body(r,w,sw,ind="  "):
    """statements writing q of w bits"""
    o=[]; N=1<<sw; names=["a","b"]
    miss=r.random()<.25
    k=r.randrange(8); E=lambda: expr(r,w,names)
    tgt=lambda: "q"
    def asg(): 
        if w>1 and r.random()<.25: c=r.randrange(1,w); return f"begin q[{c-1}:0] = {c}'({E()}); q[{w-1}:{c}] = {w-c}'({E()}); end"
        return f"q = {E()};"
    if k<=2:
        kw=r.choice(["case","case","casez","unique case","priority case"]); vals=list(range(N)); 
        if r.random()<.5: r.shuffle(vals)
        if miss: vals.pop()
        o.append(f"{kw} (s)")
        while vals:
            g=[vals.pop(0) for _ in range(min(len(vals),r.choice([1,1,2])))]
            o.append("  "+", ".join(lit(r,v,sw) for v in g)+": "+asg())
        o.append("endcase")
    elif k==3:
        c=r.choice(["s[0]","s == 1","s < 2","(s & 1) != 0","|s","^s"]); o+= [f"if ({c}) {asg()}",f"if (!({c})) {asg()}"]
        if miss: o.pop()
    elif k==4:
        o.append("case (1'b1)"); o+= [f"  s == {v}: {asg()}" for v in range(N-(1 if miss else 0))]; o.append("endcase")
    elif k==5:
        o+= [f"if (s == {v}) {asg()}" for v in range(N-(1 if miss else 0))]
    elif k==6:
        o.append(" else ".join(f"if (s == {v}) {asg()}" for v in range(N-(1 if miss else 0))))
    else:
        h=N//2; o.append(f"if (s < {h}) case (s) "+" ".join(f"{v}: {asg()}" for v in range(h))+" endcase else case (s) "+" ".join(f"{v}: {asg()}" for v in range(h,N-(1 if miss else 0)))+" endcase")
    # reread
    for _ in range(r.randrange(1,4)):
        j=r.randrange(9); b=r.randrange(w)
        if j==0: o.append(f"if (q[{b}]) q = {E()};")
        elif j==1: o.append(f"q = q[{b}] ? {E()} : q;")
        elif j==2: o.append(f"z = q == {r.randrange(1<<w)} ? a : q;")
        elif j==3: o.append(f"if (q > b) z = q; else z = ~q;")
        elif j==4: o.append(f"q = q + 1;")
        elif j==5: o.append(f"for (int i = 0; i < {w}; i++) z[i] = q[{w-1} - i];")
        elif j==6: o.append(f"case (q[{b}]) 0: z = a; 1: z = b; endcase")
        elif j==7: o.append(f"z = q; q[{b}] = c;")
        else: o.append(f"z = c && q[{b}] ? q : z ^ b;")
    return o
def made(r):
    w=r.choice([1,1,2,4,8]); sw=r.choice([1,2,2,3]); st=body(r,w,sw); T=f"logic [{w-1}:0]"
    if w==1 : 
        st=[x.replace("q[0]","q[0]") for x in st]
    B="\n    ".join(st); pl=r.randrange(9); ports=f"input clk, c, input [{sw-1}:0] s, input [{w-1}:0] a, b"; outs=f"output {T} y, v"
    if pl==0: m=f"module t({ports}, {outs}); {T} q, z;\n always_comb begin z = 0;\n    {B}\n end assign y = q, v = z; endmodule"
    elif pl==1: m=f"module t({ports}, {outs}); {T} q, z;\n always @* begin z = 0;\n    {B}\n end assign y = q, v = z; endmodule"
    elif pl==2: m=f"module t({ports}, {outs}); {T} q, z;\n always @(posedge clk) begin z = 0;\n    {B}\n y <= q; v <= z; end endmodule"
    elif pl==3: m=f"module t({ports}, {outs}); function automatic logic [{2*w-1}:0] f(input c, input [{sw-1}:0] s, input [{w-1}:0] a, b); {T} q, z; begin q = 0; z = 0;\n    {B}\n f = {{q, z}}; end endfunction assign {{y, v}} = f(c, s, a, b); endmodule"
    elif pl==4: m=f"module t({ports}, {outs}); {T} q, z; task tt; z = 0;\n    {B}\n endtask always @* tt; assign y = q, v = z; endmodule"
    elif pl==5: m=f"module t({ports}, {outs}); for (genvar g = 0; g < 1; g++) begin : G {T} q, z;\n always_comb begin z = 0;\n    {B}\n end assign y = q, v = z; end endmodule"
    elif pl==6: m=f"module u({ports}, {outs}); always_comb begin : B {T} q, z; z = 0; q = a;\n    {B}\n y = q; v = z; end endmodule module t({ports}, {outs}); u i(.*); endmodule"
    elif pl==7: m=f"package p; function automatic logic [{2*w-1}:0] f(input c, input [{sw-1}:0] s, input [{w-1}:0] a, b); {T} q, z; z = 0; q = '1;\n    {B}\n return {{q, z}}; endfunction endpackage module t({ports}, {outs}); always_ff @(posedge clk) {{y, v}} <= p::f(c, s, a, b); endmodule"
    else: m=f"module t({ports}, {outs}); typedef struct packed {{{T} q, z;}} S; S x;\n always_comb begin x.z = 0;\n    "+__import__('re').sub(r"\b([qz])\b",r"x.\1",B)+"\n end assign y = x.q, v = x.z; endmodule"
    return m


def make(name, r): return re.sub(r"\bmodule t\b", f"module {name}", made(r)) + "\n"
