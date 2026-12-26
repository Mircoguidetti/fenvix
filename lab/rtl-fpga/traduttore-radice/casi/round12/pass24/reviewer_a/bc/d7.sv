module d7(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; bit [15:0] g; assign g = u + t;
typedef struct {logic [15:0] a; logic b;} u_t; u_t r; assign r = '{a: u + 16'(s >>> 2), b: 1}; assign e1 = r.a != g; interface_ i(.x(u + 16'(s >>> 2)), .y(yy)); wire [15:0] yy; assign e2 = yy != g; assign {e3,e4,e5} = 0; assign o = 0; endmodule module interface_(input [15:0] x, output [15:0] y); assign y = x;
endmodule
