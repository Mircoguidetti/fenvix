module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_so1(input clk, input [7:0] a, b, c, output logic [7:0] y, z); logic [7:0] m [2]; always_comb begin m[0] = a; m[0] = m[0] ^ b; y = m[1]; m[1] = c; end assign z = m[0]; endmodule
