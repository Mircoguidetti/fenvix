"""wide.py: 1-bit and narrow results extended to several words, inverted, joined at odd places, with constants that fill only some words"""
import random
def gen(n,r):
    W=[65,70,95,96,97,127,128,129,143,160,191,192,193]
    def con(w):
        v=0
        for j in range((w+31)//32): v|=r.choice([0,0,0xffffffff,0xffffffff,1,0x80000000,r.getrandbits(32)])<<(32*j)
        v&=(1<<w)-1; return f"{w}'h{v:x}"
    N=["a","b","c","s","q32","q33","q64"]
    def one():
        k=r.randint(0,9); x,y=r.choice(N),r.choice(N)
        return [f"({x} {r.choice(['<','>=','==','!=','>'])} {y})",f"(&{x})",f"(|{x})",f"(^{x})",f"{x}[{r.randint(0,7)}]",f"(!{x})",f"$signed(a[1:0])",f"(b/(c|8'h1))",f"(32'h80000000/(q32|32'h1))",f"({x}-{y})"][k]
    def wd(w,d):
        k=r.randint(0,13)
        if d<=0 or w<2 or k<3: return f"{w}'({one()})"
        if k==3: return con(w)
        if k==4: return f"(~{wd(w,d-1)})"
        if k<8: return f"({wd(w,d-1)} {r.choice(['&','|','^','~^','~^','+','-'])} {r.choice([con(w),wd(w,d-1)])})"
        if k==8: return f"({wd(w,d-1)} {r.choice(['<<','>>','>>>'])} {r.choice(['1','31','32','33','63','64','65','a[5:0]','c[6:0]'])})"
        if k==9:
            h=r.randint(1,w-1); return "{"+wd(h,d-1)+","+wd(w-h,d-1)+"}"
        if k==10: return f"(a[{r.randint(0,7)}] ? {wd(w,d-1)} : {wd(w,d-1)})"
        if k==11: return f"{w}'($signed({wd(r.choice(W),d-1)}))"
        if k==12: return "{%d{%s}}"%(w,one()) if False else "{%d{b[%d]}}"%(w,r.randint(0,7))
        return f"f{r.choice([65,96,129])}()" if w not in(65,96,129) else f"f{w}()"
    o=[];b=[]
    for i in range(4):
        w=r.choice(W); ww=w+r.choice([0,0,1,15,16,31]); x=wd(w,r.choice([1,2,2,3]))
        o.append(f"output logic [{ww-1}:0] o{i}"); t=r.randint(0,3)
        pre=f"wire {r.choice(['','signed '])}[{w-1}:0] w{i} = {x};\n"; e="{w%d,%d'h0}"%(i,ww-w) if ww>w and r.random()<.7 else f"w{i}" if r.random()<.5 else f"{ww}'({x})"
        b.append(pre+(f"assign o{i}={e};" if t<2 else f"always_ff @(posedge clk) o{i}<={e};" if t==2 else f"always_ff @(posedge clk) if (a[0]) o{i}<={e}; else o{i}<=o{i}>>1;"))
    fs="".join(f"function automatic logic [{w-1}:0] f{w}(); return {wd(w,1) if r.random()<.6 else con(w)}; endfunction\n" for w in (65,96,129)).replace("f65()","65'h1").replace("function automatic logic [64:0] 65'h1","function automatic logic [64:0] f65()").replace
    import re
    ft=""
    for w in (65,96,129):
        body=f"{w}'({one()})" if r.random()<.4 else "%d'({64'hffffffffffffffff, %s})"%(w,one()) if r.random()<.5 else con(w)
        ft+=f"function automatic logic [{w-1}:0] f{w}(); return {body}; endfunction\n"
    return f"//C clk=2\nmodule {n}(input clk, input [7:0] a,b,c, input signed [7:0] s, input [31:0] q32, input [32:0] q33, input [63:0] q64, {', '.join(o)});\n{ft}"+"\n".join(b)+"\nendmodule\n"
T=[gen]

make = gen
