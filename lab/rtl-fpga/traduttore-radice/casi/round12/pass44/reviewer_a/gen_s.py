import sys
n=int(sys.argv[2]); k=sys.argv[1]; L=max(1,(n-1).bit_length())
T={
"hist":f"""module hist(input clk, clr, input [{n-1}:0] v, input [{n-1}:0][{L-1}:0] ix, output logic [{n-1}:0][15:0] cnt);
 logic [{n-1}:0][15:0] c; always_comb begin c = clr ? '0 : cnt; for (int i=0;i<{n};i++) if (v[i]) c[ix[i]] = c[ix[i]] + 1; end always_ff @(posedge clk) cnt <= c; endmodule""",
"histmem":f"""module histmem(input clk, clr, input [{n-1}:0] v, input [{n-1}:0][{L-1}:0] ix, input [{L-1}:0] ra, output logic [15:0] q);
 logic [15:0] c [{n}], cnt [{n}]; always_comb begin for (int i=0;i<{n};i++) c[i] = clr ? '0 : cnt[i]; for (int i=0;i<{n};i++) if (v[i]) c[ix[i]] = c[ix[i]] + 1; end always_ff @(posedge clk) begin cnt <= c; q <= cnt[ra]; end endmodule""",
"regf":f"""module regf(input clk, input [1:0] we, input [1:0][4:0] wa, input [1:0][{n-1}:0] be, input [1:0][{n-1}:0][15:0] wd, input [2:0][4:0] ra, output logic [2:0][{n-1}:0][15:0] rd);
 logic [31:0][{n-1}:0][15:0] r; always_ff @(posedge clk) for (int p=0;p<2;p++) if (we[p]) for (int l=0;l<{n};l++) if (be[p][l]) r[wa[p]][l] <= wd[p][l];
 always_comb for (int q=0;q<3;q++) begin rd[q] = r[ra[q]]; for (int p=0;p<2;p++) if (we[p] && wa[p]==ra[q]) for (int l=0;l<{n};l++) if (be[p][l]) rd[q][l] = wd[p][l]; end endmodule""",
"mesh":f"""typedef struct packed {{logic v; logic [{L-1}:0] x, y; logic [31:0] d;}} flit_t;
module rt #(parameter X=0,Y=0)(input clk, rst_n, input flit_t [4:0] i, output logic [4:0] cr, output flit_t [4:0] o, input [4:0] rd);
 flit_t [4:0][3:0] q; logic [4:0][2:0] n; logic [4:0][2:0] dst; logic [4:0] pop; flit_t [4:0] on;
 always_comb begin pop='0; on='0; for (int p=0;p<5;p++) begin dst[p] = q[p][0].x > X ? 1 : q[p][0].x < X ? 2 : q[p][0].y > Y ? 3 : q[p][0].y < Y ? 4 : 0; cr[p] = n[p] < 3; end
  for (int o_=0;o_<5;o_++) for (int p=0;p<5;p++) if (!on[o_].v && n[p]!=0 && dst[p]==o_ && rd[o_]) begin on[o_]=q[p][0]; on[o_].v=1; pop[p]=1; end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin n<='0; q<='0; o<='0; end else begin o<=on; for (int p=0;p<5;p++) begin automatic logic [2:0] m = n[p]; if (pop[p]) begin for (int k=0;k<3;k++) q[p][k]<=q[p][k+1]; m=m-1; end if (i[p].v) begin q[p][m[1:0]]<=i[p]; m=m+1; end n[p]<=m; end end endmodule
module mesh(input clk, rst_n, input flit_t [{n-1}:0] inj, output flit_t [{n-1}:0] ej, input [{n-1}:0] er);
 flit_t [{n-1}:0][{n-1}:0][4:0] li, lo; logic [{n-1}:0][{n-1}:0][4:0] c, r;
 for (genvar x=0;x<{n};x++) begin:gx for (genvar y=0;y<{n};y++) begin:gy rt #(.X(x),.Y(y)) u(.clk,.rst_n,.i(li[x][y]),.cr(c[x][y]),.o(lo[x][y]),.rd(r[x][y]));
  if (y==0) begin assign li[x][y][0]=inj[x]; assign ej[x]=lo[x][y][0]; assign r[x][y][0]=er[x]; end else begin assign li[x][y][0]='0; assign r[x][y][0]=1; end
  if (x<{n-1}) begin assign li[x][y][1]=lo[x+1][y][2]; assign r[x][y][1]=c[x+1][y][2]; end else begin assign li[x][y][1]='0; assign r[x][y][1]=1; end
  if (x>0) begin assign li[x][y][2]=lo[x-1][y][1]; assign r[x][y][2]=c[x-1][y][1]; end else begin assign li[x][y][2]='0; assign r[x][y][2]=1; end
  if (y<{n-1}) begin assign li[x][y][3]=lo[x][y+1][4]; assign r[x][y][3]=c[x][y+1][4]; end else begin assign li[x][y][3]='0; assign r[x][y][3]=1; end
  if (y>0) begin assign li[x][y][4]=lo[x][y-1][3]; assign r[x][y][4]=c[x][y-1][3]; end else begin assign li[x][y][4]='0; assign r[x][y][4]=1; end
 end end endmodule""",
"pegrid":f"""module pe(input clk, rst_n, en, ld, bk, input signed [7:0] a, b, input signed [23:0] s, output logic signed [7:0] ao, bo, output logic signed [23:0] so);
 logic signed [1:0][7:0] w; always_ff @(posedge clk) if (ld) w[~bk] <= b; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ao<=0; bo<=0; so<=0; end else if (en) begin ao<=a; bo<=b; so<= s + a*$signed(w[bk]); end endmodule
module pegrid(input clk, rst_n, en, bk, input [{n-1}:0] ld, input signed [{n-1}:0][7:0] a, b, output logic signed [{n-1}:0][23:0] o);
 logic signed [{n}:0][{n}:0][7:0] h, v; logic signed [{n}:0][{n-1}:0][23:0] s;
 for (genvar i=0;i<{n};i++) begin:gi assign h[i][0]=a[i]; assign v[0][i]=b[i]; assign s[0][i]='0; assign o[i]=s[{n}][i]; for (genvar j=0;j<{n};j++) begin:gj
  pe u(.clk,.rst_n,.en,.ld(ld[i]),.bk,.a(h[i][j]),.b(v[i][j]),.s(s[i][j]),.ao(h[i][j+1]),.bo(v[i+1][j]),.so(s[i+1][j])); end end endmodule""",
"alloc":f"""module alloc(input clk, rst_n, input [3:0] rq, input fv, input [{L-1}:0] fi, output logic [3:0][{L-1}:0] ix, output logic [3:0] ok, output logic [{n-1}:0] fr);
 logic [{n-1}:0] f; always_comb begin f=fr; ix='0; ok='0; for (int p=0;p<4;p++) if (rq[p]) for (int i=0;i<{n};i++) if (f[i]) begin ix[p]={L}'(i); ok[p]=1; f[i]=0; break; end if (fv) f[fi]=1; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) fr<='1; else fr<=f; endmodule""",
"ooo":f"""typedef struct packed {{logic v, r1, r2; logic [5:0] t, s1, s2; logic [31:0] p;}} ent_t;
module ooo(input clk, rst_n, input dv, input ent_t d, input wv, input [5:0] wt, output logic iv, output ent_t io, output logic full);
 ent_t [{n-1}:0] q, qn; always_comb begin qn=q; iv=0; io='0; full=1;
  for (int i=0;i<{n};i++) begin if (wv && qn[i].s1==wt) qn[i].r1=1; if (wv && qn[i].s2==wt) qn[i].r2=1; end
  for (int i=0;i<{n};i++) if (qn[i].v && qn[i].r1 && qn[i].r2 && !iv) begin iv=1; io=qn[i]; qn[i].v=0; end
  for (int i=0;i<{n-1};i++) if (!qn[i].v) begin qn[i]=qn[i+1]; qn[i+1].v=0; end
  for (int i=0;i<{n};i++) if (!qn[i].v) begin full=0; if (dv) begin qn[i]=d; qn[i].v=1; end break; end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) q<='0; else q<=qn; endmodule""",
"matv":f"""module matv(input clk, input wv, input [{L-1}:0] wr, input signed [{n-1}:0][7:0] wd, x, output logic signed [{n-1}:0][31:0] y);
 logic signed [7:0] w [{n}][{n}]; always_ff @(posedge clk) if (wv) for (int j=0;j<{n};j++) w[wr][j] <= wd[j];
 always_ff @(posedge clk) for (int i=0;i<{n};i++) begin automatic logic signed [31:0] s = 0; for (int j=0;j<{n};j++) s += w[i][j]*$signed(x[j]); y[i] <= s; end endmodule""",
}
print(T[k])
