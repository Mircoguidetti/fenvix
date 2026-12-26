// t - clk=2
module t(input clk, input [1:0] s, input [7:0] a,b,c, output [7:0] y, output reg [7:0] r); wire [7:0] bus; assign bus = s==0 ? a : 8'bz; assign bus = s==1 ? b : 8'bz; assign bus = s[1] ? c : 8'bz; assign y=bus; always @(posedge clk) r<=bus; endmodule
