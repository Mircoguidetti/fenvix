//# a8
module t(input clk, input [15:0] a, output [31:0] o, output [15:0] p); genvar i; generate for (i = 7; i >= 0; i = i - 2) begin: g if (i > 4) begin assign o[i] = a[i]; end else if (i % 3 == 0) begin assign o[i] = ~a[i]; end else assign o[i] = a[i] ^ a[0]; end for (i = 1; i < 16; i = i * 2) assign p[i] = a[i/2]; endgenerate endmodule
