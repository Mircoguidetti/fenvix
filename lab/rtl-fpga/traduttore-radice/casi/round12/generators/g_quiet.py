"""like g_ev but without the forms that always bring a NOTE (resets active when high, lists on data that start before the first edge): what is left must be the same in the three models of Verilator, or have a NOTE that says the real reason. More hierarchy: ports tied to constants, modules used twice, wide registers, memories written with byte enables, functions, loops of vectors"""
import random
def make(r,top):
    n=r.randint; two=r.random()<.45; M=[]; T=[]; D=[]
    sig=[("a",1),("b",1),("v",4),("w",8),("x",32),("z",r.choice([65,70,96]))]; ins=list(sig); outs=[]; k=[0]
    clks=["clk"]+["ck2"]*two
    def new(w): k[0]+=1; x=f"n{k[0]}"; T.append(f" wire [{w-1}:0] {x};"); sig.append((x,w)); outs.append((x,w)); return x
    def src(w):
        c=r.random()
        if c<.18: return f"{w}'d{r.choice([0,1,(1<<min(w,30))-1])}"
        x,q=r.choice(sig)
        if c<.8: return f"{w}'({x})"
        y,_=r.choice(sig); return f"{w}'({x} {r.choice('+-^&|')} {y})"
    def ed(): return r.choice(["posedge","posedge","posedge","negedge"])
    for m in range(n(2,5)):
        w=r.choice([1,4,8,8,32,33,64,65,72,100]); name=f"m{m}_{top}"; kind=n(0,13); P=r.choice(clks); half=max(1,w//2)
        hd=f"module {name}(input ck,input rn,input e,input f,input [2:0] i,input [{w-1}:0] d,input [{w-1}:0] g,output {'reg' if kind not in(5,9,11) else 'wire'} [{w-1}:0] q);\n"
        E,F2=ed(),ed(); op=r.choice(["<=","<=","="])
        if kind==0: b=f" always @({E} ck or negedge rn) if(!rn) q<={n(0,1)}; else if(e) begin q<=q+d; if(f) q[{half-1}:0]<=g[{half-1}:0]; end"
        elif kind==1: b=f" always @({r.choice(['e or d','e','d or f','*','e or d or f or g'])}) begin q = e ? d : g; if(f) q = ~q; end"
        elif kind==2: b=f" always @({r.choice(['*','e or d','d'])}) if(e) q {r.choice(['=','<='])} d;"
        elif kind==3: b=f" wire k=ck&e; always @(posedge k) q {op} q^d; reg [{w-1}:0] h; always @({F2} ck) h<=q+g; always @(posedge ck) if(f) q {op} h;" if r.random()<.15 else f" reg l; always @(*) if(!ck) l=e|f; wire k=ck&l; always @(posedge k or negedge rn) if(!rn) q {op} 0; else q {op} q^d;"
        elif kind==4: b=f" reg t; always @({E} ck or negedge rn) if(!rn) t{op}0; else t{op}~t; always @(posedge t or negedge rn) if(!rn) q<=0; else q<=e?d:q+g;"
        elif kind==5: b=f" reg [{w-1}:0] m[0:7]; reg [2:0] p; always @({E} ck) begin p<=i; if(e) m[i][{half-1}:0]<=d[{half-1}:0]; if(f) m[p]<=g; end assign q=m[{r.choice(['i','p'])}];"
        elif kind==6: b=f" reg [{w-1}:0] s[0:3]; integer j; always @({E} ck) begin for(j=3;j>0;j=j-1) s[j]{op}s[j-1]; s[0]{op}d; q<=s[3]^(e?s[1]:g); end"
        elif kind==7: b=f" function [{w-1}:0] fu(input [{w-1}:0] a,input c); reg [{w-1}:0] t; begin t=a<<1; {'if(c) ' if r.random()<.3 else ''}fu=t^{{{w}{{c}}}}; end endfunction always @({E} ck) q<=fu(d,e)+fu(g,f);"
        elif kind==8: b=f" reg [{w-1}:0] c; always @* begin c=q; case(i) 0:c=d; 1:c=c+1; 2,3:if(e) c=g; 4: c=c<<i; 5: begin c={{w'd0}}; c[0]=f; end endcase end always @({E} ck or negedge rn) if(!rn) q<=0; else q<=c;".replace("{w'd0}",f"{w}'d0")
        elif kind==9: b=f" wire [{w}:0] c; assign c[0]=e; genvar j; generate for(j=0;j<{w};j=j+1) begin:u assign q[j]=d[j]^g[j]^c[j]; assign c[j+1]=(d[j]&g[j])|(c[j]&(d[j]|g[j])); end endgenerate"
        elif kind==10: b=f" always @({E} ck) begin if(e) q[{half-1}:0]<=d[{half-1}:0]; end always @({F2 if r.random()<.2 else E} ck) begin if(f) q[{w-1}:{half if w>1 else 0}]<=g[{w-1}:{half if w>1 else 0}]; end" if w>1 else f" always @({E} ck) q<=d;"
        elif kind==11: b=f" reg s1,s2,s3; always @({E} ck or negedge rn) if(!rn) {{s1,s2,s3}}<=0; else {{s3,s2,s1}}<={{s2,s1,e}}; assign q=(s2&~s3)?d:g;"
        elif kind==12: b=f" initial q={n(0,1)}; always @({E} ck) begin : B reg [{w-1}:0] t; integer j; t=0; for(j=0;j<{w};j=j+1) if(d[j]) t=t+g; q<=e?t:q; end"
        else: b=f" reg [2:0] s=0; always @({E} ck or negedge rn) if(!rn) s<=0; else case(s) 0:if(e) s<=1; 1:s<=f?2:3; 2:s<=i; 3:s<=0; default:s<=s-1; endcase always @* case(s) 1:q=d; 2:q=g; default:q={{{w}{{s[0]}}}}; endcase"
        M.append(hd+b+"\nendmodule")
        for u in range(n(1,2)):
            q=new(w); rs=r.choice(["rn","rn","rn","1'b1"]); D.append(f" {name} u{m}_{u}(.ck({P if r.random()<.85 else '~'+P}),.rn({rs}),.e({src(1)}),.f({src(1)}),.i({src(3)}),.d({src(w)}),.g({src(w)}),.q({q}));")
    ports=[f"input {c}" for c in clks]+["input rn"]+[f"input [{w-1}:0] {x}" for x,w in ins]+[f"output [{w-1}:0] o_{x}" for x,w in outs]
    return "\n".join(M)+f"\nmodule {top}({', '.join(ports)});\n"+"\n".join(T+D)+"\n"+"\n".join(f" assign o_{x}={x};" for x,_ in outs)+"\nendmodule\n",{"clk":(2,0),**({"ck2":r.choice([(2,0),(6,1),(4,0),(6,2)])} if two else {})}
