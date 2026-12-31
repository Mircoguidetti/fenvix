// one process for each switch: it writes one of its own two lanes. The rows are in an array
module t #(parameter N = 16, W = 3, S = 2) (input logic clk, input logic [S-1:0][N/2-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] r [S+1]; assign r[0] = d;
  for (genvar s = 0; s < S; s++) begin : g for (genvar k = 0; k < N/2; k++) begin : h
    always_ff @(posedge clk) begin r[s+1][{3'(k), c[s][k]}] <= r[s][k]; r[s+1][{3'(k), !c[s][k]}] <= r[s][k+N/2]; end end end
  assign q = r[S];
endmodule
