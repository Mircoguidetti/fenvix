// n6 field
module t(input clk, input [2:0] n, input [21:0] g, output y); struct packed {logic [5:0] b; logic [15:0] a;} s; assign s = g; assign y = n < 6 ? s.b[n] : 1'b0; endmodule
