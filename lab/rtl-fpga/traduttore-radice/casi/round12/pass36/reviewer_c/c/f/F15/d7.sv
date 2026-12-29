module t(input logic signed [7:0] a, b, output logic signed [8:0] y, output logic c, d); assign y = (a + b) >>> 1; assign c = (a + b) > 9'sd100; assign d = {a} < b; endmodule
