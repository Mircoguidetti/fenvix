module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
assign w = 2 ** a[2:0]; always @(posedge clk) q <= a ** 2;
endmodule
