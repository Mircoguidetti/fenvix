module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 logic [3:0] m [4]; initial for (int i = 0; i < 4; i++) m[i] = start + i; always_ff @(posedge clk) m[0] <= m[1]; assign q = m[0];
endmodule
module c7(input clk, output [3:0] a); cnt u0(.clk, .start(4'd2), .q(a)); endmodule
