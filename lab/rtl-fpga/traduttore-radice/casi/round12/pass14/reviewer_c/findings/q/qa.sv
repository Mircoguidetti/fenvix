module sub(input clk, en, input [7:0] a, output logic [7:0] q); initial q = en ? 5 : 9; always_ff @(posedge clk) q <= q + a; endmodule
module qa(input clk, c, input [7:0] a, b, output [7:0] o); wire [7:0] x, y; sub s(clk, 1'b1, a, x); sub t(clk, 1'b0, b, y); assign o = x ^ y; endmodule
