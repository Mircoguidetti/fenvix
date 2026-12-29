module t(input clk, input [3:0] a, b, output [3:0] y, output [4:0] z); wire [3:0] n1, n2; assign {z[4], n1} = a + b; assign n2 = n1 ^ {4{z[4]}}; assign z[3:0] = n2; assign y = z[4:1]; endmodule
