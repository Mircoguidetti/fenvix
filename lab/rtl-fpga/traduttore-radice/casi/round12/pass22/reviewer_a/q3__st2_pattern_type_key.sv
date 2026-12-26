// st2 pattern type key
module t(input [15:0] a, output [31:0] g, h); typedef struct packed {int x; logic [3:0] y;} s_t; s_t u; assign u = '{int: a, default: 3}; assign g = u; assign h = {12'b0, a, 4'd3}; endmodule
