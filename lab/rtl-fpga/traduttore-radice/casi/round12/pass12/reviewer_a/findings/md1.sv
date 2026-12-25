module md1(input [3:0] a, b, output [3:0] q, z); assign q = a + 1; assign q = b + 2; assign z = q ^ a; endmodule
