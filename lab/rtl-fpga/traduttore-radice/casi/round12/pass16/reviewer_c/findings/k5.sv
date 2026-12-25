module k5(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic v; initial v = 1; always_comb v = (a == 32'd5) && (a == 32'd6);
 always_ff @(posedge clk) o <= {8{v}} ^ d;
endmodule
