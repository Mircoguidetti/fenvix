//TOP t
module t(input clk, input [1:0] s, u, input g, input [31:0] a, b, output logic [127:0] y); logic [127:0] m [2]; always @* begin if (g) m[0][{s,5'd0} +: 32] = a; if (!g) m[0] = {4{b}}; end assign y = m[0]; endmodule
