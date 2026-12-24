//C clk=2
module b_force(input clk, input [3:0] a, input f, output reg [3:0] y); always @(posedge clk) y <= a; always @(posedge f) force y = 4'd3; always @(negedge f) release y; endmodule
