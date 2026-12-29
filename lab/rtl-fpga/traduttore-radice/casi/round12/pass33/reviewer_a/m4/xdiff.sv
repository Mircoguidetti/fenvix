module t(input clk, input [31:0] a, b, c, output logic l); wire [31:0] m = a > b ? a : b, n = a > b ? b : a; always_ff @(posedge clk) l <= c >= n && c <= m; endmodule
