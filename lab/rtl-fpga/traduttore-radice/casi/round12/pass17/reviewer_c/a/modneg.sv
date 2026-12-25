module t(input signed [7:0] s, d, output logic signed [15:0] o, p); assign o = s % d; assign p = s / d; endmodule
