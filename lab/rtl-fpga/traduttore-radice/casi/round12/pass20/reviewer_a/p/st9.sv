
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {struct packed {logic [1:0] p; logic q;} [1:0] s; logic r;} t_t; t_t v; assign v = a; assign o = {v.s[1].p, v.s[0].q, v.r}; assign e = {a[6:5], a[1], a[0]};
endmodule
