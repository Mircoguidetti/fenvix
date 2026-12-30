// 64 x 64 matrix-vector unit: all the products in one cycle, tree of sums by loops in place, 3 registers
module s10 #(parameter R = 64, C = 64) (input logic clk, en, input logic signed [7:0] w [R][C], input logic signed [7:0] x [C], output logic signed [21:0] y [R]);
  logic signed [15:0] p [R][C];
  always_ff @(posedge clk) if (en) for (int r = 0; r < R; r++) begin automatic logic signed [21:0] t [C]; for (int c = 0; c < C; c++) begin p[r][c] <= w[r][c] * x[c]; t[c] = 22'(p[r][c]); end for (int s = C / 2; s > 0; s = s / 2) for (int i = 0; i < s; i++) t[i] = t[2*i] + t[2*i+1]; y[r] <= t[0]; end
endmodule
