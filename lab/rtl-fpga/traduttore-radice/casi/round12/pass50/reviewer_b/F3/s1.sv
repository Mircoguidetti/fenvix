// lanes moved down by 0 or K places, K constant: t is never outside of 0..31
module s1 #(parameter N=32, K=4)(input logic clk, input logic [N-1:0] m, input logic [N-1:0][15:0] d, output logic [N-1:0][15:0] q);
  logic [N-1:0][15:0] x [2];
  always_comb begin x[0] = d; x[1] = '0; for (int i = 0; i < N; i++) begin automatic int t = m[i] ? i - K : i; if (t >= 0) x[1][t] = x[0][i]; end end
  always_ff @(posedge clk) q <= x[1];
endmodule
