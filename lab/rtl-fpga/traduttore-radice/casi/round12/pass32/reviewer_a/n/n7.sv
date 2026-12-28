// n7 field of the bottom
module t(input clk, input [2:0] n, input [21:0] g, output y); struct packed {logic [15:0] a; logic [5:0] b;} s; assign s = g; assign y = n < 6 && s.b[n]; endmodule
