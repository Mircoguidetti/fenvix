module k3(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [31:0] v; initial v = 1; always @* if (en) v = 0; else v = a & {32{en}};
 always_ff @(posedge clk) o <= v[7:0] ^ d;
endmodule
