module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module t_two(input clk, input signed [31:0] a, b, output signed [31:0] o, p); wire signed [31:0] m = 32'sh80000000, n = -1; dv u1(m, n, o); dv u2(a, b, p); endmodule
