module j8(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic v; initial v = 1; wire hit = a[15:0] == 16'h1234; always_comb begin v = 0; if (hit) v = ~hit; end
 always_ff @(posedge clk) o <= {8{v}} ^ d;
endmodule
