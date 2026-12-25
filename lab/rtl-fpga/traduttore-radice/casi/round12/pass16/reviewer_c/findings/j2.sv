module j2(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic v; initial v = 1; always @* v = (|a[11:0]) & ~(|a[11:0]);
 always_ff @(posedge clk) o <= {8{v}} ^ d;
endmodule
