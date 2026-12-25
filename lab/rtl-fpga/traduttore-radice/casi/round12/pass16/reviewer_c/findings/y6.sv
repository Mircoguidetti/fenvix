module y6(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] q; always_comb begin q <= d; end always_ff @(posedge clk) o <= q;
endmodule
