module sub(input [7:0] a, output [7:0] x, y); assign x = a; endmodule
module nl(input clk, c, input [7:0] a, b, output [7:0] o); wire [7:0] y; sub s(a, o, y); wire [7:0] z; sub t(b, , z); logic [7:0] q; always_ff @(posedge clk) q <= y; endmodule
