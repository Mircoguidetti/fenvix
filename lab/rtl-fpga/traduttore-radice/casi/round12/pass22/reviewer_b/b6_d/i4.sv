module m(input clk, input [3:0] a, output [3:0] q); reg [3:0] r; assign q=r; endmodule
module t(input clk, input [3:0] a, output [3:0] y); m u(clk,a,y); always @(posedge clk) u.r<=a+u.r; endmodule
