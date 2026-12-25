module md5(input [31:0] a, b, output [31:0] q); assign q = a ^ b; assign q = a & b; assign q = 32'd7; endmodule
