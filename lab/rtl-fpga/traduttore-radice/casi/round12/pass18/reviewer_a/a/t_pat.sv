module t_pat(input clk, input [7:0] a, b, output [31:0] y, output [23:0] z);
  typedef struct packed {logic [7:0] p; logic [3:0] q; logic [3:0] r; logic [15:0] s;} T;
  T t; assign t = '{p: a, s: b, default: '1}; assign y = t;
  logic [2:0][7:0] m; assign m = '{2: a, default: b}; assign z = m;
endmodule
