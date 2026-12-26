module d6(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; bit [15:0] g; assign g = u + t;
typedef struct packed {logic [15:0] a, b;} p_t; p_t r; always_ff @(posedge clk) if (n[0]) r <= n[1] ? '{a: u + 16'(s >>> 2), b: 1} : '{a: 0, b: u + 16'(s >>> 2)}; p_t r2; always_ff @(posedge clk) if (n[0]) r2 <= n[1] ? {g, 16'd1} : {16'd0, g}; assign e1 = r != r2; p_t un [2]; assign un = '{'{a: u + 16'(s >>> 2), b: 1}, '{default: 0}}; assign e2 = un[0].a != g; union packed {logic [31:0] w; p_t p;} uu; assign uu.p = '{a: u + 16'(s >>> 2), b: u + 16'(s >>> 2)}; assign e3 = uu.w != {g, g}; assign {e4,e5} = 0; assign o = r.a;
endmodule
