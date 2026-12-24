//C clk=2
module x_xbar(input clk, input [1023:0] d, input [159:0] s, output reg [1023:0] q); integer i; always @(posedge clk) for (i = 0; i < 32; i = i + 1) q[32*i +: 32] <= d[32*s[5*i +: 5] +: 32]; endmodule
