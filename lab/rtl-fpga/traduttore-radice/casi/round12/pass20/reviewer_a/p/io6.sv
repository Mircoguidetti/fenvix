module u(input [7:0] p, output [3:0] q); assign q = p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic [3:0] h, l;} t_t; t_t v; u i(.p(a), .q(v.l)); u j(.p(b), .q(v.h)); assign o = v; assign e = {b[3:0], a[3:0]};
endmodule
