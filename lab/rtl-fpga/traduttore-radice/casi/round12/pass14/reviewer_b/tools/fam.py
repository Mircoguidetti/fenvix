"""my families for time: python3 -I fam.py [names]  (translation s, notes s) for three sizes"""
import sys,os,time
sys.path.insert(0,os.environ["FRONT"]); sys.setrecursionlimit(20000)
import scale
from concurrent.futures import ProcessPoolExecutor
F=scale.FAMILIES; F.clear()
M=lambda ports,body:f"module t({ports});\n{body}\nendmodule\n"
F["rob"]=(16,lambda n:M(f"input clk,rst,input [3:0] v,input [3:0][$clog2({n})-1:0] tag,input [3:0][31:0] d,input fl,input [1:0] pop,output logic [31:0] o,output logic full",
f"""typedef struct packed {{logic valid, done; logic [4:0] rd; logic [31:0] data;}} e_t; e_t r [{n}]; logic [$clog2({n})-1:0] h, t;
always_ff @(posedge clk) if (rst) begin h<=0;t<=0; for (int i=0;i<{n};i++) r[i]<='0; end else begin for (int k=0;k<4;k++) if (v[k]) for (int i=0;i<{n};i++) if (tag[k]==i && r[i].valid) begin r[i].done<=1; r[i].data<=d[k]; end
 for (int k=0;k<2;k++) if (pop>k && r[h+k[0]].done) r[h+k[0]].valid<=0; h<=h+pop; if (!full) begin r[t].valid<=1; r[t].done<=0; r[t].rd<=d[0][4:0]; t<=t+1; end if (fl) for (int i=0;i<{n};i++) r[i].valid<=0; end
assign full=r[t].valid; assign o=r[h].data ^ r[h].rd;"""))
F["cam"]=(32,lambda n:M(f"input clk,input we,input [$clog2({n})-1:0] a,input [31:0] k,output logic hit,output logic [$clog2({n})-1:0] w,output logic [{n-1}:0] mt",
f"logic [31:0] m [{n}]; logic [{n-1}:0] v=0; always_ff @(posedge clk) if (we) begin m[a]<=k; v[a]<=1; end always_comb begin hit=0; w=0; for(int i=0;i<{n};i++) begin mt[i]=v[i]&&m[i]==k; if (mt[i]&&!hit) begin hit=1; w=i; end end end"))
F["rr arbiter"]=(16,lambda n:M(f"input clk,input [{n-1}:0] r,output logic [{n-1}:0] g",
f"logic [$clog2({n})-1:0] p; always_comb begin g=0; for(int i=0;i<{n};i++) begin automatic int j=(p+i)%{n}; if (r[j]&&g==0) g[j]=1; end end always_ff @(posedge clk) for(int i=0;i<{n};i++) if (g[i]) p<=i+1;"))
F["crossbar"]=(8,lambda n:M(f"input clk,input [{n-1}:0][31:0] d,input [{n-1}:0][$clog2({n})-1:0] s,input [{n-1}:0] v,output logic [{n-1}:0][31:0] q,output logic [{n-1}:0] qv",
f"always_ff @(posedge clk) begin qv<=0; for(int i=0;i<{n};i++) for(int j=0;j<{n};j++) if (v[j]&&s[j]==i) begin q[i]<=d[j]; qv[i]<=1; end end"))
F["write by index"]=(8,lambda n:M(f"input clk,input [{n-1}:0][15:0] d,input [{n-1}:0][$clog2({n})-1:0] s,input [{n-1}:0] v,output logic [{n-1}:0][15:0] q",
f"logic [{n-1}:0][15:0] x; always_comb begin x=q; for(int j=0;j<{n};j++) if (v[j]) x[s[j]]=d[j]; end always_ff @(posedge clk) q<=x;"))
F["write array by index"]=(8,lambda n:M(f"input clk,input [{n-1}:0][15:0] d,input [{n-1}:0][$clog2({n})-1:0] s,input [{n-1}:0] v,output logic [15:0] q",
f"logic [15:0] x[{n}],r[{n}]; always_comb begin x=r; for(int j=0;j<{n};j++) if (v[j]) x[s[j]]=x[s[j]]+d[j]; end always_ff @(posedge clk) r<=x; assign q=r[s[0]];"))
F["popcount"]=(256,lambda n:M(f"input clk,input [{n-1}:0] d,output logic [15:0] q",f"logic [15:0] c; always_comb begin c=0; for(int i=0;i<{n};i++) c+=d[i]; end always_ff @(posedge clk) q<=c;"))
F["lzc"]=(256,lambda n:M(f"input clk,input [{n-1}:0] d,output logic [15:0] q",f"logic [15:0] c; logic f; always_comb begin c=0; f=0; for(int i={n-1};i>=0;i--) if (!f) begin if (d[i]) f=1; else c=c+1; end end always_ff @(posedge clk) q<=c;"))
F["rom case"]=(512,lambda n:M("input clk,input [15:0] a,output logic [31:0] q","always_ff @(posedge clk) case (a) "+" ".join(f"{i}: q<=32'd{i*2654435761%2**32};" for i in range(n))+" default: q<=0; endcase"))
F["rom initial"]=(512,lambda n:M("input clk,input [15:0] a,output logic [31:0] q",f"logic [31:0] m[{n}]; initial begin "+" ".join(f"m[{i}]=32'd{i*2654435761%2**32};" for i in range(n))+f" end always_ff @(posedge clk) q<=m[a[$clog2({n})-1:0]];"))
F["sort"]=(8,lambda n:M(f"input clk,input [{n-1}:0][7:0] d,output logic [{n-1}:0][7:0] q",f"always_ff @(posedge clk) begin automatic logic [{n-1}:0][7:0] x=d; for(int i=0;i<{n};i++) for(int j=0;j<{n}-1-i;j++) if (x[j]>x[j+1]) {{x[j],x[j+1]}}={{x[j+1],x[j]}}; q<=x; end"))
F["barrel"]=(128,lambda n:M(f"input clk,input [{n-1}:0] d,input [$clog2({n})-1:0] s,output logic [{n-1}:0] q",f"always_ff @(posedge clk) for(int i=0;i<{n};i++) q[i]<=d[(i+s)%{n}];"))
F["systolic"]=(4,lambda n:M(f"input clk,input [{n-1}:0][7:0] a,b,output logic [31:0] o",f"logic [7:0] x[{n+1}][{n+1}],y[{n+1}][{n+1}]; logic [31:0] s[{n}][{n}]; for(genvar i=0;i<{n};i++) begin assign x[i][0]=a[i]; assign y[0][i]=b[i]; for(genvar j=0;j<{n};j++) begin logic [7:0] p,r; always_ff @(posedge clk) begin s[i][j]<=s[i][j]+x[i][j]*y[i][j]; p<=x[i][j]; r<=y[i][j]; end assign x[i][j+1]=p; assign y[i+1][j]=r; end end assign o=s[{n-1}][{n-1}];"))
F["fsm two process"]=(128,lambda n:M("input clk,rst,input [15:0] i,output logic [15:0] o,output logic [3:0] f",f"typedef enum logic [15:0] {{"+",".join(f"S{k}" for k in range(n))+"} s_t; s_t s,nx; always_comb begin nx=s; o=0; f=0; case(s) "+" ".join(f"S{k}: begin o[{k%16}]=1; if (i[{k%16}]) begin nx=S{(k*7+1)%n}; f[{k%4}]=i[{(k+3)%16}]; end else if (i[{(k+5)%16}]) nx=S{(k+1)%n}; end" for k in range(n))+" default: nx=S0; endcase end always_ff @(posedge clk) if (rst) s<=S0; else s<=nx;"))
F["predictor"]=(256,lambda n:M(f"input clk,rst_n,input [15:0] pc,upc,input u,tk,output logic p",f"logic [1:0] c[{n}]; always_ff @(posedge clk or negedge rst_n) if(!rst_n) for(int i=0;i<{n};i++) c[i]<=1; else if (u) begin if (tk&&c[upc[$clog2({n})-1:0]]!=3) c[upc[$clog2({n})-1:0]]<=c[upc[$clog2({n})-1:0]]+1; else if(!tk&&c[upc[$clog2({n})-1:0]]!=0) c[upc[$clog2({n})-1:0]]<=c[upc[$clog2({n})-1:0]]-1; end assign p=c[pc[$clog2({n})-1:0]][1];"))
F["csr"]=(64,lambda n:M(f"input clk,rst_n,input [11:0] a,input [31:0] d,input w,output logic [31:0] q",J(f"logic [31:0] c{i},n{i};" for i in range(n))+"always_comb begin q=0; "+" ".join(f"n{i}=c{i};" for i in range(n))+" if (w) case(a) "+" ".join(f"{i}: n{i}=d&32'd{i*77777};" for i in range(n))+" default:; endcase case(a) "+" ".join(f"{i}: q=c{i};" for i in range(n))+" default: q=0; endcase end always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin "+" ".join(f"c{i}<={i};" for i in range(n))+" end else begin "+" ".join(f"c{i}<=n{i};" for i in range(n))+" end"))
F["age matrix"]=(8,lambda n:M(f"input clk,input [{n-1}:0] al,rq,output logic [{n-1}:0] g",f"logic [{n-1}:0][{n-1}:0] m; always_ff @(posedge clk) for(int i=0;i<{n};i++) for(int j=0;j<{n};j++) if (al[i]) m[i][j]<=1; else if (al[j]) m[i][j]<=0; always_comb for(int i=0;i<{n};i++) begin g[i]=rq[i]; for(int j=0;j<{n};j++) if (rq[j]&&m[i][j]&&i!=j) g[i]=0; end"))
F["latch file"]=(32,lambda n:M(f"input clk,input we,input [$clog2({n})-1:0] a,ra,input [31:0] d,output [31:0] q",f"logic [31:0] m[{n}]; logic [31:0] dq; always_ff @(posedge clk) dq<=d; for(genvar i=0;i<{n};i++) begin logic e,g; always_latch if(!clk) e<=we&&a==i; assign g=clk&e; always_latch if (g) m[i]<=dq; end assign q=m[ra];"))
F["gray async"]=(16,lambda n:M(f"input clk,input [{n-1}:0] c,input [7:0] d,output [{8*n-1}:0] q",f"for(genvar i=0;i<{n};i++) begin logic [7:0] a,b; always_ff @(posedge c[i]) a<=d; always_ff @(posedge clk) b<=a; assign q[8*i+:8]=b; end"))
F["keccakish xor"]=(200,lambda n:M(f"input clk,input ld,input [{n-1}:0] d,output logic [{n-1}:0] s",f"logic [{n-1}:0] x; always_comb begin x=s; for(int r=0;r<4;r++) begin automatic logic [{n-1}:0] y=x; for(int i=0;i<{n};i++) x[i]=y[i]^(~y[(i*7+1)%{n}]&y[(i*3+2)%{n}])^y[(i+63)%{n}]; end end always_ff @(posedge clk) s<=ld?d:x;"))
J="\n".join
ns=sys.argv[1:] or list(F)
if __name__=="__main__":
  with ProcessPoolExecutor(2) as p:
    w={k:[(n,p.submit(scale.one,k,n)) for n in (F[k][0]<<s for s in range(3))] for k in ns}
    for k,t in w.items(): print(k,"|","; ".join(f"{n}: "+(r if isinstance(r,str) else f"{r[0]:.1f}+{r[1]:.1f}") for n,f in t for r in [f.result()]),flush=True)
