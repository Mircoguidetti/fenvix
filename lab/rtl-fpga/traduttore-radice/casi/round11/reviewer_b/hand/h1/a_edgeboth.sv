//C clk=2
module a_edgeboth(input clk, input [3:0] a, output reg [3:0] y, output reg [3:0] c); always @(edge clk) y <= a; always @(posedge clk or negedge clk) c <= c + a; endmodule
