//C clk=2
module case_274001654(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [95:0] o0, output logic [47:0] o1, output logic [71:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 always_ff @(posedge clk) o0 <= 96'({39'(32'(!n[j])), 32'(-32'(a<b)), 25'(a)} == 96'((~32'(32'(-32'(v)) << 6))));
 assign o1 = 48'(32'(v));
 assign o2 = (72'(72'(32'(a)) | 72'({32{v}})) ^ {4'(e), 32'(a<b ? (~32'(a==b)) : 32'(m[i])), 36'(32'(-32'(n[i])))});
endmodule
