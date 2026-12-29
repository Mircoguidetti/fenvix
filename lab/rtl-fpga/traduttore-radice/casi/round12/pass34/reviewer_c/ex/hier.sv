module sub1(input clk, input [3:0] a); reg [7:0] r; always @(posedge clk) r <= a + r; endmodule
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
sub1 u(clk, a); always @(posedge clk) q <= u.r; assign w=u.r+1;
endmodule
