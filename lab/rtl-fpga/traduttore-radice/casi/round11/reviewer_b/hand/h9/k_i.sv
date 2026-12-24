//C clk=2
module k_i(input clk, input rst_n, input [3:0] a, output reg [3:0] q); always @(posedge clk or negedge rst_n) if (!rst_n) q[1:0] <= 0; else q[1:0] <= a[1:0]; always @(posedge clk) q[3:2] <= a[3:2]; endmodule
