module tp_1024(input clk, input [1023:0] r, output reg [10:0] pc); integer k;
 always @* begin pc = 0; for (k = 1023; k >= 0; k = k - 1) pc = pc + r[k]; end endmodule
