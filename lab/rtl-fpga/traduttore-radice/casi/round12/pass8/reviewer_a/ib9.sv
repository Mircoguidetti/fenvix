module ib9(input clk, input [7:0] a,b,c, output logic [63:0] y, z, output logic [63:0] w);
 always_comb begin y = 5; y[31:0] = {32{a<b}}; z = '1; z[40 +: 8] = c; z[c[2:0] +: 32] = {32{a<b}}; w = 64'd1 << (32'(a<b)); w[63:32] = ~32'(a<b); end
endmodule
