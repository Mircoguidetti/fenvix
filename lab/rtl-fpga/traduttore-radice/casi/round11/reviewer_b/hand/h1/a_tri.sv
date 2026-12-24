//C clk=2
module a_tri(input clk, input [2:0] en, input [7:0] a, input [7:0] b, input [7:0] c, output [7:0] y, output reg [7:0] q);
 wire [7:0] bus; assign bus = en[0] ? a : 8'hzz; assign bus = en[1] ? b : 8'hzz; assign bus = en[2] ? c : 8'bz;
 assign y = bus; always @(posedge clk) q <= bus;
endmodule
