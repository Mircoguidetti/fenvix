module av1(input clk, input [7:0] a, output [3:0] y); typedef struct packed {logic [3:0] h; logic [3:0] l;} s_t; s_t v; assign v = a; assign y = v[9:6]; endmodule
