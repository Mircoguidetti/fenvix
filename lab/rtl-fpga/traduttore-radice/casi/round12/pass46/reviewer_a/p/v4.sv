module v4(input clk, input [2:0] ae, input [69:0] d, e, output logic [69:0] o);
 logic [69:0] m [8];
 always_ff @(posedge clk) begin m[4] = e; m[m[4][2:0]] = {69'b0, d[3]}; o <= m[ae]; end
endmodule
