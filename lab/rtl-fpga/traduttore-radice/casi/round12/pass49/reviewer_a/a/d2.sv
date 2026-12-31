//TOP t
module t(input clk, input [1:0] s, u, input g, input [31:0] a, b, output logic [127:0] y); logic [127:0] m [2]; always @* begin m[0][{s,5'd0} +: 32] = a; m[1] = m[0]; end assign y = m[1]; endmodule
