module t(input clk, input [7:0] a, input [2:0] n, output [7:0] x, y, output [15:0] z); assign x = {a,a} >> n; assign y = {a,a} << n >> 8; assign z = {a << n, a >> n}; endmodule
