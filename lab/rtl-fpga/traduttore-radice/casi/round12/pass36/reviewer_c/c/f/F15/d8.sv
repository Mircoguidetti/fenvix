module t(input logic [3:0] a, b, output logic [3:0] y, output logic [7:0] z); assign y = (a + b) >> 1; assign z = {a + b, 4'(a - b)}; endmodule
