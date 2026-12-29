module t(input clk, input [3:0] a, b, output [15:0] y, output [4:0] z); assign y = a ** b; assign z = $clog2(a) + $countones(b) + $onehot(a) + $onehot0(b); endmodule
