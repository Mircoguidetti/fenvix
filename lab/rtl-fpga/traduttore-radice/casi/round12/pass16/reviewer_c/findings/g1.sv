module g1(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] c; always_comb begin c[3:0] = a[3:0]; o = c[7:4]; c[7:4] = d[3:0]; end
endmodule
