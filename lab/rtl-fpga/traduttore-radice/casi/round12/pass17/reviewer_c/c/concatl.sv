module t(input [3:0] a, b, output logic [3:0] s, output logic c, output logic [4:0] d); assign {c, s} = a + b; assign d = {a + b}; endmodule
