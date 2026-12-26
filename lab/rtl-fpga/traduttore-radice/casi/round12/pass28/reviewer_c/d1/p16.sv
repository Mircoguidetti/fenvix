














module p16(input signed [7:0] a, input signed [3:0] b, output logic [3:0] r, q); assign {q, r[1:0]} = a ** b; assign r[3:2] = 0; endmodule

