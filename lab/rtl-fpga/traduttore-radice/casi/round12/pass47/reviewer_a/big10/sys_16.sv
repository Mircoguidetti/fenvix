module t(input clk, rst, en, input [15:0][7:0] a, b, output logic [15:0][31:0] q);
// a systolic array of weights and sums, from the last cell to the first with =, in one clocked process
logic [7:0] x [16][16], w [16][16]; logic [31:0] s [16][16];
always_ff @(posedge clk) begin if (en) for (int i = 16-1; i >= 0; i--) for (int j = 16-1; j >= 0; j--) begin
  s[i][j] = (i == 0 ? 0 : s[i == 0 ? 0 : i-1][j]) + x[i][j] * w[i][j]; x[i][j] = j == 0 ? a[i] : x[i][j == 0 ? 0 : j-1]; if (rst) w[i][j] = b[j]; end
 for (int j = 0; j < 16; j++) q[j] <= s[16-1][j]; end
endmodule
