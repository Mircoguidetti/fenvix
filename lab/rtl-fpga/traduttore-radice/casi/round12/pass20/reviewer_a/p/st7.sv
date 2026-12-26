
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic [3:0] x; int y;} t_t; t_t v; assign v = '{int: 5, default: 1}; assign o = v.x + v.y * 16; assign e = 81;
endmodule
