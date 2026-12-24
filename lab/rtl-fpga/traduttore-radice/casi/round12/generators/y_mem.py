"""tasks with return, nested blocks, over memories (moving index, few writes), registers in struct arrays, two processes on different lanes, function results used as index, latches allowed"""
import random
def make(n, r):
    seq=r.random()<.65; op="<=" if seq else "="; N=r.choice([4,8,16]); ab={4:2,8:3,16:4}[N]
    I=lambda: r.choice([f"i[{ab-1}:0]",f"j[{ab-1}:0]",f"i[{ab-1}:0]","0",str(r.randrange(N))])
    V=lambda: r.choice(["a","b","a^b","8'h5a","m[%s]"%I() if seq else "a+b"])
    C=lambda: r.choice(["x","y","z","w"])+f"[{r.randrange(3)}]"
    cnt=[0]
    def W():
        cnt[0]+=1; k=r.random()
        if k<.6: return f"m[{I()}] {op} {V()};"
        if k<.85: return f"m[{I()}][{r.choice([0,4])}+:4] {op} {r.choice('ab')}[{r.choice(['3:0','7:4'])}];"
        return f"r {op} {V()};"
    def block(d, esc):
        out=[]
        for _ in range(r.randint(1,3)):
            k=r.random()
            if (k<.4 and cnt[0]<7) or d>3: out.append(W())
            elif k<.8:
                a=block(d+1,esc); b=block(d+1,esc) if r.random()<.5 else ""
                if esc and r.random()<.45: a+=" "+r.choice(esc)
                out.append(f"if ({C()}) begin {a} end"+(f" else begin {b} end" if b else ""))
            else:
                cnt.append(0); nm=f"N{len(cnt)}"; out.append(f"begin : {nm} {block(d+1,esc+[f'disable {nm};'])} end")
        return " ".join(out)
    task=f"task automatic tk(input [7:0] a, input [2:0] x); {block(1,['return;'])} endtask"
    main=block(0,["disable P;"]); 
    if r.random()<.6: main+=f" if ({C()}) tk(a^b, y); "
    if r.random()<.3: main+=f" else tk(b, z);" if main.rstrip().endswith("tk(a^b, y);") else ""
    if r.random()<.5: main+=" "+block(1,["disable P;"])
    if seq: h=r.choice(["always_ff @(posedge clk)"]*2+["always_ff @(negedge clk)"]); pre=""
    else: h="always @*"; pre="r = 0; " if r.random()<.8 else ""; pre+= f"for (int k=0;k<{N};k++) m[k] = a+k; " if r.random()<.75 else ""
    rd=f"assign o = m[j[{ab-1}:0]]; assign p = r ^ m[1];"
    return f"module {n}(input clk, input [2:0] x,y,z,w, input [3:0] i,j, input [7:0] a,b, output [7:0] o,p);\nlogic [7:0] m [0:{N-1}]; logic [7:0] r;\n{task}\n{h} begin : P {pre}{main} end\n{rd}\nendmodule\n"
