module t_y2(input clk, input signed [7:0] x, input [31:0] u, output [31:0] q); assign q = u + (x**2 <<< 1); endmodule
