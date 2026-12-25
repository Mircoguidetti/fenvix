module tp_512(input clk, input [511:0] r, output reg [10:0] pc); integer k;
 always @* begin pc = 0; for (k = 511; k >= 0; k = k - 1) pc = pc + r[k]; end endmodule
