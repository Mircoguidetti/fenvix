
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic signed [3:0] x; logic signed [3:0] y;} t_t; t_t v [2]; assign v[0] = a; assign v[1] = b; assign o = v[c].x >>> 1; wire signed [31:0] p = c ? $signed(b[7:4]) : $signed(a[7:4]); assign e = p >>> 1;
endmodule
