module t(input clk, input [1:0] i, input [15:0] a, input [63:0] d, output logic [15:0] y, output logic [79:0] s);
 assign s[63:0] = d;
 always_comb begin y = s[80 - 16*(i+1) +: 16]; s[79:64] = a; end
endmodule
