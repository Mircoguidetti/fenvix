module m09(input clk, input [3:0] a, input [15:0] v, output logic y, output logic [3:0] z); // reads beside the end with guard
always_ff @(posedge clk) begin y <= a == 15 ? 1'b0 : v[a + 1]; z <= a < 13 ? v[a +: 4] : 4'(v >> a); end endmodule
