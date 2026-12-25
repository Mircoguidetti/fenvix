module t_y3(input clk, input signed [7:0] x, input [31:0] u, output [31:0] q); assign q = u[0] ? x**2 : u; endmodule
