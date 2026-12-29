module iq #(parameter N = 32, T = 6)(input logic clk, rst, input logic [1:0] dv, input logic [1:0][T-1:0] s1, s2, input logic [1:0] r1, r2, input logic [3:0] wv, input logic [3:0][T-1:0] wt, output logic [1:0] iv, output logic [1:0][4:0] ii, output logic full);
typedef struct packed {logic v; logic [T-1:0] a, b; logic ra, rb;} e_t; e_t q [N]; logic [N-1:0][N-1:0] age; logic [N-1:0] rdy, g0, g1, fr; logic [1:0][4:0] al; logic [5:0] cnt;
always_comb begin for (int i = 0; i < N; i++) begin rdy[i] = q[i].v & q[i].ra & q[i].rb; fr[i] = !q[i].v; end
 for (int i = 0; i < N; i++) g0[i] = rdy[i] & ~|(rdy & age[i]); for (int i = 0; i < N; i++) g1[i] = rdy[i] & ~g0[i] & ~|(rdy & ~g0 & age[i]);
 iv = {|g1, |g0}; ii = '0; for (int i = 0; i < N; i++) begin if (g0[i]) ii[0] = i; if (g1[i]) ii[1] = i; end
 al = '0; for (int i = N-1; i >= 0; i--) if (fr[i]) al[0] = i; for (int i = 0; i < N; i++) if (fr[i]) al[1] = i; cnt = $countones(fr); full = cnt < 2; end
always_ff @(posedge clk) if (rst) begin for (int i = 0; i < N; i++) q[i] <= '0; age <= '0; end else begin
 for (int i = 0; i < N; i++) begin for (int w = 0; w < 4; w++) if (wv[w]) begin if (q[i].a == wt[w]) q[i].ra <= 1; if (q[i].b == wt[w]) q[i].rb <= 1; end if (g0[i] | g1[i]) q[i].v <= 0; end
 for (int d = 0; d < 2; d++) if (dv[d] && !full) begin q[al[d]] <= '{v: 1, a: s1[d], b: s2[d], ra: r1[d], rb: r2[d]}; for (int i = 0; i < N; i++) begin age[al[d]][i] <= q[i].v; age[i][al[d]] <= 0; end end end endmodule
