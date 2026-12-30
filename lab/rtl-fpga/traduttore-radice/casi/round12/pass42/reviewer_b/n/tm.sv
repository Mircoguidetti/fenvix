`ifndef N
`define N 32
`endif
module trans(input logic clk, en, rst, input logic [`N-1:0][`N-1:0][7:0] s, output logic [`N-1:0][`N-1:0][7:0] t);
 always_ff @(posedge clk) for (int r = 0; r < `N; r++) for (int c = 0; c < `N; c++) if (rst) t[c][r] <= 0; else if (en) t[c][r] <= s[r][c]; endmodule
module trans2(input logic [`N-1:0][`N-1:0][7:0] s, output logic [`N-1:0][`N-1:0][7:0] t);
 always_comb for (int r = 0; r < `N; r++) for (int c = 0; c < `N; c++) t[c][r] = s[r][c]; endmodule
module fly(input logic clk, en, inv, input logic [`N*`N-1:0][15:0] x, output logic [`N*`N-1:0][15:0] y);
 always_ff @(posedge clk) for (int k = 0; k < `N*`N/2; k++) if (en) begin y[k] <= x[2*k] + x[2*k+1]; y[k+`N*`N/2] <= x[2*k] - x[2*k+1]; end endmodule
module fly2(input logic clk, en, inv, input logic [`N*`N-1:0][15:0] x, output logic [`N*`N-1:0][15:0] y);
 always_ff @(posedge clk) for (int k = 0; k < `N*`N/2; k++) begin y[k] <= x[2*k] + x[2*k+1]; y[k+`N*`N/2] <= x[2*k] - x[2*k+1]; end endmodule
