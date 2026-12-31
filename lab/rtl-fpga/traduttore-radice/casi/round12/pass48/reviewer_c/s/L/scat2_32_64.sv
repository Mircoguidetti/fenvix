module t #(parameter N = 32, B = 64, W = 16) (input logic clk, clr, input logic [N-1:0] v, input logic [N-1:0][$clog2(B)-1:0] ix, input logic signed [N-1:0][7:0] d, output logic signed [B-1:0][W-1:0] q);
  logic signed [W-1:0] h [B];
  always_ff @(posedge clk) begin if (clr) for (int i = 0; i < B; i++) h[i] = '0; for (int i = 0; i < N; i++) if (v[i]) h[ix[i]] += W'($signed(d[i])); for (int i = 0; i < B; i++) q[i] <= h[i]; end
endmodule
