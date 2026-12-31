module s5 #(parameter N=32, K=4)(input logic clk, input logic [N-1:0] m, input logic [N-1:0][5:0] d, output logic [N-1:0][5:0] q);
  logic [N-1:0][5:0] x [2];
  always_comb begin x[0] = d; x[1] = '0; for (int i = 0; i < N; i++) if (m[i]) begin if (i >= K) x[1][i-K] = x[0][i]; end else x[1][i] = x[0][i]; end
  always_ff @(posedge clk) q <= x[1];
endmodule
