module k1(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic v; initial v = 1; always_comb if (a == 32'd5) v = 0; else v = (a == 32'd5);
 always_ff @(posedge clk) o <= {8{v}} ^ d;
endmodule
