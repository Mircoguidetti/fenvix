//C clk=2
module case_268502200(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [71:0] o0, output logic [71:0] o1, output logic [63:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 always_ff @(posedge clk) o0 <= 72'(72'({32{a>8'd77}}) ^ 72'(32'(32'(n[i] ? 32'(n[i]) : 32'(-32'(m[i]==m[j]))) << 3)));
 assign o1 = 72'({{(~32'(-32'(!n[j]))), 7'(a)}, (~32'(-32'(n[i]))), 1'(e[3])} > {2'(a), 32'(-32'(a>8'd77)), {6'(m[i]), 32'(!n[j] ? 32'(a<b ? 32'(m[j]) : 32'(e[3])) : 32'(m[i]==m[j] ? 32'(a<b) : {32{a<b}}))}});
 always_ff @(posedge clk) o2 <= 64'({32'(b), 32'(-32'(-{32{v}}))} == {32'(a), (~32'(m[0]))});
endmodule
