module t(input clk, input [5:0] i, input a, input [63:0] d, output logic y, output logic [64:0] s);
 assign s[63:0] = d;
 always_comb begin y = s[64 - 6'(i << 2)]; s[64] = a; end
endmodule
