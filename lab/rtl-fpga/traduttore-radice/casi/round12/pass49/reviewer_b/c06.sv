//C clk=2
module c06(input clk, a, b, c, input [7:0] d, output logic [7:0] q, r, s, output logic [7:0] y);
 // mixed latch / pulse latch / negedge ram write
 logic [7:0] m[4]; logic [1:0] w; logic we; logic [7:0] dl;
 always_latch if (~clk) begin we = a; w = {b, c}; dl = d; end
 wire wck = clk & we; always_latch if (wck) m[w] = dl;
 assign y = m[{c, b}]; always_ff @(negedge clk) q <= y; always_ff @(posedge clk) r <= m[0] ^ m[3];
 always_comb s = m[1] + m[2];
endmodule
