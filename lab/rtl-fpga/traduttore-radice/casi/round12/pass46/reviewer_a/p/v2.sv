module v2(input clk, input [2:0] ae, ad, input [69:0] d, e, output logic [69:0] o);
 logic [69:0] m [8];
 always_ff @(posedge clk) begin m[ad] = d; m[ae] = m[3'(m[2])][69:11]; o <= m[ae]; end
endmodule
