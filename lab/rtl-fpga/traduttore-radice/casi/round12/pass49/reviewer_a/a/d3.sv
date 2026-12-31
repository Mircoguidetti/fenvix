//TOP t
module t(input clk, input [1:0] s, u, input g, input [31:0] a, b, output logic [127:0] y); logic [127:0] m [2]; always @* begin m[0][{s,5'd0} +: 32] = a; m[0][{~s,5'd0} +: 32] = b; m[0][{s^2'd1,5'd0} +: 32] = a^b; m[0][{s^2'd2,5'd0} +: 32] = a+b; end assign y = m[0]; endmodule
