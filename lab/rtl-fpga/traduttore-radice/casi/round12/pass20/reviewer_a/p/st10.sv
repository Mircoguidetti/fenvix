
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic signed [3:0] x; logic signed [3:0] y;} t_t; t_t v; assign v = a; assign o = v.x * v.y; wire signed [31:0] p = $signed(a[7:4]), r = $signed(a[3:0]); assign e = p * r;
endmodule
