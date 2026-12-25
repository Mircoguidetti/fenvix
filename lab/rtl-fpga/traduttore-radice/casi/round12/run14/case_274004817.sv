//C clk=2
module case_274004817(input clk, input [7:0] a, b, input [1:0] i, j, input v, input [31:0] e, output logic [71:0] o0, output logic [47:0] o1, output logic [63:0] o2);
 logic [15:0] m[4]; logic n[4]; always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= v; end
 always_ff @(posedge clk) o0 <= (72'(72'(32'(m[j])) + 72'(32'(32'({32{a<b}} << 7) << 7))) ^ {4'(a), (~32'(m[j])), {4'(a), (~32'(32'(m[j]) << 8))}});
 assign o1 = (48'((~32'(32'(a>8'd77) << 8))) >> 14);
 assign o2 = {32'(a), 32'(m[0])};
endmodule
