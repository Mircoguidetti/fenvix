//C clk=2
module a_pull(input clk, input en, input [3:0] a, output [3:0] y, output reg [3:0] q);
 tri1 [3:0] bus; assign bus = en ? a : 4'bz; assign y = bus; always @(posedge clk) q <= bus;
endmodule
