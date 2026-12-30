`ifndef N
`define N 64
`endif
// TCAM with ternary mask and longest match
module tcam #(parameter N=`N)(input logic clk,rst_n,we, input logic [$clog2(N)-1:0] wa, input logic [63:0] wk,wm,key, output logic hit, output logic [$clog2(N)-1:0] ix, output logic [N-1:0] mv);
 typedef struct packed {logic v; logic [63:0] k,m;} t; t e [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) foreach (e[i]) e[i].v<=0; else if (we) e[wa]<='{1'b1,wk,wm};
 always_comb begin hit=0; ix='0; for (int i=0;i<N;i++) begin mv[i]=e[i].v&&((key^e[i].k)&e[i].m)==0; if (mv[i]&&!hit) begin hit=1; ix=i[$clog2(N)-1:0]; end end end
endmodule
// histogram / scatter add with conflict merge, 4 lanes into N bins kept as a register array
module hist #(parameter N=`N)(input logic clk,clr, input logic [3:0] v, input logic [3:0][$clog2(N)-1:0] b, input logic [3:0][15:0] x, output logic [N-1:0][31:0] h);
 always_ff @(posedge clk) begin logic [31:0] t [N]; for (int i=0;i<N;i++) t[i]=clr?0:h[i]; for (int l=0;l<4;l++) if (v[l]) t[b[l]]=t[b[l]]+32'(x[l]); for (int i=0;i<N;i++) h[i]<=t[i]; end
endmodule
// transpose buffer: ping-pong, writes rows reads columns
module tpb #(parameter N=`N)(input logic clk,rst_n,v, input logic [N-1:0][7:0] r, output logic [N-1:0][7:0] c, output logic cv);
 logic [N-1:0][N-1:0][7:0] m [2]; logic [$clog2(N)-1:0] a; logic p,f; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin a<='0; p<=0; f<=0; end else if (v) begin a<=a+1; if (&a) begin p<=~p; f<=1; end end
 always_ff @(posedge clk) if (v) begin m[p][a]<=r; for (int i=0;i<N;i++) c[i]<=m[~p][i][a]; end assign cv=f;
endmodule
// PLRU for N sets of 16 ways, tree updated through a function
module plru #(parameter N=`N)(input logic clk,rst_n,h, input logic [$clog2(N)-1:0] s, input logic [3:0] w, output logic [3:0] vic);
 logic [N-1:0][14:0] t; function automatic logic [14:0] up(input logic [14:0] o, input logic [3:0] w); int n; up=o; n=0; for (int l=3;l>=0;l--) begin up[n]=~w[l]; n=2*n+1+int'(w[l]); end endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) t<='0; else if (h) t[s]<=up(t[s],w); always_comb begin int n; n=0; for (int l=3;l>=0;l--) begin vic[l]=t[s][n]; n=2*n+1+int'(t[s][n]); end end
endmodule
// rename map table: 4 wide with intra-group bypass, free list bitmap, checkpoints
module rmt #(parameter N=`N)(input logic clk,rst_n, input logic [3:0] v, input logic [3:0][4:0] rd,rs, output logic [3:0][$clog2(N)-1:0] pd,ps, output logic ok, input logic ck,rb, input logic [1:0] ci, input logic [3:0] fv, input logic [3:0][$clog2(N)-1:0] fp);
 localparam P=$clog2(N); logic [31:0][P-1:0] mp; logic [31:0][P-1:0] cp [4]; logic [N-1:0] fr, fc [4]; logic [N-1:0] f1;
 always_comb begin f1=fr; ok=1; pd='0; for (int i=0;i<4;i++) if (v[i]) begin logic fnd; fnd=0; for (int k=0;k<N;k++) if (!fnd&&f1[k]) begin fnd=1; pd[i]=P'(k); f1[k]=0; end if (!fnd) ok=0; end
  for (int i=0;i<4;i++) begin ps[i]=mp[rs[i]]; for (int j=0;j<i;j++) if (v[j]&&rd[j]==rs[i]) ps[i]=pd[j]; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i=0;i<32;i++) mp[i]<=P'(i); fr<={{(N-32){1'b1}},32'b0}; end else begin logic [N-1:0] nf; nf = rb ? fc[ci] : ok ? f1 : fr; for (int i=0;i<4;i++) if (fv[i]) nf[fp[i]]=1; fr<=nf; if (rb) mp<=cp[ci]; else begin if (ok) for (int i=0;i<4;i++) if (v[i]) mp[rd[i]]<=pd[i]; if (ck) begin cp[ci]<=mp; fc[ci]<=nf; end end end
