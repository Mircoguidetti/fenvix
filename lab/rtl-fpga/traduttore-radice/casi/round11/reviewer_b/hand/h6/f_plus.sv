//C clk=2
module f_plus(input clk, input [3:0] a, output reg [3:0] q); reg f; initial f = $test$plusargs("fast"); always @(posedge clk) q <= f ? a : ~a; endmodule
