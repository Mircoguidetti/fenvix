// top crc
// top crcb
// top ifc
// top csr
// top rob
// top mpr
// top fpl
// top sbx
// top lzw
// top cvw
`ifndef N
`define N 64
`endif
module crc #(parameter N=`N)(input logic clk,rst_n,v, input logic [N*8-1:0] d, output logic [31:0] c); function automatic logic [31:0] nx(input logic [31:0] s, input logic [N*8-1:0] d); logic fb; for (int i=0;i<N*8;i++) begin fb=s[31]^d[i]; s={s[30:0],1'b0}^(fb?32'h04C11DB7:32'h0); end return s; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) c<='1; else if (v) c<=nx(c,d); endmodule
module crcb #(parameter N=`N)(input logic clk,rst_n,v, input logic [N-1:0][7:0] d, input logic [N-1:0] be, output logic [31:0] c); logic [31:0] n; always_comb begin n=c; for (int b=0;b<N;b++) if (be[b]) begin n^=32'(d[b]); for (int k=0;k<8;k++) n=n[0]?(n>>1)^32'hEDB88320:n>>1; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) c<='1; else if (v) c<=n; endmodule
interface pi; logic v; logic [15:0] d; logic r; modport i(input v,d, output r); modport o(output v,d, input r); endinterface
module pst(input logic clk,rst_n, pi.i a, pi.o b); assign a.r=!b.v||b.r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) b.v<=0; else if (a.r) b.v<=a.v; always_ff @(posedge clk) if (a.r&&a.v) b.d<=a.d+1; endmodule
module ifc #(parameter N=`N)(input logic clk,rst_n,v,r, input logic [15:0] d, output logic ov,ir, output logic [15:0] od); pi p [N+1](); assign p[0].v=v, p[0].d=d, ir=p[0].r, ov=p[N].v, od=p[N].d, p[N].r=r; for (genvar i=0;i<N;i++) pst u(.clk,.rst_n,.a(p[i]),.b(p[i+1])); endmodule
module csr #(parameter N=`N)(input logic clk,rst_n,we, input logic [15:0] a, input logic [31:0] wd, input logic [3:0] be, output logic [31:0] rd, input logic [N-1:0] irq, output logic [N-1:0] go);
 typedef struct packed {logic en; logic [2:0] md; logic [3:0] pr; logic [7:0] st; logic [15:0] ct;} ch_t; typedef struct packed {logic [31:0] src,dst; ch_t c; logic [31:0] ln;} d_t; d_t [N-1:0] q;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<='0; else begin for (int i=0;i<N;i++) begin if (irq[i]) q[i].c.st<=q[i].c.st|8'h1; if (q[i].c.en&&q[i].c.ct!=0) q[i].c.ct<=q[i].c.ct-1; end
  if (we) for (int i=0;i<N;i++) if (a[15:4]==i) for (int b=0;b<4;b++) if (be[b]) case (a[3:2]) 0: q[i].src[8*b+:8]<=wd[8*b+:8]; 1: q[i].dst[8*b+:8]<=wd[8*b+:8]; 2: q[i].c[8*b+:8]<= b==2 ? q[i].c[23:16]&~wd[23:16] : wd[8*b+:8]; default: q[i].ln[8*b+:8]<=wd[8*b+:8]; endcase end
 always_comb begin rd='0; if (a[15:4]<N) case (a[3:2]) 0: rd=q[a[15:4]].src; 1: rd=q[a[15:4]].dst; 2: rd=q[a[15:4]].c; 3: rd=q[a[15:4]].ln; endcase for (int i=0;i<N;i++) go[i]=q[i].c.en&&q[i].c.ct==1; end endmodule
module rob #(parameter N=`N)(input logic clk,rst_n, input logic [3:0] dv, input logic [3:0][37:0] di, input logic [3:0] wv, input logic [3:0][$clog2(N)-1:0] wi, input logic [3:0][31:0] wd, output logic [3:0] cv, output logic [3:0][69:0] co, output logic full, input logic fl);
 typedef struct packed {logic v,dn; logic [37:0] i; logic [31:0] r;} e_t; e_t q [N]; localparam P=$clog2(N); logic [P-1:0] h,t; logic [P:0] n; assign full=n>N-4; logic [2:0] nc,nd;
 always_comb begin cv='0; nc=0; for (int i=0;i<4;i++) begin co[i]={q[P'(h+i)].i,q[P'(h+i)].r}; if (i==0||cv[(i+3)%4]) cv[i]=q[P'(h+i)].v&&q[P'(h+i)].dn; nc+=3'(cv[i]); end nd=full?0:3'($countones(dv)); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h<=0; t<=0; n<=0; foreach (q[i]) q[i]<='0; end else begin logic [P-1:0] p; p=t; if (!full) for (int i=0;i<4;i++) if (dv[i]) begin q[p]<='{v:1,dn:0,i:di[i],r:'0}; p=p+1'b1; end t<=p; for (int i=0;i<4;i++) if (wv[i]) begin q[wi[i]].dn<=1; q[wi[i]].r<=wd[i]; end for (int i=0;i<4;i++) if (cv[i]) q[P'(h+i)].v<=0; h<=h+P'(nc); n<=n+(P+1)'(nd)-(P+1)'(nc); if (fl) begin foreach (q[i]) q[i].v<=0; h<=0; t<=0; n<=0; end end endmodule
