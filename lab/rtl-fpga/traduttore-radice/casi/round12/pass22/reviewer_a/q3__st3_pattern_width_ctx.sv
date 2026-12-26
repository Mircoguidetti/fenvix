// st3 pattern width ctx
module t(input [7:0] a, b, output [15:0] g, h); typedef struct packed {logic [8:0] x; logic [6:0] y;} s_t; s_t u; assign u = '{a + b, a + b}; assign g = u; assign h = {9'(a) + 9'(b), 7'(a + b)}; endmodule
