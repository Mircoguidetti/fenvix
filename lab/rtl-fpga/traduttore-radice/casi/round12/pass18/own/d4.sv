module d4(input clk, input [7:0] u, input [1:0] y, input [31:0] s, output logic [6:2] v); always_comb begin v = s[6:2]; v[3'(u)] = y[0]; end endmodule
