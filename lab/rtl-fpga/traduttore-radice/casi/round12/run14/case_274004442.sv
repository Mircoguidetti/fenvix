//C clk=2
module case_274004442(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [35:0] o0, output logic [43:0] o1, output logic [71:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 assign o0 = 36'({32'(a>8'd77 ? 32'(32'(m[j]) & 32'(a)) : 32'(32'(m[j]) + e)), 4'(a)} == {32'(-32'(-32'(a==b))), 4'(a)});
 assign o1 = {32'(32'(m[i]==m[j] ? 32'(n[i]) : 32'(m[0])) << 5), 12'(m[i])};
 always_ff @(posedge clk) o2 <= 72'({4'(m[j]), 32'(-32'(a<b)), {4'(e), (~{32{a>8'd77}})}} > {4'(e), (~32'({32{n[i]}} & 32'(a))), {(~32'(m[0])), 4'(m[i])}});
endmodule
