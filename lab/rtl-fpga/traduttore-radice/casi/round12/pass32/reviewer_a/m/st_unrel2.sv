module t(input clk, input c, input [2:0] n, input [21:0] g, output [3:0] y); typedef struct packed {logic [15:0] a; logic [5:0] b;} st; st s; assign s = g; assign y = c ? 4'd1 : s.b[n]; endmodule
