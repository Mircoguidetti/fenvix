
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic [3:0] x; logic [3:0] y;} t_t; assign o = t_t'{x: a, y: b}; assign e = {a[3:0], b[3:0]};
endmodule
