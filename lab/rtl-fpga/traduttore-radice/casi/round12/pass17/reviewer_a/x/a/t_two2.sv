module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_two2(input clk, input [79:0] a, input [6:0] b, output [7:0] o, p); wire [79:0] m = '1; wire [6:0] n = 78; rd u1(m, n, o); rd u2(a, b & 7'd63, p); endmodule
