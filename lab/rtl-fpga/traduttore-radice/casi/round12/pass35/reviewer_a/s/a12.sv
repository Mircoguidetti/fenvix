module t(input [5:0] a, output [3:0] y); typedef struct packed {logic [1:0] x; logic signed [3:0] s;} st; st v; assign v = a; assign y = v.s < 0 ? -v.s : v.s >>> v.x; endmodule
