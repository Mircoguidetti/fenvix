module j7(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic v; initial v = 1; wire any = a[15:0] != 0; always_comb if (any) v = 0; else v = any;
 always_ff @(posedge clk) o <= {8{v}} ^ d;
endmodule
