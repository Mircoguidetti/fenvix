//C clk=2
module case_268500427(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [63:0] o0, output logic [95:0] o1, output logic [59:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 assign o0 = 64'({32'(32'({32{n[i]}} + 32'(-32'(n[i]))) << 6), 32'(e)} > {32'(-32'(a>8'd77)), 32'(m[j])});
 always_ff @(posedge clk) o1 <= ({1'(v), 32'(-32'(-32'(-32'(n[i])))), 63'(63'((~(~32'(a<b)))) | 63'(32'(-32'(n[i] ? 32'(v) : {32{a==b}}))))} ^ {33'(33'(32'(32'(a>8'd77) + (~{32{n[i]}}))) ^ 33'(32'(e << 2))), 32'(!n[j]), 31'(m[i])});
 always_ff @(posedge clk) o2 <= ({28'(e), 32'(a==b ? 32'(32'(m[j]) << 4) : 32'd1)} >> 4);
endmodule
