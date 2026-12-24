//C clk=2,clk2=4
module k_j(input clk, input clk2, input [3:0] a, output reg [3:0] q); always @(posedge clk) q[1:0] <= a[1:0]; always @(posedge clk2) q[3:2] <= a[3:2]; endmodule
