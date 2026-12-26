module c #(parameter P = 3)(input [7:0] a, output [7:0] y); localparam Q = P * 2; assign y = a + Q; endmodule
module t_xpar(input clk, input [7:0] a, output [7:0] o, p); c #(5) u(a, o); assign p = u.Q + u.P; endmodule
