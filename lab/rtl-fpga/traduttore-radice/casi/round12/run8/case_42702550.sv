//C clk=2
module case_42702550(input clk, input [5:0] a, input [5:0] b, input [3:0] s, output reg [0:0] q0, output [3:0] z);
  reg [5:0] t; integer i; assign z = t[3:0];
  always @* begin t[3:0] = (a[3:0] ^ b[3:0]); t[3:2] = a[1:0]; q0 = t[s[1:0]]; t[1:1] = {1{s[2]}}; t[0:0] = a[0:0]; end
endmodule
