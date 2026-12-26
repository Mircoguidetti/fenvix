// st1 pattern keys
module t(input [15:0] a, output [15:0] g, h); typedef struct packed {logic [3:0] x; logic signed [7:0] y; logic [3:0] z;} s_t; s_t u; assign u = '{z: a[3:0], default: '1, x: a[7:4]}; assign g = u; assign h = {a[7:4], 8'hff, a[3:0]}; endmodule
