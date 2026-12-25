//C clk=2
module case_277004923(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [32:0] o0, output logic [43:0] o1, output logic [71:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 assign o0 = 33'({32'(m[j]), 1'(v)} > {32'(-32'(32'(m[j]) ^ 32'(-32'(!n[j])))), 1'(!n[j])});
 always_ff @(posedge clk) o1 <= ({32'(n[i] ? 32'(-32'hffffffff) : 32'(m[i])), 12'(a)} >> 10);
 assign o2 = ({4'(b), 32'(-32'(a>8'd77)), {4'(e), 32'(-32'(a==b))}} >> 17);
endmodule
