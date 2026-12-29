module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(negedge a[3:2]) q <= q + 1;
endmodule
