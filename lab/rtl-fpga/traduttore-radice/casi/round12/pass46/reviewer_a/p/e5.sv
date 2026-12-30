module e5(input clk, input [6:0] ae, input [99:0] d, output logic [99:0] o);
 logic [99:0] m; always_ff @(posedge clk) begin m = d; m[m[6:0] % 30 +: 70] = d[80:11]; o <= m; end
endmodule
