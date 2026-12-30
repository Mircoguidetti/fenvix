module e7(input clk, input [1:0] ae, h, input [35:0] d, output logic [35:0] o);
 logic [35:0] m [4]; always_ff @(posedge clk) begin m[m[h][1:0]] = d; m[m[h][33:32]] = ~d; o <= m[ae]; end
endmodule
