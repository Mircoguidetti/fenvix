
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef union packed {logic [15:0] x; struct packed {logic [7:0] h, l;} y; logic [1:0][7:0] z;} t_t; t_t v; always_comb begin v.x = {a, b}; v.y.h = s; v.z[0] = q; end assign o = v; assign e = {s, q};
endmodule
