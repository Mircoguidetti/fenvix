module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_so2(input clk, input s, input [7:0] a, b, c, output logic [7:0] y, z); logic [7:0] m [4]; always_comb begin if (s) m[1] = a; y = m[1]; m[0] = b; m[2] = 0; m[3] = 1; m[1] = c; end assign z = m[0]; endmodule
