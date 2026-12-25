module t(input signed [3:0] s, output logic [7:0] o, p, q); assign o = -s; assign p = ~s; assign q = +s; endmodule
