//C clk=2
module k_e(input clk, input en, input [3:0] a, output reg [3:0] q); always_ff @(posedge clk iff en) q[1:0] <= a[1:0]; always_ff @(posedge clk) q[3:2] <= a[3:2]; endmodule
