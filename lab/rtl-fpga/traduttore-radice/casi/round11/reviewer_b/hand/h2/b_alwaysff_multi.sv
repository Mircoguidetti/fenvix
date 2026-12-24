//C clk=2
module b_alwaysff_multi(input clk, input [7:0] d, input [1:0] e, output reg [7:0] q); always @(posedge clk) if (e[0]) q[3:0] <= d[3:0]; always @(posedge clk) if (e[1]) q[7:4] <= d[7:4]; endmodule
