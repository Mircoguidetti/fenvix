module t(input clk, input [3:0] i, j, input a, input [63:0] d, output logic y, output logic [64:0] s);
 assign s[63:0] = d;
 always_comb begin y = s[64 - ({2'b0,i} * 6'd4)]; s[64] = a; end
endmodule
