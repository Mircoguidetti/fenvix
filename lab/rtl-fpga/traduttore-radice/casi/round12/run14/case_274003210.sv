//C clk=2
module case_274003210(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [95:0] o0, output logic [71:0] o1, output logic [39:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 always_ff @(posedge clk) o0 <= ({51'(51'(32'(-32'(a==b))) - 51'(32'(!n[j]))), (~32'(a>8'd77)), 13'(a)} >> 19);
 assign o1 = ({37'(32'(-32'(a<b ? 32'(a<b) : 32'(m[j])))), 32'(-32'(m[i]==m[j])), 3'(m[j])} ^ {6'(m[j]), 32'(-32'(n[i])), {2'(e), 32'({32{a<b}} << 7)}});
 always_ff @(posedge clk) o2 <= 40'((~(~32'(-32'(!n[j])))));
endmodule
