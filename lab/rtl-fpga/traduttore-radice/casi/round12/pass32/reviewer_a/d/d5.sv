// d5 output of an output with an initial in the middle
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module m(input clk, input [3:0] a, output reg [3:0] q = 4'd6); s u(.clk(clk), .a(a), .q(q)); endmodule
module t(input clk, input [3:0] a, output [3:0] y); m u(.clk(clk), .a(a), .q(y)); endmodule
