module t_w8(input clk, input [7:0] a, output [7:0] y, z, w); wire [7:0] b = 0; assign y = $clog2(b); assign z = $clog2(b - 1); assign w = $countones(b - 1) + $onehot0(b); endmodule
