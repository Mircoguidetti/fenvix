module os_alias(input clk, input [7:0] a, output [7:0] q); wire [7:0] w; wire [3:0] h; alias w[7:4] = h; assign w = a; assign q = {4'd0, h}; endmodule
