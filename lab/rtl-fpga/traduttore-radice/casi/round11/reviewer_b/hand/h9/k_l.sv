//C clk=2
module k_l(input clk, input [3:0] en, input [3:0] a, output reg [3:0] q); genvar i; for (i = 0; i < 4; i++) always_ff @(posedge clk iff en[i]) q[i] <= a[i]; endmodule
