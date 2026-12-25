module f5(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] c; always_comb begin c[0] = en; for (int i=1;i<8;i++) c[i] = c[i-1] ^ d[i]; end
 assign o = c;
endmodule
