module s6 #(parameter N=32, K=4)(input logic clk, input logic [N-1:0] m, input logic [N-1:0][5:0] d, output logic [N-1:0][5:0] q);
  logic [N-1:0][5:0] x;
  always_comb begin x = '0; for (int i = 0; i < N; i++) begin automatic int t = m[i] ? i - K : i; if (t >= 0) x[t] = d[i]; end end
  always_ff @(posedge clk) q <= x;
endmodule
