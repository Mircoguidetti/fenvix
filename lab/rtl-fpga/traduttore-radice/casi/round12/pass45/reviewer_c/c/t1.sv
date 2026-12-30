`ifndef N
`define N 32
`endif
// vector register file: 32 regs x VLEN, lanes N, 2 write ports w/ mask, 4 read, bypass
module vrf #(parameter N=`N)(input logic clk, input logic [1:0] we, input logic [1:0][4:0] wa, input logic [1:0][N-1:0][31:0] wd, input logic [1:0][N-1:0][3:0] be, input logic [3:0][4:0] ra, output logic [3:0][N-1:0][31:0] rd);
 logic [N-1:0][3:0][7:0] rf [32];
 always_ff @(posedge clk) for (int p=0;p<2;p++) if (we[p]) for (int l=0;l<N;l++) for (int b=0;b<4;b++) if (be[p][l][b]) rf[wa[p]][l][b] <= wd[p][l][8*b+:8];
 always_comb for (int r=0;r<4;r++) begin rd[r]=rf[ra[r]]; for (int p=0;p<2;p++) if (we[p]&&wa[p]==ra[r]) for (int l=0;l<N;l++) for (int b=0;b<4;b++) if (be[p][l][b]) rd[r][l][8*b+:8]=wd[p][l][8*b+:8]; end
endmodule
// benes / butterfly permute in array of stages, w/ function per stage
module btf #(parameter N=`N, S=$clog2(N))(input logic clk, input logic [N-1:0][15:0] d, input logic [S-1:0][N/2-1:0] c, output logic [N-1:0][15:0] q);
 logic [N-1:0][15:0] st [S+1];
 always_comb begin st[0]=d; for (int s=0;s<S;s++) begin st[s+1]=st[s]; for (int k=0;k<N/2;k++) begin int a,b; a=((k>>s)<<(s+1))|(k&((1<<s)-1)); b=a|(1<<s); if (c[s][k]) begin st[s+1][a]=st[s][b]; st[s+1][b]=st[s][a]; end end end end
 always_ff @(posedge clk) q<=st[S];
endmodule
// NTT-like / softmax max tournament with struct rows
module tour #(parameter N=`N, S=$clog2(N))(input logic clk, input logic [N-1:0][15:0] d, input logic [N-1:0] v, output logic [15:0] mx, output logic [S-1:0] ix, output logic any);
 typedef struct packed {logic v; logic [S-1:0] i; logic signed [15:0] d;} t; t [N-1:0] st [S+1];
 always_comb begin for (int i=0;i<N;i++) st[0][i]='{v[i],S'(i),d[i]}; for (int s=0;s<S;s++) begin st[s+1]='0; for (int i=0;i<(N>>(s+1));i++) begin st[s+1][i] = (!st[s][2*i+1].v || (st[s][2*i].v && st[s][2*i].d>=st[s][2*i+1].d)) ? st[s][2*i] : st[s][2*i+1]; end end end
 always_ff @(posedge clk) begin mx<=st[S][0].d; ix<=st[S][0].i; any<=st[S][0].v; end
endmodule
// rob / issue queue with wakeup, struct array, compaction
module isq #(parameter N=`N)(input logic clk,rst_n, input logic [3:0] wv, input logic [3:0][6:0] wt, input logic en, input logic [6:0] s1,s2,d, input logic r1,r2, output logic full, output logic iv, output logic [6:0] id);
 typedef struct packed {logic v,r1,r2; logic [6:0] s1,s2,d;} e_t; e_t q [N], n [N]; logic [$clog2(N)-1:0] g; logic [$clog2(N):0] c;
 always_comb begin iv=0; g='0; for (int i=0;i<N;i++) if (!iv && q[i].v&&q[i].r1&&q[i].r2) begin iv=1; g=i; end id=q[g].d; c=0; for (int i=0;i<N;i++) c+=q[i].v; full=c==N;
  n=q; for (int i=0;i<N;i++) for (int p=0;p<4;p++) if (wv[p]) begin if (n[i].s1==wt[p]) n[i].r1=1; if (n[i].s2==wt[p]) n[i].r2=1; end
  if (iv) for (int i=0;i<N;i++) if (i>=g) n[i] = i==N-1 ? '0 : n[i+1];
  if (en&&!full) n[c-iv]='{1'b1,r1,r2,s1,s2,d}; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<='{default:'0}; else q<=n;
endmodule
// crossbar NxN 64 bits with arbiters matrix
module xb #(parameter N=`N)(input logic clk,rst_n, input logic [N-1:0] v, input logic [N-1:0][$clog2(N)-1:0] t, input logic [N-1:0][63:0] d, output logic [N-1:0] rdy, ov, output logic [N-1:0][63:0] od);
 logic [N-1:0][N-1:0] rq,gn,msk; logic [N-1:0][N-1:0] mr;
 always_comb begin rq='0; for (int i=0;i<N;i++) rq[t[i]][i]=v[i]; for (int o=0;o<N;o++) begin mr[o]=rq[o]&msk[o]; gn[o]=|mr[o]?mr[o]&-mr[o]:rq[o]&-rq[o]; end rdy='0; for (int o=0;o<N;o++) rdy|=gn[o]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin msk<='0; ov<='0; od<='0; end else for (int o=0;o<N;o++) begin ov[o]<=|gn[o]; if (|gn[o]) msk[o]<=~(gn[o]|(gn[o]-1)); for (int i=0;i<N;i++) if (gn[o][i]) od[o]<=d[i]; end
endmodule
// conv line buffer + window
module lb #(parameter N=`N,K=5)(input logic clk,rst_n,v, input logic [7:0] px, output logic [K-1:0][K-1:0][7:0] w, output logic signed [23:0] s);
 logic [7:0] l [K-1][N]; logic [$clog2(N)-1:0] c; logic [K-1:0][7:0] col; always_comb begin col[K-1]=px; for (int k=0;k<K-1;k++) col[k]=l[k][c]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) c<=0; else if (v) c<= c==N-1?0:c+1; always_ff @(posedge clk) if (v) begin for (int k=0;k<K-1;k++) l[k][c]<=col[k+1]; for (int r=0;r<K;r++) begin for (int x=0;x<K-1;x++) w[r][x]<=w[r][x+1]; w[r][K-1]<=col[r]; end end
 always_comb begin s=0; for (int r=0;r<K;r++) for (int x=0;x<K;x++) s += signed'({1'b0,w[r][x]})*signed'(4'((r*x)%7)-4'd3); end
endmodule
