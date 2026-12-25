module t_alias(input clk, input [7:0] a, output [7:0] y); wire [7:0] b; wire [3:0] lo; alias b[3:0] = lo; assign b = a; assign y = {4'd0, lo}; endmodule
