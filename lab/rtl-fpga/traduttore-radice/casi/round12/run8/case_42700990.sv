//C clk=2
module case_42700990(input clk, input [7:0] a, input [7:0] b, input [3:0] s, output reg [0:0] q0, output [6:0] z);
  reg [7:0] t; integer i; assign z = t[6:0];
  always @* begin t[6:0] = (a[6:0] ^ b[6:0]); q0 = t[s[1:0]]; t[6:6] = (a[0:0] ^ b[0:0]); t[6:3] = {4{s[0]}}; end
  assign t[7:7] = (a[0:0] ^ b[0:0]);
endmodule
