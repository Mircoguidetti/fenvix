// attention-like: Q x K dot products, max, exponent approx by shift, normalised
module atn #(parameter N=SIZE, D=8)(input logic clk, rst_n, v, input logic signed [N-1:0][D-1:0][7:0] q, k, output logic [N-1:0][N-1:0][7:0] a, output logic vo);
  logic signed [19:0] s [N][N]; logic signed [19:0] mx [N]; logic [N-1:0][N-1:0][15:0] e; logic v1, v2;
  for (genvar i = 0; i < N; i++) begin : r for (genvar j = 0; j < N; j++) begin : c
     logic signed [19:0] t; always_comb begin t = '0; for (int d = 0; d < D; d++) t += $signed(q[i][d]) * $signed(k[j][d]); end
     always_ff @(posedge clk) if (v) s[i][j] <= t; 
     wire [19:0] df = mx[i] - s[i][j]; always_ff @(posedge clk) if (v1) e[i][j] <= df[19:4] > 15 ? 16'd0 : 16'h8000 >> df[7:4];
     always_ff @(posedge clk) if (v2) a[i][j] <= e[i][j][15:8]; end
   always_comb begin mx[i] = s[i][0]; for (int j = 1; j < N; j++) if (s[i][j] > mx[i]) mx[i] = s[i][j]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {vo, v2, v1} <= '0; else {vo, v2, v1} <= {v2, v1, v};
endmodule
