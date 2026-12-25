import fam
F=fam.F; M=fam.M; J="\n".join
F["setclr"]=(256,lambda n:M(f"input clk,input [{n-1}:0] s,c,output logic [{n-1}:0] v",f"always_ff @(posedge clk) for(int i=0;i<{n};i++) if (s[i]) v[i]<=1; else if (c[i]) v[i]<=0;"))
F["setclr comb"]=(256,lambda n:M(f"input clk,input [{n-1}:0] s,c,output logic [{n-1}:0] v",f"logic [{n-1}:0] x; always_comb begin x=v; for(int i=0;i<{n};i++) if (s[i]) x[i]=1; else if (c[i]) x[i]=0; end always_ff @(posedge clk) v<=x;"))
F["setclr nested"]=(16,lambda n:M(f"input clk,input [{n-1}:0] s,c,output logic [{n-1}:0][{n-1}:0] v",f"always_ff @(posedge clk) for(int i=0;i<{n};i++) for(int j=0;j<{n};j++) if (s[i]) v[i][j]<=1; else if (c[j]) v[i][j]<=0;"))
F["setclr rows"]=(16,lambda n:M(f"input clk,input [{n-1}:0] s,c,output logic [{n-1}:0][{n-1}:0] v",f"for (genvar i=0;i<{n};i++) always_ff @(posedge clk) for(int j=0;j<{n};j++) if (s[i]) v[i][j]<=1; else if (c[j]) v[i][j]<=0;"))
F["setclr unpacked"]=(16,lambda n:M(f"input clk,input [{n-1}:0] s,c,input [7:0] a,output logic [{n-1}:0] q",f"logic [{n-1}:0] v[{n}]; always_ff @(posedge clk) for(int i=0;i<{n};i++) for(int j=0;j<{n};j++) if (s[i]) v[i][j]<=1; else if (c[j]) v[i][j]<=0; assign q=v[a[$clog2({n})-1:0]];"))
F["transpose"]=(16,lambda n:M(f"input clk,input [{n*n-1}:0] a,output logic [{n*n-1}:0] q",f"always_ff @(posedge clk) for(int i=0;i<{n};i++) for(int j=0;j<{n};j++) q[i*{n}+j]<=a[j*{n}+i];"))
F["gf matrix"]=(16,lambda n:M(f"input clk,input [{n-1}:0][{n-1}:0] a,input [{n-1}:0] x,output logic [{n-1}:0] y",f"always_ff @(posedge clk) begin automatic logic [{n-1}:0] t=0; for(int i=0;i<{n};i++) for(int j=0;j<{n};j++) t[i]=t[i]^(a[i][j]&x[j]); y<=t; end"))
F["structs pipe"]=(16,lambda n:M(f"input clk,input en,input [63:0] d,output logic [63:0] q",f"typedef struct packed {{logic v; logic [6:0] op; logic [23:0] a; logic [31:0] b;}} p_t; p_t s[{n}]; always_ff @(posedge clk) begin s[0]<=d; for(int i=1;i<{n};i++) if (en|~s[i].v) begin s[i]<=s[i-1]; if (s[i-1].op[0]) s[i].a<=s[i-1].a+i; if (s[i-1].op[1]) s[i].b<=s[i-1].b^s[i-1].a; end end assign q=s[{n-1}];"))
if __name__=="__main__":
    import sys,time
    from concurrent.futures import ProcessPoolExecutor
    ns=sys.argv[2:]; k3=int(sys.argv[1])
    with ProcessPoolExecutor(2) as p:
        w={k:[(n,p.submit(fam.scale.one,k,n)) for n in (F[k][0]<<s for s in range(k3))] for k in ns or [x for x in F if x in list(F)[20:]]}
        for k,t in w.items(): print(k,"|","; ".join(f"{n}: "+(r if isinstance(r,str) else f"{r[0]:.1f}+{r[1]:.1f}") for n,f in t for r in [f.result()]),flush=True)
