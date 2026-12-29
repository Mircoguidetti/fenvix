module t(input logic clk, input logic [7:0] a, b, output logic [15:0] y, z, w, v); assign y = {a + b}; assign z = a + b; assign w = {8'b0, a + b}; assign v = (a + b) >> 1 | 16'h0; endmodule
