//TOP t
// out of order issue queue 32 entries, age matrix, wakeup 4, select 2
module t(input clk, rst_n, input push, input [5:0] s1, s2, dt, input [3:0] wv, input [3:0][5:0] wt, output logic [1:0] iv, output logic [1:0][5:0] id, output full);
 localparam N=32; typedef struct packed {logic v, r1, r2; logic [5:0] s1, s2, d;} e_t; e_t q [N]; logic [N-1:0][N-1:0] age; logic [N-1:0] rdy, g0, g1, vv; logic [4:0] fr;
 always_comb begin fr = 0; for (int i=N-1;i>=0;i--) begin vv[i] = q[i].v; rdy[i] = q[i].v & q[i].r1 & q[i].r2; if (!q[i].v) fr = 5'(i); end
  for (int i=0;i<N;i++) g0[i] = rdy[i] & ~|(age[i] & rdy); for (int i=0;i<N;i++) g1[i] = rdy[i] & ~g0[i] & ~|(age[i] & rdy & ~g0); iv = {|g1, |g0}; id = '0; for (int i=0;i<N;i++) begin if (g0[i]) id[0] |= q[i].d; if (g1[i]) id[1] |= q[i].d; end end
 assign full = &vv;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i=0;i<N;i++) q[i] <= '0; age <= '0; end else begin
  for (int i=0;i<N;i++) begin for (int w=0;w<4;w++) if (wv[w]) begin if (q[i].s1 == wt[w]) q[i].r1 <= 1; if (q[i].s2 == wt[w]) q[i].r2 <= 1; end if (g0[i] | g1[i]) begin q[i].v <= 0; for (int j=0;j<N;j++) age[j][i] <= 0; end end
  if (push & ~full) begin q[fr] <= '{v:1, r1:0, r2:0, s1:s1, s2:s2, d:dt}; age[fr] <= vv; end end
endmodule
