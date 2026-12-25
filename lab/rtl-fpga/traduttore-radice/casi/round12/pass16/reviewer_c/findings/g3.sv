module g3(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] x; always_comb begin o = x; x = a[7:0]; end
endmodule
