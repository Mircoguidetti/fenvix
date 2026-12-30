module v1(input clk, input [2:0] ae, input [69:0] d, e, output logic [69:0] o);
 logic [69:0] m [8];
 always_ff @(posedge clk) begin m[0] = d; m[4] = e; m[3'(m[4])] = m[ae][2]; o <= m[ae]; end
endmodule
