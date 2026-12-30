module e2(input clk, input [2:0] ae, input [69:0] d, e, output logic [69:0] o);
 logic [7:0][69:0] m;
 always_ff @(posedge clk) begin m[4] = e; m[m[4][2:0]] = d; o <= m[ae]; end
endmodule
