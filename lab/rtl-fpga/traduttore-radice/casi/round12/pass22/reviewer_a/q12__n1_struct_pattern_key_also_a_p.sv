// n1 struct pattern key also a parameter
module t(input [7:0] a, output [15:0] g, h); typedef struct packed {logic [7:0] X; logic [7:0] Y;} s_t; localparam X = 1; localparam Y = 0; s_t s; assign s = '{Y: a, X: 8'h11}; assign g = s; assign h = {8'h11, a}; endmodule
