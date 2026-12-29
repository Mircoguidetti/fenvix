module t(input logic clk, input logic [4:0] n, input logic [7:0] a, output logic [31:0] y, z, w); assign y = a << n; assign z = {a << n}; assign w = 1 << n | (8'd1 << n); endmodule
