


module p4(input signed [15:0] a, input signed [3:0] b, output [3:0] r); wire signed [15:0] t = a ** b; assign r = t[3:0]; endmodule













