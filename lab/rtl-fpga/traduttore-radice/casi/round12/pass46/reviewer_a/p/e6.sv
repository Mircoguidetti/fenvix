module e6(input clk, input [2:0] ae, h, input [63:0] d, output logic [69:0] o);
 logic [69:0] m [8]; always_ff @(posedge clk) begin m[m[h][2:0]] <= {ae, 3'b0, d}; o <= m[ae]; end
endmodule
