//C clk=2
module k_k(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q[1:0] <= a[1:0]; always @(negedge clk) q[3:2] <= a[3:2]; endmodule
