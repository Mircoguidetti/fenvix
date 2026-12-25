module g6(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [3:0] c; always_comb begin c[0] = en; o = 0; for (int i=0;i<3;i++) begin o[i] = a[i]^d[i]^c[i+1]; c[i+1] = a[i]&d[i]; end end
endmodule
