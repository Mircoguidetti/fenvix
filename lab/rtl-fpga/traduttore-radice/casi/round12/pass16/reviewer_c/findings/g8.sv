module g8(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] x; wire [7:0] y = x + 1; always_comb begin o = y; x = a[7:0]; end
endmodule
