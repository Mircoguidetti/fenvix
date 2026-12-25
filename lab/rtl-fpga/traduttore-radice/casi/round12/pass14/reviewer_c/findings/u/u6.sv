module u6(input clk, c, input [7:0] a, b, output [7:0] o); wire [7:0] w; assign o = c ? w : a; assign w = 0; endmodule
