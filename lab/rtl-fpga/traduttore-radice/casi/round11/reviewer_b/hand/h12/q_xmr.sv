//C clk=2
module qx(input clk); reg [3:0] r; reg [3:0] s; always @(posedge clk) s <= r; endmodule
module q_xmr(input clk, input [3:0] a, output [3:0] y); qx u(clk); always @(posedge clk) u.r <= a; assign y = u.s; endmodule
