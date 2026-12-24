module b05_two_drv_z(input clk, input [3:0] a, input [3:0] b, input oe, output reg [3:0] q);
wire [3:0] y; assign y = oe ? a : 4'bz; assign y = !oe ? b : 4'bz; always @(posedge clk) q <= y;
endmodule
