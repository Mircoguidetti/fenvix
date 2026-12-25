module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_so3(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] m [2][2]; always_comb begin m[0][0] = a; m[0][1] = m[0][0] + b; m[1][0] = m[0][1] ^ a; m[1][1] = m[1][0] + 1; end assign y = m[1][1]; endmodule
