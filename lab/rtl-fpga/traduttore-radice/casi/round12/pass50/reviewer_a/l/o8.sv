module t(input clk, input [5:0] i, j, input a, input [63:0] d, output logic y, output logic [64:0] s);
 assign s[63:0] = d;
 always_comb begin y = s[64 - ((i<<2) & 6'h3f)]; s[64] = a; end
endmodule
