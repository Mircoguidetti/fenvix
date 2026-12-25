//C clk=2
module case_271003368(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [43:0] o0, output logic [95:0] o1, output logic [95:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 always_ff @(posedge clk) o0 <= 44'({32'(a<b ? 32'(32'(v) << 7) : 32'(!n[j])), 12'(b)} == 44'(44'((~32'(m[i]))) - 44'((~{32{e[3]}}))));
 assign o1 = 96'(32'(-32'(m[i]==m[j])));
 always_ff @(posedge clk) o2 <= ({28'(m[j]), 32'(e[3] ? 32'(-32'(m[0])) : 32'(-32'(a==b))), 36'(32'(m[j]))} ^ {24'(b), (~(~32'(-32'(n[i])))), {8'(m[j]), 32'(-32'(n[i]))}});
endmodule
