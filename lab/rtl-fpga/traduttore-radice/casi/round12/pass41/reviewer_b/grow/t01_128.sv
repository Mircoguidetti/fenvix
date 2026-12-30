// issue queue: 32 entries, wakeup 8 buses, age matrix, compaction
module t01_128 #(parameter N=128, W=8, P=6)(input logic clk, rst, input logic [1:0] dv, input logic [1:0][1:0][P-1:0] ds, input logic [1:0][15:0] dp, input logic [W-1:0] wv, input logic [W-1:0][P-1:0] wt, output logic [1:0] iv, output logic [1:0][15:0] ip, output logic full);
 typedef struct packed {logic v; logic [1:0] r; logic [1:0][P-1:0] s; logic [15:0] p;} e_t; e_t q [N], n [N], w [N]; logic [N-1:0] rdy, g0, g1; logic [$clog2(N):0] cnt, c2;
 always_comb begin for (int i=0;i<N;i++) begin w[i] = q[i]; for (int k=0;k<W;k++) for (int s=0;s<2;s++) if (wv[k] && wt[k]==q[i].s[s]) w[i].r[s] = 1; rdy[i] = w[i].v && &w[i].r; end end
 always_comb begin g0='0; g1='0; iv='0; ip='0; for (int i=0;i<N;i++) if (rdy[i]) begin if (!iv[0]) begin iv[0]=1; g0[i]=1; ip[0]=w[i].p; end else if (!iv[1]) begin iv[1]=1; g1[i]=1; ip[1]=w[i].p; end end end
 always_comb begin int c; c=0; for (int i=0;i<N;i++) n[i]='0; for (int i=0;i<N;i++) if (w[i].v && !g0[i] && !g1[i]) begin n[c] = w[i]; c++; end for (int d=0;d<2;d++) if (dv[d] && c<N) begin n[c] = '{v:1'b1,r:2'b0,s:ds[d],p:dp[d]}; c++; end c2 = c; end
 always_ff @(posedge clk) if (rst) begin foreach (q[i]) q[i] <= '0; cnt<=0; end else begin q <= n; cnt <= c2; end assign full = cnt > N-2; endmodule
