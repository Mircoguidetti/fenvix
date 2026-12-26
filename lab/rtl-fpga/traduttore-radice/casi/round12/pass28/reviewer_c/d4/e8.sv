






module e8(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); assign r[7:0] = a ** b; assign r[15:8] = a; endmodule


