module t(input logic clk, input logic [2:0] a, output logic [7:0] y, z); assign y = 2 ** a - 1; assign z = 8'd3 ** a; endmodule