endmodule
// 2-D conv window over packed rows: maxpool with variable stride and kernel
module mpl #(parameter N=`N)(input logic clk, input logic [2:0][N-1:0][7:0] r, input logic [1:0] k,s, output logic [N-1:0][7:0] y);
 always_ff @(posedge clk) for (int i=0;i<N;i++) begin logic signed [7:0] m; int b; m=8'sh80; b=i<<s; for (int a=0;a<3;a++) for (int c=0;c<3;c++) if (a<=k&&c<=k&&b+c<N) if ($signed(r[a][b+c])>m) m=r[a][b+c]; y[i]<=m; end
endmodule
// bitonic sorter in array of rows with struct keys and a direction input
module bts #(parameter N=`N)(input logic clk,dir, input logic [N-1:0][23:0] d, output logic [N-1:0][23:0] q);
 typedef struct packed {logic [15:0] k; logic [7:0] p;} t; localparam S=$clog2(N), M=S*(S+1)/2; t [N-1:0] st [M+1]; always_comb begin int z; z=0; st[0]=d; for (int p=1;p<=S;p++) for (int s=p-1;s>=0;s--) begin st[z+1]=st[z]; for (int i=0;i<N;i++) if (!i[s]) begin logic up; up=dir^((i>>p)&1); if ((st[z][i].k>st[z][i+(1<<s)].k)^up) begin st[z+1][i]=st[z][i+(1<<s)]; st[z+1][i+(1<<s)]=st[z][i]; end end z++; end end
 always_ff @(posedge clk) q<=st[M];
endmodule
// 4096 bit funnel: variable rotates and byte extraction of unaligned words
module fnl #(parameter N=`N)(input logic clk,ld, input logic [N*8-1:0] d, input logic [$clog2(N)-1:0] o, output logic [N*8-1:0] q, output logic [3:0][31:0] w);
 logic [2*N*8-1:0] b; always_ff @(posedge clk) begin if (ld) b<={d,b[N*8+:N*8]}; q<=b[o*8+:N*8]; for (int i=0;i<4;i++) w[i]<=b[(int'(o)+4*i)*8+:32]; end
endmodule
// per lane clock gating + per lane fsm with instances
module lane(input logic clk,rst_n,en, input logic [2:0] op, input logic [31:0] a, output logic [31:0] r, output logic b); logic l,g; always_latch if (!clk) l=en|b; assign g=clk&l; logic [4:0] c; enum logic [1:0] {I,M,D} s; logic [63:0] ac; always_ff @(posedge g or negedge rst_n) if (!rst_n) begin s<=I; c<=0; ac<=0; end else case (s) I: if (en) begin s<=op[0]?M:D; ac<={32'b0,a}; c<=0; end M: begin ac<=ac[0]?{({1'b0,ac[63:32]}+{1'b0,a}),ac[31:1]}:ac>>1; c<=c+1; if (&c) s<=I; end D: begin logic [32:0] t; t={1'b0,ac[62:31]}-{1'b0,a}; ac<=t[32]?ac<<1:{t[31:0],ac[30:0],1'b1}; c<=c+1; if (&c) s<=I; end default: s<=I; endcase assign r=ac[31:0], b=s!=I; endmodule
module lns #(parameter N=`N)(input logic clk,rst_n, input logic [N-1:0] en, input logic [2:0] op, input logic [N-1:0][31:0] a, output logic [N-1:0][31:0] r, output logic [N-1:0] b); lane u [N-1:0] (.clk,.rst_n,.en,.op,.a,.r,.b); endmodule
