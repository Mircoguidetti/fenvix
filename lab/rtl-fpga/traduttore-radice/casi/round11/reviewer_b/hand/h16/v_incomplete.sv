//C clk=2
module v_incomplete(input clk, input [3:0] a, input [3:0] b, output reg [3:0] y, output reg [3:0] q); always @(a) y = a + b; always @(posedge clk) q <= y; endmodule
