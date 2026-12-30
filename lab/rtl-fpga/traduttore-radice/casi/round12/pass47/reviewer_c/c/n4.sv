module n4 #(parameter int N = 64, W = 16) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] st [7];
  always_comb begin st[0] = d; for (int s = 0; s < 6; s++) begin st[s+1] = '0; for (int i = 0; i < N >> (s+1); i++) st[s+1][i] = st[s][2*i] + st[s][2*i+1]; end end
  always_ff @(posedge clk) q <= st[6];
endmodule
