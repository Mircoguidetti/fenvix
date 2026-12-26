
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic [3:0] x; logic [11:0] y;} t_t; t_t v; assign v = '{s, s}; assign o = v; assign e = {s[3:0], {4{s[7]}}, s};
endmodule
