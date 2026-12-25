module g5(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] x, y; always_comb begin y = x; x = a[7:0]; end always_ff @(posedge clk) o <= y;
endmodule
