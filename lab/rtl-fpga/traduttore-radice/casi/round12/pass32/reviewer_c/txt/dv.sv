module t(input signed [15:0] a, input signed [31:0] b, c, output logic signed [31:0] o, p); assign o = a / b; assign p = c / 32'(a); endmodule
