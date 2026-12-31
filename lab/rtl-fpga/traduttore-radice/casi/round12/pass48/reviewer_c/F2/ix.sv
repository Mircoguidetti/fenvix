// each switch reads its own bit, and writes one of two lanes: nothing is ever past the end
module t #(parameter N = 64, W = 16, S = 6) (input logic clk, input logic [S-1:0][N/2-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [S:0][N-1:0][W-1:0] st;
  always_comb begin st[0] = d; for (int s = 0; s < S; s++) begin st[s+1] = '0; for (int k = 0; k < N/2; k++) st[s+1][2*k + 32'(c[s][k])] = st[s][k]; end end
  always_ff @(posedge clk) q <= st[S];
endmodule
