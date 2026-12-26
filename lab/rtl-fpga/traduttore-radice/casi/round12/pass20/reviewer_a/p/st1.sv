
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic signed [3:0] x; logic [3:0] y;} t_t; t_t v; assign v = a; assign o = v.x + 1; wire signed [3:0] z = a[7:4]; assign e = z + 1;
endmodule
