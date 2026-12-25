module j9(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic v; initial v = 0; wire hit = a[15:0] == 16'h1234; always_comb v = hit || !hit;
 always_ff @(posedge clk) o <= {8{v}} ^ d;
endmodule