module mpr #(parameter N=`N,R=12,W=6)(input logic clk, input logic [W-1:0] we, input logic [W-1:0][$clog2(N)-1:0] wa, input logic [W-1:0][31:0] wd, input logic [R-1:0][$clog2(N)-1:0] ra, output logic [R-1:0][31:0] rd); logic [31:0] m [N]; always_ff @(posedge clk) for (int w=0;w<W;w++) if (we[w]&&wa[w]!=0) m[wa[w]]<=wd[w]; always_ff @(posedge clk) for (int r=0;r<R;r++) begin rd[r]<=ra[r]==0?'0:m[ra[r]]; for (int w=0;w<W;w++) if (we[w]&&wa[w]==ra[r]&&ra[r]!=0) rd[r]<=wd[w]; end endmodule
module fpl #(parameter N=`N)(input logic clk, input logic [N-1:0][15:0] a,b, output logic [N-1:0][15:0] y); typedef struct packed {logic s; logic [4:0] e; logic [9:0] m;} h_t;
 function automatic h_t add(input h_t x, input h_t z); h_t l,g; logic [13:0] p,q; logic [14:0] r; logic [4:0] d; int k; if (x[14:0]>=z[14:0]) begin g=x; l=z; end else begin g=z; l=x; end d=g.e-l.e; p={|g.e,g.m,3'b0}; q={|l.e,l.m,3'b0}>>d; r= g.s^l.s ? p-q : p+q; add.s=g.s; if (r[14]) begin add.e=g.e+1; add.m=r[13:4]; end else begin k=0; while (k<14 && !r[13-k]) k++; if (g.e<=k) begin add.e='0; add.m=r[12:3]; end else begin add.e=g.e-5'(k); r=r<<k; add.m=r[12:3]; end end endfunction
 always_ff @(posedge clk) foreach (y[i]) y[i]<=add(a[i],b[i]); endmodule
module sbx #(parameter N=`N)(input logic clk, input logic [N-1:0][7:0] a, output logic [N-1:0][7:0] y); function automatic logic [7:0] inv(input logic [7:0] x); logic [7:0] r,b; r=1; b=x; for (int i=0;i<8;i++) begin if (i!=0) r=mul(r,b); b=mul(b,b); end return r; endfunction function automatic logic [7:0] mul(input logic [7:0] a,b); mul=0; for (int i=0;i<8;i++) begin if (b[i]) mul^=a; a={a[6:0],1'b0}^(a[7]?8'h1b:8'h00); end endfunction
 always_ff @(posedge clk) for (int i=0;i<N;i++) begin logic [7:0] t; t=inv(a[i]); y[i]<=t^{t[6:0],t[7]}^{t[5:0],t[7:6]}^8'h63; end endmodule
module lzw #(parameter N=`N)(input logic clk, input logic [N*8-1:0] x, output logic [$clog2(N*8):0] pc,lz, output logic [N*8-1:0] th, ff); always_ff @(posedge clk) begin pc<=0; for (int i=0;i<N*8;i++) pc<=pc+x[i]; end always_comb begin lz=0; for (int i=N*8-1;i>=0;i--) if (x[i]) break; else lz++; end always_comb begin th[0]=x[0]; for (int i=1;i<N*8;i++) th[i]=th[i-1]|x[i]; ff='0; for (int i=0;i<N*8;i++) if (x[i]) begin ff[i]=1; break; end end endmodule
module cvw #(parameter N=`N)(input logic clk,rst_n,iv, input logic [N*8-1:0] id, input logic [N-1:0] ik, input logic il, output logic ov, output logic [N*8-1:0] od, output logic [N-1:0] ok); // packer that removes null bytes
 logic [2*N-1:0][7:0] b; logic [$clog2(2*N):0] n; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin n<=0; ov<=0; b<='0; end else begin logic [2*N-1:0][7:0] t; int k; t=b; k=int'(n); ov<=0; if (iv) for (int i=0;i<N;i++) if (ik[i]) begin t[k]=id[8*i+:8]; k++; end if (k>=N||il) begin ov<=1; od<=t[N-1:0]; ok<= k>=N?'1:N'((1<<k)-1); t=t>>(8*N); k= k>=N?k-N:0; end b<=t; n<=($clog2(2*N)+1)'(k); end endmodule
