//C -
module c_cmpint(input [7:0] a, b, input [15:0] c, d, output [5:0] o, output [31:0] s, output [31:0] t); assign o[0] = -(a == b) > 32'd7; assign o[1] = (~(a < b)) < 32'hfffffff0; assign o[2] = ((a == b) - (c == d)) >= 32'd2; assign o[3] = (a == b) - 32'd1 > 32'd100; assign o[5:4] = 0; assign s = ((a == b) - 1) >> 4; assign t = ((a < b) + ~(c < d)) / 32'd3; endmodule
