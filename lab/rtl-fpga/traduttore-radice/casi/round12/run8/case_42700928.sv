//C clk=2
module case_42700928(input clk, input [32:0] a, input [32:0] b, input [3:0] s, output reg [0:0] q0, output [7:0] z);
  reg [32:0] t; integer i; assign z = t[7:0];
  always @* begin t[7:0] = (a[7:0] ^ b[7:0]); q0 = t[s[1:0]]; t[5:3] = a[2:0]; end
endmodule
