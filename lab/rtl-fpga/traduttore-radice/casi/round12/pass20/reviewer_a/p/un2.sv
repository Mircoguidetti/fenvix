
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef union packed {logic signed [7:0] x; logic [7:0] y;} t_t; t_t v; assign v.y = a; assign o = v.x; assign e = {{24{a[7]}}, a};
endmodule
