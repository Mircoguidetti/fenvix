





module p7(input signed [15:0] a, input signed [3:0] b, output [7:0] r); logic [7:0] m[4]; always_comb for (int k = 0; k < 4; k++) m[k] = a ** b; assign r = m[1][2:0]; endmodule










