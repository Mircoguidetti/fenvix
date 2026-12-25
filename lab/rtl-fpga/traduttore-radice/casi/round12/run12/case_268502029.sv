//C clk=2
module case_268502029(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [71:0] o0, output logic [35:0] o1, output logic [35:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 always_ff @(posedge clk) o0 <= ({18'(m[j]), 32'(-(~e)), 22'(b)} ^ {5'(b), 32'(32'(-32'(a>8'd77)) - 32'(32'(m[j]) | 32'(m[i]))), 35'(35'(32'(v)) | 35'((~32'(-32'(m[0])))))});
 always_ff @(posedge clk) o1 <= 36'({32'(-32'(m[i])), 4'(m[j])} > 36'(36'(32'(m[0])) & 36'(32'(a>8'd77 ? 32'(32'(m[i]) << 7) : (~32'(m[j]))))));
 assign o2 = (36'(32'((~32'(v)) << 5)) >> 17);
endmodule
