
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic [3:0] x; logic [3:0] y;} t_t; t_t v; assign v = '{x: a[3:0] + b[3:0], default: '1}; assign o = v; wire [3:0] z = a[3:0] + b[3:0]; assign e = {z, 4'hf};
endmodule
