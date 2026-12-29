module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(a[1:0] or b[1:0]) q = q + 1;
endmodule
